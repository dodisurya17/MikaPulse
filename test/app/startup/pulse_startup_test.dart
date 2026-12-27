import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:myfinance/app/app.dart';
import 'package:myfinance/app/startup/pulse_startup_controller.dart';
import 'package:myfinance/app/startup/pulse_startup_screen.dart';
import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/features/dashboard/data/dashboard_summary_provider.dart';
import 'package:myfinance/shared/widgets/mika_avatar.dart';

void main() {
  final inMemoryPrefs = InMemorySharedPreferencesAsync.empty();

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = inMemoryPrefs;
    await inMemoryPrefs.clear(
      const ClearPreferencesParameters(filter: PreferencesFilters()),
      const SharedPreferencesOptions(),
    );
  });

  group('PulseStartupGate & Animation Lifecycle', () {
    testWidgets(
      'shows animated Mika startup while initializing and transitions immediately without artificial delay',
      (tester) async {
        final completer = Completer<void>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pulseStartupInitializerProvider.overrideWithValue(
                (_) => completer.future,
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: const PulseStartupGate(
                child: Scaffold(body: Center(child: Text('Home Ready'))),
              ),
            ),
          ),
        );

        // Startup animation renders on frame 1 while initialization is running.
        expect(find.byType(PulseStartupScreen), findsOneWidget);
        expect(
          find.byKey(const ValueKey('pulse-startup-animated-visual')),
          findsOneWidget,
        );
        expect(find.text('Mika PULSE'), findsOneWidget);
        expect(find.text('Home Ready'), findsNothing);

        // Simulate slow initialization frames — animation stays smooth & clean.
        await tester.pump(const Duration(milliseconds: 600));
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.byType(PulseStartupScreen), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Complete initialization — transitions immediately (no artificial delay).
        completer.complete();
        await tester.pump();
        // Wait only for the short 220ms AnimatedSwitcher cross-fade.
        await tester.pump(const Duration(milliseconds: 260));

        expect(find.text('Home Ready'), findsOneWidget);
        expect(find.byType(PulseStartupScreen), findsNothing);
        // No running tickers left behind after startup completes.
        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'handles initialization error cleanly and recovers when Retry is tapped',
      (tester) async {
        var attempts = 0;

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pulseStartupInitializerProvider.overrideWithValue((_) async {
                attempts++;
                if (attempts == 1) {
                  throw StateError('Disk temporarily locked');
                }
              }),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: const PulseStartupGate(
                child: Scaffold(body: Center(child: Text('Recovered Home'))),
              ),
            ),
          ),
        );

        // Let the first failing attempt settle into the error state.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        expect(find.text('Unable to prepare local data.'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('pulse-startup-retry-button')),
          findsOneWidget,
        );
        final errorAvatar = tester.widget<MikaAvatar>(find.byType(MikaAvatar));
        expect(errorAvatar.expression, MikaExpression.thinking);
        // Animation controller stops in error state (no infinite spinner loop).
        expect(tester.binding.transientCallbackCount, 0);

        // Tap Retry — second attempt succeeds and enters Home.
        await tester.tap(
          find.byKey(const ValueKey('pulse-startup-retry-button')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 260));

        expect(attempts, 2);
        expect(find.text('Recovered Home'), findsOneWidget);
        expect(find.byType(PulseStartupScreen), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'respects reduced-motion accessibility preference with static visual and instant transition',
      (tester) async {
        final completer = Completer<void>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pulseStartupInitializerProvider.overrideWithValue(
                (_) => completer.future,
              ),
            ],
            child: MediaQuery(
              data: const MediaQueryData(disableAnimations: true),
              child: MaterialApp(
                theme: AppTheme.themeDataFor(PulseThemeId.midnight),
                home: const PulseStartupGate(
                  child: Scaffold(body: Center(child: Text('Reduced Home'))),
                ),
              ),
            ),
          ),
        );

        expect(
          find.byKey(const ValueKey('pulse-startup-static-visual')),
          findsOneWidget,
        );
        expect(
          find.byKey(const ValueKey('pulse-startup-animated-visual')),
          findsNothing,
        );
        expect(find.text('Starting…'), findsOneWidget);
        // Zero active animation frames in reduced-motion mode.
        expect(tester.binding.transientCallbackCount, 0);

        completer.complete();
        await tester.pump();

        expect(find.text('Reduced Home'), findsOneWidget);
        expect(find.byType(PulseStartupScreen), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'disposes animation controller cleanly when unmounted mid-initialization',
      (tester) async {
        final completer = Completer<void>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pulseStartupInitializerProvider.overrideWithValue(
                (_) => completer.future,
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.sageGarden),
              home: const PulseStartupGate(child: SizedBox.shrink()),
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 250));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();

        // Completing after dispose must not throw.
        completer.complete();
        await tester.pump();

        expect(tester.binding.transientCallbackCount, 0);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('PulseStartupScreen across all six Color Themes', () {
    for (final spec in PulseThemeCatalog.all) {
      testWidgets('renders loading and error states cleanly in ${spec.name}', (
        tester,
      ) async {
        // Loading state
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.themeDataFor(spec.id),
            home: PulseStartupScreen(
              state: const PulseStartupState.initializing(),
              onRetry: _noop,
            ),
          ),
        );

        final loadingScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(loadingScaffold.backgroundColor, spec.background);
        expect(find.text('Mika PULSE'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 450));
        expect(tester.takeException(), isNull);

        // Error state
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.themeDataFor(spec.id),
            home: PulseStartupScreen(
              state: const PulseStartupState.error('Startup failed'),
              onRetry: _noop,
            ),
          ),
        );
        await tester.pump();

        final errorScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(errorScaffold.backgroundColor, spec.background);
        expect(find.text('Startup failed'), findsOneWidget);
        expect(find.text('Retry'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  group('Full AppRouter Startup Integration', () {
    testWidgets(
      'PulseApp transitions from animated startup screen into PulseShell Home',
      (tester) async {
        final testDatabase = AppDatabase.forTesting(NativeDatabase.memory());
        final startupGate = Completer<void>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWith((ref) => testDatabase),
              dashboardSummaryProvider.overrideWith(
                (ref) => const AsyncData(
                  DashboardSummary(
                    totalIncome: 5000000,
                    totalExpense: 2000000,
                    totalBalance: 3000000,
                    weeklyExpense: 500000,
                    weeklyExpensesByDay: [0, 0, 0, 0, 0, 0, 0],
                    recentTransactions: [],
                  ),
                ),
              ),
              pulseStartupInitializerProvider.overrideWithValue((ref) async {
                await testDatabase.select(testDatabase.appProfiles).get();
                await startupGate.future;
              }),
            ],
            child: const PulseApp(),
          ),
        );

        try {
          expect(find.byType(PulseStartupScreen), findsOneWidget);
          expect(find.text('Your money'), findsNothing);

          startupGate.complete();
          await tester.pump();
          await tester.pump(const Duration(milliseconds: 280));

          expect(find.byType(PulseStartupScreen), findsNothing);
          expect(find.text('Your money'), findsOneWidget);
          expect(find.text("Mika's Corner"), findsOneWidget);
          expect(tester.takeException(), isNull);
        } finally {
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(milliseconds: 1));
          await testDatabase.close();
        }
      },
    );
  });
}

void _noop() {}
