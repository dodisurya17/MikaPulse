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
    final tokens = context.pulseTheme;
    final dailyExpenses = summary.weeklyExpensesByDay;

    final maxExpense = dailyExpenses.fold<int>(
      0,
      (currentMax, value) => value > currentMax ? value : currentMax,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spending Overview',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Your spending in the last 7 days',
            style: TextStyle(fontSize: 12, color: tokens.muted),
          ),
          const SizedBox(height: 22),
          Text(
            formatRupiah(summary.weeklyExpense),
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 125,
            child: Builder(
              builder: (context) {
                final anchor = summary.referenceDate ?? DateTime.now();
                final anchorDay = DateTime(
                  anchor.year,
                  anchor.month,
                  anchor.day,
                );
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: List.generate(7, (index) {
                    final date = DateTime(
                      anchorDay.year,
                      anchorDay.month,
                      anchorDay.day - (6 - index),
                    );
                    final amount = dailyExpenses[index];
                    final barHeight = maxExpense == 0
                        ? 4.0
                        : (95.0 * amount / maxExpense)
                              .clamp(4.0, 95.0)
                              .toDouble();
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
                                  ? tokens.primary
                                  : tokens.primarySurface,
                              borderRadius: BorderRadius.circular(8),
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
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
