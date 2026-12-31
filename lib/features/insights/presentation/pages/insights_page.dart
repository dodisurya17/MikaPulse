import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../data/insights_provider.dart';
import '../../domain/insights_calculator.dart';
import '../../domain/financial_health_calculator.dart';
import '../../../demon_court/presentation/widgets/demon_court_review_action_bar.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/refresh/pulse_refresh_coordinator.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_refresh_indicator.dart';
import '../../../../shared/widgets/pulse_rule.dart';
import '../../../../shared/widgets/pulse_segmented_control.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';

class InsightsPage extends ConsumerWidget {
  const InsightsPage({super.key});

  Widget _buildCashFlowHeader(
    PulseThemeTokens tokens,
    WidgetRef ref,
    int selectedPeriod,
  ) {
    const periods = [1, 3, 6, 12];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Monthly cash flow',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            color: tokens.ink,
          ),
        ),
        const SizedBox(height: 12),
        PulseSegmentedControl<int>(
          height: 38,
          options: [
            for (final months in periods)
              PulseSegmentOption(
                value: months,
                label: '$months ${months == 1 ? 'Month' : 'Months'}',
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

  String _formatRupiah(int amount) => PulseFormatter.rupiah(amount);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final insightsAsync = ref.watch(insightsProvider);

    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: PulseStyleBackdrop(
        child: insightsAsync.when(
          loading: () =>
              Center(child: CircularProgressIndicator(color: tokens.primary)),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                'Failed to load insights.\n$error',
                textAlign: TextAlign.center,
              ),
            ),
          ),
          data: (summary) => _buildContent(tokens, summary, ref, topInset),
        ),
      ),
    );
  }

  Widget _buildFinancialHealthCard(
    PulseThemeTokens tokens,
    AsyncValue<FinancialHealthSummary> healthAsync,
  ) {
    return healthAsync.when(
      loading: () => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(30),
        decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
        child: Center(child: CircularProgressIndicator(color: tokens.primary)),
      ),
      error: (error, stackTrace) {
        debugPrint('Financial Health error: $error');

        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
          child: Text(
            'Unable to load financial health data.',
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
                      'Your Financial Overview',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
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
                    tokens,
                    title: 'Savings Rate',
                    value: _formatPercentage(summary.savingsRate),
                    description: 'Income remaining after expenses',
                    icon: Icons.savings_outlined,
                    color: savingsColor,
                  ),
                  const SizedBox(width: 10),
                  _healthMetricTile(
                    tokens,
                    title: 'Expense Ratio',
                    value: _formatPercentage(summary.expenseRatio),
                    description: 'Share of income spent',
                    icon: Icons.pie_chart_outline_rounded,
                    color: tokens.primaryText,
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  _healthMetricTile(
                    tokens,
                    title: 'Budget Utilization',
                    value: _formatPercentage(summary.budgetUtilization),
                    description: summary.hasBudget
                        ? '${_formatRupiah(summary.budgetedExpense)} of ${_formatRupiah(summary.totalBudget)}'
                        : 'No budget configured',
                    icon: Icons.account_balance_wallet_outlined,
                    color: budgetColor,
                  ),
                  const SizedBox(width: 10),
                  _healthMetricTile(
                    tokens,
                    title: 'Net cash flow',
                    value: _formatRupiah(summary.netCashFlow),
                    description: 'Income minus total expenses',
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
                  color: tokens.surfaceInset,
                  borderRadius: BorderRadius.circular(13),
                ),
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
                        'Metrics are calculated from this month’s recorded income, expenses, and budgets.',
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

  Widget _healthMetricTile(
    PulseThemeTokens tokens, {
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
              style: TextStyle(fontSize: 11, height: 1.4, color: tokens.muted),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPercentage(double? value) =>
      PulseFormatter.ratioPercentage(value);

  String _formatComparisonRange(DateTime start, DateTime exclusiveEnd) {
    final inclusiveEnd = exclusiveEnd.subtract(const Duration(days: 1));
    final startLabel = DateFormat('d MMM', 'en_US').format(start);
    final endLabel = DateFormat('d MMM', 'en_US').format(inclusiveEnd);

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
  ) {
    final change = summary.expenseChangePercentage;
    final isNegligible = change != null && change.abs() < 0.05;
    final isIncrease =
        !isNegligible && summary.totalExpense > summary.previousMonthExpense;
    final isDecrease =
        !isNegligible && summary.totalExpense < summary.previousMonthExpense;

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

    String statusText;

    if (summary.previousMonthExpense == 0 && summary.totalExpense > 0) {
      statusText = 'New · No expenses in the comparable period last month';
    } else if (summary.totalExpense == 0 && summary.previousMonthExpense == 0) {
      statusText = '0% · No expenses in either comparable period';
    } else if (change == null || isNegligible) {
      statusText = '0% · Spending unchanged vs the same period last month';
    } else {
      statusText =
          '${PulseFormatter.percentageMagnitude(change)} '
          '${isIncrease ? 'higher' : 'lower'} than the same period last month';
    }

    final currentRange = _formatComparisonRange(
      summary.currentPeriodStart,
      summary.currentPeriodEnd,
    );
    final previousRange = _formatComparisonRange(
      summary.previousPeriodStart,
      summary.previousPeriodEnd,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(19),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Spending Comparison',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            '$currentRange compared with $previousRange',
            style: TextStyle(fontSize: 11, color: tokens.muted),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: _comparisonValue(
                  tokens,
                  'This period',
                  summary.totalExpense,
                ),
              ),
              Container(width: 1, height: 45, color: tokens.line),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 18),
                  child: _comparisonValue(
                    tokens,
                    'Same period last month',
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
              color: statusColor.withValues(alpha: tokens.isDark ? 0.14 : 0.08),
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
            _formatRupiah(amount),
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent(
    PulseThemeTokens tokens,
    InsightsSummary summary,
    WidgetRef ref,
    double topInset,
  ) {
    final now = DateTime.now();
    final selectedPeriod = ref.watch(insightsPeriodProvider);
    final financialHealthAsync = ref.watch(financialHealthProvider);

    return PulseRefreshIndicator(
      edgeOffset: topInset,
      onRefresh: () => ref
          .read(pulseRefreshCoordinatorProvider)
          .refresh(PulseRefreshScope.insights),
      child: SingleChildScrollView(
        key: const PageStorageKey<String>('insights-scroll'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, topInset + 24, 20, 110),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(tokens, now),
            const SizedBox(height: 20),
            const RepaintBoundary(child: DemonCourtWeeklyReviewBanner()),
            const SizedBox(height: 20),
            _buildSummaryCard(tokens, summary),
            const SizedBox(height: 28),

            _buildSectionTitle(tokens, 'Financial Health', 'This month'),
            const SizedBox(height: 14),
            _buildFinancialHealthCard(tokens, financialHealthAsync),

            const SizedBox(height: 28),

            _buildExpenseComparisonCard(tokens, summary),
            const SizedBox(height: 28),

            _buildCashFlowHeader(tokens, ref, selectedPeriod),
            const SizedBox(height: 14),
            _buildCashFlowCard(tokens, summary),

            const SizedBox(height: 28),
            _buildSectionTitle(tokens, 'Expense Breakdown', 'This month'),
            const SizedBox(height: 14),
            _buildExpenseCard(tokens, summary),

            const SizedBox(height: 28),
            _buildSectionTitle(tokens, 'Top Spending Categories', 'This month'),
            const SizedBox(height: 14),
            _buildCategoryList(tokens, summary),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(PulseThemeTokens tokens, DateTime now) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Financial Insights',
          style: TextStyle(
            fontSize: 30,
            fontWeight: FontWeight.w600,
            color: tokens.ink,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          DateFormat('MMMM yyyy', 'en_US').format(now),
          style: TextStyle(fontSize: 15, color: tokens.muted),
        ),
      ],
    );
  }

  Widget _buildSummaryCard(PulseThemeTokens tokens, InsightsSummary summary) {
    final netCashFlowColor = summary.netCashFlow > 0
        ? tokens.income
        : summary.netCashFlow < 0
        ? tokens.expense
        : tokens.heroMuted;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: tokens.heroSurface,
        depth: 1.08,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Closing balance',
            style: TextStyle(
              color: tokens.heroMuted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              _formatRupiah(summary.closingBalance),
              style: TextStyle(
                color: tokens.heroText,
                fontSize: 30,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 18),
          PulseRule(color: tokens.heroLine, accent: tokens.heroAccent),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: _balanceDetail(
                  tokens,
                  'Opening balance',
                  summary.openingBalance,
                  color: tokens.heroText,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: _balanceDetail(
                  tokens,
                  'Net cash flow',
                  summary.netCashFlow,
                  color: netCashFlowColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Container(height: 1, color: tokens.heroLine),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _summaryItem(
                  tokens,
                  'Income',
                  summary.totalIncome,
                  green: true,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _summaryItem(
                  tokens,
                  'Expenses',
                  summary.totalExpense,
                  green: false,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            '${summary.transactionCount} transactions this month',
            style: TextStyle(color: tokens.heroMuted, fontSize: 13),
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
        Text(label, style: TextStyle(color: tokens.heroMuted, fontSize: 12)),
        const SizedBox(height: 7),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            _formatRupiah(amount),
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
        Text(label, style: TextStyle(color: tokens.heroMuted, fontSize: 13)),
        const SizedBox(height: 8),
        Text(
          _formatRupiah(amount),
          style: TextStyle(
            color: green ? tokens.income : tokens.expense,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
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
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
        ),
        Text(subtitle, style: TextStyle(fontSize: 12, color: tokens.muted)),
      ],
    );
  }

  Widget _buildCashFlowCard(PulseThemeTokens tokens, InsightsSummary summary) {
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
              _legend(tokens, tokens.income, 'Income'),
              const SizedBox(width: 20),
              _legend(tokens, tokens.expense, 'Expenses'),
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
                              DateFormat('MMM', 'en_US').format(month),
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
                      getTooltipColor: (_) => tokens.heroSurface,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        final label = rodIndex == 0 ? 'Income' : 'Expenses';

                        return BarTooltipItem(
                          '$label\n${_formatRupiah(rod.toY.round())}',
                          TextStyle(
                            color: tokens.heroText,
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

  Widget _buildExpenseCard(PulseThemeTokens tokens, InsightsSummary summary) {
    final categories = summary.categorySpending;
    final categoryColors = tokens.categoryChartColors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: categories.isEmpty
          ? _emptyState(tokens, 'No expenses recorded this month.')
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
                              categoryColors[index % categoryColors.length];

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
                  final color = categoryColors[index % categoryColors.length];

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
                            item.category,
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

  Widget _buildCategoryList(PulseThemeTokens tokens, InsightsSummary summary) {
    final categories = summary.categorySpending.take(5).toList();
    final categoryColors = tokens.categoryChartColors;

    if (categories.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
        child: _emptyState(
          tokens,
          'Your spending categories will appear here.',
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        children: List.generate(categories.length, (index) {
          final item = categories[index];
          final percentage = item.percentage / 100;
          final color = categoryColors[index % categoryColors.length];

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
                        item.category,
                        style: TextStyle(
                          color: tokens.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      _formatRupiah(item.amount),
                      style: TextStyle(
                        color: tokens.ink,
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
                    backgroundColor: tokens.primarySurface,
                    valueColor: AlwaysStoppedAnimation<Color>(color),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${item.percentage.toStringAsFixed(1)}% of monthly expenses',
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
