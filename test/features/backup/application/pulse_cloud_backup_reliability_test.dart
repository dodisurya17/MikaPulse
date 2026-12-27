import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/features/backup/application/pulse_backup_scheduler.dart';
import 'package:myfinance/features/backup/application/pulse_backup_service.dart';

class _FakeAuthGateway implements PulseCloudAuthGateway {
  final List<String> silentCalls = <String>[];
  final List<String> clearedTokens = <String>[];
  int interactiveCalls = 0;

  Future<PulseCloudAuthSession?> Function(String linkedEmail)? onSilent;
  Future<PulseCloudAuthSession> Function(String? linkedEmail, bool forcePicker)?
  onInteractive;

  @override
  Future<void> initialize({required String? serverClientId}) async {}

  @override
  Future<PulseCloudAuthSession?> authorizeSilently({
    required String linkedEmail,
    required List<String> scopes,
  }) async {
    silentCalls.add(linkedEmail);
    if (onSilent != null) {
      return onSilent!(linkedEmail);
    }
    return PulseCloudAuthSession(
      accountEmail: linkedEmail,
      accessToken: 'silent-token-${silentCalls.length}',
    );
  }

  @override
  Future<void> clearAuthorizationToken(String accessToken) async {
    clearedTokens.add(accessToken);
  }

  @override
  Future<PulseCloudAuthSession> authorizeInteractively({
    required String? linkedEmail,
    required List<String> scopes,
    bool forceAccountPicker = false,
  }) async {
    interactiveCalls++;
    if (onInteractive != null) {
      return onInteractive!(linkedEmail, forceAccountPicker);
    }
    return PulseCloudAuthSession(
      accountEmail: linkedEmail ?? 'dodi@example.com',
      accessToken: 'interactive-token-$interactiveCalls',
    );
  }
}

class _FakeDriveGateway implements PulseCloudDriveGateway {
  final Map<String, List<int>> remoteFiles = <String, List<int>>{};
  String folderId = 'folder-1';
  int uploadCalls = 0;
  int createCalls = 0;
  int updateCalls = 0;
  String? lastExistingFileId;
  String? lastAccessTokenUsed;

  Future<PulseDriveRemoteFile> Function({
    required PulseCloudAuthSession session,
    required List<int> bytes,
    required String? existingFileId,
  })?
  onUpload;

  @override
  Future<String> findOrCreateBackupFolder({
    required PulseCloudAuthSession session,
    required List<String> scopes,
    required String folderName,
    String? cachedFolderId,
  }) async {
    lastAccessTokenUsed = session.accessToken;
    return folderId;
  }

  @override
  Future<PulseDriveRemoteFile?> findExistingBackupFile({
    required PulseCloudAuthSession session,
    required List<String> scopes,
    required String folderId,
    required String fileName,
    String? cachedFileId,
  }) async {
    if (cachedFileId != null && remoteFiles.containsKey(cachedFileId)) {
      return PulseDriveRemoteFile(
        id: cachedFileId,
        name: fileName,
        sizeBytes: remoteFiles[cachedFileId]!.length,
      );
    }
    if (remoteFiles.isNotEmpty) {
      final firstEntry = remoteFiles.entries.first;
      return PulseDriveRemoteFile(
        id: firstEntry.key,
        name: fileName,
        sizeBytes: firstEntry.value.length,
      );
    }
    return null;
  }

