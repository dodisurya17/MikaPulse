import 'dart:io';
import 'dart:ui' as ui;

import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:myfinance/app/pulse_shell.dart';
import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/app/theme/pulse_theme_provider.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/features/backup/application/pulse_backup_scheduler.dart';
import 'package:myfinance/features/backup/application/pulse_backup_service.dart';
import 'package:myfinance/features/backup/application/pulse_local_backup_service.dart';
import 'package:myfinance/features/backup/presentation/widgets/pulse_backup_card.dart';
import 'package:myfinance/features/backup/presentation/widgets/pulse_local_backup_card.dart';
import 'package:myfinance/features/dashboard/data/dashboard_summary_provider.dart';
import 'package:myfinance/features/profile/presentation/pages/appearance_page.dart';
import 'package:myfinance/features/transactions/data/transaction_provider.dart';
import 'package:myfinance/features/transactions/presentation/pages/activity_page.dart';
import 'package:myfinance/features/wallets/data/wallet_provider.dart';
import 'package:myfinance/shared/widgets/pulse_style_backdrop.dart';

const bool _captureVisuals = bool.fromEnvironment('PULSE_CAPTURE_VISUALS');
const String _captureDir = String.fromEnvironment('PULSE_CAPTURE_DIR');

class _VisualCloudService extends PulseBackupService {
  _VisualCloudService(super.database);

  @override
  Future<String?> getLastAccountEmail() async => 'dodi@example.com';

  @override
  Future<DateTime?> getLastBackupAt() async => DateTime(2026, 12, 27, 21, 30);

  @override
  Future<PulseCloudBackupState> getBackupState() async => PulseCloudBackupState(
    accountEmail: 'dodi@example.com',
    lastBackupAt: DateTime(2026, 12, 27, 21, 30),
    lastAttemptAt: DateTime(2026, 12, 27, 21, 30),
    reconnectionRequired: false,
    lastErrorCode: null,
    lastErrorMessage: null,
    isInProgress: false,
  );
}

class _VisualScheduler implements PulseBackupScheduler {
  @override
  bool get supportsAutomaticBackup => true;

  @override
  Future<void> clearLastError() async {}

  @override
  Future<void> configure({
    required bool enabled,
    required TimeOfDay time,
  }) async {}

  @override
  Future<String?> getLastError() async => null;

  @override
  Future<PulseBackupScheduleSettings> getSettings() async =>
      const PulseBackupScheduleSettings(
        enabled: true,
        time: TimeOfDay(hour: 2, minute: 0),
      );

  @override
  Future<void> initialize() async {}

  @override
  Future<void> saveLastError(Object error) async {}

  @override
  Future<void> scheduleNextRun({bool replaceExisting = false}) async {}

  @override
  Future<void> syncScheduleFromSavedSettings() async {}

  @override
  Future<bool> executeBackgroundBackup({
    required PulseBackupService backupService,
  }) async => true;

  @override
  Future<bool> recoverMissedBackupIfNeeded({
    required PulseBackupService backupService,
  }) async => false;
}

class _VisualLocalService extends PulseLocalBackupService {
  _VisualLocalService(super.database, this._dir);

  final Directory _dir;

  @override
  Future<DateTime?> getLastBackupAt() async => DateTime(2026, 12, 27, 22, 10);

  @override
  Future<List<PulseLocalBackupFileInfo>> listBackupFiles() async => const [];

  @override
  Future<Directory> resolveBackupDirectory() async => _dir;
}

Future<void> _loadReadableTestFonts() async {
  // Load realistic sans-serif + Material Icons fonts when available on host so
  // layout widths & visual captures match real Android devices cleanly.
  const textFontPath = r'C:\Windows\Fonts\segoeui.ttf';
  final textFile = File(textFontPath);
  if (textFile.existsSync()) {
    final bytes = textFile.readAsBytesSync();
    for (final family in const ['Roboto', 'FlutterTest']) {
      final loader = FontLoader(family)
        ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
      await loader.load();
    }
  }

  if (_captureVisuals) {
    const iconCandidates = <String>[
      r'C:\Users\tudis\flutter\3.44.8\bin\cache\artifacts\material_fonts\MaterialIcons-Regular.otf',
    ];
    for (final path in iconCandidates) {
      final file = File(path);
      if (file.existsSync()) {
        final bytes = file.readAsBytesSync();
        final loader = FontLoader('MaterialIcons')
          ..addFont(Future<ByteData>.value(ByteData.sublistView(bytes)));
        await loader.load();
        break;
      }
    }
  }
}

