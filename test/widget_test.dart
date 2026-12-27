import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:myfinance/app/app.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/features/dashboard/data/dashboard_summary_provider.dart';

final InMemorySharedPreferencesAsync testPreferences =
    InMemorySharedPreferencesAsync.empty();

void main() {
  setUp(() async {
    // Register the in-memory platform before PulseApp is constructed.
    SharedPreferencesAsyncPlatform.instance = testPreferences;

    // Clear preferences between test runs.
    await testPreferences.clear(
      const ClearPreferencesParameters(filter: PreferencesFilters()),
      const SharedPreferencesOptions(),
    );
  });

  testWidgets('PULSE dashboard renders correctly', (tester) async {
    final testDatabase = AppDatabase.forTesting(NativeDatabase.memory());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWith((ref) {
            return testDatabase;
          }),
          dashboardSummaryProvider.overrideWith(
            (ref) => const AsyncData(
              DashboardSummary(
                totalIncome: 5000000,
                totalExpense: 2000000,
                totalBalance: 3000000,
                weeklyExpense: 500000,
                weeklyExpensesByDay: [
                  50000,
                  75000,
                  100000,
                  50000,
                  75000,
                  100000,
                  50000,
                ],
                recentTransactions: [],
              ),
            ),
          ),
        ],
        child: const PulseApp(),
      ),
    );

    try {
      expect(find.text('Your money'), findsOneWidget);
      expect(find.text('Total balance'), findsOneWidget);
      expect(find.text('Income'), findsOneWidget);
      expect(find.text('Expenses'), findsOneWidget);
      expect(find.text("Mika's Corner"), findsOneWidget);
      expect(
        find.byKey(const ValueKey('pulse-add-transaction-fab')),
        findsOneWidget,
      );
      expect(find.byTooltip('Add transaction'), findsOneWidget);

      expect(tester.takeException(), isNull);
    } finally {
      // Unmount ProviderScope and release subscriptions.
      await tester.pumpWidget(const SizedBox.shrink());

      // Give Drift time to complete stream cleanup.
      await tester.pump(const Duration(milliseconds: 1));

      // Close the in-memory database after subscriptions are released.
      await testDatabase.close();
    }
  });
}
