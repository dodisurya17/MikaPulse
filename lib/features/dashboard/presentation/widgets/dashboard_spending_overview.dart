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

    final tokens = context.pulseTheme;
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.spendingOverview,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.spendingLast7Days,
            style: TextStyle(fontSize: 12, color: tokens.muted),
          ),
          const SizedBox(height: 20),
          Text(
            FinanceFormatter.rupiah(summary.weeklyExpense),
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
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
                              ? tokens.primary
                              : tokens.primarySurface,
                          borderRadius: BorderRadius.circular(isFlat ? 2 : 8),
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        dayLabels[date.weekday - 1],
                        style: TextStyle(fontSize: 11, color: tokens.muted),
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
