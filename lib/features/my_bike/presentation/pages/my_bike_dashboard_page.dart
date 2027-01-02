import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/pulse_navigator.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/refresh/pulse_refresh_coordinator.dart';
import '../../../../shared/widgets/pulse_refresh_indicator.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../application/my_bike_gps_tracker_service.dart';
import '../../data/my_bike_provider.dart';
import '../../domain/my_bike_models.dart';
import '../widgets/my_bike_initial_setup_view.dart';
import '../widgets/my_bike_recap_section.dart';
import '../widgets/my_bike_sheets.dart';
import 'odometer_input_page.dart';

/// Integrated My Bike Ride & Maintenance Tracker dashboard.
///
/// Displays the authoritative manual odometer checkpoint card, optional GPS
/// ride tracker, weekly/monthly GPS reconciliation recaps, maintenance
/// schedules, and append-only checkpoint audit history.
class MyBikeDashboardPage extends ConsumerWidget {
  const MyBikeDashboardPage({super.key});

  Future<void> _openOdometerInput(
    BuildContext context, {
    OdometerCheckpointSource initialSource =
        OdometerCheckpointSource.weeklyManual,
  }) async {
    if (initialSource == OdometerCheckpointSource.weeklyManual) {
      await PulseNavigator.push<void>(
        context,
        routePath: PulseRoutes.myBikeOdometer,
        fallbackBuilder: (_) => const OdometerInputPage(),
      );
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => OdometerInputPage(initialSource: initialSource),
      ),
    );
  }

  Future<void> _openReminderSettings(
    BuildContext context,
    MyBikeDashboardData data,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MyBikeReminderSettingsSheet(profile: data.profile),
    );
  }

  Future<void> _snoozeReminder(
    BuildContext context,
    WidgetRef ref,
    MyBikeDashboardData data,
  ) async {
    final snoozedUntil = await ref
        .read(myBikeRepositoryProvider)
        .snoozeOdometerReminder(bikeId: data.profile.id);
    if (!context.mounted || snoozedUntil == null) return;
    PulseToast.show(
      context,
      'Reminder snoozed until ${DateFormat('EEE, d MMM · HH:mm').format(snoozedUntil)}.',
      title: 'Reminder snoozed',
    );
  }

  Future<void> _openAddMaintenance(
    BuildContext context,
    MyBikeDashboardData data,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MyBikeMaintenanceFormSheet(
        bikeId: data.profile.id,
        currentConfirmedOdometerKm: data.profile.currentConfirmedOdometerKm,
      ),
    );
  }

  Future<void> _openCompleteMaintenance(
    BuildContext context,
    MyBikeDashboardData data,
    MaintenanceEvaluation evaluation,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MyBikeCompleteMaintenanceSheet(
        evaluation: evaluation,
        currentConfirmedOdometerKm: data.profile.currentConfirmedOdometerKm,
      ),
    );
  }

  Future<void> _toggleGpsRide(
    BuildContext context,
    WidgetRef ref,
    MyBikeDashboardData data,
    ActiveGpsRideState gpsState,
  ) async {
    final tracker = ref.read(myBikeGpsTrackerProvider.notifier);
    if (!gpsState.isTracking) {
      final started = await tracker.startTracking();
      if (!context.mounted) return;
      if (!started) {
        final msg = ref.read(myBikeGpsTrackerProvider).errorMessage;
        if (msg != null) {
          PulseToast.show(
            context,
            msg,
            isError: true,
            title: 'GPS unavailable',
          );
        }
      }
      return;
    }

    final session = tracker.stopTracking();
    if (session == null) return;

    await ref
        .read(myBikeRepositoryProvider)
        .saveGpsRide(
          bikeId: data.profile.id,
          startedAt: session.startedAt,
          endedAt: session.endedAt,
          distanceKm: session.distanceKm,
          durationSeconds: session.durationSeconds,
          pointCount: session.pointCount,
        );
    if (!context.mounted) return;
    PulseToast.show(
      context,
      'Saved GPS ride (${BikeMetricsFormatter.formatKm(session.distanceKm)}). '
      'Confirmed odometer remains authoritative.',
      title: 'GPS ride recorded',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final dashboardAsync = ref.watch(myBikeDashboardDataProvider);
    final gpsState = ref.watch(myBikeGpsTrackerProvider);
    final dateFmt = DateFormat('d MMM yyyy');
    final dateTimeFmt = DateFormat('EEE, d MMM · HH:mm');

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.styleId == PulseInterfaceStyleId.glassmorphism
            ? Colors.transparent
            : tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'My Bike',
          style: TextStyle(
            fontSize: 20,
            fontWeight: tokens.style.titleFontWeight,
            color: tokens.ink,
          ),
        ),
        actions: [
          if (dashboardAsync.asData?.value != null)
            IconButton(
              tooltip: 'Reminder & baseline settings',
              icon: Icon(Icons.tune_rounded, color: tokens.primaryText),
              onPressed: () => unawaited(
                _openReminderSettings(context, dashboardAsync.asData!.value!),
              ),
            ),
        ],
      ),
      body: PulseStyleBackdrop(
        child: SafeArea(
          child: dashboardAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Text(
                'Unable to load My Bike.',
                style: TextStyle(color: tokens.muted),
              ),
            ),
            data: (data) {
              if (data == null) {
                return const MyBikeInitialSetupView();
              }

              return PulseRefreshIndicator(
                onRefresh: () => ref
                    .read(pulseRefreshCoordinatorProvider)
                    .refresh(PulseRefreshScope.myBike),
                child: ListView(
                  key: const PageStorageKey<String>('my-bike-scroll'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
                  children: [
                    // 1. Authoritative Odometer & Weekly Checkpoint Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: tokens.raisedDecoration(
                        radius: AppTheme.radiusCard,
                        emphasize: true,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 42,
                                height: 42,
                                decoration: tokens.iconWellDecoration(
                                  fill: tokens.primarySurface,
                                  accentColor: tokens.primary,
                                  radius: 13,
                                ),
                                child: Icon(
                                  Icons.two_wheeler_rounded,
                                  color: tokens.iconWellForeground(
                                    tokens.primaryText,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      data.profile.name,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.ink,
                                      ),
                                    ),
                                    if (data.profile.plateNumber != null)
                                      Text(
                                        data.profile.plateNumber!,
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          color: tokens.muted,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (data.hasOverdueReminder)
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.warningSurface,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    'CHECK DUE',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: tokens.warning,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Current Confirmed Odometer',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: tokens.muted,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            BikeMetricsFormatter.formatKm(
                              data.profile.currentConfirmedOdometerKm,
                            ),
                            key: const ValueKey('my-bike-confirmed-odometer'),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: tokens.ink,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _BikeInfoRow(
                            label: 'Last reading date',
                            value: dateFmt.format(
                              data.profile.lastCheckpointAt,
                            ),
                          ),
                          _BikeInfoRow(
                            label: 'Distance since last checkpoint',
                            value: BikeMetricsFormatter.formatSignedKm(
                              data.lastCheckpointDeltaKm,
                            ),
                            valueColor: tokens.income,
                          ),
                          _BikeInfoRow(
                            label: 'Next checkpoint date',
                            value: !data.profile.reminderEnabled
                                ? 'Reminder paused'
                                : data.profile.nextReminderAt == null
                                ? 'Not scheduled'
                                : dateTimeFmt.format(
                                    data.profile.nextReminderAt!,
                                  ),
                            valueColor: data.hasOverdueReminder
                                ? tokens.warning
                                : null,
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: FilledButton.icon(
                                  key: const ValueKey(
                                    'my-bike-update-odometer-button',
                                  ),
                                  onPressed: () =>
                                      unawaited(_openOdometerInput(context)),
                                  icon: const Icon(
                                    Icons.speed_rounded,
                                    size: 18,
                                  ),
                                  label: const Text('Update Odometer'),
                                ),
                              ),
                              if (data.hasOverdueReminder) ...[
                                const SizedBox(width: 8),
                                OutlinedButton(
                                  onPressed: () => unawaited(
                                    _snoozeReminder(context, ref, data),
                                  ),
                                  child: Text(
                                    'Snooze ${data.profile.snoozeHours}h',
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. Supplementary GPS Ride Tracker Card (strictly opt-in)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: tokens.raisedDecoration(
                        radius: AppTheme.radiusCard,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.gps_fixed_rounded,
                                size: 19,
                                color: gpsState.isTracking
                                    ? tokens.income
                                    : tokens.info,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Optional GPS Ride Tracking',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.ink,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: tokens.infoSurface,
                                  borderRadius: BorderRadius.circular(99),
                                ),
                                child: Text(
                                  'SUPPLEMENTARY',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.info,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (gpsState.isTracking) ...[
                            Text(
                              'Tracking active · ${BikeMetricsFormatter.formatKm(gpsState.distanceKm)} '
                              '· ${BikeMetricsFormatter.formatDuration(gpsState.elapsed)}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: tokens.income,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: FilledButton.icon(
                                    onPressed: () => unawaited(
                                      _toggleGpsRide(
                                        context,
                                        ref,
                                        data,
                                        gpsState,
                                      ),
                                    ),
                                    icon: const Icon(Icons.stop_rounded),
                                    label: const Text('Stop & Save Ride'),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                TextButton(
                                  onPressed: () => ref
                                      .read(myBikeGpsTrackerProvider.notifier)
                                      .cancelTracking(),
                                  child: const Text('Discard'),
                                ),
                              ],
                            ),
                          ] else ...[
                            Text(
                              data.gpsDistanceSinceLastCheckpointKm > 0
                                  ? 'GPS estimate since last checkpoint: '
                                        '${BikeMetricsFormatter.formatKm(data.estimatedOdometerKm)} '
                                        '(+${BikeMetricsFormatter.formatKm(data.gpsDistanceSinceLastCheckpointKm)} GPS estimate).'
                                  : 'GPS stays off until you explicitly start a ride. '
                                        'Manual odometer updates never need GPS.',
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.muted,
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              onPressed: () => unawaited(
                                _toggleGpsRide(context, ref, data, gpsState),
                              ),
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('Start GPS Ride'),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 3. Weekly & Monthly Recaps with GPS Reconciliation
                    MyBikeRecapSection(
                      weeklyRecap: data.weeklyRecap,
                      monthlyRecap: data.monthlyRecap,
                      onRecordMonthEndCheckpoint: () => unawaited(
                        _openOdometerInput(
                          context,
                          initialSource:
                              OdometerCheckpointSource.monthEndManual,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 4. Maintenance Schedules Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: tokens.raisedDecoration(
                        radius: AppTheme.radiusCard,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Maintenance Schedules',
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    fontWeight: FontWeight.w700,
                                    color: tokens.ink,
                                  ),
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => unawaited(
                                  _openAddMaintenance(context, data),
                                ),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text('Add'),
                              ),
                            ],
                          ),
                          if (data.maintenanceEvaluations.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Text(
                                'No maintenance schedules yet. Add Engine Oil, '
                                'Brake Pads, or custom kilometer/time intervals.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: tokens.muted,
                                ),
                              ),
                            )
                          else
                            ...data.maintenanceEvaluations.map(
                              (eval) => _MaintenanceScheduleTile(
                                evaluation: eval,
                                onComplete: () => unawaited(
                                  _openCompleteMaintenance(context, data, eval),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 5. Append-Only Checkpoint & Calibration History
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: tokens.raisedDecoration(
                        radius: AppTheme.radiusCard,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Odometer Checkpoint History',
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.ink,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...data.checkpoints.take(10).map((cp) {
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 6),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${BikeMetricsFormatter.formatKm(cp.newReadingKm)} '
                                          '· ${cp.source.label}',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: tokens.ink,
                                          ),
                                        ),
                                        Text(
                                          '${dateTimeFmt.format(cp.readingAt)}'
                                          '${cp.note != null ? ' · ${cp.note}' : ''}',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: tokens.muted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    BikeMetricsFormatter.formatSignedKm(
                                      cp.distanceDeltaKm,
                                    ),
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: cp.source.isCorrectionOrCalibration
                                          ? tokens.warning
                                          : tokens.income,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _BikeInfoRow extends StatelessWidget {
  const _BikeInfoRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: tokens.muted)),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: valueColor ?? tokens.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MaintenanceScheduleTile extends StatelessWidget {
  const _MaintenanceScheduleTile({
    required this.evaluation,
    required this.onComplete,
  });

  final MaintenanceEvaluation evaluation;
  final VoidCallback onComplete;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final (badgeBg, badgeFg) = switch (evaluation.status) {
      MaintenanceStatus.overdue => (tokens.errorSurface, tokens.error),
      MaintenanceStatus.due => (tokens.warningSurface, tokens.warning),
      MaintenanceStatus.upcoming => (tokens.infoSurface, tokens.info),
      MaintenanceStatus.ok => (tokens.incomeSurface, tokens.income),
    };

    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: tokens.surfaceInset,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    evaluation.title,
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: tokens.ink,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    evaluation.status.label.toUpperCase(),
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: badgeFg,
                    ),
                  ),
                ),
              ],
            ),
            if (evaluation.nextDueOdometerKm != null &&
                evaluation.remainingKm != null) ...[
              const SizedBox(height: 6),
              Text(
                'Next: ${BikeMetricsFormatter.formatKm(evaluation.nextDueOdometerKm!)} · '
                '${evaluation.remainingKm! < 0 ? '${BikeMetricsFormatter.formatKm(evaluation.remainingKm!.abs())} overdue' : '${BikeMetricsFormatter.formatKm(evaluation.remainingKm!)} remaining'}',
                style: TextStyle(fontSize: 12, color: tokens.ink),
              ),
              if (evaluation.distanceProgress != null) ...[
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: evaluation.distanceProgress,
                    minHeight: 6,
                    backgroundColor: tokens.line,
                    color: badgeFg,
                  ),
                ),
              ],
            ],
            if (evaluation.nextDueAt != null &&
                evaluation.remainingDays != null) ...[
              const SizedBox(height: 5),
              Text(
                'Date rule: ${DateFormat('d MMM yyyy').format(evaluation.nextDueAt!)} '
                '(${evaluation.remainingDays! < 0 ? '${evaluation.remainingDays!.abs()}d overdue' : '${evaluation.remainingDays!}d left'})',
                style: TextStyle(fontSize: 11.5, color: tokens.muted),
              ),
            ],
            if (evaluation.hasGpsEstimateEarlyWarning &&
                evaluation.estimatedRemainingKm != null) ...[
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: tokens.warningSurface,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'GPS Estimate (${evaluation.gpsEstimatedStatus.label}): '
                  '~${BikeMetricsFormatter.formatKm(evaluation.estimatedRemainingKm!.abs())} '
                  '${evaluation.estimatedRemainingKm! < 0 ? 'past due' : 'remaining'} — update odometer to confirm.',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: tokens.warning,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onComplete,
                icon: const Icon(Icons.build_outlined, size: 16),
                label: const Text('Log Service Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
