import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_glass_surface.dart';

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
    final styleId = tokens.styleId;

    // STYLE 01 — CLEAN MINIMAL: Open frameless metric column (used inside
    // DashboardPage's hairline-divided metric strip; clean flat padding standalone).
    if (styleId == PulseInterfaceStyleId.cleanMinimal) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 14),
                const SizedBox(width: 6),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                    color: tokens.muted,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                amount,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w500,
                  letterSpacing: -0.4,
                  color: tokens.ink,
                ),
              ),
            ),
            const SizedBox(height: 8),
            _buildComparison(tokens),
          ],
        ),
      );
    }

    final innerContent = Padding(
      padding: EdgeInsets.all(tokens.cardPadding - 1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: tokens.iconWellDecoration(
                  fill: background,
                  accentColor: color,
                  radius: 10,
                ),
                child: Icon(
                  icon,
                  color: tokens.iconWellForeground(color),
                  size: 17,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  styleId == PulseInterfaceStyleId.flatDesign
                      ? title.toUpperCase()
                      : title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: styleId == PulseInterfaceStyleId.flatDesign
                        ? 11
                        : 12,
                    fontWeight: styleId == PulseInterfaceStyleId.flatDesign
                        ? FontWeight.w800
                        : FontWeight.w500,
                    letterSpacing: styleId == PulseInterfaceStyleId.flatDesign
                        ? 0.6
                        : 0,
                    color: styleId == PulseInterfaceStyleId.flatDesign
                        ? tokens.ink
                        : tokens.muted,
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
                fontSize: styleId == PulseInterfaceStyleId.flatDesign ? 17 : 16,
                fontWeight: styleId == PulseInterfaceStyleId.flatDesign
                    ? FontWeight.w800
                    : FontWeight.w600,
                color: tokens.ink,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _buildComparison(tokens),
        ],
      ),
    );

    final decoration = tokens.raisedDecoration(
      radius: 20,
      emphasize: tokens.style.usesBentoFraming && !isExpense,
      accentEdgeColor: styleId == PulseInterfaceStyleId.flatDesign
          ? color
          : null,
    );

    if (styleId == PulseInterfaceStyleId.glassmorphism) {
      return PulseGlassSurface(
        sigma: 12,
        borderRadius: BorderRadius.circular(tokens.dynamicCardRadius),
        child: Container(decoration: decoration, child: innerContent),
      );
    }

    return Container(decoration: decoration, child: innerContent);
  }

  Widget _buildComparison(PulseThemeTokens tokens) {
    final percentage = changePercentage;

    if (percentage == null || !percentage.isFinite) {
      return Row(
        children: [
          Icon(Icons.fiber_new_rounded, size: 13, color: tokens.info),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              'New vs prev period',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w500,
                color: tokens.muted,
              ),
            ),
          ),
        ],
      );
    }

    final isUnchanged = percentage.abs() < 0.05;
    final isIncrease = !isUnchanged && percentage > 0;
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

    final formattedPercentage = PulseFormatter.percentageChange(percentage);

    if (tokens.styleId == PulseInterfaceStyleId.flatDesign ||
        tokens.styleId == PulseInterfaceStyleId.neoBrutalism ||
        tokens.styleId == PulseInterfaceStyleId.retroTerminal ||
        tokens.styleId == PulseInterfaceStyleId.cyberpunkHud) {
      final isTerminal = tokens.styleId == PulseInterfaceStyleId.retroTerminal;
      final isBrutal = tokens.styleId == PulseInterfaceStyleId.neoBrutalism;
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: comparisonColor.withValues(alpha: tokens.isDark ? 0.2 : 0.12),
          borderRadius: BorderRadius.circular(isTerminal ? 2 : 4),
          border: isBrutal || isTerminal
              ? Border.all(
                  color: isBrutal ? tokens.brutalOutline : comparisonColor,
                  width: isBrutal ? 1.5 : 1.0,
                )
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(comparisonIcon, size: 12, color: comparisonColor),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                isTerminal ? '[$formattedPercentage]' : formattedPercentage,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: tokens.fontFamily,
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: comparisonColor,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Icon(comparisonIcon, size: 13, color: comparisonColor),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            '$formattedPercentage vs prev',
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
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;

    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: tokens.iconWellDecoration(
            fill: background,
            accentColor: color,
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
                  fontWeight: isFlat ? FontWeight.w700 : FontWeight.w500,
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
            fontWeight: isFlat ? FontWeight.w800 : FontWeight.w600,
            color: amountColor ?? tokens.ink,
          ),
        ),
      ],
    );
  }
}
