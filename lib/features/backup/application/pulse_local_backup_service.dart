import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/pulse_backup_crypto.dart';

final pulseLocalBackupServiceProvider = Provider<PulseLocalBackupService>((
  ref,
) {
  return PulseLocalBackupService(ref.watch(appDatabaseProvider));
});

class PulseLocalBackupFileInfo {
  const PulseLocalBackupFileInfo({
    required this.file,
    required this.fileName,
    required this.sizeBytes,
    required this.modifiedAt,
    required this.isEncrypted,
  });

  final File file;
  final String fileName;
  final int sizeBytes;
  final DateTime modifiedAt;
  final bool isEncrypted;
}

class PulseLocalBackupResult {
  const PulseLocalBackupResult({
    required this.file,
    required this.fileName,
    required this.directoryPath,
    required this.recordCount,
    required this.sizeBytes,
    required this.createdAt,
  });

  final File file;
  final String fileName;
  final String directoryPath;
  final int recordCount;
  final int sizeBytes;
  final DateTime createdAt;
}

class PulseLocalRestoreResult {
  const PulseLocalRestoreResult({
    required this.fileName,
    required this.recordCount,
    required this.restoredAt,
  });

  final String fileName;
  final int recordCount;
  final DateTime restoredAt;
}

/// Manages encrypted local storage backups and atomic full-database restores
/// for all 9 Mika Pulse tables (including legacy Mika history tables).
///
/// Also supports restoring legacy plain `PULSE_Backup.json` exports placed in
/// the local backup directory.
class PulseLocalBackupService {
  PulseLocalBackupService(
    this._database, {
    PulseBackupCrypto? crypto,
    this.backupDirectoryResolver,
  }) : _crypto = crypto ?? PulseBackupCrypto();

  final AppDatabase _database;
  final PulseBackupCrypto _crypto;
  final Future<Directory> Function()? backupDirectoryResolver;

  static const String encryptedExtension = '.pulsebackup';
  static const String plainJsonExtension = '.json';
  static const String _filePrefix = 'MikaPulse_Backup_';
  static const int _backupFormatVersion = 1;
  static const String _lastLocalBackupAtKey = 'pulse_local_backup_last_at';

  Future<Directory> resolveBackupDirectory() async {
    final Directory target;
    if (backupDirectoryResolver != null) {
      target = await backupDirectoryResolver!();
    } else {
      Directory? baseDir;
      if (!kIsWeb && Platform.isAndroid) {
        try {
          baseDir = await getExternalStorageDirectory();
        } catch (_) {
          baseDir = null;
        }
      }
      baseDir ??= await getApplicationDocumentsDirectory();
      target = Directory(
        '${baseDir.path}${Platform.pathSeparator}PULSE_LocalBackups',
      );
    }

    if (!await target.exists()) {
      await target.create(recursive: true);
    }
    return target;
  }

  /// Creates an AES-256-GCM encrypted backup of all 9 tables on internal storage.
  Future<PulseLocalBackupResult> createEncryptedBackup({
    required String passphrase,
  }) async {
    if (passphrase.trim().length < 6) {
      throw ArgumentError('Passphrase must be at least 6 characters.');
    }

    final payload = await _buildBackupPayload();
    final plaintext = await _encodeJsonInIsolate(payload);
    final encryptedEnvelope = await _crypto.encryptWithPassphrase(
      plaintext,
      passphrase,
    );

    final directory = await resolveBackupDirectory();
    final createdAt = DateTime.now();
    final fileName =
        '$_filePrefix${_formatTimestamp(createdAt)}$encryptedExtension';
    final targetFile = File(
      '${directory.path}${Platform.pathSeparator}$fileName',
    );
    final tempFile = File('${targetFile.path}.tmp');

    final bytes = utf8.encode(encryptedEnvelope);
    try {
      await tempFile.writeAsBytes(bytes, flush: true);
      if (await targetFile.exists()) {
        await targetFile.delete();
      }
      await tempFile.rename(targetFile.path);
    } catch (_) {
      if (await tempFile.exists()) {
        try {
          await tempFile.delete();
        } catch (_) {}
      }
      rethrow;
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(
      _lastLocalBackupAtKey,
      createdAt.toIso8601String(),
    );

    final recordCounts = payload['recordCounts'] as Map<String, dynamic>;
    final recordCount = recordCounts.values.fold<int>(
      0,
      (total, value) => total + (value as int),
    );

    return PulseLocalBackupResult(
      file: targetFile,
      fileName: fileName,
      directoryPath: directory.path,
      recordCount: recordCount,
      sizeBytes: bytes.length,
      createdAt: createdAt,
    );
  }

  /// Lists `.pulsebackup` and `.json` backup files in the local backup folder.
  Future<List<PulseLocalBackupFileInfo>> listBackupFiles() async {
    final directory = await resolveBackupDirectory();
    final entities = await directory.list().toList();
    final results = <PulseLocalBackupFileInfo>[];

    for (final entity in entities) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.isEmpty
          ? entity.path.split(Platform.pathSeparator).last
          : entity.uri.pathSegments.last;

      final isEncrypted = name.endsWith(encryptedExtension);
      final isPlainJson = name.endsWith(plainJsonExtension);
      if (!isEncrypted && !isPlainJson) continue;

      final stat = await entity.stat();
      results.add(
        PulseLocalBackupFileInfo(
          file: entity,
          fileName: name,
          sizeBytes: stat.size,
          modifiedAt: stat.modified,
          isEncrypted: isEncrypted,
        ),
      );
    }

    results.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return results;
  }

