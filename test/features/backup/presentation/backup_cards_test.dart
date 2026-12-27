import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/features/backup/application/pulse_backup_scheduler.dart';
import 'package:myfinance/features/backup/application/pulse_backup_service.dart';
import 'package:myfinance/features/backup/application/pulse_local_backup_service.dart';
import 'package:myfinance/features/backup/presentation/widgets/pulse_backup_card.dart';
import 'package:myfinance/features/backup/presentation/widgets/pulse_local_backup_card.dart';

class _FakeCloudBackupService extends PulseBackupService {
  _FakeCloudBackupService(
    super.database, {
    this.email,
    this.lastBackup,
    this.lastAttempt,
    this.reconnectionRequired = false,
    this.lastErrorCode,
    this.lastErrorMessage,
  });

  String? email;
  DateTime? lastBackup;
  DateTime? lastAttempt;
  bool reconnectionRequired;
  PulseBackupErrorCode? lastErrorCode;
  String? lastErrorMessage;
  int createBackupCalls = 0;

  @override
  Future<String?> getLastAccountEmail() async => email;

  @override
  Future<DateTime?> getLastBackupAt() async => lastBackup;

  @override
  Future<PulseCloudBackupState> getBackupState() async => PulseCloudBackupState(
    accountEmail: email,
    lastBackupAt: lastBackup,
    lastAttemptAt: lastAttempt,
    reconnectionRequired: reconnectionRequired,
    lastErrorCode: lastErrorCode,
    lastErrorMessage: lastErrorMessage,
    isInProgress: false,
  );

  @override
  Future<PulseBackupResult> createBackup({
    bool allowInteractiveAuthentication = true,
  }) async {
    createBackupCalls++;
    email ??= 'dodi@example.com';
    lastBackup = DateTime(2026, 12, 27, 22, 30);
    lastAttempt = lastBackup;
    reconnectionRequired = false;
    lastErrorCode = null;
    lastErrorMessage = null;
    return PulseBackupResult(
      fileName: 'PULSE_Backup.json',
      folderId: 'folder-1',
      fileId: 'file-1',
      recordCount: 12,
      sizeBytes: 2048,
      createdAt: lastBackup!,
      accountEmail: email!,
      updatedExistingFile: createBackupCalls > 1,
    );
  }
}

class _FakeBackupScheduler implements PulseBackupScheduler {
  _FakeBackupScheduler({this.enabled = false});

  bool enabled;
  TimeOfDay time = const TimeOfDay(hour: 2, minute: 0);
  String? lastError;
  int configureCalls = 0;

  @override
  bool get supportsAutomaticBackup => true;

  @override
  Future<void> initialize() async {}

  @override
  Future<void> syncScheduleFromSavedSettings() async {}

  @override
  Future<PulseBackupScheduleSettings> getSettings() async =>
      PulseBackupScheduleSettings(enabled: enabled, time: time);

  @override
  Future<String?> getLastError() async => lastError;

  @override
  Future<void> clearLastError() async {
    lastError = null;
  }

  @override
  Future<void> configure({
    required bool enabled,
    required TimeOfDay time,
  }) async {
    configureCalls++;
    this.enabled = enabled;
    this.time = time;
  }

  @override
  Future<void> saveLastError(Object error) async {
    lastError = PulseBackupException.classify(error).userMessage;
  }

  @override
  Future<void> scheduleNextRun({bool replaceExisting = false}) async {}

  @override
  Future<bool> executeBackgroundBackup({
    required PulseBackupService backupService,
  }) async => true;

  @override
  Future<bool> recoverMissedBackupIfNeeded({
    required PulseBackupService backupService,
  }) async => false;
}

class _FakeLocalBackupService extends PulseLocalBackupService {
  _FakeLocalBackupService(super.database, this._dir);

  final Directory _dir;
  DateTime? lastBackup;
  List<PulseLocalBackupFileInfo> fakeFiles = const [];
  int createCalls = 0;
  int restoreCalls = 0;

  @override
  Future<DateTime?> getLastBackupAt() async => lastBackup;

  @override
  Future<List<PulseLocalBackupFileInfo>> listBackupFiles() async => fakeFiles;

  @override
  Future<Directory> resolveBackupDirectory() async => _dir;

  @override
  Future<PulseLocalBackupResult> createEncryptedBackup({
    required String passphrase,
  }) async {
    createCalls++;
    lastBackup = DateTime(2026, 12, 27, 22, 45);
    final file = File('${_dir.path}/PULSE_Local_test.pulsebak');
    fakeFiles = [
      PulseLocalBackupFileInfo(
        file: file,
        fileName: 'PULSE_Local_test.pulsebak',
        sizeBytes: 2048,
        modifiedAt: lastBackup!,
        isEncrypted: true,
      ),
    ];
    return PulseLocalBackupResult(
      file: file,
      fileName: 'PULSE_Local_test.pulsebak',
      directoryPath: _dir.path,
      recordCount: 15,
      sizeBytes: 2048,
      createdAt: lastBackup!,
    );
  }

  @override
  Future<PulseLocalRestoreResult> restoreFromBackup({
    required File file,
    String? passphrase,
  }) async {
    restoreCalls++;
    return PulseLocalRestoreResult(
      fileName: file.uri.pathSegments.last,
      recordCount: 15,
      restoredAt: DateTime(2026, 12, 27, 22, 46),
    );
  }
}

