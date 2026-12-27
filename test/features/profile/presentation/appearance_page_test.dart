import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/app/theme/pulse_theme_provider.dart';
import 'package:myfinance/app/theme/pulse_theme_repository.dart';
import 'package:myfinance/features/dashboard/data/dashboard_summary_provider.dart';
import 'package:myfinance/features/dashboard/presentation/widgets/dashboard_category_summary.dart';
import 'package:myfinance/features/dashboard/presentation/widgets/dashboard_section_widgets.dart';
import 'package:myfinance/features/dashboard/presentation/widgets/dashboard_spending_overview.dart';
import 'package:myfinance/features/dashboard/presentation/widgets/total_balance_card.dart';
import 'package:myfinance/features/mika_corner/presentation/widgets/mika_corner_card.dart';
import 'package:myfinance/features/profile/presentation/pages/appearance_page.dart';

class _TestAppearanceHost extends ConsumerWidget {
  const _TestAppearanceHost();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = ref.watch(pulseThemeDataProvider);
    return MaterialApp(theme: theme, home: const AppearancePage());
  }
}

void main() {
  final inMemoryPrefs = InMemorySharedPreferencesAsync.empty();

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = inMemoryPrefs;
    await inMemoryPrefs.clear(
      const ClearPreferencesParameters(filter: PreferencesFilters()),
      const SharedPreferencesOptions(),
    );
  });

  group('AppearancePage', () {
    testWidgets(
      'renders title, section label, and all six preset theme previews',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: _TestAppearanceHost()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Appearance'), findsOneWidget);
        expect(find.text('Theme'), findsOneWidget);

        for (final spec in PulseThemeCatalog.all) {
          expect(find.text(spec.name), findsOneWidget);
          expect(
            find.byKey(ValueKey('theme-preset-${spec.id.storageKey}')),
            findsOneWidget,
          );
        }

        // Ocean Mist is selected by default.
        final oceanSemantics = tester.widget<Semantics>(
          find.byKey(const ValueKey('theme-preset-ocean_mist')),
        );
        expect(oceanSemantics.properties.selected, isTrue);

        final midnightSemantics = tester.widget<Semantics>(
          find.byKey(const ValueKey('theme-preset-midnight')),
        );
        expect(midnightSemantics.properties.selected, isFalse);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'switches immediately to Midnight and reflects theme on AppearancePage',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: _TestAppearanceHost()),
        );
        await tester.pumpAndSettle();

        // Tap Midnight theme preview.
        await tester.tap(find.byKey(const ValueKey('theme-preset-midnight')));
        await tester.pumpAndSettle();

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(scaffold.backgroundColor, const Color(0xFF101827));

        final theme = Theme.of(tester.element(find.byType(AppearancePage)));
        expect(theme.brightness, Brightness.dark);

        final midnightSemantics = tester.widget<Semantics>(
          find.byKey(const ValueKey('theme-preset-midnight')),
        );
        expect(midnightSemantics.properties.selected, isTrue);

        final oceanSemantics = tester.widget<Semantics>(
          find.byKey(const ValueKey('theme-preset-ocean_mist')),
        );
        expect(oceanSemantics.properties.selected, isFalse);

        final stored = await SharedPreferencesAsync().getString(
          PulseThemeRepository.themePreferenceKey,
        );
        expect(stored, 'midnight');

        // Switch to Emerald Vault and verify immediate update.
        final emeraldFinder = find.byKey(
          const ValueKey('theme-preset-emerald_vault'),
        );
        await tester.ensureVisible(emeraldFinder);
        await tester.pumpAndSettle();
        await tester.tap(emeraldFinder);
        await tester.pumpAndSettle();

        final updatedScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(updatedScaffold.backgroundColor, const Color(0xFFEFF5F1));
        expect(
          Theme.of(tester.element(find.byType(AppearancePage))).brightness,
          Brightness.light,
        );
      },
    );

    testWidgets('restores initial persisted theme on startup without flash', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            initialPulseThemeIdProvider.overrideWithValue(
              PulseThemeId.warmSand,
            ),
          ],
          child: const _TestAppearanceHost(),
        ),
      );
      // Verify on the very first frame (no pumpAndSettle needed).
      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, const Color(0xFFF8F3EC));

      final warmSandSemantics = tester.widget<Semantics>(
        find.byKey(const ValueKey('theme-preset-warm_sand')),
      );
      expect(warmSandSemantics.properties.selected, isTrue);
    });
  });

  group('Representative Financial & Mika UI across all six themes', () {
    const sampleSummary = DashboardSummary(
      totalIncome: 8500000,
      totalExpense: 3250000,
      totalBalance: 12450000,
      weeklyExpense: 950000,
      weeklyExpensesByDay: [
        120000,
        80000,
        210000,
        150000,
        90000,
        180000,
        120000,
      ],
      recentTransactions: [],
      previousMonthIncome: 7800000,
      previousMonthExpense: 3500000,
      incomeChangePercentage: 8.9,
      expenseChangePercentage: -7.1,
      categorySpending: [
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

    for (final spec in PulseThemeCatalog.all) {
      testWidgets(
        'renders dashboard financial widgets cleanly under ${spec.name}',
        (tester) async {
          await tester.pumpWidget(
            MaterialApp(
              theme: AppTheme.themeDataFor(spec.id),
              home: Scaffold(
                body: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TotalBalanceCard(totalBalance: 12450000),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: DashboardSummaryCard(
                              title: 'Income',
                              amount: 'Rp 8.500.000',
                              color: spec.income,
                              background: spec.incomeSurface,
                              icon: Icons.arrow_downward_rounded,
                              changePercentage: 8.9,
                              isExpense: false,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DashboardSummaryCard(
                              title: 'Expense',
                              amount: 'Rp 3.250.000',
                              color: spec.expense,
                              background: spec.expenseSurface,
                              icon: Icons.arrow_upward_rounded,
                              changePercentage: -7.1,
                              isExpense: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const MikaCornerCard(),
                      const SizedBox(height: 16),
                      DashboardSpendingOverview(
                        summary: sampleSummary,
                        formatRupiah: (value) => 'Rp $value',
                      ),
                      const SizedBox(height: 16),
                      DashboardCategorySummary(
                        summary: sampleSummary,
                        formatRupiah: (value) => 'Rp $value',
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );

          await tester.pump();
          expect(find.text('Total balance'), findsOneWidget);
          expect(find.text('Income'), findsOneWidget);
          expect(find.text('Expense'), findsOneWidget);
          expect(find.text("Mika's Corner"), findsOneWidget);
          expect(find.text('Spending Overview'), findsOneWidget);
          expect(find.text('Expense by Category'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
