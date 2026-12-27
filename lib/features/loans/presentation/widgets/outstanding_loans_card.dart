import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_glass_surface.dart';
import '../../data/loan_provider.dart';
import '../../domain/loan_models.dart';
import '../pages/loans_page.dart';

/// Compact summary card showing total outstanding outgoing loans and a direct
/// shortcut to the Loans management screen. Used on Home Dashboard and Activity.
class OutstandingLoansCard extends ConsumerWidget {
  const OutstandingLoansCard({super.key, this.compact = false});

  final bool compact;

  void _openLoans(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const LoansPage()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final overviewAsync = ref.watch(loansOverviewProvider);
    final overview = overviewAsync.maybeWhen(
      data: (data) => data,
      orElse: () => LoansOverviewSummary.empty,
    );

    final radius = BorderRadius.circular(tokens.dynamicCardRadius);
    final hasOverdue = overview.overdueCount > 0;
    final accentColor = hasOverdue ? tokens.warning : tokens.info;
    final accentSurface = hasOverdue
        ? tokens.warningSurface
        : tokens.infoSurface;

    final statusSubtitle = overview.activeCount == 0
        ? 'No active loans'
        : hasOverdue
        ? '${overview.activeCount} active · ${overview.overdueCount} overdue'
        : '${overview.activeCount} active ${overview.activeCount == 1 ? 'loan' : 'loans'}';

    final body = Material(
      type: MaterialType.transparency,
      borderRadius: radius,
      child: InkWell(
        key: ValueKey(
          compact ? 'activity-loans-entry-card' : 'home-outstanding-loans-card',
        ),
        onTap: () => _openLoans(context),
        borderRadius: radius,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 14 : 16,
            vertical: compact ? 12 : 14,
          ),
          child: Row(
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
                  Icons.handshake_outlined,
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
                      compact ? 'Loans' : 'Outstanding Loans',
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
                      statusSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: hasOverdue
                            ? FontWeight.w600
                            : FontWeight.w400,
                        color: hasOverdue ? tokens.warning : tokens.muted,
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
                    PulseFormatter.rupiah(overview.totalOutstanding),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: tokens.ink,
                    ),
                  ),
                  if (!compact)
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
              Icon(Icons.chevron_right_rounded, size: 19, color: tokens.muted),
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

    if (tokens.styleId == PulseInterfaceStyleId.glassmorphism) {
      return PulseGlassSurface(
        sigma: 12,
        borderRadius: radius,
        child: Container(decoration: decoration, child: body),
      );
    }

    return Container(decoration: decoration, child: body);
  }
}
