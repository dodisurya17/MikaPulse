import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../profile/data/profile_media_provider.dart';
import '../../data/dashboard_summary_provider.dart';
import '../widgets/dashboard_budget_section.dart';
import '../widgets/dashboard_category_summary.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_month_selector.dart';
import '../widgets/dashboard_recent_transactions.dart';
import '../widgets/dashboard_section_widgets.dart';
import '../widgets/dashboard_spending_overview.dart';
import '../widgets/total_balance_card.dart';

/// Composes style-aware dashboard sections across Clean Minimal, Neumorphism,
/// Flat Design, and Bento Cards while isolating card state to minimize rebuilds.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({
    super.key,
    this.onSeeAll,
    this.onOpenNotifications,
    this.onOpenWallets,
  });

  final VoidCallback? onSeeAll;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenWallets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final selectedMonth = ref.watch(dashboardSelectedMonthProvider);
    final strings = ref.watch(appStringsProvider);
    final tokens = context.pulseTheme;
    final isBento = tokens.styleId == PulseInterfaceStyleId.bentoCards;
    final sectionGap = tokens.style.sectionSpacing;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: PulseStyleBackdrop(
        child: summaryAsync.when(
          data: (summary) => SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 108),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DashboardHeader(onOpenNotifications: onOpenNotifications),
                  SizedBox(height: isBento ? 14 : 20),
                  DashboardMonthSelector(selectedMonth: selectedMonth),
                  SizedBox(height: isBento ? 14 : 20),
                  if (isBento)
                    _buildBentoTopSection(tokens, summary, strings)
                  else ...[
                    _DashboardBalanceSection(
                      totalBalance: summary.totalBalance,
                    ),
                    SizedBox(height: isBento ? 14 : 20),
                    _buildFinancialSummary(tokens, summary, strings),
                  ],
                  SizedBox(height: sectionGap),
                  DashboardSpendingOverview(summary: summary),
                  SizedBox(height: sectionGap),
                  DashboardCategorySummary(summary: summary),
                  SizedBox(height: sectionGap),
                  DashboardBudgetSection(selectedMonth: selectedMonth),
                  SizedBox(height: sectionGap),
                  DashboardRecentTransactions(
                    summary: summary,
                    onSeeAll: onSeeAll,
                  ),
                ],
              ),
            ),
          ),
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Dashboard error: $error');
            return Center(
              child: Text(
                strings.unableToLoadFinancialData,
                style: TextStyle(color: tokens.muted),
              ),
            );
          },
        ),
      ),
    );
  }

  /// Asymmetric modular Bento grid: featured balance + compact KPIs + quick tiles.
  Widget _buildBentoTopSection(
    PulseThemeTokens tokens,
    DashboardSummary summary,
    AppStrings strings,
  ) {
    return Column(
      children: [
        _DashboardBalanceSection(totalBalance: summary.totalBalance),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 6,
              child: DashboardSummaryCard(
                title: strings.income,
                amount: FinanceFormatter.rupiah(summary.totalIncome),
                icon: Icons.arrow_downward_rounded,
                color: tokens.income,
                background: tokens.incomeSurface,
                changePercentage: summary.incomeChangePercentage,
                isExpense: false,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 5,
              child: Column(
                children: [
                  DashboardSummaryCard(
                    title: strings.expenses,
                    amount: FinanceFormatter.rupiah(summary.totalExpense),
                    icon: Icons.arrow_upward_rounded,
                    color: tokens.expense,
                    background: tokens.expenseSurface,
                    changePercentage: summary.expenseChangePercentage,
                    isExpense: true,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _BentoQuickTileButton(
                          icon: Icons.account_balance_wallet_outlined,
                          label: strings.myWallets,
                          onTap: onOpenWallets,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _BentoQuickTileButton(
                          icon: Icons.receipt_long_rounded,
                          label: strings.navActivity,
                          onTap: onSeeAll,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFinancialSummary(
    PulseThemeTokens tokens,
    DashboardSummary summary,
    AppStrings strings,
  ) {
    if (tokens.styleId == PulseInterfaceStyleId.cleanMinimal) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(color: tokens.line, width: 0.75),
            bottom: BorderSide(color: tokens.line, width: 0.75),
          ),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: DashboardSummaryCard(
                  title: strings.income,
                  amount: FinanceFormatter.rupiah(summary.totalIncome),
                  icon: Icons.arrow_downward_rounded,
                  color: tokens.income,
                  background: tokens.incomeSurface,
                  changePercentage: summary.incomeChangePercentage,
                  isExpense: false,
                ),
              ),
              VerticalDivider(
                width: 24,
                thickness: 0.75,
                color: tokens.line.withValues(alpha: 0.8),
              ),
              Expanded(
                child: DashboardSummaryCard(
                  title: strings.expenses,
                  amount: FinanceFormatter.rupiah(summary.totalExpense),
                  icon: Icons.arrow_upward_rounded,
                  color: tokens.expense,
                  background: tokens.expenseSurface,
                  changePercentage: summary.expenseChangePercentage,
                  isExpense: true,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: DashboardSummaryCard(
            title: strings.income,
            amount: FinanceFormatter.rupiah(summary.totalIncome),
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
            title: strings.expenses,
            amount: FinanceFormatter.rupiah(summary.totalExpense),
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
    final radius = BorderRadius.circular(16);
    return Container(
      decoration: tokens.raisedDecoration(
        radius: 16,
        color: tokens.primarySurface,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 17, color: tokens.primaryText),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: tokens.primaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Isolates profile media updates so changing the avatar or balance card
/// background only rebuilds TotalBalanceCard, never the whole dashboard.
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
