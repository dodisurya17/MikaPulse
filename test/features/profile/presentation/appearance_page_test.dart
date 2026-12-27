import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:myfinance/app/startup/pulse_startup_controller.dart';
import 'package:myfinance/app/startup/pulse_startup_screen.dart';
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
      'renders Color Theme (6 presets) and Interface Style (10 presets) sections',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: _TestAppearanceHost()),
        );
        await tester.pumpAndSettle();

        expect(find.text('Appearance'), findsOneWidget);
        expect(find.text('Color Theme'), findsOneWidget);

        for (final spec in PulseThemeCatalog.all) {
          final finder = find.byKey(
            ValueKey('theme-preset-${spec.id.storageKey}'),
          );
          await tester.scrollUntilVisible(
            finder,
            240,
            scrollable: find.byType(Scrollable).first,
          );
          expect(finder, findsOneWidget);
          expect(find.text(spec.name), findsOneWidget);
        }

        // Scroll to Interface Style section.
        final styleHeading = find.text('Interface Style');
        await tester.scrollUntilVisible(
          styleHeading,
          240,
          scrollable: find.byType(Scrollable).first,
        );
        expect(styleHeading, findsOneWidget);

        for (final styleSpec in PulseInterfaceStyleCatalog.all) {
          final finder = find.byKey(
            ValueKey('interface-style-${styleSpec.id.storageKey}'),
          );
          await tester.scrollUntilVisible(
            finder,
            240,
            scrollable: find.byType(Scrollable).first,
          );
          expect(finder, findsOneWidget);
          expect(find.text(styleSpec.name), findsOneWidget);
        }

        // Clean Minimal is selected by default.
        final cleanMinimal = tester.widget<Semantics>(
          find.byKey(const ValueKey('interface-style-clean_minimal')),
        );
        expect(cleanMinimal.properties.selected, isTrue);
        expect(find.text('Material 3'), findsNothing);

        expect(tester.takeException(), isNull);
      },
    );

    testWidgets(
      'switches Color Theme and Interface Style independently and persists both',
      (tester) async {
        await tester.pumpWidget(
          const ProviderScope(child: _TestAppearanceHost()),
        );
        await tester.pumpAndSettle();

        // Tap Midnight Color Theme.
        await tester.tap(find.byKey(const ValueKey('theme-preset-midnight')));
        await tester.pumpAndSettle();

        expect(
          tester.widget<Scaffold>(find.byType(Scaffold)).backgroundColor,
          const Color(0xFF101827),
        );
        expect(
          Theme.of(tester.element(find.byType(AppearancePage))).brightness,
          Brightness.dark,
        );

        // Scroll to Glassmorphism Interface Style and select it.
        final glassFinder = find.byKey(
          const ValueKey('interface-style-glassmorphism'),
        );
        await tester.scrollUntilVisible(
          glassFinder,
          260,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(glassFinder);
        await tester.pumpAndSettle();

        final activeTokens = Theme.of(
          tester.element(find.byType(AppearancePage)),
        ).extension<PulseThemeTokens>();
        expect(activeTokens?.id, PulseThemeId.midnight);
        expect(activeTokens?.styleId, PulseInterfaceStyleId.glassmorphism);

        final prefs = SharedPreferencesAsync();
        expect(
          await prefs.getString(PulseThemeRepository.themePreferenceKey),
          'midnight',
        );
        expect(
          await prefs.getString(
            PulseThemeRepository.interfaceStylePreferenceKey,
          ),
          'glassmorphism',
        );
      },
    );

    testWidgets(
      'restores persisted Color Theme and Interface Style on startup without flash',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              initialPulseThemeIdProvider.overrideWithValue(
                PulseThemeId.warmSand,
              ),
              initialPulseInterfaceStyleIdProvider.overrideWithValue(
                PulseInterfaceStyleId.bentoCards,
              ),
            ],
            child: const _TestAppearanceHost(),
          ),
        );

        final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
        expect(scaffold.backgroundColor, const Color(0xFFF8F3EC));

        final tokens = Theme.of(
          tester.element(find.byType(AppearancePage)),
        ).extension<PulseThemeTokens>();
        expect(tokens?.id, PulseThemeId.warmSand);
        expect(tokens?.styleId, PulseInterfaceStyleId.bentoCards);
      },
    );
  });

  group('All 60 Color Theme x Interface Style combinations render cleanly', () {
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

    testWidgets(
      'renders financial dashboard widgets & startup view across all 60 combinations without overflow',
      (tester) async {
        for (final colorSpec in PulseThemeCatalog.all) {
          for (final styleSpec in PulseInterfaceStyleCatalog.all) {
            await tester.pumpWidget(
              MaterialApp(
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
                                title: 'Expense',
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
            expect(
              tester.takeException(),
              isNull,
              reason: 'Failed rendering ${colorSpec.name} + ${styleSpec.name}',
            );
          }
        }

        // Also validate PulseStartupScreen across distinct styles (Midnight + Cyberpunk HUD).
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.themeDataFor(
              PulseThemeId.midnight,
              styleId: PulseInterfaceStyleId.cyberpunkHud,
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
