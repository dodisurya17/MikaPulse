import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../domain/my_bike_models.dart';

/// Weekly and monthly recap panel that clearly distinguishes authoritative
/// odometer distances from supplementary GPS-tracked distances and never
/// fabricates proportional calendar-month totals.
class MyBikeRecapSection extends StatefulWidget {
  const MyBikeRecapSection({
    super.key,
    required this.weeklyRecap,
    required this.monthlyRecap,
    required this.onRecordMonthEndCheckpoint,
  });

  final BikeWeeklyRecap weeklyRecap;
  final BikeMonthlyRecap monthlyRecap;
  final VoidCallback onRecordMonthEndCheckpoint;

  @override
  State<MyBikeRecapSection> createState() => _MyBikeRecapSectionState();
}

class _MyBikeRecapSectionState extends State<MyBikeRecapSection> {
  bool _showMonthly = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Distance & GPS Reconciliation',
                  style: TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: tokens.ink,
                  ),
                ),
              ),
              SegmentedButton<bool>(
                showSelectedIcon: false,
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                segments: const [
                  ButtonSegment<bool>(value: false, label: Text('Weekly')),
                  ButtonSegment<bool>(value: true, label: Text('Monthly')),
                ],
                selected: {_showMonthly},
                onSelectionChanged: (selection) {
                  setState(() => _showMonthly = selection.first);
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (!_showMonthly)
            _buildWeeklyBody(context, widget.weeklyRecap)
          else
            _buildMonthlyBody(context, widget.monthlyRecap),
        ],
      ),
    );
  }

  Widget _buildWeeklyBody(BuildContext context, BikeWeeklyRecap recap) {
    final tokens = context.pulseTheme;
    final dateFmt = DateFormat('d MMM yyyy');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: recap.isExtendedInterval
                ? tokens.warningSurface
                : tokens.primarySurface,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            recap.intervalLabel,
            key: const ValueKey('my-bike-weekly-interval-label'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: recap.isExtendedInterval
                  ? tokens.warning
                  : tokens.primaryText,
            ),
          ),
        ),
        if (recap.startDate != null && recap.endDate != null) ...[
          const SizedBox(height: 6),
          Text(
            'Checkpoints: ${dateFmt.format(recap.startDate!)} → ${dateFmt.format(recap.endDate!)}',
            style: TextStyle(fontSize: 11.5, color: tokens.muted),
          ),
        ],
        const SizedBox(height: 12),
        if (!recap.hasCompletedInterval) ...[
          Text(
            'Record your next manual odometer checkpoint to reconcile confirmed '
            'odometer distance against optional GPS rides.',
            style: TextStyle(fontSize: 12, color: tokens.muted),
          ),
          const SizedBox(height: 10),
          _RecapMetricRow(
            label: 'GPS tracked since baseline (estimate)',
            value: BikeMetricsFormatter.formatKm(
              recap.gpsDistanceSinceLatestCheckpointKm,
            ),
            color: tokens.info,
          ),
          _RecapMetricRow(
            label: 'Recorded GPS rides',
            value:
                '${recap.gpsRideCount} · ${BikeMetricsFormatter.formatDuration(recap.totalGpsDuration)}',
          ),
        ] else ...[
          _RecapMetricRow(
            label: 'Confirmed distance (authoritative)',
            value: BikeMetricsFormatter.formatKm(recap.confirmedDistanceKm),
            emphasize: true,
            color: tokens.income,
          ),
          _RecapMetricRow(
            label: 'GPS tracked distance',
            value: BikeMetricsFormatter.formatKm(recap.gpsTrackedDistanceKm),
            color: tokens.info,
          ),
          _RecapMetricRow(
            label: 'Untracked distance',
            value: BikeMetricsFormatter.formatKm(recap.untrackedDistanceKm),
            color: tokens.muted,
          ),
          if (recap.gpsExcessDistanceKm > 0)
            _RecapMetricRow(
              label: 'GPS above odometer (unmodified)',
              value:
                  '+${BikeMetricsFormatter.formatKm(recap.gpsExcessDistanceKm)}',
              color: tokens.warning,
            ),
          const SizedBox(height: 6),
          Divider(color: tokens.line, height: 1),
          const SizedBox(height: 6),
          _RecapMetricRow(
            label: 'Recorded GPS rides',
            value: '${recap.gpsRideCount}',
          ),
          _RecapMetricRow(
            label: 'Total GPS-tracked duration',
            value: BikeMetricsFormatter.formatDuration(recap.totalGpsDuration),
          ),
        ],
      ],
    );
  }

  Widget _buildMonthlyBody(BuildContext context, BikeMonthlyRecap recap) {
    final tokens = context.pulseTheme;
    final dateFmt = DateFormat('d MMM yyyy');
    final monthLabel = DateFormat(
      'MMMM yyyy',
    ).format(DateTime(recap.year, recap.month, 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          monthLabel,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: tokens.ink,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: recap.alignsWithCalendarMonth
                ? tokens.incomeSurface
                : tokens.warningSurface,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            recap.summaryLabel,
            key: const ValueKey('my-bike-monthly-summary-label'),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: recap.alignsWithCalendarMonth
                  ? tokens.income
                  : tokens.warning,
            ),
          ),
        ),
        if (recap.coveredIntervalStart != null &&
            recap.coveredIntervalEnd != null) ...[
          const SizedBox(height: 6),
          Text(
            'Checkpoint interval: ${dateFmt.format(recap.coveredIntervalStart!)} '
            '→ ${dateFmt.format(recap.coveredIntervalEnd!)}',
            style: TextStyle(fontSize: 11.5, color: tokens.muted),
          ),
        ],
        const SizedBox(height: 12),
        _RecapMetricRow(
          label: 'Odometer-confirmed (intervals)',
          value: recap.odometerConfirmedIntervalDistanceKm == null
              ? 'Not yet confirmed'
              : BikeMetricsFormatter.formatKm(
                  recap.odometerConfirmedIntervalDistanceKm!,
                ),
          emphasize: true,
          color: tokens.income,
        ),
        _RecapMetricRow(
          label: 'GPS recorded (calendar month)',
          value: BikeMetricsFormatter.formatKm(recap.gpsRecordedDistanceKm),
          color: tokens.info,
        ),
        _RecapMetricRow(
          label: 'Untracked distance (intervals)',
          value: recap.untrackedDistanceKm == null
              ? 'Unavailable'
              : BikeMetricsFormatter.formatKm(recap.untrackedDistanceKm!),
          color: tokens.muted,
        ),
        const SizedBox(height: 6),
        Divider(color: tokens.line, height: 1),
        const SizedBox(height: 6),
        _RecapMetricRow(
          label: 'GPS rides & duration',
          value:
              '${recap.gpsRideCount} rides · ${BikeMetricsFormatter.formatDuration(recap.totalGpsDuration)}',
        ),
        _RecapMetricRow(
          label: 'Last confirmed odometer',
          value: BikeMetricsFormatter.formatKm(recap.lastConfirmedOdometerKm),
        ),
        if (!recap.alignsWithCalendarMonth) ...[
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: widget.onRecordMonthEndCheckpoint,
              icon: const Icon(Icons.event_available_outlined, size: 17),
              label: const Text('Record Month-End Checkpoint'),
            ),
          ),
        ],
      ],
    );
  }
}

class _RecapMetricRow extends StatelessWidget {
  const _RecapMetricRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.color,
  });

  final String label;
  final String value;
  final bool emphasize;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3.5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 12, color: tokens.muted),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: emphasize ? 14 : 12.5,
              fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
              color: color ?? tokens.ink,
            ),
          ),
        ],
      ),
    );
  }
}
