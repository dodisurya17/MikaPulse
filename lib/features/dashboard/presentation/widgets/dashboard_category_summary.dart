import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/dashboard_summary_provider.dart';
import 'dashboard_category_style.dart';

class DashboardCategorySummary extends StatelessWidget {
  const DashboardCategorySummary({
    super.key,
    required this.summary,
    required this.formatRupiah,
  });

  final DashboardSummary summary;
  final String Function(int) formatRupiah;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final categories = summary.categorySpending;
    final visibleCategories = categories.take(5).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Expense by Category',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Where your money went in the selected period.',
            style: TextStyle(fontSize: 12, color: tokens.muted),
          ),
          const SizedBox(height: 18),
          if (categories.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.pie_chart_outline_rounded,
                      size: 30,
                      color: tokens.chartMid,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'No expenses in this period.',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: tokens.ink,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            ...visibleCategories.map((item) {
              final progress = (item.percentage / 100)
                  .clamp(0.0, 1.0)
                  .toDouble();
              final catColor = DashboardCategoryStyle.color(
                item.category,
                tokens: tokens,
              );
              final catBg = DashboardCategoryStyle.background(
                item.category,
                tokens: tokens,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: tokens.raisedDecoration(
                            radius: 11,
                            color: catBg,
                            depth: 0.42,
                          ),
                          child: Icon(
                            DashboardCategoryStyle.icon(item.category),
                            size: 17,
                            color: catColor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.category,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: tokens.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          formatRupiah(item.amount),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: tokens.ink,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 6,
                              backgroundColor: tokens.primarySurface,
                              valueColor: AlwaysStoppedAnimation(catColor),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 42,
                          child: Text(
                            '${item.percentage.toStringAsFixed(1)}%',
                            textAlign: TextAlign.end,
                            style: TextStyle(
                              fontSize: 10,
                              color: tokens.muted,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),
            if (categories.length > visibleCategories.length)
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Showing top ${visibleCategories.length} of ${categories.length} categories',
                  style: TextStyle(fontSize: 10, color: tokens.muted),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
