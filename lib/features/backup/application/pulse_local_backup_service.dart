import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/pulse_backup_crypto.dart';
import 'pulse_backup_codec.dart';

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
/// for all Mika Pulse tables (including legacy Mika tables, Demon Court, My
/// Bike, and optional profile personalization media).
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

  /// Creates an AES-256-GCM encrypted backup of all tables on internal storage.
  Future<PulseLocalBackupResult> createEncryptedBackup({
    required String passphrase,
  }) async {
    if (passphrase.trim().length < 6) {
      throw ArgumentError('Passphrase must be at least 6 characters.');
    }

    final payload = await PulseBackupCodec.buildBackupPayload(
      _database,
      exportedAt: DateTime.now().toUtc(),
    );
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

    final totalRecords = await PulseBackupCodec.restorePayload(
      _database,
      payload,
    );

    return PulseLocalRestoreResult(
      fileName: PulseBackupCodec.extractFileName(file),
      recordCount: totalRecords,
      restoredAt: DateTime.now(),
    );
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
}
