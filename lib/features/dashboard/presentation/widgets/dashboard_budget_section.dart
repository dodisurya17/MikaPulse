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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                strings.monthlyBudget,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.ink,
                ),
              ),
            ),
            Text(
              strings.formatShortMonthYear(month),
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.muted,
                fontWeight: FontWeight.w500,
              ),
            ),
            TextButton(
              onPressed: () => _openBudgetPage(context),
              child: Text(
                strings.manage,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.primary,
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
            style: const TextStyle(color: AppTheme.muted),
          ),
          data: (budgets) {
            if (budgets.isEmpty) {
              return InkWell(
                onTap: () => _openBudgetPage(context),
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: AppTheme.raisedDecoration(
                    radius: AppTheme.radiusCard,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 32,
                        color: AppTheme.primary,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              strings.noBudgetsYet,
                              style: const TextStyle(
                                fontWeight: FontWeight.w500,
                                color: AppTheme.ink,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              strings.createFirstBudget,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 15,
                        color: AppTheme.primary,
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
                style: const TextStyle(color: AppTheme.muted),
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
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: AppTheme.raisedDecoration(
                      radius: AppTheme.radiusCard,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.account_balance_wallet_rounded,
                              color: AppTheme.primary,
                              size: 20,
                            ),
                            const SizedBox(width: 9),
                            Expanded(
                              child: Text(
                                strings.totalMonthlyBudget,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: AppTheme.ink,
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 13,
                              color: AppTheme.muted,
                            ),
                          ],
                        ),
                        const SizedBox(height: 18),
                        Text(
                          FinanceFormatter.rupiah(totalBudget),
                          style: const TextStyle(
                            fontSize: 23,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.ink,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          strings.spentAmount(
                            FinanceFormatter.rupiah(totalSpent),
                          ),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.muted,
                          ),
                        ),
                        const SizedBox(height: 17),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: progress,
                            minHeight: 8,
                            backgroundColor: AppTheme.primarySurface,
                            valueColor: AlwaysStoppedAnimation(
                              isExceeded ? AppTheme.expense : AppTheme.primary,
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
                                fontWeight: FontWeight.w500,
                                color: isExceeded
                                    ? AppTheme.expense
                                    : AppTheme.primary,
                              ),
                            ),
                            Text(
                              '${remaining < 0 ? strings.overBudget : strings.remaining} '
                              '${FinanceFormatter.rupiah(remaining.abs())}',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppTheme.muted,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          strings.budgetCategoriesFootnote(budgets.length),
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppTheme.muted,
                          ),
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
