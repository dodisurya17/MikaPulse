import 'dart:io';

import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/pulse_backup_crypto.dart';
import 'pulse_profile_media_backup.dart';

/// Shared serialization and atomic restore codec used by both Cloud Backup
/// (`PulseBackupService`) and Encrypted Local Backup (`PulseLocalBackupService`).
///
/// Consolidating table serialization here eliminates ~1,000 lines of duplicated
/// code across backup services and guarantees that all 28 tables (including
/// legacy Mika tables, Demon Court tables, and My Bike tables) plus optional
/// profile personalization media stay 100% consistent across backup targets.
abstract final class PulseBackupCodec {
  static const int backupFormatVersion = 1;

  /// Core tables that must exist in every valid modern snapshot.
  static const List<String> requiredTables = <String>[
    'transactions',
    'budgets',
    'wallets',
    'transfers',
    'mika_memories',
    'mika_conversations',
    'mika_conversation_messages',
    'app_notifications',
    'app_profiles',
    'loans',
    'loan_repayments',
    'savings_goals',
    'savings_movements',
    'savings_income_reminder_events',
    'exp_ledger',
    'monthly_income_exp_buckets',
    'demon_court_badge_unlocks',
    'demon_court_backfill_runs',
    'demon_court_quest_records',
    'demon_court_achievements',
    'demon_court_streak_days',
    'demon_court_streak_state',
    'demon_court_profile_cosmetics',
    'bike_profiles',
    'bike_odometer_checkpoints',
    'bike_gps_rides',
    'bike_maintenance_schedules',
    'bike_maintenance_logs',
  ];