  Future<void> deleteBackupFile(File file) async {
    final backupDir = await resolveBackupDirectory();
    if (!file.absolute.path.startsWith(backupDir.absolute.path)) {
      throw ArgumentError('Refusing to delete file outside backup directory.');
    }
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Restores either an encrypted `.pulsebackup` (with [passphrase]) or a
  /// legacy plain `pulse_database_backup` `.json` file atomically.
  Future<PulseLocalRestoreResult> restoreFromBackup({
    required File file,
    String? passphrase,
  }) async {
    if (!await file.exists()) {
      throw const PulseBackupCorruptedException('Backup file does not exist.');
    }

    final rawContent = await file.readAsString();
    final Object? rawDecoded;
    try {
      rawDecoded = await _decodeJsonInIsolate(rawContent);
    } catch (_) {
      throw const PulseBackupCorruptedException();
    }

    if (rawDecoded is! Map<String, dynamic>) {
      throw const PulseBackupCorruptedException();
    }

    final Map<String, dynamic> payload;
    if (rawDecoded['format'] == PulseBackupCrypto.envelopeFormat) {
      if (passphrase == null || passphrase.isEmpty) {
        throw const PulseBackupInvalidPassphraseException(
          'Passphrase is required to decrypt this backup.',
        );
      }
      final decryptedJson = await _crypto.decryptWithPassphrase(
        rawContent,
        passphrase,
      );
      final Object? innerDecoded;
      try {
        innerDecoded = await _decodeJsonInIsolate(decryptedJson);
      } catch (_) {
        throw const PulseBackupCorruptedException();
      }
      if (innerDecoded is! Map<String, dynamic>) {
        throw const PulseBackupCorruptedException();
      }
      payload = innerDecoded;
    } else {
      payload = rawDecoded;
    }

    if (payload['format'] != 'pulse_database_backup' ||
        payload['data'] is! Map<String, dynamic>) {
      throw const PulseBackupCorruptedException();
    }

    final data = payload['data'] as Map<String, dynamic>;
    final walletsRaw = _readRowList(data['wallets']);
    final transactionsRaw = _readRowList(data['transactions']);
    final budgetsRaw = _readRowList(data['budgets']);
    final transfersRaw = _readRowList(data['transfers']);
    final memoriesRaw = _readRowList(data['mika_memories']);
    final conversationsRaw = _readRowList(data['mika_conversations']);
    final messagesRaw = _readRowList(data['mika_conversation_messages']);
    final notificationsRaw = _readRowList(data['app_notifications']);
    final profilesRaw = _readRowList(data['app_profiles']);
    final loansRaw = _readRowList(data['loans']);
    final loanRepaymentsRaw = _readRowList(data['loan_repayments']);
    final savingsGoalsRaw = _readRowList(data['savings_goals']);
    final savingsMovementsRaw = _readRowList(data['savings_movements']);
    final savingsReminderEventsRaw = _readRowList(
      data['savings_income_reminder_events'],
    );
    final expLedgerRaw = _readRowList(data['exp_ledger']);
    final monthlyIncomeBucketsRaw = _readRowList(
      data['monthly_income_exp_buckets'],
    );
    final badgeUnlocksRaw = _readRowList(data['demon_court_badge_unlocks']);
    final backfillRunsRaw = _readRowList(data['demon_court_backfill_runs']);
    final questRecordsRaw = _readRowList(data['demon_court_quest_records']);
    final achievementsRaw = _readRowList(data['demon_court_achievements']);
    final streakDaysRaw = _readRowList(data['demon_court_streak_days']);
    final streakStateRaw = _readRowList(data['demon_court_streak_state']);
    final profileCosmeticsRaw = _readRowList(
      data['demon_court_profile_cosmetics'],
    );

    final totalRecords =
        walletsRaw.length +
        transactionsRaw.length +
        budgetsRaw.length +
        transfersRaw.length +
        memoriesRaw.length +
        conversationsRaw.length +
        messagesRaw.length +
        notificationsRaw.length +
        profilesRaw.length +
        loansRaw.length +
        loanRepaymentsRaw.length +
        savingsGoalsRaw.length +
        savingsMovementsRaw.length +
        savingsReminderEventsRaw.length +
        expLedgerRaw.length +
        monthlyIncomeBucketsRaw.length +
        badgeUnlocksRaw.length +
        backfillRunsRaw.length +
        questRecordsRaw.length +
        achievementsRaw.length +
        streakDaysRaw.length +
        streakStateRaw.length +
        profileCosmeticsRaw.length;

    await _database.transaction(() async {
      // Delete child tables before parent tables to satisfy FK constraints.
      await _database.delete(_database.demonCourtProfileCosmetics).go();
      await _database.delete(_database.demonCourtStreakState).go();
      await _database.delete(_database.demonCourtStreakDays).go();
      await _database.delete(_database.demonCourtAchievements).go();
      await _database.delete(_database.demonCourtQuestRecords).go();
      await _database.delete(_database.demonCourtBackfillRuns).go();
      await _database.delete(_database.expLedger).go();
      await _database.delete(_database.monthlyIncomeExpBuckets).go();
      await _database.delete(_database.demonCourtBadgeUnlocks).go();
      await _database.delete(_database.savingsIncomeReminderEvents).go();
      await _database.delete(_database.savingsMovements).go();
      await _database.delete(_database.transfers).go();
      await _database.delete(_database.savingsGoals).go();
      await _database.delete(_database.loanRepayments).go();
      await _database.delete(_database.loans).go();
      await _database.delete(_database.transactions).go();
      await _database.delete(_database.mikaConversationMessages).go();
      await _database.delete(_database.mikaConversations).go();
      await _database.delete(_database.mikaMemories).go();
      await _database.delete(_database.budgets).go();
      await _database.delete(_database.appNotifications).go();
      await _database.delete(_database.appProfiles).go();
      await _database.delete(_database.wallets).go();

      await _database.batch((batch) {
        if (walletsRaw.isNotEmpty) {
          batch.insertAll(
            _database.wallets,
            walletsRaw.map(
              (row) => WalletsCompanion(
                id: Value(_requireInt(row, 'id')),
                name: Value(_requireString(row, 'name')),
                type: Value(_requireString(row, 'type')),
                initialBalance: Value(_optionalInt(row, 'initialBalance') ?? 0),
                isArchived: Value(_optionalBool(row, 'isArchived') ?? false),
                isSavingsWallet: Value(
                  _optionalBool(row, 'isSavingsWallet') ?? false,
                ),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (transactionsRaw.isNotEmpty) {
          batch.insertAll(
            _database.transactions,
            transactionsRaw.map(
              (row) => TransactionsCompanion(
                id: Value(_requireInt(row, 'id')),
                title: Value(_requireString(row, 'title')),
                amount: Value(_requireInt(row, 'amount')),
                type: Value(_requireString(row, 'type')),
                category: Value(_requireString(row, 'category')),
                transactionDate: Value(_parseDateTime(row['transactionDate'])),
                note: Value(row['note'] as String?),
                walletId: Value(_optionalInt(row, 'walletId')),
                createdAt: Value(_parseDateTime(row['createdAt'])),
                rewardMonth: Value(_optionalString(row, 'rewardMonth')),
              ),
            ),
          );
        }

        if (budgetsRaw.isNotEmpty) {
          batch.insertAll(
            _database.budgets,
            budgetsRaw.map(
              (row) => BudgetsCompanion(
                id: Value(_requireInt(row, 'id')),
                category: Value(_requireString(row, 'category')),
                amount: Value(_requireInt(row, 'amount')),
                budgetMonth: Value(_parseDateTime(row['budgetMonth'])),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (savingsGoalsRaw.isNotEmpty) {
          batch.insertAll(
            _database.savingsGoals,
            savingsGoalsRaw.map(
              (row) => SavingsGoalsCompanion(
                id: Value(_requireInt(row, 'id')),
                name: Value(_requireString(row, 'name')),
                targetAmount: Value(_requireInt(row, 'targetAmount')),
                fundingWalletId: Value(_requireInt(row, 'fundingWalletId')),
                targetDate: Value(
                  row['targetDate'] == null
                      ? null
                      : _parseDateTime(row['targetDate']),
                ),
                description: Value(_optionalString(row, 'description')),
                reminderEnabled: Value(
                  _optionalBool(row, 'reminderEnabled') ?? true,
                ),
                contributionPercentage: Value(
                  _optionalDouble(row, 'contributionPercentage') ?? 10.0,
                ),
                isArchived: Value(_optionalBool(row, 'isArchived') ?? false),
                isDeleted: Value(_optionalBool(row, 'isDeleted') ?? false),
                deletedAt: Value(
                  row['deletedAt'] == null
                      ? null
                      : _parseDateTime(row['deletedAt']),
                ),
                createdAt: Value(_parseDateTime(row['createdAt'])),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (transfersRaw.isNotEmpty) {
          batch.insertAll(
            _database.transfers,
            transfersRaw.map(
              (row) => TransfersCompanion(
                id: Value(_requireInt(row, 'id')),
                sourceWalletId: Value(_requireInt(row, 'sourceWalletId')),
                destinationWalletId: Value(
                  _requireInt(row, 'destinationWalletId'),
                ),
                amount: Value(_requireInt(row, 'amount')),
                transferDate: Value(_parseDateTime(row['transferDate'])),
                note: Value(row['note'] as String?),
                kind: Value(_optionalString(row, 'kind') ?? 'standard'),
                savingsGoalId: Value(_optionalInt(row, 'savingsGoalId')),
                linkedIncomeTransactionId: Value(
                  _optionalInt(row, 'linkedIncomeTransactionId'),
                ),
                isVoided: Value(_optionalBool(row, 'isVoided') ?? false),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (memoriesRaw.isNotEmpty) {
          batch.insertAll(
            _database.mikaMemories,
            memoriesRaw.map(
              (row) => MikaMemoriesCompanion(
                id: Value(_requireInt(row, 'id')),
                memoryKey: Value(_requireString(row, 'memoryKey')),
                content: Value(_requireString(row, 'content')),
                category: Value(_requireString(row, 'category')),
                sensitivity: Value(
                  _optionalString(row, 'sensitivity') ?? 'nonSensitive',
                ),
                createdAt: Value(_parseDateTime(row['createdAt'])),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (conversationsRaw.isNotEmpty) {
          batch.insertAll(
            _database.mikaConversations,
            conversationsRaw.map(
              (row) => MikaConversationsCompanion(
                id: Value(_requireInt(row, 'id')),
                title: Value(_requireString(row, 'title')),
                createdAt: Value(_parseDateTime(row['createdAt'])),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (messagesRaw.isNotEmpty) {
          batch.insertAll(
            _database.mikaConversationMessages,
            messagesRaw.map(
              (row) => MikaConversationMessagesCompanion(
                id: Value(_requireInt(row, 'id')),
                conversationId: Value(_requireInt(row, 'conversationId')),
                isUser: Value(_optionalBool(row, 'isUser') ?? false),
                content: Value(_requireString(row, 'content')),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (notificationsRaw.isNotEmpty) {
          batch.insertAll(
            _database.appNotifications,
            notificationsRaw.map(
              (row) => AppNotificationsCompanion(
                id: Value(_requireInt(row, 'id')),
                title: Value(_requireString(row, 'title')),
                message: Value(_requireString(row, 'message')),
                type: Value(_requireString(row, 'type')),
                deduplicationKey: Value(row['deduplicationKey'] as String?),
                isRead: Value(_optionalBool(row, 'isRead') ?? false),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (profilesRaw.isNotEmpty) {
          batch.insertAll(
            _database.appProfiles,
            profilesRaw.map(
              (row) => AppProfilesCompanion(
                id: Value(_requireInt(row, 'id')),
                displayName: Value(_optionalString(row, 'displayName') ?? ''),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (loansRaw.isNotEmpty) {
          batch.insertAll(
            _database.loans,
            loansRaw.map(
              (row) => LoansCompanion(
                id: Value(_requireInt(row, 'id')),
                borrowerName: Value(_requireString(row, 'borrowerName')),
                amount: Value(_requireInt(row, 'amount')),
                sourceWalletId: Value(_requireInt(row, 'sourceWalletId')),
                loanDate: Value(_parseDateTime(row['loanDate'])),
                dueDate: Value(
                  row['dueDate'] == null
                      ? null
                      : _parseDateTime(row['dueDate']),
                ),
                note: Value(_optionalString(row, 'note')),
                isVoided: Value(_optionalBool(row, 'isVoided') ?? false),
                reminderEnabled: Value(
                  _optionalBool(row, 'reminderEnabled') ?? false,
                ),
                reminderDateTime: Value(
                  row['reminderDateTime'] == null
                      ? null
                      : _parseDateTime(row['reminderDateTime']),
                ),
                reminderRecurrence: Value(
                  _optionalString(row, 'reminderRecurrence') ?? 'once',
                ),
                createdAt: Value(_parseDateTime(row['createdAt'])),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (loanRepaymentsRaw.isNotEmpty) {
          batch.insertAll(
            _database.loanRepayments,
            loanRepaymentsRaw.map(
              (row) => LoanRepaymentsCompanion(
                id: Value(_requireInt(row, 'id')),
                loanId: Value(_requireInt(row, 'loanId')),
                destinationWalletId: Value(
                  _requireInt(row, 'destinationWalletId'),
                ),
                amount: Value(_requireInt(row, 'amount')),
                repaymentDate: Value(_parseDateTime(row['repaymentDate'])),
                note: Value(_optionalString(row, 'note')),
                isVoided: Value(_optionalBool(row, 'isVoided') ?? false),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (savingsMovementsRaw.isNotEmpty) {
          batch.insertAll(
            _database.savingsMovements,
            savingsMovementsRaw.map(
              (row) => SavingsMovementsCompanion(
                id: Value(_requireInt(row, 'id')),
                goalId: Value(_requireInt(row, 'goalId')),
                walletId: Value(_requireInt(row, 'walletId')),
                type: Value(_requireString(row, 'type')),
                amount: Value(_requireInt(row, 'amount')),
                movementDate: Value(_parseDateTime(row['movementDate'])),
                transferId: Value(_optionalInt(row, 'transferId')),
                isLegacyVirtual: Value(
                  _optionalBool(row, 'isLegacyVirtual') ??
                      (_optionalInt(row, 'transferId') == null),
                ),
                linkedIncomeTransactionId: Value(
                  _optionalInt(row, 'linkedIncomeTransactionId'),
                ),
                note: Value(_optionalString(row, 'note')),
                isVoided: Value(_optionalBool(row, 'isVoided') ?? false),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (savingsReminderEventsRaw.isNotEmpty) {
          batch.insertAll(
            _database.savingsIncomeReminderEvents,
            savingsReminderEventsRaw.map(
              (row) => SavingsIncomeReminderEventsCompanion(
                id: Value(_requireInt(row, 'id')),
                incomeTransactionId: Value(
                  _requireInt(row, 'incomeTransactionId'),
                ),
                outcome: Value(_requireString(row, 'outcome')),
                savingsMovementId: Value(
                  _optionalInt(row, 'savingsMovementId'),
                ),
                handledAt: Value(_parseDateTime(row['handledAt'])),
              ),
            ),
          );
        }

        if (expLedgerRaw.isNotEmpty) {
          batch.insertAll(
            _database.expLedger,
            expLedgerRaw.map(
              (row) => ExpLedgerCompanion(
                id: Value(_requireInt(row, 'id')),
                eventKey: Value(_requireString(row, 'eventKey')),
                sourceEventType: Value(_requireString(row, 'sourceEventType')),
                sourceRecordId: Value(_optionalInt(row, 'sourceRecordId')),
                expAmount: Value(_requireInt(row, 'expAmount')),
                rewardCategory: Value(_requireString(row, 'rewardCategory')),
                rewardMonth: Value(_optionalString(row, 'rewardMonth')),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (monthlyIncomeBucketsRaw.isNotEmpty) {
          batch.insertAll(
            _database.monthlyIncomeExpBuckets,
            monthlyIncomeBucketsRaw.map(
              (row) => MonthlyIncomeExpBucketsCompanion(
                rewardMonth: Value(_requireString(row, 'rewardMonth')),
                eligibleIncomeTotal: Value(
                  _optionalInt(row, 'eligibleIncomeTotal') ?? 0,
                ),
                grantedExp: Value(_optionalInt(row, 'grantedExp') ?? 0),
                adjustmentSeq: Value(_optionalInt(row, 'adjustmentSeq') ?? 0),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (badgeUnlocksRaw.isNotEmpty) {
          final restoreTime = DateTime.now();
          batch.insertAll(
            _database.demonCourtBadgeUnlocks,
            badgeUnlocksRaw.map(
              (row) => DemonCourtBadgeUnlocksCompanion(
                rankLevel: Value(_requireInt(row, 'rankLevel')),
                rankSlug: Value(_requireString(row, 'rankSlug')),
                unlockedAt: Value(_parseDateTime(row['unlockedAt'])),
                unlockedAtExp: Value(_optionalInt(row, 'unlockedAtExp') ?? 0),
                // Restored badges must never re-trigger Level-Up popups.
                popupShownAt: Value(
                  row['popupShownAt'] == null
                      ? restoreTime
                      : _parseDateTime(row['popupShownAt']),
                ),
              ),
            ),
          );
        }

        if (backfillRunsRaw.isNotEmpty) {
          final restoreTime = DateTime.now();
          batch.insertAll(
            _database.demonCourtBackfillRuns,
            backfillRunsRaw.map(
              (row) => DemonCourtBackfillRunsCompanion(
                backfillVersion: Value(_requireString(row, 'backfillVersion')),
                status: Value(_optionalString(row, 'status') ?? 'completed'),
                historicalExpEarned: Value(
                  _optionalInt(row, 'historicalExpEarned') ?? 0,
                ),
                fixedExpEarned: Value(_optionalInt(row, 'fixedExpEarned') ?? 0),
                incomeExpEarned: Value(
                  _optionalInt(row, 'incomeExpEarned') ?? 0,
                ),
                previousLifetimeExp: Value(
                  _optionalInt(row, 'previousLifetimeExp') ?? 0,
                ),
                finalLifetimeExp: Value(
                  _optionalInt(row, 'finalLifetimeExp') ?? 0,
                ),
                previousRankLevel: Value(
                  _optionalInt(row, 'previousRankLevel') ?? 1,
                ),
                newRankLevel: Value(_optionalInt(row, 'newRankLevel') ?? 1),
                newlyUnlockedLevelsCsv: Value(
                  _optionalString(row, 'newlyUnlockedLevelsCsv') ?? '',
                ),
                processedEligibleCount: Value(
                  _optionalInt(row, 'processedEligibleCount') ?? 0,
                ),
                completedAt: Value(_parseDateTime(row['completedAt'])),
                // Restored backfill summaries must never re-open popups.
                acknowledgedAt: Value(
                  row['acknowledgedAt'] == null
                      ? restoreTime
                      : _parseDateTime(row['acknowledgedAt']),
                ),
              ),
            ),
          );
        }

        if (questRecordsRaw.isNotEmpty) {
          batch.insertAll(
            _database.demonCourtQuestRecords,
            questRecordsRaw.map(
              (row) => DemonCourtQuestRecordsCompanion(
                instanceKey: Value(_requireString(row, 'instanceKey')),
                questId: Value(_requireString(row, 'questId')),
                periodType: Value(_requireString(row, 'periodType')),
                periodKey: Value(_requireString(row, 'periodKey')),
                progress: Value(_optionalInt(row, 'progress') ?? 0),
                target: Value(_requireInt(row, 'target')),
                rewardExp: Value(_optionalInt(row, 'rewardExp') ?? 0),
                completedAt: Value(
                  row['completedAt'] == null
                      ? null
                      : _parseDateTime(row['completedAt']),
                ),
                claimedAt: Value(
                  row['claimedAt'] == null
                      ? null
                      : _parseDateTime(row['claimedAt']),
                ),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (achievementsRaw.isNotEmpty) {
          batch.insertAll(
            _database.demonCourtAchievements,
            achievementsRaw.map(
              (row) => DemonCourtAchievementsCompanion(
                achievementId: Value(_requireString(row, 'achievementId')),
                category: Value(_requireString(row, 'category')),
                rewardExp: Value(_optionalInt(row, 'rewardExp') ?? 0),
                progressValue: Value(_optionalInt(row, 'progressValue') ?? 0),
                unlockedAt: Value(_parseDateTime(row['unlockedAt'])),
              ),
            ),
          );
        }

        if (streakDaysRaw.isNotEmpty) {
          batch.insertAll(
            _database.demonCourtStreakDays,
            streakDaysRaw.map(
              (row) => DemonCourtStreakDaysCompanion(
                dateKey: Value(_requireString(row, 'dateKey')),
                triggerSource: Value(_requireString(row, 'triggerSource')),
                qualifiedAt: Value(_parseDateTime(row['qualifiedAt'])),
              ),
            ),
          );
        }

        if (streakStateRaw.isNotEmpty) {
          batch.insertAll(
            _database.demonCourtStreakState,
            streakStateRaw.map(
              (row) => DemonCourtStreakStateCompanion(
                id: Value(_requireInt(row, 'id')),
                currentStreak: Value(_optionalInt(row, 'currentStreak') ?? 0),
                bestStreak: Value(_optionalInt(row, 'bestStreak') ?? 0),
                lastQualifyingDate: Value(
                  _optionalString(row, 'lastQualifyingDate'),
                ),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (profileCosmeticsRaw.isNotEmpty) {
          batch.insertAll(
            _database.demonCourtProfileCosmetics,
            profileCosmeticsRaw.map(
              (row) => DemonCourtProfileCosmeticsCompanion(
                id: Value(_requireInt(row, 'id')),
                equippedTitleId: Value(_optionalString(row, 'equippedTitleId')),
                featuredAchievementId: Value(
                  _optionalString(row, 'featuredAchievementId'),
                ),
                selectedFrameId: Value(_optionalString(row, 'selectedFrameId')),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }
      });

      if (walletsRaw.isEmpty) {
        await _database
            .into(_database.wallets)
            .insert(WalletsCompanion.insert(name: 'Cash', type: 'cash'));
      }
      if (profilesRaw.isEmpty) {
        await _database
            .into(_database.appProfiles)
            .insert(const AppProfilesCompanion(id: Value(1)));
      }
      // Guarantee initial Imp rank exists silently after legacy restores.
      final now = DateTime.now();
      await _database
          .into(_database.demonCourtBadgeUnlocks)
          .insert(
            DemonCourtBadgeUnlocksCompanion.insert(
              rankLevel: const Value(1),
              rankSlug: 'imp',
              unlockedAt: now,
              unlockedAtExp: const Value(0),
              popupShownAt: Value(now),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    });

    final fileName = file.path.split(Platform.pathSeparator).last;
    return PulseLocalRestoreResult(
      fileName: fileName,
      recordCount: totalRecords,
      restoredAt: DateTime.now(),
    );
  }

  Future<Map<String, Object?>> _buildBackupPayload() async {
    final exportedAt = DateTime.now().toUtc();

    return _database.transaction(() async {
      final transactionRows = await _database
          .select(_database.transactions)
          .get();
      final budgetRows = await _database.select(_database.budgets).get();
      final walletRows = await _database.select(_database.wallets).get();
      final transferRows = await _database.select(_database.transfers).get();
      final memoryRows = await _database.select(_database.mikaMemories).get();
      final conversationRows = await _database
          .select(_database.mikaConversations)
          .get();
      final messageRows = await _database
          .select(_database.mikaConversationMessages)
          .get();
      final notificationRows = await _database
          .select(_database.appNotifications)
          .get();
      final profileRows = await _database.select(_database.appProfiles).get();
      final loanRows = await _database.select(_database.loans).get();
      final loanRepaymentRows = await _database
          .select(_database.loanRepayments)
          .get();
      final savingsGoalRows = await _database
          .select(_database.savingsGoals)
          .get();
      final savingsMovementRows = await _database
          .select(_database.savingsMovements)
          .get();
      final savingsReminderEventRows = await _database
          .select(_database.savingsIncomeReminderEvents)
          .get();
      final expLedgerRows = await _database.select(_database.expLedger).get();
      final monthlyIncomeBucketRows = await _database
          .select(_database.monthlyIncomeExpBuckets)
          .get();
      final badgeUnlockRows = await _database
          .select(_database.demonCourtBadgeUnlocks)
          .get();
      final backfillRunRows = await _database
          .select(_database.demonCourtBackfillRuns)
          .get();
      final questRecordRows = await _database
          .select(_database.demonCourtQuestRecords)
          .get();
      final achievementRows = await _database
          .select(_database.demonCourtAchievements)
          .get();
      final streakDayRows = await _database
          .select(_database.demonCourtStreakDays)
          .get();
      final streakStateRows = await _database
          .select(_database.demonCourtStreakState)
          .get();
      final profileCosmeticRows = await _database
          .select(_database.demonCourtProfileCosmetics)
          .get();

      final data = <String, Object?>{
        'transactions': transactionRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'title': row.title,
                'amount': row.amount,
                'type': row.type,
                'category': row.category,
                'transactionDate': row.transactionDate.toIso8601String(),
                'note': row.note,
                'walletId': row.walletId,
                'createdAt': row.createdAt.toIso8601String(),
                'rewardMonth': row.rewardMonth,
              },
            )
            .toList(growable: false),
        'budgets': budgetRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'category': row.category,
                'amount': row.amount,
                'budgetMonth': row.budgetMonth.toIso8601String(),
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'wallets': walletRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'name': row.name,
                'type': row.type,
                'initialBalance': row.initialBalance,
                'isArchived': row.isArchived,
                'isSavingsWallet': row.isSavingsWallet,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'transfers': transferRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'sourceWalletId': row.sourceWalletId,
                'destinationWalletId': row.destinationWalletId,
                'amount': row.amount,
                'transferDate': row.transferDate.toIso8601String(),
                'note': row.note,
                'kind': row.kind,
                'savingsGoalId': row.savingsGoalId,
                'linkedIncomeTransactionId': row.linkedIncomeTransactionId,
                'isVoided': row.isVoided,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'mika_memories': memoryRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'memoryKey': row.memoryKey,
                'content': row.content,
                'category': row.category,
                'sensitivity': row.sensitivity,
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'mika_conversations': conversationRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'title': row.title,
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'mika_conversation_messages': messageRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'conversationId': row.conversationId,
                'isUser': row.isUser,
                'content': row.content,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'app_notifications': notificationRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'title': row.title,
                'message': row.message,
                'type': row.type,
                'deduplicationKey': row.deduplicationKey,
                'isRead': row.isRead,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'app_profiles': profileRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'displayName': row.displayName,
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'loans': loanRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'borrowerName': row.borrowerName,
                'amount': row.amount,
                'sourceWalletId': row.sourceWalletId,
                'loanDate': row.loanDate.toIso8601String(),
                'dueDate': row.dueDate?.toIso8601String(),
                'note': row.note,
                'isVoided': row.isVoided,
                'reminderEnabled': row.reminderEnabled,
                'reminderDateTime': row.reminderDateTime?.toIso8601String(),
                'reminderRecurrence': row.reminderRecurrence,
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'loan_repayments': loanRepaymentRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'loanId': row.loanId,
                'destinationWalletId': row.destinationWalletId,
                'amount': row.amount,
                'repaymentDate': row.repaymentDate.toIso8601String(),
                'note': row.note,
                'isVoided': row.isVoided,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'savings_goals': savingsGoalRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'name': row.name,
                'targetAmount': row.targetAmount,
                'fundingWalletId': row.fundingWalletId,
                'targetDate': row.targetDate?.toIso8601String(),
                'description': row.description,
                'reminderEnabled': row.reminderEnabled,
                'contributionPercentage': row.contributionPercentage,
                'isArchived': row.isArchived,
                'isDeleted': row.isDeleted,
                'deletedAt': row.deletedAt?.toIso8601String(),
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'savings_movements': savingsMovementRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'goalId': row.goalId,
                'walletId': row.walletId,
                'type': row.type,
                'amount': row.amount,
                'movementDate': row.movementDate.toIso8601String(),
                'transferId': row.transferId,
                'isLegacyVirtual': row.isLegacyVirtual,
                'linkedIncomeTransactionId': row.linkedIncomeTransactionId,
                'note': row.note,
                'isVoided': row.isVoided,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'savings_income_reminder_events': savingsReminderEventRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'incomeTransactionId': row.incomeTransactionId,
                'outcome': row.outcome,
                'savingsMovementId': row.savingsMovementId,
                'handledAt': row.handledAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'exp_ledger': expLedgerRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'eventKey': row.eventKey,
                'sourceEventType': row.sourceEventType,
                'sourceRecordId': row.sourceRecordId,
                'expAmount': row.expAmount,
                'rewardCategory': row.rewardCategory,
                'rewardMonth': row.rewardMonth,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'monthly_income_exp_buckets': monthlyIncomeBucketRows
            .map(
              (row) => <String, Object?>{
                'rewardMonth': row.rewardMonth,
                'eligibleIncomeTotal': row.eligibleIncomeTotal,
                'grantedExp': row.grantedExp,
                'adjustmentSeq': row.adjustmentSeq,
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_badge_unlocks': badgeUnlockRows
            .map(
              (row) => <String, Object?>{
                'rankLevel': row.rankLevel,
                'rankSlug': row.rankSlug,
                'unlockedAt': row.unlockedAt.toIso8601String(),
                'unlockedAtExp': row.unlockedAtExp,
                'popupShownAt': row.popupShownAt?.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_backfill_runs': backfillRunRows
            .map(
              (row) => <String, Object?>{
                'backfillVersion': row.backfillVersion,
                'status': row.status,
                'historicalExpEarned': row.historicalExpEarned,
                'fixedExpEarned': row.fixedExpEarned,
                'incomeExpEarned': row.incomeExpEarned,
                'previousLifetimeExp': row.previousLifetimeExp,
                'finalLifetimeExp': row.finalLifetimeExp,
                'previousRankLevel': row.previousRankLevel,
                'newRankLevel': row.newRankLevel,
                'newlyUnlockedLevelsCsv': row.newlyUnlockedLevelsCsv,
                'processedEligibleCount': row.processedEligibleCount,
                'completedAt': row.completedAt.toIso8601String(),
                'acknowledgedAt': row.acknowledgedAt?.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_quest_records': questRecordRows
            .map(
              (row) => <String, Object?>{
                'instanceKey': row.instanceKey,
                'questId': row.questId,
                'periodType': row.periodType,
                'periodKey': row.periodKey,
                'progress': row.progress,
                'target': row.target,
                'rewardExp': row.rewardExp,
                'completedAt': row.completedAt?.toIso8601String(),
                'claimedAt': row.claimedAt?.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_achievements': achievementRows
            .map(
              (row) => <String, Object?>{
                'achievementId': row.achievementId,
                'category': row.category,
                'rewardExp': row.rewardExp,
                'progressValue': row.progressValue,
                'unlockedAt': row.unlockedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_streak_days': streakDayRows
            .map(
              (row) => <String, Object?>{
                'dateKey': row.dateKey,
                'triggerSource': row.triggerSource,
                'qualifiedAt': row.qualifiedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_streak_state': streakStateRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'currentStreak': row.currentStreak,
                'bestStreak': row.bestStreak,
                'lastQualifyingDate': row.lastQualifyingDate,
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_profile_cosmetics': profileCosmeticRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'equippedTitleId': row.equippedTitleId,
                'featuredAchievementId': row.featuredAchievementId,
                'selectedFrameId': row.selectedFrameId,
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
      };

      final recordCounts = <String, int>{
        for (final entry in data.entries)
          entry.key: (entry.value as List).length,
      };

      return <String, Object?>{
        'format': 'pulse_database_backup',
        'backupFormatVersion': _backupFormatVersion,
        'application': <String, Object?>{'name': 'PULSE', 'version': '1.0.2'},
        'database': <String, Object?>{
          'name': 'pulse_database',
          'schemaVersion': _database.schemaVersion,
        },
        'exportedAt': exportedAt.toIso8601String(),
        'recordCounts': recordCounts,
        'data': data,
      };
    });
  }

  Future<DateTime?> getLastBackupAt() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_lastLocalBackupAtKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  static Future<String> _encodeJsonInIsolate(Map<String, Object?> payload) =>
      Isolate.run<String>(() => jsonEncode(payload));

  static Future<Object?> _decodeJsonInIsolate(String raw) =>
      Isolate.run<Object?>(() => jsonDecode(raw));

  static String _formatTimestamp(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}${two(dt.month)}${two(dt.day)}_'
        '${two(dt.hour)}${two(dt.minute)}${two(dt.second)}';
  }

  static List<Map<String, dynamic>> _readRowList(Object? raw) {
    if (raw == null) return const <Map<String, dynamic>>[];
    if (raw is! List) throw const PulseBackupCorruptedException();
    return raw
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const PulseBackupCorruptedException();
          }
          return item;
        })
        .toList(growable: false);
  }

  static int _requireInt(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is int) return value;
    throw const PulseBackupCorruptedException();
  }

  static int? _optionalInt(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is int) return value;
    throw const PulseBackupCorruptedException();
  }

  static double? _optionalDouble(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is num) return value.toDouble();
    throw const PulseBackupCorruptedException();
  }

  static String _requireString(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is String) return value;
    throw const PulseBackupCorruptedException();
  }

  static String? _optionalString(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is String) return value;
    throw const PulseBackupCorruptedException();
  }

  static bool? _optionalBool(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is bool) return value;
    throw const PulseBackupCorruptedException();
  }

  static DateTime _parseDateTime(Object? raw) {
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return parsed.toLocal();
    }
    throw const PulseBackupCorruptedException();
  }
}
