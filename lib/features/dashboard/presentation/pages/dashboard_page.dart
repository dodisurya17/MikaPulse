import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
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

  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  String _formatRupiah(int amount) => _rupiahFormatter.format(amount);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final selectedMonth = ref.watch(dashboardSelectedMonthProvider);
    final profileMedia = ref.watch(profileMediaProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppTheme.background,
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
                TotalBalanceCard(
                  totalBalance: summary.totalBalance,
                  backgroundImagePath: profileMedia.balanceBackgroundPath,
                  contentAlignment: profileMedia.balanceAlignment,
                ),
                const SizedBox(height: 20),
                _buildFinancialSummary(summary),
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
          return const Center(
            child: Text(
              'Unable to load financial data.',
              style: TextStyle(color: AppTheme.muted),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFinancialSummary(DashboardSummary summary) {
    return Row(
      children: [
        Expanded(
          child: DashboardSummaryCard(
            title: 'Income',
            amount: _formatRupiah(summary.totalIncome),
            icon: Icons.arrow_downward_rounded,
            color: AppTheme.income,
            background: AppTheme.incomeSurface,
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
            color: AppTheme.expense,
            background: AppTheme.expenseSurface,
            changePercentage: summary.expenseChangePercentage,
            isExpense: true,
          ),
        ),
      ],
    );
  }
}