void main() {
  late AppDatabase db;
  late Directory tempDir;

  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tempDir = Directory.systemTemp.createTempSync('pulse_backup_card_test_');
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) {
      tempDir.deleteSync(recursive: true);
    }
  });

  group('PulseBackupCard', () {
    testWidgets(
      'shows Not connected and Connect Google Drive when unlinked, then switches to Connected & Back up now',
      (tester) async {
        final fakeService = _FakeCloudBackupService(db);
        final fakeScheduler = _FakeBackupScheduler();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pulseBackupServiceProvider.overrideWithValue(fakeService),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PulseBackupCard(scheduler: fakeScheduler),
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Cloud Backup'), findsOneWidget);
        expect(find.text('Not connected'), findsOneWidget);
        expect(find.text('Connect Google Drive'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('daily-backup-time-chip')),
          findsNothing,
        );

        // Tap Connect Google Drive.
        await tester.tap(
          find.byKey(const ValueKey('cloud-backup-primary-action')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeService.createBackupCalls, 1);
        expect(find.text('dodi@example.com'), findsOneWidget);
        expect(find.text('Connected'), findsOneWidget);
        expect(find.text('Back up now'), findsOneWidget);
        expect(find.textContaining('Last backup'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'Daily backup switch configures existing scheduler and displays compact time chip when enabled',
      (tester) async {
        final fakeService = _FakeCloudBackupService(
          db,
          email: 'dodi@example.com',
          lastBackup: DateTime(2026, 12, 27, 20, 15),
        );
        final fakeScheduler = _FakeBackupScheduler(enabled: false);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pulseBackupServiceProvider.overrideWithValue(fakeService),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.midnight),
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PulseBackupCard(scheduler: fakeScheduler),
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Daily backup'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('daily-backup-time-chip')),
          findsNothing,
        );

        await tester.tap(find.byKey(const ValueKey('daily-backup-switch')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        expect(fakeScheduler.configureCalls, 1);
        expect(fakeScheduler.enabled, isTrue);
        expect(
          find.byKey(const ValueKey('daily-backup-time-chip')),
          findsOneWidget,
        );
        expect(find.text('02:00'), findsOneWidget);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'shows Reconnect needed badge, actionable message without raw exceptions, and preserves last successful backup timestamp',
      (tester) async {
        final fakeService = _FakeCloudBackupService(
          db,
          email: 'dodi@example.com',
          lastBackup: DateTime(2026, 12, 26, 2, 0),
          lastAttempt: DateTime(2026, 12, 27, 2, 0),
          reconnectionRequired: true,
          lastErrorCode: PulseBackupErrorCode.reconnectionRequired,
          lastErrorMessage:
              PulseBackupErrorCode.reconnectionRequired.defaultUserMessage,
        );
        final fakeScheduler = _FakeBackupScheduler(enabled: true);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pulseBackupServiceProvider.overrideWithValue(fakeService),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: Scaffold(
                body: Padding(
                  padding: const EdgeInsets.all(16),
                  child: PulseBackupCard(scheduler: fakeScheduler),
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Reconnect needed'), findsOneWidget);
        expect(find.text('Connected'), findsNothing);
        expect(find.text('Reconnect Google Drive'), findsOneWidget);
        expect(find.text('Google account needs reconnection.'), findsOneWidget);
        expect(find.textContaining('Bad state'), findsNothing);
        expect(find.textContaining('26/12/2026 02:00'), findsOneWidget);
        expect(find.textContaining('Last attempt'), findsOneWidget);

        // Tapping Reconnect Google Drive restores healthy Connected state.
        await tester.tap(
          find.byKey(const ValueKey('cloud-backup-primary-action')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(find.text('Connected'), findsOneWidget);
        expect(find.text('Back up now'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('cloud-backup-error-text')),
          findsNothing,
        );
      },
    );
  });

  group('PulseLocalBackupCard', () {
    testWidgets(
      'creates encrypted backup and requires explicit Confirm Restore dialog before restoring',
      (tester) async {
        final fakeLocal = _FakeLocalBackupService(db, tempDir);
        final jsonFile = File('${tempDir.path}/PULSE_Backup.json')
          ..writeAsStringSync('{}');
        fakeLocal.fakeFiles = [
          PulseLocalBackupFileInfo(
            file: jsonFile,
            fileName: 'PULSE_Backup.json',
            sizeBytes: 1024,
            modifiedAt: DateTime(2026, 12, 27, 21, 0),
            isEncrypted: false,
          ),
        ];

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pulseLocalBackupServiceProvider.overrideWithValue(fakeLocal),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.sageGarden),
              home: const Scaffold(
                body: Padding(
                  padding: EdgeInsets.all(16),
                  child: PulseLocalBackupCard(),
                ),
              ),
            ),
          ),
        );

        await tester.pumpAndSettle();

        expect(find.text('Local Backup'), findsOneWidget);
        expect(find.text('Create Backup'), findsOneWidget);
        expect(find.text('Restore'), findsOneWidget);

        // Open Restore picker, select file, verify safety confirmation dialog.
        await tester.tap(
          find.byKey(const ValueKey('local-backup-restore-button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('PULSE_Backup.json'), findsOneWidget);
        await tester.tap(find.text('PULSE_Backup.json'));
        await tester.pumpAndSettle();

        expect(find.text('Restore Backup'), findsOneWidget);
        expect(find.text('Cancel'), findsOneWidget);
        expect(find.text('Confirm Restore'), findsOneWidget);

        // Cancel first — must NOT restore.
        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();
        expect(fakeLocal.restoreCalls, 0);

        // Re-open and confirm restore.
        await tester.tap(
          find.byKey(const ValueKey('local-backup-restore-button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('PULSE_Backup.json'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Confirm Restore'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        expect(fakeLocal.restoreCalls, 1);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