  /// Reads all 28 Drift tables inside a single consistent SQLite transaction
  /// and optionally attaches profile personalization media (`profileMedia`).
  static Future<Map<String, Object?>> buildBackupPayload(
    AppDatabase database, {
    required DateTime exportedAt,
    bool includeProfileMedia = true,
  }) async {
    final profileMedia = includeProfileMedia
        ? await PulseProfileMediaBackupHelper.exportSnapshot()
        : null;

    return database.transaction(() async {
      final transactionRows = await database
          .select(database.transactions)
          .get();
      final budgetRows = await database.select(database.budgets).get();
      final walletRows = await database.select(database.wallets).get();
      final transferRows = await database.select(database.transfers).get();
      final memoryRows = await database.select(database.mikaMemories).get();
      final conversationRows = await database
          .select(database.mikaConversations)
          .get();
      final messageRows = await database
          .select(database.mikaConversationMessages)
          .get();
      final notificationRows = await database
          .select(database.appNotifications)
          .get();
      final profileRows = await database.select(database.appProfiles).get();
      final loanRows = await database.select(database.loans).get();
      final loanRepaymentRows = await database
          .select(database.loanRepayments)
          .get();
      final savingsGoalRows = await database
          .select(database.savingsGoals)
          .get();
      final savingsMovementRows = await database
          .select(database.savingsMovements)
          .get();
      final savingsReminderEventRows = await database
          .select(database.savingsIncomeReminderEvents)
          .get();
      final expLedgerRows = await database.select(database.expLedger).get();
      final monthlyIncomeBucketRows = await database
          .select(database.monthlyIncomeExpBuckets)
          .get();
      final badgeUnlockRows = await database
          .select(database.demonCourtBadgeUnlocks)
          .get();
      final backfillRunRows = await database
          .select(database.demonCourtBackfillRuns)
          .get();
      final questRecordRows = await database
          .select(database.demonCourtQuestRecords)
          .get();
      final achievementRows = await database
          .select(database.demonCourtAchievements)
          .get();
      final streakDayRows = await database
          .select(database.demonCourtStreakDays)
          .get();
      final streakStateRows = await database
          .select(database.demonCourtStreakState)
          .get();
      final profileCosmeticRows = await database
          .select(database.demonCourtProfileCosmetics)
          .get();
      final bikeProfileRows = await database
          .select(database.bikeProfiles)
          .get();
      final bikeCheckpointRows = await database
          .select(database.bikeOdometerCheckpoints)
          .get();
      final bikeGpsRideRows = await database
          .select(database.bikeGpsRides)
          .get();
      final bikeMaintenanceScheduleRows = await database
          .select(database.bikeMaintenanceSchedules)
          .get();
      final bikeMaintenanceLogRows = await database
          .select(database.bikeMaintenanceLogs)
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
        'bike_profiles': bikeProfileRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'name': row.name,
                'plateNumber': row.plateNumber,
                'initialOdometerKm': row.initialOdometerKm,
                'initialReadingAt': row.initialReadingAt.toIso8601String(),
                'currentConfirmedOdometerKm': row.currentConfirmedOdometerKm,
                'lastConfirmedOdometerKm': row.lastConfirmedOdometerKm,
                'lastCheckpointAt': row.lastCheckpointAt.toIso8601String(),
                'reminderEnabled': row.reminderEnabled,
                'reminderHour': row.reminderHour,
                'reminderMinute': row.reminderMinute,
                'reminderFrequencyDays': row.reminderFrequencyDays,
                'snoozeHours': row.snoozeHours,
                'nextReminderAt': row.nextReminderAt?.toIso8601String(),
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'bike_odometer_checkpoints': bikeCheckpointRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'bikeId': row.bikeId,
                'previousReadingKm': row.previousReadingKm,
                'newReadingKm': row.newReadingKm,
                'distanceDeltaKm': row.distanceDeltaKm,
                'readingAt': row.readingAt.toIso8601String(),
                'source': row.source,
                'dedupKey': row.dedupKey,
                'note': row.note,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'bike_gps_rides': bikeGpsRideRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'bikeId': row.bikeId,
                'startedAt': row.startedAt.toIso8601String(),
                'endedAt': row.endedAt.toIso8601String(),
                'distanceKm': row.distanceKm,
                'durationSeconds': row.durationSeconds,
                'pointCount': row.pointCount,
                'note': row.note,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'bike_maintenance_schedules': bikeMaintenanceScheduleRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'bikeId': row.bikeId,
                'title': row.title,
                'intervalKm': row.intervalKm,
                'intervalDays': row.intervalDays,
                'warningBeforeKm': row.warningBeforeKm,
                'warningBeforeDays': row.warningBeforeDays,
                'lastServiceOdometerKm': row.lastServiceOdometerKm,
                'lastServiceAt': row.lastServiceAt?.toIso8601String(),
                'nextDueOdometerKm': row.nextDueOdometerKm,
                'nextDueAt': row.nextDueAt?.toIso8601String(),
                'cachedStatus': row.cachedStatus,
                'reminderEnabled': row.reminderEnabled,
                'lastNotifiedStatus': row.lastNotifiedStatus,
                'lastNotifiedAt': row.lastNotifiedAt?.toIso8601String(),
                'isArchived': row.isArchived,
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'bike_maintenance_logs': bikeMaintenanceLogRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'scheduleId': row.scheduleId,
                'bikeId': row.bikeId,
                'serviceOdometerKm': row.serviceOdometerKm,
                'serviceDate': row.serviceDate.toIso8601String(),
                'costAmount': row.costAmount,
                'note': row.note,
                'createdAt': row.createdAt.toIso8601String(),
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
        'backupFormatVersion': backupFormatVersion,
        'application': <String, Object?>{'name': 'PULSE', 'version': '1.0.2'},
        'database': <String, Object?>{
          'name': 'pulse_database',
          'schemaVersion': database.schemaVersion,
        },
        'exportedAt': exportedAt.toIso8601String(),
        'recordCounts': recordCounts,
        'data': data,
        'profileMedia': ?profileMedia,
      };
    });
  }

  /// Atomically restores all database tables from a validated backup payload,
  /// maintaining full backward compatibility with older backups that omit
  /// newer tables or `profileMedia`.
  static Future<int> restorePayload(
    AppDatabase database,
    Map<String, dynamic> payload,
  ) async {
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
    final bikeProfilesRaw = _readRowList(data['bike_profiles']);
    final bikeCheckpointsRaw = _readRowList(data['bike_odometer_checkpoints']);
    final bikeGpsRidesRaw = _readRowList(data['bike_gps_rides']);
    final bikeSchedulesRaw = _readRowList(data['bike_maintenance_schedules']);
    final bikeLogsRaw = _readRowList(data['bike_maintenance_logs']);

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
        profileCosmeticsRaw.length +
        bikeProfilesRaw.length +
        bikeCheckpointsRaw.length +
        bikeGpsRidesRaw.length +
        bikeSchedulesRaw.length +
        bikeLogsRaw.length;

    await database.transaction(() async {
      // Delete child tables before parent tables to satisfy FK constraints.
      await database.delete(database.bikeMaintenanceLogs).go();
      await database.delete(database.bikeMaintenanceSchedules).go();
      await database.delete(database.bikeGpsRides).go();
      await database.delete(database.bikeOdometerCheckpoints).go();
      await database.delete(database.bikeProfiles).go();
      await database.delete(database.demonCourtProfileCosmetics).go();
      await database.delete(database.demonCourtStreakState).go();
      await database.delete(database.demonCourtStreakDays).go();
      await database.delete(database.demonCourtAchievements).go();
      await database.delete(database.demonCourtQuestRecords).go();
      await database.delete(database.demonCourtBackfillRuns).go();
      await database.delete(database.expLedger).go();
      await database.delete(database.monthlyIncomeExpBuckets).go();
      await database.delete(database.demonCourtBadgeUnlocks).go();
      await database.delete(database.savingsIncomeReminderEvents).go();
      await database.delete(database.savingsMovements).go();
      await database.delete(database.transfers).go();
      await database.delete(database.savingsGoals).go();
      await database.delete(database.loanRepayments).go();
      await database.delete(database.loans).go();
      await database.delete(database.transactions).go();
      await database.delete(database.mikaConversationMessages).go();
      await database.delete(database.mikaConversations).go();
      await database.delete(database.mikaMemories).go();
      await database.delete(database.budgets).go();
      await database.delete(database.appNotifications).go();
      await database.delete(database.appProfiles).go();
      await database.delete(database.wallets).go();

      await database.batch((batch) {
        if (walletsRaw.isNotEmpty) {
          batch.insertAll(
            database.wallets,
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
            database.transactions,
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
            database.budgets,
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
            database.savingsGoals,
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
            database.transfers,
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
            database.mikaMemories,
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
            database.mikaConversations,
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
            database.mikaConversationMessages,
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
            database.appNotifications,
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
            database.appProfiles,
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
            database.loans,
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
            database.loanRepayments,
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
            database.savingsMovements,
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
            database.savingsIncomeReminderEvents,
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
            database.expLedger,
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
            database.monthlyIncomeExpBuckets,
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
            database.demonCourtBadgeUnlocks,
            badgeUnlocksRaw.map(
              (row) => DemonCourtBadgeUnlocksCompanion(
                rankLevel: Value(_requireInt(row, 'rankLevel')),
                rankSlug: Value(_requireString(row, 'rankSlug')),
                unlockedAt: Value(_parseDateTime(row['unlockedAt'])),
                unlockedAtExp: Value(_optionalInt(row, 'unlockedAtExp') ?? 0),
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
            database.demonCourtBackfillRuns,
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
            database.demonCourtQuestRecords,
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
            database.demonCourtAchievements,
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
            database.demonCourtStreakDays,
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
            database.demonCourtStreakState,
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
            database.demonCourtProfileCosmetics,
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

        if (bikeProfilesRaw.isNotEmpty) {
          batch.insertAll(
            database.bikeProfiles,
            bikeProfilesRaw.map(
              (row) => BikeProfilesCompanion(
                id: Value(_requireInt(row, 'id')),
                name: Value(_optionalString(row, 'name') ?? 'My Bike'),
                plateNumber: Value(_optionalString(row, 'plateNumber')),
                initialOdometerKm: Value(
                  _requireDouble(row, 'initialOdometerKm'),
                ),
                initialReadingAt: Value(
                  _parseDateTime(row['initialReadingAt']),
                ),
                currentConfirmedOdometerKm: Value(
                  _requireDouble(row, 'currentConfirmedOdometerKm'),
                ),
                lastConfirmedOdometerKm: Value(
                  _requireDouble(row, 'lastConfirmedOdometerKm'),
                ),
                lastCheckpointAt: Value(
                  _parseDateTime(row['lastCheckpointAt']),
                ),
                reminderEnabled: Value(
                  _optionalBool(row, 'reminderEnabled') ?? true,
                ),
                reminderHour: Value(_optionalInt(row, 'reminderHour') ?? 9),
                reminderMinute: Value(_optionalInt(row, 'reminderMinute') ?? 0),
                reminderFrequencyDays: Value(
                  _optionalInt(row, 'reminderFrequencyDays') ?? 7,
                ),
                snoozeHours: Value(_optionalInt(row, 'snoozeHours') ?? 24),
                nextReminderAt: Value(
                  row['nextReminderAt'] == null
                      ? null
                      : _parseDateTime(row['nextReminderAt']),
                ),
                createdAt: Value(_parseDateTime(row['createdAt'])),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (bikeCheckpointsRaw.isNotEmpty) {
          batch.insertAll(
            database.bikeOdometerCheckpoints,
            bikeCheckpointsRaw.map(
              (row) => BikeOdometerCheckpointsCompanion(
                id: Value(_requireInt(row, 'id')),
                bikeId: Value(_requireInt(row, 'bikeId')),
                previousReadingKm: Value(
                  _requireDouble(row, 'previousReadingKm'),
                ),
                newReadingKm: Value(_requireDouble(row, 'newReadingKm')),
                distanceDeltaKm: Value(_requireDouble(row, 'distanceDeltaKm')),
                readingAt: Value(_parseDateTime(row['readingAt'])),
                source: Value(_requireString(row, 'source')),
                dedupKey: Value(_optionalString(row, 'dedupKey')),
                note: Value(_optionalString(row, 'note')),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (bikeGpsRidesRaw.isNotEmpty) {
          batch.insertAll(
            database.bikeGpsRides,
            bikeGpsRidesRaw.map(
              (row) => BikeGpsRidesCompanion(
                id: Value(_requireInt(row, 'id')),
                bikeId: Value(_requireInt(row, 'bikeId')),
                startedAt: Value(_parseDateTime(row['startedAt'])),
                endedAt: Value(_parseDateTime(row['endedAt'])),
                distanceKm: Value(_requireDouble(row, 'distanceKm')),
                durationSeconds: Value(_requireInt(row, 'durationSeconds')),
                pointCount: Value(_optionalInt(row, 'pointCount') ?? 0),
                note: Value(_optionalString(row, 'note')),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }

        if (bikeSchedulesRaw.isNotEmpty) {
          batch.insertAll(
            database.bikeMaintenanceSchedules,
            bikeSchedulesRaw.map(
              (row) => BikeMaintenanceSchedulesCompanion(
                id: Value(_requireInt(row, 'id')),
                bikeId: Value(_requireInt(row, 'bikeId')),
                title: Value(_requireString(row, 'title')),
                intervalKm: Value(_optionalDouble(row, 'intervalKm')),
                intervalDays: Value(_optionalInt(row, 'intervalDays')),
                warningBeforeKm: Value(
                  _optionalDouble(row, 'warningBeforeKm') ?? 200.0,
                ),
                warningBeforeDays: Value(
                  _optionalInt(row, 'warningBeforeDays') ?? 7,
                ),
                lastServiceOdometerKm: Value(
                  _optionalDouble(row, 'lastServiceOdometerKm'),
                ),
                lastServiceAt: Value(
                  row['lastServiceAt'] == null
                      ? null
                      : _parseDateTime(row['lastServiceAt']),
                ),
                nextDueOdometerKm: Value(
                  _optionalDouble(row, 'nextDueOdometerKm'),
                ),
                nextDueAt: Value(
                  row['nextDueAt'] == null
                      ? null
                      : _parseDateTime(row['nextDueAt']),
                ),
                cachedStatus: Value(
                  _optionalString(row, 'cachedStatus') ?? 'ok',
                ),
                reminderEnabled: Value(
                  _optionalBool(row, 'reminderEnabled') ?? true,
                ),
                lastNotifiedStatus: Value(
                  _optionalString(row, 'lastNotifiedStatus'),
                ),
                lastNotifiedAt: Value(
                  row['lastNotifiedAt'] == null
                      ? null
                      : _parseDateTime(row['lastNotifiedAt']),
                ),
                isArchived: Value(_optionalBool(row, 'isArchived') ?? false),
                createdAt: Value(_parseDateTime(row['createdAt'])),
                updatedAt: Value(_parseDateTime(row['updatedAt'])),
              ),
            ),
          );
        }

        if (bikeLogsRaw.isNotEmpty) {
          batch.insertAll(
            database.bikeMaintenanceLogs,
            bikeLogsRaw.map(
              (row) => BikeMaintenanceLogsCompanion(
                id: Value(_requireInt(row, 'id')),
                scheduleId: Value(_requireInt(row, 'scheduleId')),
                bikeId: Value(_requireInt(row, 'bikeId')),
                serviceOdometerKm: Value(
                  _requireDouble(row, 'serviceOdometerKm'),
                ),
                serviceDate: Value(_parseDateTime(row['serviceDate'])),
                costAmount: Value(_optionalInt(row, 'costAmount')),
                note: Value(_optionalString(row, 'note')),
                createdAt: Value(_parseDateTime(row['createdAt'])),
              ),
            ),
          );
        }
      });

      if (walletsRaw.isEmpty) {
        await database
            .into(database.wallets)
            .insert(WalletsCompanion.insert(name: 'Cash', type: 'cash'));
      }
      if (profilesRaw.isEmpty) {
        await database
            .into(database.appProfiles)
            .insert(const AppProfilesCompanion(id: Value(1)));
      }
      final now = DateTime.now();
      await database
          .into(database.demonCourtBadgeUnlocks)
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

    // Best-effort restore of optional profile media personalization.
    await PulseProfileMediaBackupHelper.restoreSnapshot(
      payload['profileMedia'],
    );

    return totalRecords;
  }

  static String extractFileName(File file) =>
      file.path.split(Platform.pathSeparator).last;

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

  static double _requireDouble(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is num) return value.toDouble();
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
