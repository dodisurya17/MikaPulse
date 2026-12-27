import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/dashboard_summary_provider.dart';
import 'dashboard_category_style.dart';

class DashboardCategorySummary extends ConsumerWidget {
  const DashboardCategorySummary({super.key, required this.summary});

  final DashboardSummary summary;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final categories = summary.categorySpending;
    final visibleCategories = categories.take(5).toList(growable: false);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.expenseByCategory,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppTheme.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            strings.expenseByCategorySubtitle,
            style: const TextStyle(fontSize: 12, color: AppTheme.muted),
          ),
          const SizedBox(height: 18),
          if (categories.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.pie_chart_outline_rounded,
                      size: 30,
                      color: AppTheme.chartMid,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      strings.noExpensesInPeriod,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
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
                          decoration: AppTheme.raisedDecoration(
                            radius: 11,
                            color: DashboardCategoryStyle.background(
                              item.category,
                            ),
                            depth: 0.42,
                          ),
                          child: Icon(
                            DashboardCategoryStyle.icon(item.category),
                            size: 17,
                            color: DashboardCategoryStyle.color(item.category),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            strings.categoryLabel(item.category),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.ink,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          FinanceFormatter.rupiah(item.amount),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: AppTheme.ink,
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
                              backgroundColor: AppTheme.primarySurface,
                              valueColor: AlwaysStoppedAnimation(
                                DashboardCategoryStyle.color(item.category),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        SizedBox(
                          width: 42,
                          child: Text(
                            '${item.percentage.toStringAsFixed(1)}%',
                            textAlign: TextAlign.end,
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppTheme.muted,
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
                  strings.showingTopCategories(
                    visibleCategories.length,
                    categories.length,
                  ),
                  style: const TextStyle(fontSize: 10, color: AppTheme.muted),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
