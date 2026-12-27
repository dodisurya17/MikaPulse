import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';

class DashboardSummaryCard extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: tokens.raisedDecoration(radius: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: tokens.raisedDecoration(
                  radius: 10,
                  color: background,
                  depth: 0.34,
                ),
                child: Icon(icon, color: color, size: 17),
              ),
              const SizedBox(width: 8),
              Text(title, style: TextStyle(fontSize: 12, color: tokens.muted)),
            ],
          ),
          const SizedBox(height: 15),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              amount,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: tokens.ink,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildComparison(tokens),
        ],
      ),
    );
  }

  Widget _buildComparison(PulseThemeTokens tokens) {
    final percentage = changePercentage;

    if (percentage == null) {
      return Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 12, color: tokens.muted),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'No previous data',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 9, color: tokens.muted),
            ),
          ),
        ],
      );
    }

    final isIncrease = percentage > 0;
    final isUnchanged = percentage == 0;
    final isFavorable = isUnchanged || (isExpense ? !isIncrease : isIncrease);

    final comparisonColor = isUnchanged
        ? tokens.muted
        : isFavorable
        ? tokens.income
        : tokens.expense;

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
            '$formattedPercentage vs previous period',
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
    final tokens = context.pulseTheme;

    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: tokens.raisedDecoration(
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
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: tokens.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$category • $walletName',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: tokens.muted),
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
            color: amountColor ?? tokens.ink,
          ),
        ),
      ],
    );
  }
}
