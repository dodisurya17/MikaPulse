import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/features/my_bike/application/my_bike_reminder_scheduler.dart';
import 'package:myfinance/features/my_bike/data/my_bike_provider.dart';
import 'package:myfinance/features/my_bike/domain/my_bike_models.dart';
import 'package:myfinance/features/my_bike/presentation/pages/my_bike_dashboard_page.dart';
import 'package:myfinance/features/my_bike/presentation/pages/odometer_input_page.dart';

class _NoOpBikeReminderScheduler implements MyBikeReminderScheduler {
  @override
  Future<void> cancelMaintenanceReminder(int scheduleId) async {}

  @override
  Future<void> cancelOdometerReminder() async {}

  @override
  Future<bool> scheduleMaintenanceReminder({
    required MaintenanceEvaluation evaluation,
    DateTime? now,
  }) async => true;

  @override
  Future<bool> scheduleOdometerReminder({
    required DateTime scheduledAt,
    DateTime? now,
  }) async => true;
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('My Bike UI — Initial Setup, Odometer Checkpoint & Correction Workflow', () {
    late AppDatabase db;
    late _NoOpBikeReminderScheduler scheduler;

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _NoOpBikeReminderScheduler();
    });

    tearDown(() async => db.close());

    Widget buildHost(Widget child) {
      return ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          myBikeReminderSchedulerProvider.overrideWithValue(scheduler),
        ],
        child: MaterialApp(
          theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
          home: child,
        ),
      );
    }

    testWidgets(
      'requires initial odometer setup, then records weekly checkpoint with confirmation summary and blocks unexplained decrease',
      (tester) async {
        await tester.pumpWidget(buildHost(const MyBikeDashboardPage()));
        await tester.pumpAndSettle();

        // 1. Initial setup required; submitting empty value shows validation error.
        expect(find.text('Set Initial Odometer Baseline'), findsOneWidget);
        await tester.tap(
          find.byKey(const ValueKey('my-bike-setup-submit-button')),
        );
        await tester.pumpAndSettle();
        expect(
          find.text("Enter your motorcycle's current odometer reading."),
          findsOneWidget,
        );

        // Enter 12500 km and save initial baseline.
        await tester.enterText(
          find.byKey(const ValueKey('my-bike-initial-odometer-field')),
          '12500',
        );
        await tester.tap(
          find.byKey(const ValueKey('my-bike-setup-submit-button')),
        );
        await tester.pumpAndSettle();

        // Dashboard displays 12,500 km confirmed odometer and Update Odometer CTA.
        expect(find.text('12,500 km'), findsWidgets);
        expect(
          find.byKey(const ValueKey('my-bike-update-odometer-button')),
          findsOneWidget,
        );

        // 2. Tap Update Odometer -> enter 12780 -> preview +280 km -> confirm summary -> save.
        await tester.tap(
          find.byKey(const ValueKey('my-bike-update-odometer-button')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(OdometerInputPage), findsOneWidget);

        await tester.enterText(
          find.byKey(const ValueKey('odometer-input-field')),
          '12780',
        );
        await tester.pumpAndSettle();
        expect(find.text('+280 km'), findsOneWidget);

        await tester.tap(find.byKey(const ValueKey('odometer-confirm-button')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('odometer-confirm-summary-dialog')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey('odometer-summary-save-button')),
        );
        await tester.pumpAndSettle();

        // Back on dashboard with confirmed odometer 12,780 km.
        expect(find.text('12,780 km'), findsWidgets);

        // 3. Re-open Update Odometer and enter lower reading (12600) -> opens correction workflow.
        await tester.tap(
          find.byKey(const ValueKey('my-bike-update-odometer-button')),
        );
        await tester.pumpAndSettle();

        await tester.enterText(
          find.byKey(const ValueKey('odometer-input-field')),
          '12600',
        );
        await tester.pumpAndSettle();

        final confirmButton = find.byKey(
          const ValueKey('odometer-confirm-button'),
        );
        await tester.scrollUntilVisible(
          confirmButton,
          150,
          scrollable: find.byType(Scrollable).first,
        );
        expect(find.text('Open Correction Workflow'), findsOneWidget);

        await tester.tap(confirmButton);
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('odometer-correction-dialog')),
          findsOneWidget,
        );

        await tester.tap(
          find.byKey(const ValueKey('odometer-correction-confirm-button')),
        );
        await tester.pumpAndSettle();

        expect(find.text('12,600 km'), findsWidgets);

        // Flush toast timers and unmount widget tree cleanly so Drift stream
        // cleanup timers settle before invariant verification.
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(const Duration(milliseconds: 1));
      },
    );
  });
}
