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

    final tokens = context.pulseTheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.expenseByCategory,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.expenseByCategorySubtitle,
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
                      strings.noExpensesInPeriod,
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
              final catColor = AppTheme.categoryIconColor(
                item.category,
                isDark: tokens.isDark,
              );
              final catSurface = AppTheme.categoryIconSurface(
                item.category,
                isDark: tokens.isDark,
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
                          decoration: tokens.iconWellDecoration(
                            tintColor: catColor,
                            softBackground: catSurface,
                            radius: 11,
                          ),
                          child: Icon(
                            DashboardCategoryStyle.icon(item.category),
                            size: 17,
                            color: tokens.iconWellForeground(catColor),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            strings.categoryLabel(item.category),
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
                          FinanceFormatter.rupiah(item.amount),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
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
                  strings.showingTopCategories(
                    visibleCategories.length,
                    categories.length,
                  ),
                  style: TextStyle(fontSize: 10, color: tokens.muted),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
