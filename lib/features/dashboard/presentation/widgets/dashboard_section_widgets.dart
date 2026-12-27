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
    final tokens = context.pulseTheme;
    final isMinimal = tokens.styleId == PulseInterfaceStyleId.cleanMinimal;
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;

    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 30,
              height: 30,
              decoration: tokens.iconWellDecoration(
                tintColor: color,
                softBackground: background,
                radius: 10,
              ),
              child: Icon(
                icon,
                color: tokens.iconWellForeground(color),
                size: 16,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                isFlat ? title.toUpperCase() : title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: isFlat ? 11 : 12,
                  fontWeight: isFlat ? FontWeight.w700 : FontWeight.w500,
                  color: tokens.muted,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            amount,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
        ),
        const SizedBox(height: 9),
        _buildComparison(strings, tokens),
      ],
    );

    if (isMinimal) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: content,
      );
    }

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: tokens.raisedDecoration(
        radius: 20,
        accentEdgeColor: isFlat ? color : null,
      ),
      child: content,
    );
  }

  Widget _buildComparison(AppStrings strings, PulseThemeTokens tokens) {
    final percentage = changePercentage;

    if (percentage == null) {
      return Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 12, color: tokens.muted),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              strings.newThisPeriod,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 9.5, color: tokens.muted),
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
            isUnchanged
                ? strings.noChangeVsLastMonth
                : strings.vsLastMonthChange(formattedPercentage),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 9.5,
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
          width: 44,
          height: 44,
          decoration: tokens.iconWellDecoration(
            tintColor: color,
            softBackground: background,
            radius: 14,
          ),
          child: Icon(icon, color: tokens.iconWellForeground(color), size: 20),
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
              const SizedBox(height: 3),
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
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: amountColor ?? tokens.ink,
          ),
        ),
      ],
    );
  }
}
