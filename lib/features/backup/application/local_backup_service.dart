import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/backup_crypto.dart';

final localBackupServiceProvider = Provider<LocalBackupService>((ref) {
  return LocalBackupService(ref.watch(appDatabaseProvider));
});

class LocalBackupFileInfo {
  const LocalBackupFileInfo({
    required this.file,
    required this.fileName,
    required this.sizeBytes,
    required this.modifiedAt,
    required this.isAutomatic,
  });

  final File file;
  final String fileName;
  final int sizeBytes;
  final DateTime modifiedAt;
  final bool isAutomatic;
}

class LocalBackupResult {
  const LocalBackupResult({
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

class LocalRestoreResult {
  const LocalRestoreResult({
    required this.fileName,
    required this.recordCount,
    required this.restoredAt,
  });

  final String fileName;
  final int recordCount;
  final DateTime restoredAt;
}

/// Manages AES-256-GCM encrypted local database backups and atomic restores
/// stored on internal device storage (no cloud/network required).
class LocalBackupService {
  LocalBackupService(
    this._database, {
    BackupCrypto? crypto,
    this.backupDirectoryResolver,
  }) : _crypto = crypto ?? BackupCrypto();

  final AppDatabase _database;
  final BackupCrypto _crypto;
  final Future<Directory> Function()? backupDirectoryResolver;

  static const String backupExtension = '.fpbackup';
  static const String _manualPrefix = 'FinancePulse_Backup_';
  static const String _autoPrefix = 'FinancePulse_Auto_';
  static const int _backupPayloadVersion = 1;
  static const int _maxRetainedAutoBackups = 10;

  static const String _lastBackupAtKey = 'fp_local_backup_last_at';
  static const String _autoKeyB64Key = 'fp_local_backup_auto_key';
  static const String _autoSaltB64Key = 'fp_local_backup_auto_salt';
  static const String _autoIterationsKey = 'fp_local_backup_auto_iterations';

  /// Resolves (and creates if missing) the local backup directory in internal
  /// device storage.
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
        '${baseDir.path}${Platform.pathSeparator}FinancePulseBackups',
      );
    }

    if (!await target.exists()) {
      await target.create(recursive: true);
    }
    return target;
  }

  /// Creates an AES-256-GCM encrypted backup file on internal storage.
  Future<LocalBackupResult> createEncryptedBackup({
    required String passphrase,
    bool isAutomatic = false,
  }) async {
    if (passphrase.trim().length < 6) {
      throw ArgumentError('Passphrase must be at least 6 characters.');
    }

    final payload = await _buildBackupPayload();
    final plaintext = jsonEncode(payload);
    final encryptedEnvelope = await _crypto.encryptWithPassphrase(
      plaintext,
      passphrase,
    );

    return _writeEncryptedEnvelope(
      encryptedEnvelope: encryptedEnvelope,
      payload: payload,
      isAutomatic: isAutomatic,
    );
  }

