import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_rule.dart';
import '../../../../shared/widgets/pulse_segmented_control.dart';
import '../../data/insights_provider.dart';
import '../../domain/financial_health_calculator.dart';
import '../../domain/insights_calculator.dart';

class InsightsPage extends ConsumerWidget {
  const InsightsPage({super.key});

  static const Color primary = AppTheme.primary;
  static const Color green = AppTheme.income;
  static const Color red = AppTheme.expense;
  static const Color background = AppTheme.background;
  static const Color textDark = AppTheme.ink;
  static const Color textGrey = AppTheme.muted;
  static const List<Color> _categoryColors = AppTheme.categoryChartColors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final insightsAsync = ref.watch(insightsProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: background,
      body: SafeArea(
        child: insightsAsync.when(
          loading: () =>
              const Center(child: CircularProgressIndicator(color: primary)),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                '${strings.failedToLoadInsights}\n$error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          data: (summary) => _buildContent(summary, ref, strings),
        ),
      ),
    );
  }

  Widget _buildContent(
    InsightsSummary summary,
    WidgetRef ref,
    AppStrings strings,
  ) {
    final now = DateTime.now();
    final selectedPeriod = ref.watch(insightsPeriodProvider);
    final financialHealthAsync = ref.watch(financialHealthProvider);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(now, strings),
          const SizedBox(height: 28),
          _buildSummaryCard(summary, strings),
          const SizedBox(height: 28),
          _buildSectionTitle(
            strings.isId ? 'Kesehatan Finansial' : 'Financial Health',
            strings.thisMonth,
          ),
          const SizedBox(height: 14),
          _buildFinancialHealthCard(financialHealthAsync, strings),
          const SizedBox(height: 28),
          _buildExpenseComparisonCard(summary, strings),
          const SizedBox(height: 28),
          _buildCashFlowHeader(ref, selectedPeriod, strings),
          const SizedBox(height: 14),
          _buildCashFlowCard(summary, strings),
          const SizedBox(height: 28),
          _buildSectionTitle(strings.categoryBreakdown, strings.thisMonth),
          const SizedBox(height: 14),
          _buildExpenseCard(summary, strings),
          const SizedBox(height: 28),
          _buildSectionTitle(
            strings.isId
                ? 'Kategori Pengeluaran Terbesar'
                : 'Top Spending Categories',
            strings.thisMonth,
          ),
          const SizedBox(height: 14),
          _buildCategoryList(summary, strings),
        ],
      ),
    );
  }

  Widget _buildHeader(DateTime now, AppStrings strings) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.isId ? 'Wawasan Keuangan' : 'Financial Insights',
          style: const TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w600,
            color: textDark,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          strings.formatMonthYear(now),
          style: const TextStyle(fontSize: 15, color: textGrey),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(InsightsSummary summary, AppStrings strings) {
    final netCashFlowColor = summary.netCashFlow > 0
        ? AppTheme.income
        : summary.netCashFlow < 0
        ? AppTheme.expense
        : AppTheme.heroMuted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: AppTheme.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: AppTheme.heroSurface,
        depth: 1.08,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.isId ? 'Saldo akhir' : 'Closing balance',
            style: const TextStyle(
              color: AppTheme.heroMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              FinanceFormatter.rupiah(summary.closingBalance),
              style: const TextStyle(
                color: AppTheme.heroText,
                fontSize: 30,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 18),
          const PulseRule(
            color: AppTheme.heroLine,
            accent: AppTheme.heroAccent,
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _balanceDetail(
                  strings.isId ? 'Saldo awal' : 'Opening balance',
                  summary.openingBalance,
                  color: AppTheme.heroText,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _balanceDetail(
                  strings.netCashFlow,
                  summary.netCashFlow,
                  color: netCashFlowColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: AppTheme.heroLine),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  strings.income,
                  summary.totalIncome,
                  green: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryItem(
                  strings.expenses,
                  summary.totalExpense,
                  green: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            strings.isId
                ? '${summary.transactionCount} transaksi bulan ini'
                : '${summary.transactionCount} transactions this month',
            style: const TextStyle(color: AppTheme.heroMuted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _balanceDetail(String label, int amount, {required Color color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.heroMuted, fontSize: 12),
        ),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            FinanceFormatter.rupiah(amount),
            style: TextStyle(
              color: color,
              fontSize: 17,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _summaryItem(String label, int amount, {required bool green}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: AppTheme.heroMuted, fontSize: 13),
        ),
        const SizedBox(height: 8),
        Text(
          FinanceFormatter.rupiah(amount),
          style: TextStyle(
            color: green ? AppTheme.income : AppTheme.expense,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialHealthCard(
    AsyncValue<FinancialHealthSummary> healthAsync,
    AppStrings strings,
  ) {
    return healthAsync.when(
      loading: () => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
        child: const Center(child: CircularProgressIndicator(color: primary)),
      ),
      error: (error, stackTrace) {
        debugPrint('Financial Health error: $error');
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
          child: Text(
            strings.unableToLoadHealth,
            style: const TextStyle(color: textGrey, fontSize: 12),
          ),
        );
      },
      data: (summary) {
        final savingsColor = summary.savingsRate == null
            ? textGrey
            : summary.savingsRate! < 0
            ? red
            : green;
        final cashFlowColor = summary.netCashFlow > 0
            ? green
            : summary.netCashFlow < 0
            ? red
            : textGrey;
        final budgetColor = summary.budgetUtilization == null
            ? textGrey
            : summary.isOverBudget
            ? red
            : primary;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
          child: Column(
            children: [
              Row(
                children: [
                  const Icon(Icons.insights_rounded, color: primary, size: 21),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      strings.yourFinancialOverview,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: textDark,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _healthMetricTile(
                    title: strings.savingsRate,
                    value: FinanceFormatter.percentage(summary.savingsRate),
                    description: strings.savingsRateDesc,
                    icon: Icons.savings_outlined,
                    color: savingsColor,
                  ),
                  const SizedBox(width: 10),
                  _healthMetricTile(
                    title: strings.expenseRatio,
                    value: FinanceFormatter.percentage(summary.expenseRatio),
                    description: strings.expenseRatioDesc,
                    icon: Icons.pie_chart_outline_rounded,
                    color: primary,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _healthMetricTile(
                    title: strings.budgetUtilization,
                    value: FinanceFormatter.percentage(
                      summary.budgetUtilization,
                    ),
                    description: summary.hasBudget
                        ? strings.budgetUtilizationOf(
                            FinanceFormatter.rupiah(summary.budgetedExpense),
                            FinanceFormatter.rupiah(summary.totalBudget),
                          )
                        : strings.noBudgetConfigured,
                    icon: Icons.account_balance_wallet_outlined,
                    color: budgetColor,
                  ),
                  const SizedBox(width: 10),
                  _healthMetricTile(
                    title: strings.netCashFlow,
                    value: FinanceFormatter.rupiah(summary.netCashFlow),
                    description: strings.netCashFlowDesc,
                    icon: Icons.account_balance_outlined,
                    color: cashFlowColor,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppTheme.background,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 17,
                      color: textGrey,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        strings.financialHealthFootnote,
                        style: const TextStyle(
                          fontSize: 10,
                          height: 1.5,
                          color: textGrey,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _healthMetricTile({
    required String title,
    required String value,
    required String description,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 142),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.07),
          borderRadius: BorderRadius.circular(17),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 19),
            const SizedBox(height: 11),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 10,
                color: textGrey,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 27,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                    color: color,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                height: 1.4,
                color: textGrey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatComparisonRange(
    DateTime start,
    DateTime exclusiveEnd,
    AppStrings strings,
  ) {
    final inclusiveEnd = exclusiveEnd.subtract(const Duration(days: 1));
    final startLabel = strings.formatShortDayMonth(start);
    final endLabel = strings.formatShortDayMonth(inclusiveEnd);

    if (start.year == inclusiveEnd.year &&
        start.month == inclusiveEnd.month &&
        start.day == inclusiveEnd.day) {
      return startLabel;
    }
    return '$startLabel–$endLabel';
  }

  Widget _buildExpenseComparisonCard(
    InsightsSummary summary,
    AppStrings strings,
  ) {
    final change = summary.expenseChangePercentage;
    final isIncrease = summary.totalExpense > summary.previousMonthExpense;
    final isDecrease = summary.totalExpense < summary.previousMonthExpense;

    final Color statusColor = isIncrease
        ? red
        : isDecrease
        ? green
        : textGrey;
    final IconData statusIcon = isIncrease
        ? Icons.trending_up_rounded
        : isDecrease
        ? Icons.trending_down_rounded
        : Icons.horizontal_rule_rounded;

    final String statusText;
    if (summary.previousMonthExpense == 0 && summary.totalExpense > 0) {
      statusText = strings.noExpensesLastComparable;
    } else if (summary.totalExpense == 0 && summary.previousMonthExpense == 0) {
      statusText = strings.noExpensesBothPeriods;
    } else if (change == 0) {
      statusText = strings.spendingUnchanged;
    } else {
      final pct = change!.abs().toStringAsFixed(1);
      statusText = isIncrease
          ? strings.spendingHigherBy(pct)
          : strings.spendingLowerBy(pct);
    }

    final currentRange = _formatComparisonRange(
      summary.currentPeriodStart,
      summary.currentPeriodEnd,
      strings,
    );
    final previousRange = _formatComparisonRange(
      summary.previousPeriodStart,
      summary.previousPeriodEnd,
      strings,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.expenseComparison,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: textDark,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            strings.isId
                ? '$currentRange dibanding $previousRange'
                : '$currentRange compared with $previousRange',
            style: const TextStyle(fontSize: 11, color: textGrey),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _comparisonValue(
                  strings.isId ? 'Periode ini' : 'This period',
                  summary.totalExpense,
                ),
              ),
              Container(width: 1, height: 45, color: AppTheme.line),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 18),
                  child: _comparisonValue(
                    strings.isId
                        ? 'Periode sama bulan lalu'
                        : 'Same period last month',
                    summary.previousMonthExpense,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 12),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(13),
            ),
            child: Row(
              children: [
                Icon(statusIcon, size: 20, color: statusColor),
                const SizedBox(width: 9),
                Expanded(
                  child: Text(
                    statusText,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: statusColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _comparisonValue(String label, int amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: textGrey)),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            FinanceFormatter.rupiah(amount),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: textDark,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCashFlowHeader(
    WidgetRef ref,
    int selectedPeriod,
    AppStrings strings,
  ) {
    const periods = [1, 3, 6, 12];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.monthlyCashFlow,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: textDark,
          ),
        ),
        const SizedBox(height: 12),
        PulseSegmentedControl<int>(
          height: 38,
          options: [
            for (final months in periods)
              PulseSegmentOption(
                value: months,
                label: strings.monthPeriodLabel(months),
              ),
          ],
          value: selectedPeriod,
          onChanged: (months) {
            ref.read(insightsPeriodProvider.notifier).setPeriod(months);
          },
        ),
      ],
    );
  }

  Widget _buildSectionTitle(String title, String subtitle) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: textDark,
            ),
          ),
        ),
        Text(subtitle, style: const TextStyle(fontSize: 12, color: textGrey)),
      ],
    );
  }

  Widget _buildCashFlowCard(InsightsSummary summary, AppStrings strings) {
    final maxAmount = summary.monthlyCashFlow.fold<int>(0, (max, item) {
      final itemMax = item.income > item.expense ? item.income : item.expense;
      return itemMax > max ? itemMax : max;
    });
    final chartMax = maxAmount == 0 ? 100000.0 : maxAmount * 1.2;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _legend(green, strings.income),
              const SizedBox(width: 20),
              _legend(red, strings.expenses),
            ],
          ),
          const SizedBox(height: 24),
          RepaintBoundary(
            child: SizedBox(
              height: 220,
              child: BarChart(
                BarChartData(
                  maxY: chartMax,
                  minY: 0,
                  alignment: BarChartAlignment.spaceAround,
                  gridData: FlGridData(
                    drawVerticalLine: false,
                    horizontalInterval: chartMax / 4,
                    getDrawingHorizontalLine: (value) =>
                        const FlLine(color: AppTheme.chartGrid, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 ||
                              index >= summary.monthlyCashFlow.length) {
                            return const SizedBox.shrink();
                          }
                          final month = summary.monthlyCashFlow[index].month;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat(
                                'MMM',
                                strings.intlLocale,
                              ).format(month),
                              style: const TextStyle(
                                color: textGrey,
                                fontSize: 11,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final label = rodIndex == 0
                            ? strings.income
                            : strings.expenses;
                        return BarTooltipItem(
                          '$label\n${FinanceFormatter.rupiah(rod.toY.round())}',
                          const TextStyle(
                            color: AppTheme.heroText,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                  ),
                  barGroups: List.generate(summary.monthlyCashFlow.length, (
                    index,
                  ) {
                    final item = summary.monthlyCashFlow[index];
                    return BarChartGroupData(
                      x: index,
                      barsSpace: 5,
                      barRods: [
                        BarChartRodData(
                          toY: item.income.toDouble(),
                          color: green,
                          width: 9,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        BarChartRodData(
                          toY: item.expense.toDouble(),
                          color: red,
                          width: 9,
                          borderRadius: BorderRadius.circular(5),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(InsightsSummary summary, AppStrings strings) {
    final categories = summary.categorySpending;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: categories.isEmpty
          ? _emptyState(strings.noExpensesInPeriod)
          : Column(
              children: [
                RepaintBoundary(
                  child: SizedBox(
                    height: 190,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 48,
                        sections: List.generate(categories.length, (index) {
                          final item = categories[index];
                          final color =
                              _categoryColors[index % _categoryColors.length];
                          return PieChartSectionData(
                            value: item.amount.toDouble(),
                            color: color,
                            radius: 25,
                            showTitle: false,
                          );
                        }),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ...List.generate(categories.length, (index) {
                  final item = categories[index];
                  final color = _categoryColors[index % _categoryColors.length];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: color,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            strings.categoryLabel(item.category),
                            style: const TextStyle(
                              color: textDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          '${item.percentage.toStringAsFixed(1)}%',
                          style: const TextStyle(
                            color: textGrey,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
    );
  }

  Widget _buildCategoryList(InsightsSummary summary, AppStrings strings) {
    final categories = summary.categorySpending.take(5).toList(growable: false);

    if (categories.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
        child: _emptyState(strings.noChartData),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        children: List.generate(categories.length, (index) {
          final item = categories[index];
          final percentage = item.percentage / 100;
          final color = _categoryColors[index % _categoryColors.length];

          return Padding(
            padding: EdgeInsets.only(
              bottom: index == categories.length - 1 ? 0 : 22,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        strings.categoryLabel(item.category),
                        style: const TextStyle(
                          color: textDark,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      FinanceFormatter.rupiah(item.amount),
                      style: const TextStyle(
                        color: textDark,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: LinearProgressIndicator(
                    value: percentage.clamp(0.0, 1.0),
                    minHeight: 8,
                    backgroundColor: AppTheme.primarySurface,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.isId
                      ? '${item.percentage.toStringAsFixed(1)}% dari pengeluaran bulan ini'
                      : '${item.percentage.toStringAsFixed(1)}% of monthly expenses',
                  style: const TextStyle(color: textGrey, fontSize: 12),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _legend(Color color, String label) {
    return Row(
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 7),
        Text(
          label,
          style: const TextStyle(
            color: textGrey,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _emptyState(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: textGrey, fontSize: 13),
        ),
      ),
    );
  }
}
