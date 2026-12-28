import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../data/savings_provider.dart';
import '../../domain/savings_models.dart';
import '../pages/savings_page.dart';

/// Compact summary card showing total savings balance, active goals count,
/// overall progress, and a direct shortcut to [SavingsPage].
///
/// Used on Home Dashboard (`compact: false`) and Activity (`compact: true`)
/// without adding any bottom-navigation destination.
class SavingsGoalsSummaryCard extends ConsumerWidget {
  const SavingsGoalsSummaryCard({super.key, this.compact = false});

  final bool compact;

  void _openSavings(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const SavingsPage()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final overviewAsync = ref.watch(savingsOverviewProvider);
    final overview = overviewAsync.maybeWhen(
      data: (data) => data,
      orElse: () => SavingsOverviewSummary.empty,
    );

    final radius = BorderRadius.circular(tokens.dynamicCardRadius);
    final accentColor = tokens.income;
    final accentSurface = tokens.incomeSurface;

    final statusSubtitle = overview.activeCount == 0
        ? (overview.completedCount > 0
              ? '${overview.completedCount} completed'
              : 'No active goals')
        : '${overview.activeCount} active ${overview.activeCount == 1 ? 'goal' : 'goals'}';

    final progressLabel = SavingsCalculator.formatPercentage(
      overview.overallProgressPercentage,
    );

    final body = Material(
      type: MaterialType.transparency,
      borderRadius: radius,
      child: InkWell(
        key: ValueKey(
          compact ? 'activity-savings-entry-card' : 'home-savings-goals-card',
        ),
        onTap: () => _openSavings(context),
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 12 : 16,
            vertical: compact ? 11 : 14,
          ),
          child: compact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: tokens.iconWellDecoration(
                            fill: accentSurface,
                            accentColor: accentColor,
                            radius: 9,
                          ),
                          child: Icon(
                            Icons.savings_outlined,
                            color: tokens.iconWellForeground(accentColor),
                            size: 16,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Savings',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: tokens.ink,
                            ),
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 17,
                          color: tokens.muted,
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Text(
                        PulseFormatter.rupiah(overview.totalSavings),
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: tokens.ink,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 10.5, color: tokens.muted),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: tokens.iconWellDecoration(
                            fill: accentSurface,
                            accentColor: accentColor,
                            radius: 12,
                          ),
                          child: Icon(
                            Icons.savings_outlined,
                            color: tokens.iconWellForeground(accentColor),
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Savings Goals',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: tokens.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                overview.nonArchivedCount > 0
                                    ? '$statusSubtitle · $progressLabel'
                                    : statusSubtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: tokens.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              PulseFormatter.rupiah(overview.totalSavings),
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: tokens.ink,
                              ),
                            ),
                            Text(
                              'View all',
                              style: TextStyle(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: tokens.primaryText,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 19,
                          color: tokens.muted,
                        ),
                      ],
                    ),
                    if (overview.nonArchivedCount > 0) ...[
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: overview.clampedOverallProgress,
                          minHeight: 5,
                          backgroundColor: tokens.surfaceInset,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            accentColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
        ),
      ),
    );

    final decoration = tokens.raisedDecoration(
      radius: AppTheme.radiusCard,
      accentEdgeColor: tokens.styleId == PulseInterfaceStyleId.flatDesign
          ? accentColor
          : null,
    );

    return Container(decoration: decoration, child: body);
  }
}
