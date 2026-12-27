import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';

class DashboardSummaryCard extends ConsumerWidget {
  final String title;
  final String amount;
  final IconData icon;
  final Color color;
  final Color background;
  final double? changePercentage;
  final bool isExpense;

  const DashboardSummaryCard({
    super.key,
    required this.title,
    required this.amount,
    required this.icon,
    required this.color,
    required this.background,
    required this.changePercentage,
    required this.isExpense,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: AppTheme.raisedDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: AppTheme.raisedDecoration(
                  radius: 10,
                  color: background,
                  depth: 0.34,
                ),
                child: Icon(icon, color: color, size: 17),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTheme.ink,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildComparison(strings),
        ],
      ),
    );
  }

  Widget _buildComparison(AppStrings strings) {
    final percentage = changePercentage;

    if (percentage == null) {
      return Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            size: 12,
            color: AppTheme.muted,
          ),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              strings.newThisPeriod,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 9, color: AppTheme.muted),
            ),
          ),
        ],
      );
    }

    final isIncrease = percentage > 0;
    final isUnchanged = percentage == 0;
    final isFavorable = isUnchanged || (isExpense ? !isIncrease : isIncrease);

    final comparisonColor = isUnchanged
        ? AppTheme.muted
        : isFavorable
        ? AppTheme.income
        : AppTheme.expense;

    final comparisonIcon = isUnchanged
        ? Icons.remove_rounded
        : isIncrease
        ? Icons.trending_up_rounded
        : Icons.trending_down_rounded;

    final formattedPercentage =
        '${percentage > 0 ? '+' : ''}${percentage.toStringAsFixed(1)}%';

    return Row(
      children: [
        Icon(comparisonIcon, size: 13, color: comparisonColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            isUnchanged
                ? strings.noChangeVsLastMonth
                : strings.vsLastMonthChange(formattedPercentage),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w500,
              color: comparisonColor,
            ),
          ),
        ),
      ],
    );
  }
}

class DashboardTransactionTile extends StatelessWidget {
  final String title;
  final String category;
  final String amount;
  final IconData icon;
  final Color color;
  final Color background;
  final Color? amountColor;
  final String walletName;

  const DashboardTransactionTile({
    super.key,
    required this.title,
    required this.category,
    required this.amount,
    required this.icon,
    required this.color,
    required this.background,
    required this.walletName,
    this.amountColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: AppTheme.raisedDecoration(
            radius: 15,
            color: background,
            depth: 0.42,
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$category • $walletName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, color: AppTheme.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Text(
          amount,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: amountColor ?? AppTheme.ink,
          ),
        ),
      ],
    );
  }
}
