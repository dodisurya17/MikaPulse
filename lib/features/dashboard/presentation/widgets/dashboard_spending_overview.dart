import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/dashboard_summary_provider.dart';

class DashboardSpendingOverview extends ConsumerWidget {
  const DashboardSpendingOverview({super.key, required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final dailyExpenses = summary.weeklyExpensesByDay;
    final dayLabels = strings.shortWeekdayLetters;
    final now = DateTime.now();

    final maxExpense = dailyExpenses.fold<int>(
      0,
      (currentMax, value) => value > currentMax ? value : currentMax,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.spendingOverview,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            strings.spendingLast7Days,
            style: const TextStyle(fontSize: 12, color: AppTheme.muted),
          ),
          const SizedBox(height: 22),
          Text(
            FinanceFormatter.rupiah(summary.weeklyExpense),
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w500,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 125,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                final date = now.subtract(Duration(days: 6 - index));
                final amount = dailyExpenses[index];
                final barHeight = maxExpense == 0
                    ? 4.0
                    : (95.0 * amount / maxExpense).clamp(4.0, 95.0).toDouble();
                final isHighest = amount > 0 && amount == maxExpense;

                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Container(
                        width: 16,
                        height: barHeight,
                        decoration: BoxDecoration(
                          color: isHighest
                              ? AppTheme.primary
                              : AppTheme.primarySurface,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        dayLabels[date.weekday - 1],
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppTheme.muted,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
