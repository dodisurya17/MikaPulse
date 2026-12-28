import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:myfinance/app/pulse_shell.dart';
import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/core/refresh/pulse_refresh_coordinator.dart';
import 'package:myfinance/features/insights/data/insights_provider.dart';
import 'package:myfinance/features/loans/application/loan_reminder_scheduler.dart';
import 'package:myfinance/features/loans/data/loan_provider.dart';
import 'package:myfinance/features/loans/data/loan_repository.dart';
import 'package:myfinance/features/loans/domain/loan_models.dart';
import 'package:myfinance/features/loans/presentation/pages/loans_page.dart';
import 'package:myfinance/features/transactions/presentation/pages/activity_page.dart';
import 'package:myfinance/features/transactions/presentation/widgets/add_transaction_sheet.dart';
import 'package:myfinance/features/wallets/data/wallet_repository.dart';

class _NoOpLoanReminderScheduler implements LoanReminderScheduler {
  int resyncCalls = 0;

  @override
  Future<void> cancelForLoan(int loanId) async {}

  @override
  Future<void> resyncAll(List<LoanDetails> loans, {DateTime? now}) async {
    resyncCalls++;
  }

  @override
  Future<bool> scheduleForLoan(LoanDetails details, {DateTime? now}) async =>
      true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('PulseRefreshCoordinator — Concurrency & Targeted Refresh', () {
    late AppDatabase db;
    late _NoOpLoanReminderScheduler scheduler;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _NoOpLoanReminderScheduler();
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'deduplicates concurrent refresh requests for the same scope while allowing distinct scopes',
      () async {
        final homeCompleter = Completer<void>();
        var homeCalls = 0;
        var loansCalls = 0;

        final coordinator = PulseRefreshCoordinator(
          database: db,
          customRefresher: (scope) async {
            if (scope == PulseRefreshScope.home) {
              homeCalls++;
              await homeCompleter.future;
            } else if (scope == PulseRefreshScope.loans) {
              loansCalls++;
            }
          },
        );

        final firstHome = coordinator.refresh(PulseRefreshScope.home);
        final secondHome = coordinator.refresh(PulseRefreshScope.home);
        expect(identical(firstHome, secondHome), isTrue);
        expect(coordinator.isRefreshing(PulseRefreshScope.home), isTrue);

        // Distinct scope executes independently without waiting on Home.
        await coordinator.refresh(PulseRefreshScope.loans);
        expect(loansCalls, 1);

        homeCompleter.complete();
        await Future.wait<void>([firstHome, secondHome]);
        expect(homeCalls, 1);
        expect(coordinator.isRefreshing(PulseRefreshScope.home), isFalse);

        // After completion, a new refresh executes cleanly.
        await coordinator.refresh(PulseRefreshScope.loans);
        expect(loansCalls, 2);
      },
    );

    test(
      'executes real Drift verification for all scopes and resyncs loan reminders on Loans refresh',
      () async {
        var mikaTickCount = 0;
        final coordinator = PulseRefreshCoordinator(
          database: db,
          onLoanReminderResync: () => scheduler.resyncAll(const []),
          onMikaCornerRefresh: () => mikaTickCount++,
        );

        for (final scope in PulseRefreshScope.values) {
          await coordinator.refresh(scope);
        }

        expect(mikaTickCount, 1);
        expect(scheduler.resyncCalls, 1);
      },
    );
  });

  group('PulseShell — Horizontal Swipe Navigation, State Preservation & Gestures', () {
    late AppDatabase db;
    late _NoOpLoanReminderScheduler scheduler;

    setUp(() {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _NoOpLoanReminderScheduler();
    });

    tearDown(() async {
      await db.close();
    });

    Widget buildTestShell({
      PulseRefreshCoordinator? coordinator,
      bool disableAnimations = false,
      PulseThemeId themeId = PulseThemeId.oceanMist,
      VoidCallback? onExitApp,
    }) {
      return ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          loanReminderSchedulerProvider.overrideWithValue(scheduler),
          if (coordinator != null)
            pulseRefreshCoordinatorProvider.overrideWithValue(coordinator),
        ],
        child: MaterialApp(
          theme: AppTheme.themeDataFor(themeId),
          builder: (context, child) {
            if (!disableAnimations) return child!;
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            );
          },
          home: PulseShell(onExitApp: onExitApp),
        ),
      );
    }

    // Bounded transition helper matching profile_page_test.dart because
    // PulseNotificationSettingsCard renders an indeterminate progress bar
    // while platform notification channels are unavailable in VM widget tests.
    Future<void> pumpTransition(WidgetTester tester) async {
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 200));
    }

    testWidgets(
      'swipes left/right across Home -> Activity -> Insights -> Profile, stops at boundaries, and syncs bottom nav',
      (tester) async {
        await tester.pumpWidget(buildTestShell());
        await tester.pumpAndSettle();

        final pageViewFinder = find.byKey(
          const ValueKey('pulse-main-swipe-area'),
        );
        expect(pageViewFinder, findsOneWidget);

        // At Home (index 0): swiping right stops at boundary.
        await tester.fling(pageViewFinder, const Offset(400, 0), 1000);
        await tester.pumpAndSettle();
        expect(find.text('Spending Overview'), findsOneWidget);

        // Swipe left -> Activity (index 1) triggers subtle directional slide
        await tester.fling(pageViewFinder, const Offset(-400, 0), 1000);
        await tester.pump(const Duration(milliseconds: 50));
        final midSlide = tester.widget<FractionalTranslation>(
          find.byKey(const ValueKey('pulse-main-tab-slide')),
        );
        expect(midSlide.translation.dx, greaterThan(0));
        await tester.pumpAndSettle();
        final settledSlide = tester.widget<FractionalTranslation>(
          find.byKey(const ValueKey('pulse-main-tab-slide')),
        );
        expect(settledSlide.translation.dx, closeTo(0.0, 0.001));
        expect(find.byType(ActivityPage), findsOneWidget);

        // Swipe left -> Insights (index 2)
        await tester.fling(pageViewFinder, const Offset(-400, 0), 1000);
        await pumpTransition(tester);
        expect(find.text('Financial Insights'), findsOneWidget);

        // Swipe left -> Profile (index 3)
        await tester.fling(pageViewFinder, const Offset(-400, 0), 1000);
        await pumpTransition(tester);
        expect(
          find.text('Manage your profile and money settings.'),
          findsOneWidget,
        );

        // At Profile (last page): swiping left stops at boundary.
        await tester.fling(pageViewFinder, const Offset(-400, 0), 1000);
        await pumpTransition(tester);
        expect(
          find.text('Manage your profile and money settings.'),
          findsOneWidget,
        );

        // Swipe right -> Insights -> Activity -> Home
        await tester.fling(pageViewFinder, const Offset(400, 0), 1000);
        await pumpTransition(tester);
        expect(find.text('Financial Insights'), findsOneWidget);

        // Tap bottom nav Home directly (jumps across tabs without flicker/loop)
        await tester.tap(find.text('Home'));
        await pumpTransition(tester);
        expect(find.text('Spending Overview'), findsOneWidget);

        // Tap bottom nav Profile directly
        await tester.tap(find.text('Profile'));
        await pumpTransition(tester);
        expect(
          find.text('Manage your profile and money settings.'),
          findsOneWidget,
        );

        // Dispose shell cleanly (verifies PageController disposal)
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpTransition(tester);
      },
    );

    testWidgets(
      'preserves Home scroll position and Activity search query across horizontal swipes',
      (tester) async {
        await tester.pumpWidget(buildTestShell());
        await tester.pumpAndSettle();

        final pageViewFinder = find.byKey(
          const ValueKey('pulse-main-swipe-area'),
        );
        final dashboardScroll = find.byKey(
          const PageStorageKey<String>('dashboard-scroll'),
        );

        // Scroll Home down
        await tester.drag(dashboardScroll, const Offset(0, -240));
        await tester.pumpAndSettle();
        final homeScrollState = tester.state<ScrollableState>(
          find.descendant(
            of: dashboardScroll,
            matching: find.byType(Scrollable),
          ),
        );
        final savedHomeOffset = homeScrollState.position.pixels;
        expect(savedHomeOffset, greaterThan(50));

        // Swipe to Activity and enter a search query
        await tester.fling(pageViewFinder, const Offset(-400, 0), 1000);
        await tester.pumpAndSettle();
        final searchField = find.byType(TextField).first;
        await tester.enterText(searchField, 'Kopi');
        await tester.pump(const Duration(milliseconds: 260));
        await tester.pumpAndSettle();

        // Swipe back to Home -> Home scroll position is preserved
        await tester.fling(pageViewFinder, const Offset(400, 0), 1000);
        await tester.pumpAndSettle();
        final restoredHomeScroll = tester.state<ScrollableState>(
          find.descendant(
            of: dashboardScroll,
            matching: find.byType(Scrollable),
          ),
        );
        expect(
          restoredHomeScroll.position.pixels,
          closeTo(savedHomeOffset, 1.0),
        );

        // Swipe back to Activity -> search query "Kopi" is preserved
        await tester.fling(pageViewFinder, const Offset(-400, 0), 1000);
        await tester.pumpAndSettle();
        expect(find.text('Kopi'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'modal bottom sheet does not allow horizontal swipes to navigate background PageView and respects reduced motion',
      (tester) async {
        await tester.pumpWidget(buildTestShell(disableAnimations: true));
        await tester.pumpAndSettle();

        // Open Add Transaction modal via FAB
        await tester.tap(find.byIcon(Icons.add_rounded).first);
        await tester.pumpAndSettle();
        final modalFinder = find.byType(AddTransactionSheet);
        expect(modalFinder, findsOneWidget);

        // Horizontal drag on modal does not navigate underlying Home tab
        await tester.fling(modalFinder, const Offset(-300, 0), 1000);
        await tester.pumpAndSettle();
        expect(modalFinder, findsOneWidget);

        // Close modal and verify still on Home
        Navigator.of(tester.element(modalFinder)).pop();
        await tester.pumpAndSettle();
        expect(find.text('Spending Overview'), findsOneWidget);

        // Reduced-motion bottom nav jump works immediately
        await tester.tap(find.text('Insights'));
        await pumpTransition(tester);
        expect(find.text('Financial Insights'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await pumpTransition(tester);
      },
    );

    testWidgets(
      'pull-to-refresh on Home and Insights triggers targeted scope and preserves existing data on error',
      (tester) async {
        final triggeredScopes = <PulseRefreshScope>[];
        var shouldFail = false;

        final coordinator = PulseRefreshCoordinator(
          database: db,
          customRefresher: (scope) async {
            triggeredScopes.add(scope);
            if (shouldFail) {
              throw StateError('Simulated refresh failure');
            }
          },
        );

        await tester.pumpWidget(buildTestShell(coordinator: coordinator));
        await tester.pumpAndSettle();

        // Pull down on Home
        await tester.fling(
          find.byKey(const PageStorageKey<String>('dashboard-scroll')),
          const Offset(0, 320),
          1000,
        );
        await tester.pumpAndSettle();
        expect(triggeredScopes, contains(PulseRefreshScope.home));
        expect(find.text('Spending Overview'), findsOneWidget);

        // Simulate failure on Home refresh -> existing data stays visible + error toast
        shouldFail = true;
        await tester.fling(
          find.byKey(const PageStorageKey<String>('dashboard-scroll')),
          const Offset(0, 320),
          1000,
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.text('Spending Overview'), findsOneWidget);
        expect(find.text('Refresh failed'), findsOneWidget);

        // Wait for toast timer to dismiss cleanly before tearing down
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();

        // Navigate to Activity and verify pull-to-refresh from top edge works
        // consistently (header is inside the refreshable list) while keeping search.
        shouldFail = false;
        await tester.tap(find.text('Activity'));
        await tester.pumpAndSettle();
        await tester.fling(
          find.byKey(const PageStorageKey<String>('activity-list')),
          const Offset(0, 320),
          1000,
        );
        await tester.pumpAndSettle();
        expect(triggeredScopes, contains(PulseRefreshScope.activity));

        // Navigate to Insights, change period to 3 Months, pull to refresh -> period preserved
        await tester.tap(find.text('Insights'));
        await pumpTransition(tester);
        final insightsContainer = ProviderScope.containerOf(
          tester.element(find.text('Financial Insights')),
        );
        insightsContainer.read(insightsPeriodProvider.notifier).setPeriod(3);
        await pumpTransition(tester);

        await tester.fling(
          find.byKey(const PageStorageKey<String>('insights-scroll')),
          const Offset(0, 320),
          1000,
        );
        await pumpTransition(tester);
        expect(triggeredScopes, contains(PulseRefreshScope.insights));
        expect(insightsContainer.read(insightsPeriodProvider), 3);

        await tester.pumpWidget(const SizedBox.shrink());
        await pumpTransition(tester);
      },
    );

    testWidgets(
      'system back button at root shows exit confirmation dialog, stays open on Cancel, and exits on Confirm',
      (tester) async {
        var exitCalls = 0;
        await tester.pumpWidget(buildTestShell(onExitApp: () => exitCalls++));
        await tester.pumpAndSettle();

        // System back when AddTransactionSheet is open closes modal without exit dialog.
        await tester.tap(find.byIcon(Icons.add_rounded).first);
        await tester.pumpAndSettle();
        expect(find.byType(AddTransactionSheet), findsOneWidget);

        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(find.byType(AddTransactionSheet), findsNothing);
        expect(
          find.byKey(const ValueKey('pulse-exit-confirm-dialog')),
          findsNothing,
        );
        expect(exitCalls, 0);

        // System back at root PulseShell shows exit confirmation popup.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('pulse-exit-confirm-dialog')),
          findsOneWidget,
        );
        expect(find.text('Exit Mika PULSE?'), findsOneWidget);
        expect(exitCalls, 0);

        // Cancel keeps the app open.
        await tester.tap(
          find.byKey(const ValueKey('pulse-exit-cancel-button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('pulse-exit-confirm-dialog')),
          findsNothing,
        );
        expect(exitCalls, 0);

        // Back again -> Confirm exits the app.
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('pulse-exit-confirm-button')),
        );
        await tester.pumpAndSettle();
        expect(exitCalls, 1);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  });

  group('LoansPage — Pull-to-Refresh on Short/Empty & Filtered Views', () {
    testWidgets(
      'works on empty Loans screen and preserves active search query and filter after refresh',
      (tester) async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        final scheduler = _NoOpLoanReminderScheduler();
        final triggered = <PulseRefreshScope>[];
        final coordinator = PulseRefreshCoordinator(
          database: db,
          customRefresher: (scope) async => triggered.add(scope),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              loanReminderSchedulerProvider.overrideWithValue(scheduler),
              pulseRefreshCoordinatorProvider.overrideWithValue(coordinator),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.midnight),
              home: const LoansPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Empty Loans page still supports pull-to-refresh (AlwaysScrollableScrollPhysics)
        await tester.fling(
          find.byKey(const PageStorageKey<String>('loans-list')),
          const Offset(0, 320),
          1000,
        );
        await tester.pumpAndSettle();
        expect(triggered, [PulseRefreshScope.loans]);

        // Seed a loan, type search query, switch to All, pull to refresh -> query & filter preserved!
        final walletRepo = WalletRepository(db);
        final loanRepo = LoanRepository(db, reminderScheduler: scheduler);
        final walletId = (await db.select(db.wallets).get()).single.id;
        await walletRepo.updateWallet(
          id: walletId,
          name: 'Cash',
          type: 'cash',
          currentBalance: 1000000,
        );
        await loanRepo.createLoan(
          borrowerName: 'Faisal',
          amount: 200000,
          sourceWalletId: walletId,
          loanDate: DateTime(2026, 12, 10),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('loans-search-field')),
          'Faisal',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('All'));
        await tester.pumpAndSettle();

        await tester.fling(
          find.byKey(const PageStorageKey<String>('loans-list')),
          const Offset(0, 320),
          1000,
        );
        await tester.pumpAndSettle();

        expect(triggered, [PulseRefreshScope.loans, PulseRefreshScope.loans]);
        expect(
          find.byKey(const ValueKey('borrower-summary-faisal')),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await db.close();
      },
    );
  });
}