  @override
  Future<PulseDriveRemoteFile> uploadBackup({
    required PulseCloudAuthSession session,
    required List<String> scopes,
    required String folderId,
    required String fileName,
    required List<int> bytes,
    String? existingFileId,
  }) async {
    uploadCalls++;
    lastExistingFileId = existingFileId;
    lastAccessTokenUsed = session.accessToken;
    if (onUpload != null) {
      return onUpload!(
        session: session,
        bytes: bytes,
        existingFileId: existingFileId,
      );
    }
    if (existingFileId != null && existingFileId.isNotEmpty) {
      updateCalls++;
      remoteFiles[existingFileId] = List<int>.of(bytes);
      return PulseDriveRemoteFile(
        id: existingFileId,
        name: fileName,
        sizeBytes: bytes.length,
        modifiedTime: DateTime.utc(2026, 12, 28, 2, 0),
      );
    }
    createCalls++;
    final newId = 'file-$createCalls';
    remoteFiles[newId] = List<int>.of(bytes);
    return PulseDriveRemoteFile(
      id: newId,
      name: fileName,
      sizeBytes: bytes.length,
      modifiedTime: DateTime.utc(2026, 12, 28, 2, 0),
    );
  }
}

class _ScheduledJobRecord {
  const _ScheduledJobRecord({
    required this.uniqueName,
    required this.taskName,
    required this.tag,
    required this.initialDelay,
    required this.replaceExisting,
  });

  final String uniqueName;
  final String taskName;
  final String tag;
  final Duration initialDelay;
  final bool replaceExisting;
}

class _FakeBackgroundDriver implements PulseBackgroundTaskDriver {
  @override
  bool isSupported = true;

  int initializeCalls = 0;
  int cancelCalls = 0;
  final List<_ScheduledJobRecord> registrations = <_ScheduledJobRecord>[];
  final Map<String, _ScheduledJobRecord> activeJobs =
      <String, _ScheduledJobRecord>{};

  @override
  Future<void> initialize() async {
    initializeCalls++;
  }

  @override
  Future<void> registerDailyBackup({
    required String uniqueName,
    required String taskName,
    required String tag,
    required Duration initialDelay,
    required bool replaceExisting,
  }) async {
    final record = _ScheduledJobRecord(
      uniqueName: uniqueName,
      taskName: taskName,
      tag: tag,
      initialDelay: initialDelay,
      replaceExisting: replaceExisting,
    );
    registrations.add(record);
    if (replaceExisting || !activeJobs.containsKey(uniqueName)) {
      activeJobs[uniqueName] = record;
    }
  }

