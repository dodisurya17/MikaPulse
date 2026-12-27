import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/dashboard_summary_provider.dart';

class DashboardSpendingOverview extends StatelessWidget {
  const DashboardSpendingOverview({
    super.key,
    required this.summary,
    required this.formatRupiah,
  });

  final DashboardSummary summary;
  final String Function(int) formatRupiah;

  @override
  Widget build(BuildContext context) {
    final dailyExpenses = summary.weeklyExpensesByDay;

    final maxExpense = dailyExpenses.fold<int>(0, (currentMax, value) {
      return value > currentMax ? value : currentMax;
    });

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Spending Overview',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppTheme.ink,
            ),
          ),

          const SizedBox(height: 5),

          const Text(
            'Your spending in the last 7 days',
            style: TextStyle(fontSize: 12, color: AppTheme.muted),
          ),

          const SizedBox(height: 22),

          Text(
            formatRupiah(summary.weeklyExpense),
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
                final date = DateTime.now().subtract(Duration(days: 6 - index));

                final amount = dailyExpenses[index];

                final barHeight = maxExpense == 0
                    ? 4.0
                    : (95.0 * amount / maxExpense).clamp(4.0, 95.0).toDouble();

                final isHighest = amount > 0 && amount == maxExpense;

                const dayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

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
