import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../profile/data/profile_media_provider.dart';
import '../../data/dashboard_summary_provider.dart';
import '../../../mika_corner/presentation/widgets/mika_corner_card.dart';
import '../widgets/dashboard_budget_section.dart';
import '../widgets/dashboard_category_summary.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/dashboard_month_selector.dart';
import '../widgets/dashboard_recent_transactions.dart';
import '../widgets/dashboard_section_widgets.dart';
import '../widgets/dashboard_spending_overview.dart';
import '../widgets/total_balance_card.dart';

/// Composes dashboard sections; individual cards own their local UI state.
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

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: summaryAsync.when(
        data: (summary) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 104),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DashboardHeader(onOpenNotifications: onOpenNotifications),
                const SizedBox(height: 20),
                DashboardMonthSelector(selectedMonth: selectedMonth),
                const SizedBox(height: 20),
                _DashboardBalanceSection(totalBalance: summary.totalBalance),
                const SizedBox(height: 20),
                _buildFinancialSummary(summary, tokens),
                const SizedBox(height: 22),
                const MikaCornerCard(),
                const SizedBox(height: 28),
                DashboardSpendingOverview(
                  summary: summary,
                  formatRupiah: _formatRupiah,
                ),
                const SizedBox(height: 28),
                DashboardCategorySummary(
                  summary: summary,
                  formatRupiah: _formatRupiah,
                ),
                const SizedBox(height: 28),
                DashboardBudgetSection(
                  selectedMonth: selectedMonth,
                  formatRupiah: _formatRupiah,
                ),
                const SizedBox(height: 28),
                DashboardRecentTransactions(
                  summary: summary,
                  formatRupiah: _formatRupiah,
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
              'Unable to load financial data.',
              style: TextStyle(color: tokens.muted),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFinancialSummary(
    DashboardSummary summary,
    PulseThemeTokens tokens,
  ) {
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
