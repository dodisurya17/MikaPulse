import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/refresh/pulse_refresh_coordinator.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_refresh_indicator.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../profile/data/profile_media_provider.dart';
import '../../data/dashboard_summary_provider.dart';
import '../../../demon_court/presentation/widgets/demon_court_home_summary_card.dart';
import '../../../loans/presentation/widgets/outstanding_loans_card.dart';
import '../../../my_bike/presentation/widgets/my_bike_home_summary_card.dart';
import '../../../savings/presentation/widgets/savings_goals_summary_card.dart';
import '../../../mika_corner/presentation/widgets/mika_corner_card.dart';
import '../widgets/dashboard_budget_section.dart';
import '../widgets/dashboard_category_summary.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_month_selector.dart';
import '../widgets/dashboard_recent_transactions.dart';
import '../widgets/dashboard_section_widgets.dart';
import '../widgets/dashboard_spending_overview.dart';
import '../widgets/total_balance_card.dart';

/// Composes dashboard sections with style-specific visual hierarchy and layout
/// while sharing identical financial data and business logic across all six
/// Interface Styles.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key, this.onSeeAll, this.onOpenNotifications});

  final VoidCallback? onSeeAll;
  final VoidCallback? onOpenNotifications;

  String _formatRupiah(int amount) => PulseFormatter.rupiah(amount);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final selectedMonth = ref.watch(dashboardSelectedMonthProvider);
    final gap = tokens.sectionSpacing;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: PulseStyleBackdrop(
        child: summaryAsync.when(
          data: (summary) {
            final topInset = MediaQuery.paddingOf(context).top;
            return PulseRefreshIndicator(
              edgeOffset: topInset,
              onRefresh: () => ref
                  .read(pulseRefreshCoordinatorProvider)
                  .refresh(PulseRefreshScope.home),
              child: SingleChildScrollView(
                key: const PageStorageKey<String>('dashboard-scroll'),
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.fromLTRB(
                  tokens.styleId == PulseInterfaceStyleId.bentoCards ? 14 : 20,
                  topInset + 18,
                  tokens.styleId == PulseInterfaceStyleId.bentoCards ? 14 : 20,
                  112,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DashboardHeader(onOpenNotifications: onOpenNotifications),
                    SizedBox(height: gap * 0.72),
                    DashboardMonthSelector(selectedMonth: selectedMonth),
                    SizedBox(height: gap * 0.72),
                    RepaintBoundary(
                      child: _DashboardBalanceSection(
                        totalBalance: summary.totalBalance,
                      ),
                    ),
                    SizedBox(height: gap * 0.78),
                    _buildFinancialSummary(summary, tokens),
                    if (tokens.style.usesOpenMinimalSections) ...[
                      const SizedBox(height: 18),
                      Divider(height: 1, color: tokens.line),
                      const SizedBox(height: 22),
                    ] else
                      SizedBox(height: gap),
                    RepaintBoundary(
                      child: Consumer(
                        builder: (context, ref, _) => MikaCornerCard(
                          refreshTick: ref.watch(mikaCornerRefreshTickProvider),
                        ),
                      ),
                    ),
                    SizedBox(height: gap),
                    const RepaintBoundary(child: OutstandingLoansCard()),
                    SizedBox(height: gap * 0.72),
                    const RepaintBoundary(child: SavingsGoalsSummaryCard()),
                    SizedBox(height: gap * 0.72),
                    const RepaintBoundary(child: MyBikeHomeSummaryCard()),
                    SizedBox(height: gap * 0.72),
                    const RepaintBoundary(child: DemonCourtHomeSummaryCard()),
                    SizedBox(height: gap),
                    RepaintBoundary(
                      child: DashboardSpendingOverview(
                        summary: summary,
                        formatRupiah: _formatRupiah,
                      ),
                    ),
                    SizedBox(height: gap),
                    RepaintBoundary(
                      child: DashboardCategorySummary(
                        summary: summary,
                        formatRupiah: _formatRupiah,
                      ),
                    ),
                    SizedBox(height: gap),
                    DashboardBudgetSection(
                      selectedMonth: selectedMonth,
                      formatRupiah: _formatRupiah,
                    ),
                    SizedBox(height: gap),
                    DashboardRecentTransactions(
                      summary: summary,
                      formatRupiah: _formatRupiah,
                      onSeeAll: onSeeAll,
                    ),
                  ],
                ),
              ),
            );
          },
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Dashboard error: $error');
            return Center(
              child: Text(
                'Unable to load financial data.',
                style: TextStyle(color: tokens.muted),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildFinancialSummary(
    DashboardSummary summary,
    PulseThemeTokens tokens,
  ) {
    // STYLE 06 — BENTO CARDS: Asymmetrical 6:5 modular KPI + Quick Action grid.
    if (tokens.styleId == PulseInterfaceStyleId.bentoCards) {
      final netFlow = summary.totalIncome - summary.totalExpense;
      final netPositive = netFlow >= 0;

      return SizedBox(
        height: 192,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              flex: 6,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: tokens.raisedDecoration(
                  radius: 26,
                  emphasize: true,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: tokens.iconWellDecoration(
                            fill: tokens.incomeSurface,
                            accentColor: tokens.income,
                          ),
                          child: Icon(
                            Icons.arrow_downward_rounded,
                            color: tokens.income,
                            size: 18,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.incomeSurface,
                            borderRadius: BorderRadius.circular(99),
                          ),
                          child: Text(
                            'INFLOW',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.6,
                              color: tokens.income,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Income',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: tokens.muted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            _formatRupiah(summary.totalIncome),
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: tokens.ink,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.surface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            netPositive
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            size: 14,
                            color: netPositive ? tokens.income : tokens.expense,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Net ${_formatRupiah(netFlow)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: netPositive
                                    ? tokens.income
                                    : tokens.expense,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: Column(
                children: [
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: tokens.raisedDecoration(radius: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: tokens.iconWellDecoration(
                                  fill: tokens.expenseSurface,
                                  accentColor: tokens.expense,
                                ),
                                child: Icon(
                                  Icons.arrow_upward_rounded,
                                  color: tokens.expense,
                                  size: 15,
                                ),
                              ),
                              const SizedBox(width: 7),
                              Expanded(
                                child: Text(
                                  'Expenses',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: tokens.muted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            alignment: Alignment.centerLeft,
                            child: Text(
                              _formatRupiah(summary.totalExpense),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: tokens.expense,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            PulseFormatter.percentageChange(
                              summary.expenseChangePercentage,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                              color:
                                  summary.expenseChangePercentage == null ||
                                      summary.expenseChangePercentage!.abs() <
                                          0.05
                                  ? tokens.muted
                                  : summary.expenseChangePercentage! > 0
                                  ? tokens.expense
                                  : tokens.income,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: tokens.raisedDecoration(radius: 22),
                    child: Row(
                      children: [
                        Expanded(
                          child: _BentoQuickTileButton(
                            icon: Icons.receipt_long_rounded,
                            label: 'Activity',
                            onTap: onSeeAll,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: _BentoQuickTileButton(
                            icon: Icons.notifications_none_rounded,
                            label: 'Alerts',
                            onTap: onOpenNotifications,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      );
    }

    // STYLE 01 — CLEAN MINIMAL: Open editorial two-column metric strip without
    // heavy double card boxes.
    if (tokens.styleId == PulseInterfaceStyleId.cleanMinimal) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: tokens.line.withValues(alpha: 0.75)),
            bottom: BorderSide(color: tokens.line.withValues(alpha: 0.75)),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: DashboardSummaryCard(
                title: 'Income',
                amount: _formatRupiah(summary.totalIncome),
                icon: Icons.arrow_downward_rounded,
                color: tokens.income,
                background: tokens.incomeSurface,
                changePercentage: summary.incomeChangePercentage,
                isExpense: false,
              ),
            ),
            Container(
              width: 0.75,
              height: 64,
              margin: const EdgeInsets.symmetric(horizontal: 12),
              color: tokens.line.withValues(alpha: 0.8),
            ),
            Expanded(
              child: DashboardSummaryCard(
                title: 'Expenses',
                amount: _formatRupiah(summary.totalExpense),
                icon: Icons.arrow_upward_rounded,
                color: tokens.expense,
                background: tokens.expenseSurface,
                changePercentage: summary.expenseChangePercentage,
                isExpense: true,
              ),
            ),
          ],
        ),
      );
    }

    // Non-minimal, non-bento styles use two distinct side-by-side KPI cards.
    return Row(
      children: [
        Expanded(
          child: DashboardSummaryCard(
            title: 'Income',
            amount: _formatRupiah(summary.totalIncome),
            icon: Icons.arrow_downward_rounded,
            color: tokens.income,
            background: tokens.incomeSurface,
            changePercentage: summary.incomeChangePercentage,
            isExpense: false,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: DashboardSummaryCard(
            title: 'Expenses',
            amount: _formatRupiah(summary.totalExpense),
            icon: Icons.arrow_upward_rounded,
            color: tokens.expense,
            background: tokens.expenseSurface,
            changePercentage: summary.expenseChangePercentage,
            isExpense: true,
          ),
        ),
      ],
    );
  }
}

class _BentoQuickTileButton extends StatelessWidget {
  const _BentoQuickTileButton({
    required this.icon,
    required this.label,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Material(
      color: tokens.primarySurface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: tokens.primaryText),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  color: tokens.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Isolates profile media updates so avatar or alignment changes rebuild only
/// TotalBalanceCard rather than the entire dashboard and Mika's Corner.
class _DashboardBalanceSection extends ConsumerWidget {
  const _DashboardBalanceSection({required this.totalBalance});

  final int totalBalance;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final backgroundPath = ref.watch(
      profileMediaProvider.select((media) => media.balanceBackgroundPath),
    );
    final alignment = ref.watch(
      profileMediaProvider.select((media) => media.balanceAlignment),
    );

    return TotalBalanceCard(
      totalBalance: totalBalance,
      backgroundImagePath: backgroundPath,
      contentAlignment: alignment,
    );
  }
}