Future<ui.Image> _captureBoundary(
  WidgetTester tester,
  GlobalKey boundaryKey,
) async {
  final boundary =
      boundaryKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  return (await tester.binding.runAsync(
    () => boundary.toImage(pixelRatio: 1.5),
  ))!;
}

Future<void> _saveSideBySideStrip({
  required WidgetTester tester,
  required String fileName,
  required List<ui.Image> panels,
}) async {
  if (!_captureVisuals || _captureDir.isEmpty || panels.isEmpty) {
    for (final panel in panels) {
      panel.dispose();
    }
    return;
  }

  const gap = 16.0;
  const pad = 16.0;
  final panelW = panels.first.width.toDouble();
  final panelH = panels.first.height.toDouble();
  final totalW =
      (pad * 2 + (panelW * panels.length) + (gap * (panels.length - 1)))
          .round();
  final totalH = (pad * 2 + panelH).round();

  final pngBytes = await tester.binding.runAsync(() async {
    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);
    canvas.drawRect(
      ui.Rect.fromLTWH(0, 0, totalW.toDouble(), totalH.toDouble()),
      ui.Paint()..color = const Color(0xFF181E2A),
    );
    for (var i = 0; i < panels.length; i++) {
      final dx = pad + i * (panelW + gap);
      canvas.drawImage(panels[i], ui.Offset(dx, pad), ui.Paint());
    }
    final picture = recorder.endRecording();
    final composite = await picture.toImage(totalW, totalH);
    final byteData = await composite.toByteData(format: ui.ImageByteFormat.png);
    composite.dispose();
    picture.dispose();
    for (final panel in panels) {
      panel.dispose();
    }
    return byteData!.buffer.asUint8List();
  });

  if (pngBytes == null) return;
  final outDir = Directory(_captureDir);
  if (!outDir.existsSync()) outDir.createSync(recursive: true);
  File('${outDir.path}/$fileName').writeAsBytesSync(pngBytes);
}