  /// Stores a derived AES-256 key (never the raw passphrase) in private app
  /// preferences so scheduled background jobs can encrypt daily backups.
  Future<void> configureAutoBackupPassphrase(String passphrase) async {
    if (passphrase.trim().length < 6) {
      throw ArgumentError('Passphrase must be at least 6 characters.');
    }

    final derived = await _crypto.deriveKey(passphrase);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_autoKeyB64Key, base64Encode(derived.keyBytes));
    await preferences.setString(
      _autoSaltB64Key,
      base64Encode(derived.saltBytes),
    );
    await preferences.setInt(_autoIterationsKey, derived.iterations);
  }

  Future<bool> hasAutoBackupPassphrase() async {
    final preferences = await SharedPreferences.getInstance();
    final key = preferences.getString(_autoKeyB64Key);
    final salt = preferences.getString(_autoSaltB64Key);
    return key != null && key.isNotEmpty && salt != null && salt.isNotEmpty;
  }

  /// Runs an encrypted daily backup using the previously derived key.
  /// Any file produced here is decryptable with the user's original passphrase.
  Future<LocalBackupResult> createScheduledAutoBackup() async {
    final preferences = await SharedPreferences.getInstance();
    final keyB64 = preferences.getString(_autoKeyB64Key);
    final saltB64 = preferences.getString(_autoSaltB64Key);
    final iterations =
        preferences.getInt(_autoIterationsKey) ??
        BackupCrypto.defaultPbkdf2Iterations;

    if (keyB64 == null ||
        keyB64.isEmpty ||
        saltB64 == null ||
        saltB64.isEmpty) {
      throw StateError(
        'Backup passphrase is not configured. Open Finance Pulse to set it.',
      );
    }

    final derivedKey = DerivedBackupKey(
      keyBytes: base64Decode(keyB64),
      saltBytes: base64Decode(saltB64),
      iterations: iterations,
    );

    final payload = await _buildBackupPayload();
    final plaintext = jsonEncode(payload);
    final encryptedEnvelope = await _crypto.encryptWithDerivedKey(
      plaintext,
      derivedKey,
    );

    final result = await _writeEncryptedEnvelope(
      encryptedEnvelope: encryptedEnvelope,
      payload: payload,
      isAutomatic: true,
    );

    await _pruneOldAutoBackups();
    return result;
  }

  Future<LocalBackupResult> _writeEncryptedEnvelope({
    required String encryptedEnvelope,
    required Map<String, Object?> payload,
    required bool isAutomatic,
  }) async {
    final directory = await resolveBackupDirectory();
    final createdAt = DateTime.now();
    final prefix = isAutomatic ? _autoPrefix : _manualPrefix;
    final fileName = '$prefix${_formatTimestamp(createdAt)}$backupExtension';
    final targetFile = File(
      '${directory.path}${Platform.pathSeparator}$fileName',
    );
    final tempFile = File('${targetFile.path}.tmp');

    final bytes = utf8.encode(encryptedEnvelope);
    await tempFile.writeAsBytes(bytes, flush: true);
    if (await targetFile.exists()) {
      await targetFile.delete();
    }
    await tempFile.rename(targetFile.path);

    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_lastBackupAtKey, createdAt.toIso8601String());

    final recordCounts = payload['recordCounts'] as Map<String, dynamic>;
    final recordCount = recordCounts.values.fold<int>(
      0,
      (total, value) => total + (value as int),
    );

    return LocalBackupResult(
      file: targetFile,
      fileName: fileName,
      directoryPath: directory.path,
      recordCount: recordCount,
      sizeBytes: bytes.length,
      createdAt: createdAt,
    );
  }

  Future<void> _pruneOldAutoBackups() async {
    try {
      final files = await listBackupFiles();
      final autoFiles = files.where((item) => item.isAutomatic).toList();
      if (autoFiles.length <= _maxRetainedAutoBackups) return;

      for (final stale in autoFiles.skip(_maxRetainedAutoBackups)) {
        if (await stale.file.exists()) {
          await stale.file.delete();
        }
      }
    } catch (error) {
      debugPrint('Pruning old automatic backups failed: $error');
    }
  }

  /// Lists all `.fpbackup` files in the local backup folder, newest first.
  Future<List<LocalBackupFileInfo>> listBackupFiles() async {
    final directory = await resolveBackupDirectory();
    final entities = await directory.list().toList();
    final results = <LocalBackupFileInfo>[];

    for (final entity in entities) {
      if (entity is! File) continue;
      final name = entity.uri.pathSegments.isEmpty
          ? entity.path.split(Platform.pathSeparator).last
          : entity.uri.pathSegments.last;
      if (!name.endsWith(backupExtension)) continue;

      final stat = await entity.stat();
      results.add(
        LocalBackupFileInfo(
          file: entity,
          fileName: name,
          sizeBytes: stat.size,
          modifiedAt: stat.modified,
          isAutomatic: name.startsWith(_autoPrefix),
        ),
      );
    }

    results.sort((a, b) => b.modifiedAt.compareTo(a.modifiedAt));
    return results;
  }

  Future<void> deleteBackupFile(File file) async {
    final backupDir = await resolveBackupDirectory();
    final normalizedDir = backupDir.absolute.path;
    final normalizedFile = file.absolute.path;
    if (!normalizedFile.startsWith(normalizedDir)) {
      throw ArgumentError('Refusing to delete file outside backup folder.');
    }
    if (await file.exists()) {
      await file.delete();
    }
  }

  /// Decrypts [file] with [passphrase] and atomically replaces local database
  /// contents inside a single Drift transaction.
  Future<LocalRestoreResult> restoreFromBackup({
    required File file,
    required String passphrase,
  }) async {
    if (!await file.exists()) {
      throw const BackupCorruptedException('Backup file does not exist.');
    }

    final rawEnvelope = await file.readAsString();
    final plaintext = await _crypto.decryptWithPassphrase(
      rawEnvelope,
      passphrase,
    );

    final Object? decoded;
    try {
      decoded = jsonDecode(plaintext);
    } catch (_) {
      throw const BackupCorruptedException();
    }

    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != 'finance_pulse_database_backup' ||
        decoded['data'] is! Map<String, dynamic>) {
      throw const BackupCorruptedException();
    }

    final data = decoded['data'] as Map<String, dynamic>;
    final walletsRaw = _readRowList(data['wallets']);
    final transactionsRaw = _readRowList(data['transactions']);
    final budgetsRaw = _readRowList(data['budgets']);
    final transfersRaw = _readRowList(data['transfers']);
    final notificationsRaw = _readRowList(data['app_notifications']);
    final profilesRaw = _readRowList(data['app_profiles']);

    final totalRecords =
        walletsRaw.length +
        transactionsRaw.length +
        budgetsRaw.length +
        transfersRaw.length +
        notificationsRaw.length +
        profilesRaw.length;

    await _database.transaction(() async {
      // Delete child tables before parent tables to satisfy FK constraints.
      await _database.delete(_database.transfers).go();
      await _database.delete(_database.transactions).go();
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
      });

      // Guarantee at least one default wallet and profile exist after restore.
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
    });

    final fileName = file.path.split(Platform.pathSeparator).last;
    return LocalRestoreResult(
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
      final notificationRows = await _database
          .select(_database.appNotifications)
          .get();
      final profileRows = await _database.select(_database.appProfiles).get();

      final data = <String, Object?>{
        'wallets': walletRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'name': row.name,
                'type': row.type,
                'initialBalance': row.initialBalance,
                'isArchived': row.isArchived,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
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
        'transfers': transferRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'sourceWalletId': row.sourceWalletId,
                'destinationWalletId': row.destinationWalletId,
                'amount': row.amount,
                'transferDate': row.transferDate.toIso8601String(),
                'note': row.note,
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
      };

      final recordCounts = <String, int>{
        for (final entry in data.entries)
          entry.key: (entry.value as List).length,
      };

      return <String, Object?>{
        'format': 'finance_pulse_database_backup',
        'backupFormatVersion': _backupPayloadVersion,
        'application': <String, Object?>{
          'name': 'Finance Pulse',
          'version': '1.0.0',
        },
        'database': <String, Object?>{
          'name': 'finance_pulse_database',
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
    final value = preferences.getString(_lastBackupAtKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  static String _formatTimestamp(DateTime dt) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${dt.year}${two(dt.month)}${two(dt.day)}_'
        '${two(dt.hour)}${two(dt.minute)}${two(dt.second)}';
  }

  static List<Map<String, dynamic>> _readRowList(Object? raw) {
    if (raw == null) return const <Map<String, dynamic>>[];
    if (raw is! List) throw const BackupCorruptedException();
    return raw
        .map((item) {
          if (item is! Map<String, dynamic>) {
            throw const BackupCorruptedException();
          }
          return item;
        })
        .toList(growable: false);
  }

  static int _requireInt(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is int) return value;
    throw const BackupCorruptedException();
  }

  static int? _optionalInt(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is int) return value;
    throw const BackupCorruptedException();
  }

  static String _requireString(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value is String) return value;
    throw const BackupCorruptedException();
  }

  static String? _optionalString(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is String) return value;
    throw const BackupCorruptedException();
  }

  static bool? _optionalBool(Map<String, dynamic> row, String key) {
    final value = row[key];
    if (value == null) return null;
    if (value is bool) return value;
    throw const BackupCorruptedException();
  }

  static DateTime _parseDateTime(Object? raw) {
    if (raw is String) {
      final parsed = DateTime.tryParse(raw);
      if (parsed != null) return parsed;
    }
    throw const BackupCorruptedException();
  }
}
