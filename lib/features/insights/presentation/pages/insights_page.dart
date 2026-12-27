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
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../data/insights_provider.dart';
import '../../domain/financial_health_calculator.dart';
import '../../domain/insights_calculator.dart';

class InsightsPage extends ConsumerWidget {
  const InsightsPage({super.key});

  static const List<Color> _categoryColors = AppTheme.categoryChartColors;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final insightsAsync = ref.watch(insightsProvider);
    final tokens = context.pulseTheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: PulseStyleBackdrop(
        child: SafeArea(
          child: insightsAsync.when(
            loading: () => Center(
              child: CircularProgressIndicator(color: tokens.primaryText),
            ),
            error: (error, stack) => Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  '${strings.failedToLoadInsights}\n$error',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: tokens.muted),
                ),
              ),
            ),
            data: (summary) => _buildContent(tokens, summary, ref, strings),
          ),
        ),
      ),
    );
  }

  Widget _buildContent(
    PulseThemeTokens tokens,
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
          _buildHeader(tokens, now, strings),
          const SizedBox(height: 28),
          _buildSummaryCard(tokens, summary, strings),
          const SizedBox(height: 28),
          _buildSectionTitle(
            tokens,
            strings.isId ? 'Kesehatan Finansial' : 'Financial Health',
            strings.thisMonth,
          ),
          const SizedBox(height: 14),
          _buildFinancialHealthCard(tokens, financialHealthAsync, strings),
          const SizedBox(height: 28),
          _buildExpenseComparisonCard(tokens, summary, strings),
          const SizedBox(height: 28),
          _buildCashFlowHeader(tokens, ref, selectedPeriod, strings),
          const SizedBox(height: 14),
          _buildCashFlowCard(tokens, summary, strings),
          const SizedBox(height: 28),
          _buildSectionTitle(
            tokens,
            strings.categoryBreakdown,
            strings.thisMonth,
          ),
          const SizedBox(height: 14),
          _buildExpenseCard(tokens, summary, strings),
          const SizedBox(height: 28),
          _buildSectionTitle(
            tokens,
            strings.isId
                ? 'Kategori Pengeluaran Terbesar'
                : 'Top Spending Categories',
            strings.thisMonth,
          ),
          const SizedBox(height: 14),
          _buildCategoryList(tokens, summary, strings),
        ],
      ),
    );
  }

  Widget _buildHeader(
    PulseThemeTokens tokens,
    DateTime now,
    AppStrings strings,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.isId ? 'Wawasan Keuangan' : 'Financial Insights',
          style: tokens.pageTitleStyle,
        ),
        const SizedBox(height: 8),
        Text(
          strings.formatMonthYear(now),
          style: TextStyle(fontSize: 14, color: tokens.muted),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    PulseThemeTokens tokens,
    InsightsSummary summary,
    AppStrings strings,
  ) {
    final netCashFlowColor = summary.netCashFlow > 0
        ? tokens.income
        : summary.netCashFlow < 0
        ? tokens.expense
        : tokens.muted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: tokens.primarySurface,
        depth: 1.08,
        emphasize: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.isId ? 'Saldo akhir' : 'Closing balance',
            style: TextStyle(
              color: tokens.muted,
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
              style: TextStyle(
                color: tokens.ink,
                fontSize: 30,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 18),
          PulseRule(color: tokens.line, accent: tokens.primary),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _balanceDetail(
                  tokens,
                  strings.isId ? 'Saldo awal' : 'Opening balance',
                  summary.openingBalance,
                  color: tokens.ink,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _balanceDetail(
                  tokens,
                  strings.netCashFlow,
                  summary.netCashFlow,
                  color: netCashFlowColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: tokens.line),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  tokens,
                  strings.income,
                  summary.totalIncome,
                  green: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryItem(
                  tokens,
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
            style: TextStyle(color: tokens.muted, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _balanceDetail(
    PulseThemeTokens tokens,
    String label,
    int amount, {
    required Color color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: tokens.muted, fontSize: 12)),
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

  Widget _summaryItem(
    PulseThemeTokens tokens,
    String label,
    int amount, {
    required bool green,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: tokens.muted, fontSize: 13)),
        const SizedBox(height: 8),
        Text(
          FinanceFormatter.rupiah(amount),
          style: TextStyle(
            color: green ? tokens.income : tokens.expense,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildFinancialHealthCard(
    PulseThemeTokens tokens,
    AsyncValue<FinancialHealthSummary> healthAsync,
    AppStrings strings,
  ) {
    return healthAsync.when(
      loading: () => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
        child: Center(
          child: CircularProgressIndicator(color: tokens.primaryText),
        ),
      ),
      error: (error, stackTrace) {
        debugPrint('Financial Health error: $error');
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
          child: Text(
            strings.unableToLoadHealth,
            style: TextStyle(color: tokens.muted, fontSize: 12),
          ),
        );
      },
      data: (summary) {
        final savingsColor = summary.savingsRate == null
            ? tokens.muted
            : summary.savingsRate! < 0
            ? tokens.expense
            : tokens.income;
        final cashFlowColor = summary.netCashFlow > 0
            ? tokens.income
            : summary.netCashFlow < 0
            ? tokens.expense
            : tokens.muted;
        final budgetColor = summary.budgetUtilization == null
            ? tokens.muted
            : summary.isOverBudget
            ? tokens.expense
            : tokens.primaryText;

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(19),
          decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
          child: Column(
            children: [
              Row(
                children: [
                  Icon(
                    Icons.insights_rounded,
                    color: tokens.primaryText,
                    size: 21,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      strings.yourFinancialOverview,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: tokens.ink,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  _healthMetricTile(
                    tokens: tokens,
                    title: strings.savingsRate,
                    value: FinanceFormatter.percentage(summary.savingsRate),
                    description: strings.savingsRateDesc,
                    icon: Icons.savings_outlined,
                    color: savingsColor,
                  ),
                  const SizedBox(width: 10),
                  _healthMetricTile(
                    tokens: tokens,
                    title: strings.expenseRatio,
                    value: FinanceFormatter.percentage(summary.expenseRatio),
                    description: strings.expenseRatioDesc,
                    icon: Icons.pie_chart_outline_rounded,
                    color: tokens.primaryText,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _healthMetricTile(
                    tokens: tokens,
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
                    tokens: tokens,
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
                decoration: tokens.insetDecoration(radius: 13),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 17,
                      color: tokens.muted,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        strings.financialHealthFootnote,
                        style: TextStyle(
                          fontSize: 10,
                          height: 1.5,
                          color: tokens.muted,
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
    required PulseThemeTokens tokens,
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
          color: color.withValues(alpha: tokens.isDark ? 0.14 : 0.08),
          borderRadius: BorderRadius.circular(tokens.dynamicControlRadius + 3),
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
              style: TextStyle(
                fontSize: 10,
                color: tokens.muted,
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
                    fontWeight: FontWeight.w600,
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
              style: TextStyle(fontSize: 11, height: 1.4, color: tokens.muted),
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
    PulseThemeTokens tokens,
    InsightsSummary summary,
    AppStrings strings,
  ) {
    final change = summary.expenseChangePercentage;
    final isIncrease = summary.totalExpense > summary.previousMonthExpense;
    final isDecrease = summary.totalExpense < summary.previousMonthExpense;

    final Color statusColor = isIncrease
        ? tokens.expense
        : isDecrease
        ? tokens.income
        : tokens.muted;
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
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.expenseComparison,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            strings.isId
                ? '$currentRange dibanding $previousRange'
                : '$currentRange compared with $previousRange',
            style: TextStyle(fontSize: 11, color: tokens.muted),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _comparisonValue(
                  tokens,
                  strings.isId ? 'Periode ini' : 'This period',
                  summary.totalExpense,
                ),
              ),
              Container(width: 1, height: 45, color: tokens.line),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 18),
                  child: _comparisonValue(
                    tokens,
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
              color: statusColor.withValues(alpha: tokens.isDark ? 0.16 : 0.08),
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

  Widget _comparisonValue(PulseThemeTokens tokens, String label, int amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: tokens.muted)),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            FinanceFormatter.rupiah(amount),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCashFlowHeader(
    PulseThemeTokens tokens,
    WidgetRef ref,
    int selectedPeriod,
    AppStrings strings,
  ) {
    const periods = [1, 3, 6, 12];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.monthlyCashFlow, style: tokens.sectionTitleStyle),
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

  Widget _buildSectionTitle(
    PulseThemeTokens tokens,
    String title,
    String subtitle,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(child: Text(title, style: tokens.sectionTitleStyle)),
        Text(subtitle, style: TextStyle(fontSize: 12, color: tokens.muted)),
      ],
    );
  }

  Widget _buildCashFlowCard(
    PulseThemeTokens tokens,
    InsightsSummary summary,
    AppStrings strings,
  ) {
    final maxAmount = summary.monthlyCashFlow.fold<int>(0, (max, item) {
      final itemMax = item.income > item.expense ? item.income : item.expense;
      return itemMax > max ? itemMax : max;
    });
    final chartMax = maxAmount == 0 ? 100000.0 : maxAmount * 1.2;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 16),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _legend(tokens, tokens.income, strings.income),
              const SizedBox(width: 20),
              _legend(tokens, tokens.expense, strings.expenses),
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
                        FlLine(color: tokens.chartGrid, strokeWidth: 1),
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
                              style: TextStyle(
                                color: tokens.muted,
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
                      getTooltipColor: (_) => tokens.surface,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final label = rodIndex == 0
                            ? strings.income
                            : strings.expenses;
                        return BarTooltipItem(
                          '$label\n${FinanceFormatter.rupiah(rod.toY.round())}',
                          TextStyle(
                            color: tokens.ink,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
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
                          color: tokens.income,
                          width: 9,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        BarChartRodData(
                          toY: item.expense.toDouble(),
                          color: tokens.expense,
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

  Widget _buildExpenseCard(
    PulseThemeTokens tokens,
    InsightsSummary summary,
    AppStrings strings,
  ) {
    final categories = summary.categorySpending;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: categories.isEmpty
          ? _emptyState(tokens, strings.noExpensesInPeriod)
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
                            style: TextStyle(
                              color: tokens.ink,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        Text(
                          '${item.percentage.toStringAsFixed(1)}%',
                          style: TextStyle(
                            color: tokens.muted,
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

  Widget _buildCategoryList(
    PulseThemeTokens tokens,
    InsightsSummary summary,
    AppStrings strings,
  ) {
    final categories = summary.categorySpending.take(5).toList(growable: false);

    if (categories.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
        child: _emptyState(tokens, strings.noChartData),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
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
                        style: TextStyle(
                          color: tokens.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      FinanceFormatter.rupiah(item.amount),
                      style: TextStyle(
                        color: tokens.ink,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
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
                    backgroundColor: tokens.primarySurface,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  strings.isId
                      ? '${item.percentage.toStringAsFixed(1)}% dari pengeluaran bulan ini'
                      : '${item.percentage.toStringAsFixed(1)}% of monthly expenses',
                  style: TextStyle(color: tokens.muted, fontSize: 12),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget _legend(PulseThemeTokens tokens, Color color, String label) {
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
          style: TextStyle(
            color: tokens.muted,
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _emptyState(PulseThemeTokens tokens, String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(color: tokens.muted, fontSize: 13),
        ),
      ),
    );
  }
}
