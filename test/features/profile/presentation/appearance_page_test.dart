import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:finance_pulse/app/startup/pulse_startup_controller.dart';
import 'package:finance_pulse/app/startup/pulse_startup_screen.dart';
import 'package:finance_pulse/app/theme/app_theme.dart';
import 'package:finance_pulse/app/theme/pulse_theme_provider.dart';
import 'package:finance_pulse/app/theme/pulse_theme_repository.dart';
import 'package:finance_pulse/features/dashboard/data/dashboard_summary_provider.dart';
import 'package:finance_pulse/features/dashboard/presentation/widgets/dashboard_category_summary.dart';
import 'package:finance_pulse/features/dashboard/presentation/widgets/dashboard_section_widgets.dart';
import 'package:finance_pulse/features/dashboard/presentation/widgets/dashboard_spending_overview.dart';
import 'package:finance_pulse/features/dashboard/presentation/widgets/total_balance_card.dart';
import 'package:finance_pulse/features/profile/presentation/pages/appearance_page.dart';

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

  group('Finance Pulse AppearancePage', () {
    testWidgets(
      'renders exactly 2 Color Themes and 4 Interface Styles and switches cleanly',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: _TestAppearanceHost()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Appearance'), findsOneWidget);
        expect(find.text('Color Theme'), findsOneWidget);
        expect(find.text('Ocean Mist'), findsOneWidget);
        expect(find.text('Midnight'), findsOneWidget);
        expect(find.text('Sage Garden'), findsNothing);

        expect(find.text('Interface Style'), findsOneWidget);
        expect(find.text('Clean Minimal'), findsOneWidget);
        expect(find.text('Neumorphism'), findsOneWidget);
        expect(find.text('Flat Design'), findsOneWidget);
        expect(find.text('Bento Cards'), findsOneWidget);
        expect(find.text('Glassmorphism'), findsNothing);

        await tester.tap(find.byKey(const ValueKey('theme-preset-midnight')));
        await tester.pumpAndSettle();

        final bentoFinder = find.byKey(
          const ValueKey('interface-style-bento_cards'),
        );
        await tester.scrollUntilVisible(
          bentoFinder,
          240,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.ensureVisible(bentoFinder);
        await tester.pumpAndSettle();
        await tester.tap(bentoFinder);
        await tester.pumpAndSettle();

        final tokens = Theme.of(
          tester.element(find.byType(AppearancePage)),
        ).extension<PulseThemeTokens>();
        expect(tokens?.id, PulseThemeId.midnight);
        expect(tokens?.styleId, PulseInterfaceStyleId.bentoCards);

        final prefs = SharedPreferencesAsync();
        expect(
          await prefs.getString(PulseThemeRepository.themePreferenceKey),
          'midnight',
        );
        expect(
          await prefs.getString(
            PulseThemeRepository.interfaceStylePreferenceKey,
          ),
          'bento_cards',
        );
      },
    );

    testWidgets(
      'renders financial widgets & startup screen across all 8 combinations without overflow',
      (tester) async {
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
          ],
        );

        for (final colorSpec in PulseThemeCatalog.all) {
          for (final styleSpec in PulseInterfaceStyleCatalog.all) {
            await tester.pumpWidget(
              ProviderScope(
                child: MaterialApp(
                  theme: AppTheme.themeDataFor(
                    colorSpec.id,
                    styleId: styleSpec.id,
                  ),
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
                                  color: colorSpec.income,
                                  background: colorSpec.incomeSurface,
                                  icon: Icons.arrow_downward_rounded,
                                  changePercentage: 8.9,
                                  isExpense: false,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: DashboardSummaryCard(
                                  title: 'Expenses',
                                  amount: 'Rp 3.250.000',
                                  color: colorSpec.expense,
                                  background: colorSpec.expenseSurface,
                                  icon: Icons.arrow_upward_rounded,
                                  changePercentage: -7.1,
                                  isExpense: true,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const DashboardSpendingOverview(
                            summary: sampleSummary,
                          ),
                          const SizedBox(height: 16),
                          const DashboardCategorySummary(
                            summary: sampleSummary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
            await tester.pump();
            expect(
              tester.takeException(),
              isNull,
              reason: 'Failed rendering ${colorSpec.name} + ${styleSpec.name}',
            );
          }
        }

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.themeDataFor(
              PulseThemeId.midnight,
              styleId: PulseInterfaceStyleId.bentoCards,
            ),
            home: PulseStartupScreen(
              state: const PulseStartupState.error('Test'),
              onRetry: _noop,
            ),
          ),
        );
        await tester.pump();
        expect(tester.takeException(), isNull);
      },
    );
  });
}

void _noop() {}