void main() {
  final inMemoryPrefs = InMemorySharedPreferencesAsync.empty();
  late AppDatabase db;
  late Directory tempDir;

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day, 10, 30);

  final sampleWallets = <WalletEntry>[
    WalletEntry(
      id: 1,
      name: 'BCA Main',
      type: 'bank',
      initialBalance: 10000000,
      createdAt: today,
      isArchived: false,
      isSavingsWallet: false,
    ),
    WalletEntry(
      id: 2,
      name: 'GoPay',
      type: 'e_wallet',
      initialBalance: 1500000,
      createdAt: today,
      isArchived: false,
      isSavingsWallet: false,
    ),
  ];

  final sampleTransactions = <TransactionEntry>[
    TransactionEntry(
      id: 1,
      title: 'Monthly Salary',
      amount: 8500000,
      type: 'income',
      category: 'Salary',
      note: 'Monthly Salary',
      transactionDate: today,
      createdAt: today,
      walletId: 1,
    ),
    TransactionEntry(
      id: 2,
      title: 'Coffee & Lunch',
      amount: 145000,
      type: 'expense',
      category: 'Food & Drink',
      note: 'Coffee & Lunch',
      transactionDate: today.subtract(const Duration(hours: 2)),
      createdAt: today,
      walletId: 2,
    ),
    TransactionEntry(
      id: 3,
      title: 'Commuter Pass',
      amount: 85000,
      type: 'expense',
      category: 'Transport',
      note: 'Commuter Pass',
      transactionDate: today.subtract(const Duration(hours: 4)),
      createdAt: today,
      walletId: 2,
    ),
  ];

  final sampleSummary = DashboardSummary(
    totalIncome: 8500000,
    totalExpense: 3250000,
    totalBalance: 14750000,
    weeklyExpense: 950000,
    weeklyExpensesByDay: const [
      120000,
      80000,
      210000,
      150000,
      90000,
      180000,
      120000,
    ],
    recentTransactions: sampleTransactions,
    previousMonthIncome: 7800000,
    previousMonthExpense: 3500000,
    incomeChangePercentage: 8.9,
    expenseChangePercentage: -7.1,
    categorySpending: const [
      DashboardCategorySpending(
        category: 'Food & Drink',
        amount: 1450000,
        percentage: 44.6,
      ),
      DashboardCategorySpending(
        category: 'Transport',
        amount: 850000,
        percentage: 26.2,
      ),
      DashboardCategorySpending(
        category: 'Bills',
        amount: 950000,
        percentage: 29.2,
      ),
    ],
  );

  setUpAll(() async {
    await _loadReadableTestFonts();
  });

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = inMemoryPrefs;
    await inMemoryPrefs.clear(
      const ClearPreferencesParameters(filter: PreferencesFilters()),
      const SharedPreferencesOptions(),
    );
    db = AppDatabase.forTesting(NativeDatabase.memory());
    tempDir = Directory.systemTemp.createTempSync('pulse_visual_capture_');
  });

  tearDown(() async {
    await db.close();
    if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
  });

  Future<void> runSixStyleCapture({
    required WidgetTester tester,
    required String fileName,
    required Widget Function(PulseInterfaceStyleSpec styleSpec) builder,
    double viewportHeight = 820,
  }) async {
    tester.view.physicalSize = Size(412, viewportHeight);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final panels = <ui.Image>[];

    for (final styleSpec in PulseInterfaceStyleCatalog.all) {
      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            initialPulseThemeIdProvider.overrideWithValue(
              PulseThemeId.oceanMist,
            ),
            initialPulseInterfaceStyleIdProvider.overrideWithValue(
              styleSpec.id,
            ),
            dashboardSummaryProvider.overrideWith(
              (ref) => AsyncData(sampleSummary),
            ),
            transactionsProvider.overrideWith(
              (ref) => Stream.value(sampleTransactions),
            ),
            walletsProvider.overrideWith((ref) => Stream.value(sampleWallets)),
            pulseBackupServiceProvider.overrideWithValue(
              _VisualCloudService(db),
            ),
            pulseLocalBackupServiceProvider.overrideWithValue(
              _VisualLocalService(db, tempDir),
            ),
          ],
          child: RepaintBoundary(
            key: boundaryKey,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              theme: AppTheme.themeDataFor(
                PulseThemeId.oceanMist,
                styleId: styleSpec.id,
              ),
              home: builder(styleSpec),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester.takeException(),
        isNull,
        reason: '$fileName failed for ${styleSpec.name}',
      );

      if (_captureVisuals) {
        panels.add(await _captureBoundary(tester, boundaryKey));
      }

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 10));
    }

    await _saveSideBySideStrip(
      tester: tester,
      fileName: fileName,
      panels: panels,
    );
  }

  testWidgets(
    'visual comparison: Home Dashboard across all ten Interface Styles (Ocean Mist)',
    (tester) async {
      await runSixStyleCapture(
        tester: tester,
        fileName: 'compare_dashboard.png',
        builder: (_) => const PulseShell(),
      );
    },
  );

  testWidgets(
    'visual comparison: Transaction List across all ten Interface Styles (Ocean Mist)',
    (tester) async {
      await runSixStyleCapture(
        tester: tester,
        fileName: 'compare_activity.png',
        builder: (_) => const ActivityPage(),
      );
    },
  );

  testWidgets(
    'visual comparison: Appearance Settings across all ten Interface Styles (Ocean Mist)',
    (tester) async {
      await runSixStyleCapture(
        tester: tester,
        fileName: 'compare_appearance.png',
        viewportHeight: 1680,
        builder: (_) => const AppearancePage(),
      );
    },
  );

  testWidgets(
    'visual comparison: Backup Settings across all ten Interface Styles (Ocean Mist)',
    (tester) async {
      await runSixStyleCapture(
        tester: tester,
        fileName: 'compare_backup.png',
        viewportHeight: 620,
        builder: (styleSpec) => Scaffold(
          body: PulseStyleBackdrop(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      styleSpec.name,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    PulseBackupCard(scheduler: _VisualScheduler()),
                    const SizedBox(height: 12),
                    const PulseLocalBackupCard(),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
