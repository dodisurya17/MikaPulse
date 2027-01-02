import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../application/my_bike_reminder_scheduler.dart';
import '../domain/my_bike_calculator.dart';
import '../domain/my_bike_models.dart';
import 'my_bike_repository.dart';

final myBikeReminderSchedulerProvider = Provider<MyBikeReminderScheduler>(
  (ref) => AndroidMyBikeReminderScheduler.instance,
);

final myBikeRepositoryProvider = Provider<MyBikeRepository>((ref) {
  return MyBikeRepository(
    ref.watch(appDatabaseProvider),
    reminderScheduler: ref.watch(myBikeReminderSchedulerProvider),
  );
});

final primaryBikeProvider = StreamProvider<BikeProfileEntry?>((ref) {
  return ref.watch(myBikeRepositoryProvider).watchPrimaryBike();
});

final bikeCheckpointsProvider =
    StreamProvider.family<List<BikeOdometerCheckpointEntry>, int>((
      ref,
      bikeId,
    ) {
      return ref.watch(myBikeRepositoryProvider).watchCheckpoints(bikeId);
    });

final bikeGpsRidesProvider = StreamProvider.family<List<BikeGpsRideEntry>, int>(
  (ref, bikeId) {
    return ref.watch(myBikeRepositoryProvider).watchGpsRides(bikeId);
  },
);

final bikeMaintenanceSchedulesProvider =
    StreamProvider.family<List<BikeMaintenanceScheduleEntry>, int>((
      ref,
      bikeId,
    ) {
      return ref
          .watch(myBikeRepositoryProvider)
          .watchMaintenanceSchedules(bikeId);
    });

final bikeMaintenanceLogsProvider =
    StreamProvider.family<List<BikeMaintenanceLogEntry>, int>((ref, bikeId) {
      return ref.watch(myBikeRepositoryProvider).watchMaintenanceLogs(bikeId);
    });

/// Composed immutable view model for the My Bike dashboard & home summary card.
@immutable
class MyBikeDashboardData {
  const MyBikeDashboardData({
    required this.profile,
    required this.checkpoints,
    required this.gpsRides,
    required this.maintenanceEvaluations,
    required this.maintenanceLogs,
    required this.weeklyRecap,
    required this.monthlyRecap,
    required this.gpsDistanceSinceLastCheckpointKm,
    required this.estimatedOdometerKm,
    required this.lastCheckpointDeltaKm,
  });

  final BikeProfileEntry profile;
  final List<OdometerCheckpointRecord> checkpoints;
  final List<BikeGpsRideRecord> gpsRides;
  final List<MaintenanceEvaluation> maintenanceEvaluations;
  final List<BikeMaintenanceLogEntry> maintenanceLogs;
  final BikeWeeklyRecap weeklyRecap;
  final BikeMonthlyRecap monthlyRecap;
  final double gpsDistanceSinceLastCheckpointKm;
  final double estimatedOdometerKm;
  final double lastCheckpointDeltaKm;

  bool get hasOverdueReminder {
    final next = profile.nextReminderAt;
    if (!profile.reminderEnabled || next == null) return false;
    return !next.isAfter(DateTime.now());
  }

  int get attentionMaintenanceCount =>
      maintenanceEvaluations.where((e) => e.status.needsAttention).length;
}

final myBikeDashboardDataProvider = Provider<AsyncValue<MyBikeDashboardData?>>((
  ref,
) {
  final bikeAsync = ref.watch(primaryBikeProvider);
  return bikeAsync.whenData((profile) {
    if (profile == null) return null;

    final checkpointsRaw =
        ref.watch(bikeCheckpointsProvider(profile.id)).asData?.value ??
        const <BikeOdometerCheckpointEntry>[];
    final ridesRaw =
        ref.watch(bikeGpsRidesProvider(profile.id)).asData?.value ??
        const <BikeGpsRideEntry>[];
    final schedulesRaw =
        ref.watch(bikeMaintenanceSchedulesProvider(profile.id)).asData?.value ??
        const <BikeMaintenanceScheduleEntry>[];
    final logsRaw =
        ref.watch(bikeMaintenanceLogsProvider(profile.id)).asData?.value ??
        const <BikeMaintenanceLogEntry>[];

    final checkpoints = checkpointsRaw
        .map(
          (row) => OdometerCheckpointRecord(
            id: row.id,
            bikeId: row.bikeId,
            previousReadingKm: row.previousReadingKm,
            newReadingKm: row.newReadingKm,
            distanceDeltaKm: row.distanceDeltaKm,
            readingAt: row.readingAt,
            source: OdometerCheckpointSource.fromStorageKey(row.source),
            dedupKey: row.dedupKey,
            note: row.note,
          ),
        )
        .toList(growable: false);

    final rides = ridesRaw
        .map(
          (row) => BikeGpsRideRecord(
            id: row.id,
            bikeId: row.bikeId,
            startedAt: row.startedAt,
            endedAt: row.endedAt,
            distanceKm: row.distanceKm,
            durationSeconds: row.durationSeconds,
            pointCount: row.pointCount,
            note: row.note,
          ),
        )
        .toList(growable: false);

    final gpsSinceLast = MyBikeCalculator.computeGpsDistanceSince(
      rides: rides,
      lastCheckpointAt: profile.lastCheckpointAt,
    );
    final estimatedOdometer = MyBikeCalculator.computeEstimatedOdometerKm(
      confirmedOdometerKm: profile.currentConfirmedOdometerKm,
      gpsDistanceSinceLastCheckpointKm: gpsSinceLast,
    );

    final now = DateTime.now();
    final weeklyRecap = MyBikeCalculator.computeWeeklyRecap(
      checkpoints: checkpoints,
      rides: rides,
    );
    final monthlyRecap = MyBikeCalculator.computeMonthlyRecap(
      year: now.year,
      month: now.month,
      lastConfirmedOdometerKm: profile.currentConfirmedOdometerKm,
      checkpoints: checkpoints,
      rides: rides,
    );

    final evaluations =
        schedulesRaw
            .map(
              (s) => MyBikeCalculator.evaluateMaintenance(
                scheduleId: s.id,
                title: s.title,
                confirmedOdometerKm: profile.currentConfirmedOdometerKm,
                gpsDistanceSinceLastCheckpointKm: gpsSinceLast,
                intervalKm: s.intervalKm,
                intervalDays: s.intervalDays,
                warningBeforeKm: s.warningBeforeKm,
                warningBeforeDays: s.warningBeforeDays,
                lastServiceOdometerKm: s.lastServiceOdometerKm,
                lastServiceAt: s.lastServiceAt,
                reminderEnabled: s.reminderEnabled,
                now: now,
              ),
            )
            .toList(growable: false)
          ..sort((a, b) => b.status.severity.compareTo(a.status.severity));

    final lastDelta = checkpoints.isNotEmpty
        ? checkpoints.first.distanceDeltaKm
        : BikeMetricsFormatter.roundKm(
            profile.currentConfirmedOdometerKm -
                profile.lastConfirmedOdometerKm,
          );

    return MyBikeDashboardData(
      profile: profile,
      checkpoints: checkpoints,
      gpsRides: rides,
      maintenanceEvaluations: evaluations,
      maintenanceLogs: logsRaw,
      weeklyRecap: weeklyRecap,
      monthlyRecap: monthlyRecap,
      gpsDistanceSinceLastCheckpointKm: gpsSinceLast,
      estimatedOdometerKm: estimatedOdometer,
      lastCheckpointDeltaKm: lastDelta,
    );
  });
});
