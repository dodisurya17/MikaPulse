import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/dashboard_summary_provider.dart';
import '../../../wallets/data/wallet_provider.dart';
import 'dashboard_category_style.dart';
import 'dashboard_section_widgets.dart';

class DashboardRecentTransactions extends StatelessWidget {
  const DashboardRecentTransactions({
    super.key,
    required this.summary,
    required this.formatRupiah,
    this.onSeeAll,
  });

  final DashboardSummary summary;
  final String Function(int) formatRupiah;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, child) {
        final walletsAsync = ref.watch(walletsProvider);

        return walletsAsync.when(
          data: (wallets) {
            final walletNames = {
              for (final wallet in wallets) wallet.id: wallet.name,
            };

            return _buildRecentTransactionsContent(
              summary,
              walletNames,
              onSeeAll: onSeeAll,
            );
          },
          loading: () => _buildRecentTransactionsContent(
            summary,
            const {},
            onSeeAll: onSeeAll,
          ),
          error: (error, stackTrace) {
            debugPrint('Dashboard wallet loading error: $error');

            return _buildRecentTransactionsContent(
              summary,
              const {},
              onSeeAll: onSeeAll,
            );
          },
        );
      },
    );
  }

  Widget _buildRecentTransactionsContent(
    DashboardSummary summary,
    Map<int, String> walletNames, {
    VoidCallback? onSeeAll,
  }) {
    final transactions = summary.recentTransactions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w500,
                color: AppTheme.ink,
              ),
            ),
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                foregroundColor: AppTheme.primary,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              child: const Text(
                'See all',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        if (transactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No transactions in this period.',
                style: TextStyle(fontSize: 13, color: AppTheme.muted),
              ),
            ),
          )
        else
          ...List.generate(transactions.length, (index) {
            final transaction = transactions[index];

            final isIncome = transaction.type == 'income';

            final note = transaction.note?.trim();

            final title = note != null && note.isNotEmpty
                ? note
                : transaction.title;

            final walletName = transaction.walletId == null
                ? 'Unassigned'
                : walletNames[transaction.walletId] ?? 'Unknown wallet';

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == transactions.length - 1 ? 0 : 12,
              ),
              child: DashboardTransactionTile(
                title: title,
                category: transaction.category,
                walletName: walletName,
                amount:
                    '${isIncome ? '+' : '-'} ${formatRupiah(transaction.amount)}',
                icon: isIncome
                    ? Icons.arrow_downward_rounded
                    : DashboardCategoryStyle.icon(transaction.category),
                color: isIncome
                    ? AppTheme.income
                    : DashboardCategoryStyle.color(transaction.category),
                background: isIncome
                    ? AppTheme.incomeSurface
                    : DashboardCategoryStyle.background(transaction.category),
                amountColor: isIncome ? AppTheme.income : AppTheme.expense,
              ),
            );
          }),
      ],
    );
  }
}
