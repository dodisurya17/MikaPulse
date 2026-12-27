import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../budget/data/budget_provider.dart';
import '../../../budget/presentation/pages/budget_page.dart';

class DashboardBudgetSection extends ConsumerWidget {
  const DashboardBudgetSection({super.key, required this.selectedMonth});

  final DateTime selectedMonth;

  void _openBudgetPage(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const BudgetPage()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final month = DateTime(selectedMonth.year, selectedMonth.month);
    final budgetsAsync = ref.watch(monthlyBudgetsProvider(month));
    final expensesAsync = ref.watch(monthlyExpenseTotalsProvider(month));

    final tokens = context.pulseTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                strings.monthlyBudget,
                style: tokens.sectionTitleStyle,
              ),
            ),
            Text(
              strings.formatShortMonthYear(month),
              style: TextStyle(
                fontSize: 10,
                color: tokens.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextButton(
              onPressed: () => _openBudgetPage(context),
              child: Text(
                strings.manage,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: tokens.primaryText,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        budgetsAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, stackTrace) => Text(
            strings.unableToLoadBudgets,
            style: TextStyle(color: tokens.muted),
          ),
          data: (budgets) {
            if (budgets.isEmpty) {
              return InkWell(
                onTap: () => _openBudgetPage(context),
                borderRadius: BorderRadius.circular(tokens.dynamicCardRadius),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: tokens.raisedDecoration(
                    radius: AppTheme.radiusCard,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 32,
                        color: tokens.primaryText,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.noBudgetsYet,
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: tokens.ink,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.createFirstBudget,
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: tokens.primaryText,
                      ),
                    ],
                  ),
                ),
              );
            }

            return expensesAsync.when(
              loading: () => const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
              ),
              error: (error, stackTrace) => Text(
                strings.unableToCalculateBudget,
                style: TextStyle(color: tokens.muted),
              ),
              data: (expenseTotals) {
                final totalBudget = budgets.fold<int>(
                  0,
                  (total, budget) => total + budget.amount,
                );
                final totalSpent = budgets.fold<int>(
                  0,
                  (total, budget) =>
                      total + (expenseTotals[budget.category] ?? 0),
                );
                final remaining = totalBudget - totalSpent;
                final rawProgress = totalBudget <= 0
                    ? 0.0
                    : totalSpent / totalBudget;
                final progress = rawProgress.clamp(0.0, 1.0).toDouble();
                final usedPercentage = rawProgress * 100;
                final isExceeded = totalSpent > totalBudget;

                return InkWell(
                  onTap: () => _openBudgetPage(context),
                  borderRadius: BorderRadius.circular(tokens.dynamicCardRadius),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: tokens.raisedDecoration(
                      radius: AppTheme.radiusCard,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.account_balance_wallet_rounded,
                              color: tokens.primaryText,
                              size: 20,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                strings.totalMonthlyBudget,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: tokens.ink,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: tokens.muted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          FinanceFormatter.rupiah(totalBudget),
                          style: TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w600,
                            color: tokens.ink,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          strings.spentAmount(
                            FinanceFormatter.rupiah(totalSpent),
                          ),
                          style: TextStyle(fontSize: 11, color: tokens.muted),
                        ),
                        const SizedBox(height: 17),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: tokens.primarySurface,
                            valueColor: AlwaysStoppedAnimation(
                              isExceeded ? tokens.expense : tokens.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isExceeded
                                  ? strings.budgetExceeded
                                  : strings.percentUsed(usedPercentage.round()),
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isExceeded
                                    ? tokens.expense
                                    : tokens.primaryText,
                              ),
                            ),
                            Text(
                              '${remaining < 0 ? strings.overBudget : strings.remaining} '
                              '${FinanceFormatter.rupiah(remaining.abs())}',
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          strings.budgetCategoriesFootnote(budgets.length),
                          style: TextStyle(fontSize: 10, color: tokens.muted),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }
}
