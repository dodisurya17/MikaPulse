import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/dashboard_summary_provider.dart';
import 'dashboard_category_style.dart';
import 'dashboard_section_widgets.dart';

class DashboardRecentTransactions extends ConsumerWidget {
  const DashboardRecentTransactions({
    super.key,
    required this.summary,
    this.onSeeAll,
  });

  final DashboardSummary summary;
  final VoidCallback? onSeeAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final walletNames = ref.watch(walletNamesByIdProvider);
    final transactions = summary.recentTransactions;

    final tokens = context.pulseTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(strings.recentTransactions, style: tokens.sectionTitleStyle),
            TextButton(
              onPressed: onSeeAll,
              style: TextButton.styleFrom(
                foregroundColor: tokens.primaryText,
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
              child: Text(
                strings.seeAll,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (transactions.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                strings.noTransactionsInPeriod,
                style: TextStyle(fontSize: 13, color: tokens.muted),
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
                : strings.categoryLabel(transaction.title);

            final walletName = transaction.walletId == null
                ? strings.unassigned
                : walletNames[transaction.walletId] ?? strings.unknownWallet;

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == transactions.length - 1 ? 0 : 12,
              ),
              child: DashboardTransactionTile(
                title: title,
                category: strings.categoryLabel(transaction.category),
                walletName: walletName,
                amount: FinanceFormatter.signedRupiah(
                  transaction.amount,
                  isIncome: isIncome,
                ),
                icon: isIncome
                    ? Icons.arrow_downward_rounded
                    : DashboardCategoryStyle.icon(transaction.category),
                color: isIncome
                    ? tokens.income
                    : AppTheme.categoryIconColor(
                        transaction.category,
                        isDark: tokens.isDark,
                      ),
                background: isIncome
                    ? tokens.incomeSurface
                    : AppTheme.categoryIconSurface(
                        transaction.category,
                        isDark: tokens.isDark,
                      ),
                amountColor: isIncome ? tokens.income : tokens.expense,
              ),
            );
          }),
      ],
    );
  }
}
