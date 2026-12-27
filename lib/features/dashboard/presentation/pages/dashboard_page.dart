import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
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

/// Composes dashboard sections; individual cards isolate their own state and
/// provider watches to minimize widget rebuilds.
class DashboardPage extends ConsumerWidget {
  const DashboardPage({super.key, this.onSeeAll, this.onOpenNotifications});

  final VoidCallback? onSeeAll;
  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(dashboardSummaryProvider);
    final selectedMonth = ref.watch(dashboardSelectedMonthProvider);
    final strings = ref.watch(appStringsProvider);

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
                _DashboardBalanceSection(totalBalance: summary.totalBalance),
                const SizedBox(height: 20),
                _buildFinancialSummary(summary, strings),
                const SizedBox(height: 26),
                DashboardSpendingOverview(summary: summary),
                const SizedBox(height: 26),
                DashboardCategorySummary(summary: summary),
                const SizedBox(height: 26),
                DashboardBudgetSection(selectedMonth: selectedMonth),
                const SizedBox(height: 26),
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
              style: const TextStyle(color: AppTheme.muted),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFinancialSummary(DashboardSummary summary, AppStrings strings) {
    return Row(
      children: [
        Expanded(
          child: DashboardSummaryCard(
            title: strings.income,
            amount: FinanceFormatter.rupiah(summary.totalIncome),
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
            title: strings.expenses,
            amount: FinanceFormatter.rupiah(summary.totalExpense),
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