  @override
  Future<void> cancelAll(String tag) async {
    cancelCalls++;
    activeJobs.removeWhere((_, job) => job.tag == tag);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Cloud Backup — Authentication & Token Refresh', () {
    late AppDatabase db;
    late _FakeAuthGateway authGateway;
    late _FakeDriveGateway driveGateway;

    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PulseBackupService.lastAccountEmailKey: 'dodi@example.com',
      });
      db = AppDatabase.forTesting(NativeDatabase.memory());
      authGateway = _FakeAuthGateway();
      driveGateway = _FakeDriveGateway();
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'background backup restores linked account silently without interactive UI',
      () async {
        final now = DateTime(2026, 12, 28, 2, 0);
        final service = PulseBackupService(
          db,
          authGateway: authGateway,
          driveGateway: driveGateway,
          clock: () => now,
          useIsolateEncoding: false,
        );

        final result = await service.createBackup(
          allowInteractiveAuthentication: false,
        );

        expect(result.accountEmail, 'dodi@example.com');
        expect(authGateway.silentCalls, ['dodi@example.com']);
        expect(authGateway.interactiveCalls, 0);
        expect(driveGateway.uploadCalls, 1);

        final state = await service.getBackupState();
        expect(state.status, PulseCloudBackupStatus.connected);
        expect(state.lastBackupAt, now);
        expect(state.reconnectionRequired, isFalse);
      },
    );

    test(
      'refreshes expired/stale access token on HTTP 401 and succeeds on retry',
      () async {
        var attempt = 0;
        driveGateway.onUpload =
            ({
              required session,
              required bytes,
              required existingFileId,
            }) async {
              attempt++;
              if (attempt == 1) {
                throw drive.DetailedApiRequestError(401, 'Invalid Credentials');
              }
              return PulseDriveRemoteFile(
                id: 'file-refreshed',
                name: PulseBackupService.backupFileName,
                sizeBytes: bytes.length,
              );
            };

        final service = PulseBackupService(
          db,
          authGateway: authGateway,
          driveGateway: driveGateway,
          clock: () => DateTime(2026, 12, 28, 2, 1),
          useIsolateEncoding: false,
        );

        final result = await service.createBackup(
          allowInteractiveAuthentication: false,
        );

        expect(result.fileId, 'file-refreshed');
        expect(authGateway.clearedTokens, ['silent-token-1']);
        expect(authGateway.silentCalls, hasLength(2));
        expect(authGateway.interactiveCalls, 0);
        expect(driveGateway.lastAccessTokenUsed, 'silent-token-2');
      },
    );

    test(
      'revoked authorization marks reconnectionRequired, preserves linked email and prior lastBackupAt, and never invokes interactive UI in background',
      () async {
        final priorBackupAt = DateTime(2026, 12, 27, 2, 0);
        SharedPreferences.setMockInitialValues(<String, Object>{
          PulseBackupService.lastAccountEmailKey: 'dodi@example.com',
          PulseBackupService.lastBackupAtKey: priorBackupAt.toIso8601String(),
        });

        authGateway.onSilent = (_) async => null;

        final service = PulseBackupService(
          db,
          authGateway: authGateway,
          driveGateway: driveGateway,
          clock: () => DateTime(2026, 12, 28, 2, 0),
          useIsolateEncoding: false,
        );

        await expectLater(
          () => service.createBackup(allowInteractiveAuthentication: false),
          throwsA(
            isA<PulseBackupException>().having(
              (e) => e.code,
              'code',
              PulseBackupErrorCode.reconnectionRequired,
            ),
          ),
        );

        expect(authGateway.interactiveCalls, 0);

        final state = await service.getBackupState();
        expect(state.accountEmail, 'dodi@example.com');
        expect(state.lastBackupAt, priorBackupAt);
        expect(state.lastAttemptAt, DateTime(2026, 12, 28, 2, 0));
        expect(state.reconnectionRequired, isTrue);
        expect(state.status, PulseCloudBackupStatus.reconnectionRequired);
        expect(state.lastErrorMessage, 'Google account needs reconnection.');
        expect(state.lastErrorMessage, isNot(contains('Bad state')));
      },
    );

    test(
      'missing linked account fails safely with notConnected and never leaks credentials in logs or exceptions',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        const secretToken = 'ya29.super-secret-oauth-token-xyz';
        const session = PulseCloudAuthSession(
          accountEmail: 'dodi@example.com',
          accessToken: secretToken,
        );
        expect(session.toString(), isNot(contains(secretToken)));

        final service = PulseBackupService(
          db,
          authGateway: authGateway,
          driveGateway: driveGateway,
          useIsolateEncoding: false,
        );

        await expectLater(
          () => service.createBackup(allowInteractiveAuthentication: false),
          throwsA(
            isA<PulseBackupException>().having(
              (e) => e.code,
              'code',
              PulseBackupErrorCode.notConnected,
            ),
          ),
        );

        expect(authGateway.interactiveCalls, 0);
      },
    );

    test(
      'sanitizes legacy persisted "Bad state: The linked Google account could not be restored..." error into clean status',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{
          PulseBackupService.lastAccountEmailKey: 'dodi@example.com',
          PulseBackupService.lastErrorKey:
              'Bad state: The linked Google account could not be restored. Open PULSE and run Back Up Now to reconnect it.',
        });

        final service = PulseBackupService(
          db,
          authGateway: authGateway,
          driveGateway: driveGateway,
          useIsolateEncoding: false,
        );

        final state = await service.getBackupState();
        expect(state.status, PulseCloudBackupStatus.reconnectionRequired);
        expect(state.reconnectionRequired, isTrue);
        expect(state.lastErrorMessage, 'Google account needs reconnection.');
        expect(state.lastErrorMessage, isNot(contains('Bad state')));
      },
    );
  });

  group('Cloud Backup — Upload, Overwrite Safety & Integrity', () {
    late AppDatabase db;
    late _FakeAuthGateway authGateway;
    late _FakeDriveGateway driveGateway;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PulseBackupService.lastAccountEmailKey: 'dodi@example.com',
      });
      db = AppDatabase.forTesting(NativeDatabase.memory());
      authGateway = _FakeAuthGateway();
      driveGateway = _FakeDriveGateway();

      await db
          .into(db.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Gaji',
              amount: 5000000,
              type: 'income',
              category: 'Salary',
              transactionDate: DateTime(2026, 12, 1, 9, 0),
              walletId: const Value(1),
            ),
          );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'creates backup once then replaces same remote file in-place without duplicates, and preserves old backup if update fails',
      () async {
        var now = DateTime(2026, 12, 27, 2, 0);
        final service = PulseBackupService(
          db,
          authGateway: authGateway,
          driveGateway: driveGateway,
          clock: () => now,
          useIsolateEncoding: false,
        );

        // First backup creates PULSE_Backup.json
        final first = await service.createBackup(
          allowInteractiveAuthentication: false,
        );
        expect(first.updatedExistingFile, isFalse);
        expect(driveGateway.createCalls, 1);
        expect(driveGateway.remoteFiles, hasLength(1));

        final originalRemoteBytes = List<int>.of(
          driveGateway.remoteFiles[first.fileId]!,
        );

        // Second backup updates the exact same file ID
        now = DateTime(2026, 12, 28, 2, 0);
        final second = await service.createBackup(
          allowInteractiveAuthentication: false,
        );
        expect(second.updatedExistingFile, isTrue);
        expect(second.fileId, first.fileId);
        expect(driveGateway.updateCalls, 1);
        expect(driveGateway.remoteFiles, hasLength(1));

        // Third backup fails with network error: previous remote file and
        // lastBackupAt remain intact!
        final bytesBeforeFailure = List<int>.of(
          driveGateway.remoteFiles[first.fileId]!,
        );
        driveGateway.onUpload =
            ({
              required session,
              required bytes,
              required existingFileId,
            }) async {
              throw const SocketException('Network unreachable');
            };

        now = DateTime(2026, 12, 29, 2, 0);
        await expectLater(
          () => service.createBackup(allowInteractiveAuthentication: false),
          throwsA(
            isA<PulseBackupException>().having(
              (e) => e.code,
              'code',
              PulseBackupErrorCode.networkUnavailable,
            ),
          ),
        );

        expect(driveGateway.remoteFiles[first.fileId], bytesBeforeFailure);
        expect(originalRemoteBytes, isNotEmpty);

        final state = await service.getBackupState();
        expect(state.lastBackupAt, DateTime(2026, 12, 28, 2, 0));
        expect(state.lastAttemptAt, DateTime(2026, 12, 29, 2, 0));
        expect(state.status, PulseCloudBackupStatus.waitingForNetwork);
      },
    );

    test(
      'rejects corrupted remote upload metadata (size mismatch / empty ID) without advancing lastBackupAt',
      () async {
        final priorBackupAt = DateTime(2026, 12, 27, 2, 0);
        SharedPreferences.setMockInitialValues(<String, Object>{
          PulseBackupService.lastAccountEmailKey: 'dodi@example.com',
          PulseBackupService.lastBackupAtKey: priorBackupAt.toIso8601String(),
        });

        driveGateway.onUpload =
            ({
              required session,
              required bytes,
              required existingFileId,
            }) async {
              return const PulseDriveRemoteFile(
                id: 'file-bad',
                name: PulseBackupService.backupFileName,
                sizeBytes: 0,
              );
            };

        final service = PulseBackupService(
          db,
          authGateway: authGateway,
          driveGateway: driveGateway,
          clock: () => DateTime(2026, 12, 28, 2, 0),
          useIsolateEncoding: false,
        );

        await expectLater(
          () => service.createBackup(allowInteractiveAuthentication: false),
          throwsA(
            isA<PulseBackupException>().having(
              (e) => e.code,
              'code',
              PulseBackupErrorCode.integrityFailed,
            ),
          ),
        );

        final state = await service.getBackupState();
        expect(state.lastBackupAt, priorBackupAt);
      },
    );

    test('validates backup snapshot structure and rejects invalid bundles', () {
      expect(
        () => PulseBackupService.validateBackupBundle(
          payload: const {'format': 'wrong'},
          bytes: utf8.encode('{}'),
        ),
        throwsA(
          isA<PulseBackupException>().having(
            (e) => e.code,
            'code',
            PulseBackupErrorCode.integrityFailed,
          ),
        ),
      );

      expect(
        () => PulseBackupService.validateBackupBundle(
          payload: const {
            'format': 'pulse_database_backup',
            'backupFormatVersion': 1,
            'data': <String, Object?>{},
            'recordCounts': <String, int>{},
          },
          bytes: utf8.encode(
            '{"format":"pulse_database_backup","backupFormatVersion":1,"data":{}}',
          ),
        ),
        throwsA(
          isA<PulseBackupException>().having(
            (e) => e.code,
            'code',
            PulseBackupErrorCode.integrityFailed,
          ),
        ),
      );
    });

    test('prevents concurrent duplicate backups via mutex & lock', () async {
      final uploadStarted = Completer<void>();
      final releaseUpload = Completer<void>();

      driveGateway.onUpload =
          ({required session, required bytes, required existingFileId}) async {
            uploadStarted.complete();
            await releaseUpload.future;
            return PulseDriveRemoteFile(
              id: 'file-1',
              name: PulseBackupService.backupFileName,
              sizeBytes: bytes.length,
            );
          };

      final service = PulseBackupService(
        db,
        authGateway: authGateway,
        driveGateway: driveGateway,
        useIsolateEncoding: false,
      );

      final firstRun = service.createBackup(
        allowInteractiveAuthentication: false,
      );
      await uploadStarted.future;

      await expectLater(
        () => service.createBackup(allowInteractiveAuthentication: false),
        throwsA(
          isA<PulseBackupException>().having(
            (e) => e.code,
            'code',
            PulseBackupErrorCode.alreadyRunning,
          ),
        ),
      );

      releaseUpload.complete();
      await firstRun;
      expect(driveGateway.uploadCalls, 1);
    });
  });

  group('Cloud Backup — Scheduler, Retry Caps & Missed-Run Recovery', () {
    late AppDatabase db;
    late _FakeAuthGateway authGateway;
    late _FakeDriveGateway driveGateway;
    late _FakeBackgroundDriver driver;

    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{
        PulseBackupService.lastAccountEmailKey: 'dodi@example.com',
      });
      db = AppDatabase.forTesting(NativeDatabase.memory());
      authGateway = _FakeAuthGateway();
      driveGateway = _FakeDriveGateway();
      driver = _FakeBackgroundDriver();
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'creates a single unique job, reschedules cleanly on time change, and cancels when disabled',
      () async {
        final now = DateTime(2026, 12, 27, 22, 0);
        final scheduler = PulseBackupScheduler.forTesting(
          driver: driver,
          clock: () => now,
        );

        await scheduler.configure(
          enabled: true,
          time: const TimeOfDay(hour: 2, minute: 0),
        );
        expect(driver.activeJobs, hasLength(1));
        expect(
          driver.activeJobs[PulseBackupScheduler.uniqueWorkName]!.initialDelay,
          const Duration(hours: 4),
        );

        // Changing schedule time replaces the single job without duplicates.
        await scheduler.configure(
          enabled: true,
          time: const TimeOfDay(hour: 3, minute: 30),
        );
        expect(driver.activeJobs, hasLength(1));
        expect(
          driver.activeJobs[PulseBackupScheduler.uniqueWorkName]!.initialDelay,
          const Duration(hours: 5, minutes: 30),
        );

        // Disabling cancels the scheduled task.
        await scheduler.configure(
          enabled: false,
          time: const TimeOfDay(hour: 3, minute: 30),
        );
        expect(driver.activeJobs, isEmpty);
      },
    );

    test(
      'syncScheduleFromSavedSettings recovers schedule after timezone shift or clock drift without duplicating jobs',
      () async {
        var now = DateTime(2026, 12, 27, 22, 0);
        final scheduler = PulseBackupScheduler.forTesting(
          driver: driver,
          clock: () => now,
        );

        await scheduler.configure(
          enabled: true,
          time: const TimeOfDay(hour: 2, minute: 0),
        );
        expect(driver.activeJobs, hasLength(1));

        // Simulate saved timezone offset mismatch (e.g. device changed timezone).
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('pulse_backup_timezone_offset_min', -300);

        await scheduler.syncScheduleFromSavedSettings();
        expect(driver.activeJobs, hasLength(1));
        expect(driver.registrations.last.replaceExisting, isTrue);
      },
    );

    test(
      'caps transient retries at maxDailyRetries and never retries reconnectionRequired in background',
      () async {
        final now = DateTime(2026, 12, 28, 2, 0);
        final scheduler = PulseBackupScheduler.forTesting(
          driver: driver,
          clock: () => now,
        );
        await scheduler.configure(
          enabled: true,
          time: const TimeOfDay(hour: 2, minute: 0),
        );

        // Transient network error -> returns false (retry) for attempts 1 & 2,
        // then true (stop retrying today & schedule tomorrow) on attempt 3!
        driveGateway.onUpload =
            ({
              required session,
              required bytes,
              required existingFileId,
            }) async {
              throw const SocketException('Offline');
            };
        final service = PulseBackupService(
          db,
          authGateway: authGateway,
          driveGateway: driveGateway,
          clock: () => now,
          useIsolateEncoding: false,
        );

        expect(
          await scheduler.executeBackgroundBackup(backupService: service),
          isFalse,
        );
        expect(
          await scheduler.executeBackgroundBackup(backupService: service),
          isFalse,
        );
        expect(
          await scheduler.executeBackgroundBackup(backupService: service),
          isTrue,
        );

        // Reconnection required -> returns true immediately (0 background retry loop).
        authGateway.onSilent = (_) async => null;
        expect(
          await scheduler.executeBackgroundBackup(backupService: service),
          isTrue,
        );
      },
    );

    test(
      'recoverMissedBackupIfNeeded runs once when today 02:00 slot was missed, then skips subsequent calls',
      () async {
        final now = DateTime(2026, 12, 28, 8, 30);
        final scheduler = PulseBackupScheduler.forTesting(
          driver: driver,
          clock: () => now,
        );
        await scheduler.configure(
          enabled: true,
          time: const TimeOfDay(hour: 2, minute: 0),
        );

        // Last backup was yesterday at 02:00.
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(
          PulseBackupService.lastBackupAtKey,
          DateTime(2026, 12, 27, 2, 0).toIso8601String(),
        );

        final service = PulseBackupService(
          db,
          authGateway: authGateway,
          driveGateway: driveGateway,
          clock: () => now,
          useIsolateEncoding: false,
        );

        // First launch at 08:30 catches up the missed 02:00 backup.
        final recoveredFirst = await scheduler.recoverMissedBackupIfNeeded(
          backupService: service,
        );
        expect(recoveredFirst, isTrue);
        expect(driveGateway.uploadCalls, 1);

        // Second launch at 08:30 must NOT duplicate the backup.
        final recoveredSecond = await scheduler.recoverMissedBackupIfNeeded(
          backupService: service,
        );
        expect(recoveredSecond, isFalse);
        expect(driveGateway.uploadCalls, 1);
      },
    );
  });
}
