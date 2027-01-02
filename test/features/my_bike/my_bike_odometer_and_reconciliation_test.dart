import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/features/backup/application/pulse_backup_codec.dart';
import 'package:myfinance/features/my_bike/application/my_bike_reminder_scheduler.dart';
import 'package:myfinance/features/my_bike/data/my_bike_repository.dart';
import 'package:myfinance/features/my_bike/domain/my_bike_calculator.dart';
import 'package:myfinance/features/my_bike/domain/my_bike_models.dart';

class _RecordingBikeReminderScheduler implements MyBikeReminderScheduler {
  final List<DateTime> scheduledOdometerTimes = <DateTime>[];
  int cancelOdometerCalls = 0;
  final List<MaintenanceEvaluation> scheduledMaintenanceAlerts =
      <MaintenanceEvaluation>[];
  final List<int> cancelledMaintenanceIds = <int>[];

  @override
  Future<void> cancelMaintenanceReminder(int scheduleId) async {
    cancelledMaintenanceIds.add(scheduleId);
  }

  @override
  Future<void> cancelOdometerReminder() async {
    cancelOdometerCalls++;
  }

  @override
  Future<bool> scheduleMaintenanceReminder({
    required MaintenanceEvaluation evaluation,
    DateTime? now,
  }) async {
    scheduledMaintenanceAlerts.add(evaluation);
    return true;
  }

  @override
  Future<bool> scheduleOdometerReminder({
    required DateTime scheduledAt,
    DateTime? now,
  }) async {
    scheduledOdometerTimes.add(scheduledAt);
    return true;
  }
}

void main() {
  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Initial Setup & Calibration', () {
    late AppDatabase db;
    late _RecordingBikeReminderScheduler scheduler;
    late MyBikeRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _RecordingBikeReminderScheduler();
      repo = MyBikeRepository(db, reminderScheduler: scheduler);
    });

    tearDown(() async => db.close());

    test(
      'stores initial odometer baseline without assuming zero and schedules reminder 7 days later',
      () async {
        final setupTime = DateTime(2026, 12, 1, 14, 30);
        final profile = await repo.setupInitialOdometer(
          name: 'Vario 160',
          initialOdometerKm: 12500,
          readingAt: setupTime,
          reminderHour: 9,
          reminderMinute: 0,
        );

        expect(profile.initialOdometerKm, 12500.0);
        expect(profile.currentConfirmedOdometerKm, 12500.0);
        expect(profile.lastConfirmedOdometerKm, 12500.0);
        expect(profile.initialReadingAt, setupTime);
        expect(profile.lastCheckpointAt, setupTime);
        expect(profile.nextReminderAt, DateTime(2026, 12, 8, 9, 0));

        expect(scheduler.scheduledOdometerTimes, [DateTime(2026, 12, 8, 9, 0)]);

        final checkpoints = await repo.getCheckpoints(profile.id);
        expect(checkpoints, hasLength(1));
        expect(
          checkpoints.single.source,
          OdometerCheckpointSource.initialSetup.storageKey,
        );
        expect(checkpoints.single.newReadingKm, 12500.0);
        expect(checkpoints.single.distanceDeltaKm, 0.0);
      },
    );

    test('rejects invalid initial readings (empty, non-numeric, negative)', () {
      expect(MyBikeCalculator.validateInitialOdometer('').isValid, isFalse);
      expect(MyBikeCalculator.validateInitialOdometer('   ').isValid, isFalse);
      expect(MyBikeCalculator.validateInitialOdometer('abc').isValid, isFalse);
      expect(MyBikeCalculator.validateInitialOdometer('-100').isValid, isFalse);
      expect(
        repo.setupInitialOdometer(initialOdometerKm: -1),
        throwsArgumentError,
      );
    });

    test(
      'recalibrating initial baseline preserves history and appends auditable calibration event',
      () async {
        final profile = await repo.setupInitialOdometer(
          initialOdometerKm: 12500,
          readingAt: DateTime(2026, 12, 1, 8, 0),
        );

        final updated = await repo.recalibrateInitialOdometer(
          bikeId: profile.id,
          newInitialOdometerKm: 12540.5,
          note: 'Read decimal digit carefully',
          now: DateTime(2026, 12, 1, 10, 0),
        );

        expect(updated.initialOdometerKm, 12540.5);
        expect(updated.currentConfirmedOdometerKm, 12540.5);

        final checkpoints = await repo.getCheckpoints(profile.id);
        expect(checkpoints, hasLength(2));
        expect(
          checkpoints[0].source,
          OdometerCheckpointSource.initialSetup.storageKey,
        );
        expect(
          checkpoints[1].source,
          OdometerCheckpointSource.manualCalibration.storageKey,
        );
        expect(checkpoints[1].previousReadingKm, 12500.0);
        expect(checkpoints[1].newReadingKm, 12540.5);
      },
    );
  });

  group('Weekly Checkpoints, Missed Reminders & Duplicate Prevention', () {
    late AppDatabase db;
    late _RecordingBikeReminderScheduler scheduler;
    late MyBikeRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _RecordingBikeReminderScheduler();
      repo = MyBikeRepository(db, reminderScheduler: scheduler);
    });

    tearDown(() async => db.close());

    test(
      'calculates authoritative delta (+280 km) and reschedules next reminder 7 days later',
      () async {
        final t0 = DateTime(2026, 12, 1, 9, 0);
        final profile = await repo.setupInitialOdometer(
          initialOdometerKm: 12500,
          readingAt: t0,
        );

        final t1 = DateTime(2026, 12, 8, 10, 15);
        final commit = await repo.recordOdometerCheckpoint(
          bikeId: profile.id,
          newReadingKm: 12780,
          readingAt: t1,
        );

        expect(commit.checkpoint.previousReadingKm, 12500.0);
        expect(commit.checkpoint.newReadingKm, 12780.0);
        expect(commit.checkpoint.distanceDeltaKm, 280.0);
        expect(commit.updatedProfile.currentConfirmedOdometerKm, 12780.0);
        expect(commit.updatedProfile.lastConfirmedOdometerKm, 12500.0);
        expect(commit.nextReminderAt, DateTime(2026, 12, 15, 9, 0));
        expect(
          scheduler.scheduledOdometerTimes.last,
          DateTime(2026, 12, 15, 9, 0),
        );
      },
    );

    test(
      'missed reminder preserves baseline and late submission (10 days) captures full accumulated distance',
      () async {
        final t0 = DateTime(2026, 12, 1, 9, 0);
        final profile = await repo.setupInitialOdometer(
          initialOdometerKm: 12500,
          readingAt: t0,
        );

        // 10 days later — reminder on Dec 8 was missed, baseline did not reset.
        final storedBeforeLate = await repo.getPrimaryBike();
        expect(storedBeforeLate!.currentConfirmedOdometerKm, 12500.0);

        final tLate = DateTime(2026, 12, 11, 18, 0);
        final commit = await repo.recordOdometerCheckpoint(
          bikeId: profile.id,
          newReadingKm: 12915.5,
          readingAt: tLate,
        );

        expect(commit.checkpoint.distanceDeltaKm, 415.5);
        expect(commit.nextReminderAt, DateTime(2026, 12, 18, 9, 0));
      },
    );

    test(
      'prevents duplicate checkpoint records with identical key or minute',
      () async {
        final t0 = DateTime(2026, 12, 1, 9, 0);
        final profile = await repo.setupInitialOdometer(
          initialOdometerKm: 12500,
          readingAt: t0,
        );

        final t1 = DateTime(2026, 12, 8, 9, 30);
        await repo.recordOdometerCheckpoint(
          bikeId: profile.id,
          newReadingKm: 12780,
          readingAt: t1,
          dedupKey: 'weekly-2026-12-08',
        );

        await expectLater(
          () => repo.recordOdometerCheckpoint(
            bikeId: profile.id,
            newReadingKm: 12780,
            readingAt: t1,
            dedupKey: 'weekly-2026-12-08',
          ),
          throwsA(isA<DuplicateOdometerCheckpointException>()),
        );

        // Even without explicit dedupKey, same minute + value + source is rejected.
        await expectLater(
          () => repo.recordOdometerCheckpoint(
            bikeId: profile.id,
            newReadingKm: 12780,
            readingAt: t1,
          ),
          throwsA(isA<DuplicateOdometerCheckpointException>()),
        );

        expect(await repo.getCheckpoints(profile.id), hasLength(2));
      },
    );

    test(
      'snooze shifts nextReminderAt without changing baseline odometer',
      () async {
        final profile = await repo.setupInitialOdometer(
          initialOdometerKm: 12500,
          readingAt: DateTime(2026, 12, 1, 9, 0),
          snoozeHours: 12,
        );

        final now = DateTime(2026, 12, 8, 9, 10);
        final snoozed = await repo.snoozeOdometerReminder(
          bikeId: profile.id,
          now: now,
        );
        expect(snoozed, DateTime(2026, 12, 8, 21, 10));

        final refreshed = await repo.getPrimaryBike();
        expect(refreshed!.currentConfirmedOdometerKm, 12500.0);
        expect(refreshed.lastCheckpointAt, DateTime(2026, 12, 1, 9, 0));
      },
    );
  });

  group('Validation, Decimals & Explicit Correction Workflows', () {
    late AppDatabase db;
    late MyBikeRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      repo = MyBikeRepository(
        db,
        reminderScheduler: _RecordingBikeReminderScheduler(),
      );
    });

    tearDown(() async => db.close());

    test(
      'supports decimal inputs and rejects negative or unexplained decreases',
      () {
        final decimalDot = MyBikeCalculator.validateCheckpointReading(
          rawInput: '12780.5',
          previousConfirmedKm: 12500.0,
        );
        expect(decimalDot.isValid, isTrue);
        expect(decimalDot.parsedValueKm, 12780.5);
        expect(decimalDot.deltaKm, 280.5);

        final decimalComma = MyBikeCalculator.validateCheckpointReading(
          rawInput: '12780,75',
          previousConfirmedKm: 12500.0,
        );
        expect(decimalComma.isValid, isTrue);
        expect(decimalComma.parsedValueKm, 12780.75);

        final negative = MyBikeCalculator.validateCheckpointReading(
          rawInput: '-50',
          previousConfirmedKm: 12500.0,
        );
        expect(negative.status, OdometerValidationStatus.invalidInput);

        final lower = MyBikeCalculator.validateCheckpointReading(
          rawInput: '12400',
          previousConfirmedKm: 12500.0,
        );
        expect(lower.status, OdometerValidationStatus.requiresCorrection);
      },
    );

    test(
      'repository rejects unexplained lower reading without explicit workflow',
      () async {
        final profile = await repo.setupInitialOdometer(
          initialOdometerKm: 12500,
          readingAt: DateTime(2026, 12, 1),
        );

        await expectLater(
          () => repo.recordOdometerCheckpoint(
            bikeId: profile.id,
            newReadingKm: 12400,
            readingAt: DateTime(2026, 12, 8),
          ),
          throwsA(isA<OdometerRequiresCorrectionException>()),
        );
      },
    );

    test(
      'explicit correction (replacement, rollover, mistake) appends audit events and never deletes history',
      () async {
        final profile = await repo.setupInitialOdometer(
          initialOdometerKm: 99920,
          readingAt: DateTime(2026, 12, 1),
        );

        // 1. Odometer rollover across 100,000 km -> 120 km travelled!
        final rollover = await repo.recordOdometerCorrection(
          bikeId: profile.id,
          newReadingKm: 40,
          reason: OdometerCorrectionReason.odometerRollover,
          rolloverMaxKm: 100000,
          note: '5-digit cluster wrapped past 100,000 km',
          readingAt: DateTime(2026, 12, 8),
        );
        expect(rollover.checkpoint.distanceDeltaKm, 120.0);
        expect(rollover.updatedProfile.currentConfirmedOdometerKm, 40.0);
        expect(
          rollover.checkpoint.source,
          OdometerCheckpointSource.odometerRollover.storageKey,
        );

        // 2. Odometer replacement -> resets current confirmed without fabricating distance.
        final replacement = await repo.recordOdometerCorrection(
          bikeId: profile.id,
          newReadingKm: 0,
          reason: OdometerCorrectionReason.odometerReplacement,
          note: 'New speedometer unit installed',
          readingAt: DateTime(2026, 12, 15),
        );
        expect(replacement.checkpoint.distanceDeltaKm, 0.0);
        expect(replacement.updatedProfile.currentConfirmedOdometerKm, 0.0);

        // All 3 records preserved append-only.
        final history = await repo.getCheckpoints(profile.id);
        expect(history, hasLength(3));
      },
    );
  });

  group('GPS Reconciliation & No Double-Counting', () {
    final cpStart = OdometerCheckpointRecord(
      id: 1,
      bikeId: 1,
      previousReadingKm: 12500,
      newReadingKm: 12500,
      distanceDeltaKm: 0,
      readingAt: DateTime(2026, 12, 1, 9, 0),
      source: OdometerCheckpointSource.initialSetup,
    );
    final cpEnd = OdometerCheckpointRecord(
      id: 2,
      bikeId: 1,
      previousReadingKm: 12500,
      newReadingKm: 12780,
      distanceDeltaKm: 280,
      readingAt: DateTime(2026, 12, 8, 9, 0),
      source: OdometerCheckpointSource.weeklyManual,
    );

    test('GPS distance equals odometer distance', () {
      final result = MyBikeCalculator.reconcileInterval(
        startCheckpoint: cpStart,
        endCheckpoint: cpEnd,
        rides: [
          BikeGpsRideRecord(
            id: 1,
            bikeId: 1,
            startedAt: DateTime(2026, 12, 3, 8, 0),
            endedAt: DateTime(2026, 12, 3, 12, 0),
            distanceKm: 280,
            durationSeconds: 14400,
          ),
        ],
      );
      expect(result.confirmedDistanceKm, 280.0);
      expect(result.gpsTrackedDistanceKm, 280.0);
      expect(result.untrackedDistanceKm, 0.0);
      expect(result.gpsExcessDistanceKm, 0.0);
    });

    test(
      'GPS distance lower than odometer distance (200 vs 280 -> 80 untracked, no double counting)',
      () {
        final result = MyBikeCalculator.reconcileInterval(
          startCheckpoint: cpStart,
          endCheckpoint: cpEnd,
          rides: [
            BikeGpsRideRecord(
              id: 1,
              bikeId: 1,
              startedAt: DateTime(2026, 12, 2, 8, 0),
              endedAt: DateTime(2026, 12, 2, 10, 0),
              distanceKm: 120,
              durationSeconds: 7200,
            ),
            BikeGpsRideRecord(
              id: 2,
              bikeId: 1,
              startedAt: DateTime(2026, 12, 5, 17, 0),
              endedAt: DateTime(2026, 12, 5, 18, 30),
              distanceKm: 80,
              durationSeconds: 5400,
            ),
          ],
        );
        expect(result.confirmedDistanceKm, 280.0);
        expect(result.gpsTrackedDistanceKm, 200.0);
        expect(result.untrackedDistanceKm, 80.0);
        expect(result.gpsExcessDistanceKm, 0.0);
        expect(result.gpsRideCount, 2);
        expect(result.totalGpsDuration, const Duration(seconds: 12600));
      },
    );

    test(
      'GPS distance higher than odometer distance preserves both values without altering rides',
      () {
        final ride = BikeGpsRideRecord(
          id: 1,
          bikeId: 1,
          startedAt: DateTime(2026, 12, 4, 8, 0),
          endedAt: DateTime(2026, 12, 4, 13, 0),
          distanceKm: 305,
          durationSeconds: 18000,
        );
        final result = MyBikeCalculator.reconcileInterval(
          startCheckpoint: cpStart,
          endCheckpoint: cpEnd,
          rides: [ride],
        );
        expect(result.confirmedDistanceKm, 280.0);
        expect(result.gpsTrackedDistanceKm, 305.0);
        expect(result.untrackedDistanceKm, 0.0);
        expect(result.gpsExcessDistanceKm, 25.0);
        expect(ride.distanceKm, 305.0); // Original GPS ride unmodified.
      },
    );

    test(
      'missing GPS sessions reports 100% untracked without fabricating rides',
      () {
        final result = MyBikeCalculator.reconcileInterval(
          startCheckpoint: cpStart,
          endCheckpoint: cpEnd,
          rides: const <BikeGpsRideRecord>[],
        );
        expect(result.confirmedDistanceKm, 280.0);
        expect(result.gpsTrackedDistanceKm, 0.0);
        expect(result.untrackedDistanceKm, 280.0);
        expect(result.gpsRideCount, 0);
      },
    );

    test(
      'recording GPS rides never adds to authoritative confirmed odometer',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        try {
          final repo = MyBikeRepository(
            db,
            reminderScheduler: _RecordingBikeReminderScheduler(),
          );
          final profile = await repo.setupInitialOdometer(
            initialOdometerKm: 12500,
            readingAt: DateTime(2026, 12, 1, 9, 0),
          );
          await repo.saveGpsRide(
            bikeId: profile.id,
            startedAt: DateTime(2026, 12, 2, 8, 0),
            endedAt: DateTime(2026, 12, 2, 9, 30),
            distanceKm: 200,
            durationSeconds: 5400,
          );

          final afterGps = await repo.getPrimaryBike();
          expect(afterGps!.currentConfirmedOdometerKm, 12500.0);

          final cp = await repo.recordOdometerCheckpoint(
            bikeId: profile.id,
            newReadingKm: 12780,
            readingAt: DateTime(2026, 12, 8, 9, 0),
          );
          // Must be 12780 (NOT 12780 + 200 = 12980!).
          expect(cp.updatedProfile.currentConfirmedOdometerKm, 12780.0);
          expect(cp.checkpoint.distanceDeltaKm, 280.0);
        } finally {
          await db.close();
        }
      },
    );
  });

  group('Maintenance Integration & Financial Isolation', () {
    late AppDatabase db;
    late _RecordingBikeReminderScheduler scheduler;
    late MyBikeRepository repo;

    setUp(() {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _RecordingBikeReminderScheduler();
      repo = MyBikeRepository(db, reminderScheduler: scheduler);
    });

    tearDown(() async => db.close());

    test(
      'computes kilometer progress, remaining distance, upcoming/due/overdue, combined time+km, and GPS estimate early warning',
      () {
        // Spec example: Engine Oil last 12,000, interval 2,000 -> next 14,000; at 12,780 -> 1,220 remaining.
        final okEval = MyBikeCalculator.evaluateMaintenance(
          scheduleId: 1,
          title: 'Engine Oil',
          confirmedOdometerKm: 12780,
          gpsDistanceSinceLastCheckpointKm: 0,
          intervalKm: 2000,
          intervalDays: 90,
          warningBeforeKm: 200,
          warningBeforeDays: 7,
          lastServiceOdometerKm: 12000,
          lastServiceAt: DateTime(2026, 12, 1),
          reminderEnabled: true,
          now: DateTime(2026, 12, 20),
        );
        expect(okEval.nextDueOdometerKm, 14000.0);
        expect(okEval.remainingKm, 1220.0);
        expect(okEval.status, MaintenanceStatus.ok);
        expect(okEval.hasGpsEstimateEarlyWarning, isFalse);

        // GPS estimate crosses upcoming threshold before next manual checkpoint.
        final gpsWarningEval = MyBikeCalculator.evaluateMaintenance(
          scheduleId: 1,
          title: 'Engine Oil',
          confirmedOdometerKm: 13700,
          gpsDistanceSinceLastCheckpointKm: 150,
          intervalKm: 2000,
          intervalDays: null,
          warningBeforeKm: 200,
          warningBeforeDays: 7,
          lastServiceOdometerKm: 12000,
          lastServiceAt: null,
          reminderEnabled: true,
          now: DateTime(2026, 12, 20),
        );
        expect(gpsWarningEval.status, MaintenanceStatus.ok);
        expect(gpsWarningEval.hasGpsEstimateEarlyWarning, isTrue);
        expect(gpsWarningEval.gpsEstimatedStatus, MaintenanceStatus.upcoming);

        // Due exactly at 14,000 km.
        final dueEval = MyBikeCalculator.evaluateMaintenance(
          scheduleId: 1,
          title: 'Engine Oil',
          confirmedOdometerKm: 14000,
          gpsDistanceSinceLastCheckpointKm: 0,
          intervalKm: 2000,
          intervalDays: null,
          warningBeforeKm: 200,
          warningBeforeDays: 7,
          lastServiceOdometerKm: 12000,
          lastServiceAt: null,
          reminderEnabled: true,
        );
        expect(dueEval.status, MaintenanceStatus.due);
        expect(dueEval.remainingKm, 0.0);

        // Overdue at 14,150 km.
        final overdueEval = MyBikeCalculator.evaluateMaintenance(
          scheduleId: 1,
          title: 'Engine Oil',
          confirmedOdometerKm: 14150,
          gpsDistanceSinceLastCheckpointKm: 0,
          intervalKm: 2000,
          intervalDays: null,
          warningBeforeKm: 200,
          warningBeforeDays: 7,
          lastServiceOdometerKm: 12000,
          lastServiceAt: null,
          reminderEnabled: true,
        );
        expect(overdueEval.status, MaintenanceStatus.overdue);
        expect(overdueEval.remainingKm, -150.0);

        // Combined rule: distance is still OK (1,200 km remaining), but time is overdue!
        final timeTriggered = MyBikeCalculator.evaluateMaintenance(
          scheduleId: 2,
          title: 'Engine Oil',
          confirmedOdometerKm: 12800,
          gpsDistanceSinceLastCheckpointKm: 0,
          intervalKm: 2000,
          intervalDays: 90,
          warningBeforeKm: 200,
          warningBeforeDays: 7,
          lastServiceOdometerKm: 12000,
          lastServiceAt: DateTime(2026, 9, 1),
          reminderEnabled: true,
          now: DateTime(2026, 12, 10),
        );
        expect(timeTriggered.distanceStatus, MaintenanceStatus.ok);
        expect(timeTriggered.timeStatus, MaintenanceStatus.overdue);
        expect(timeTriggered.status, MaintenanceStatus.overdue);
        expect(timeTriggered.triggerType, MaintenanceTriggerType.time);
      },
    );

    test(
      'recalculates schedules on checkpoint without duplicate notifications and preserves logs on service completion',
      () async {
        final walletsBefore = await db.select(db.wallets).get();
        final txBefore = await db.select(db.transactions).get();

        final profile = await repo.setupInitialOdometer(
          initialOdometerKm: 12500,
          readingAt: DateTime(2026, 12, 1, 9, 0),
        );
        final schedule = await repo.createMaintenanceSchedule(
          bikeId: profile.id,
          title: 'Engine Oil',
          intervalKm: 2000,
          warningBeforeKm: 200,
          lastServiceOdometerKm: 12000,
          now: DateTime(2026, 12, 1, 9, 0),
        );
        expect(schedule.nextDueOdometerKm, 14000.0);
        expect(scheduler.scheduledMaintenanceAlerts, isEmpty);

        // Checkpoint reaches 13,850 km (150 km remaining -> upcoming) -> 1 alert sent.
        await repo.recordOdometerCheckpoint(
          bikeId: profile.id,
          newReadingKm: 13850,
          readingAt: DateTime(2026, 12, 8, 9, 0),
        );
        expect(scheduler.scheduledMaintenanceAlerts, hasLength(1));
        expect(
          scheduler.scheduledMaintenanceAlerts.last.status,
          MaintenanceStatus.upcoming,
        );

        // Another checkpoint still in 'upcoming' (13,900 km) -> NO duplicate alert!
        await repo.recordOdometerCheckpoint(
          bikeId: profile.id,
          newReadingKm: 13900,
          readingAt: DateTime(2026, 12, 10, 9, 0),
        );
        expect(scheduler.scheduledMaintenanceAlerts, hasLength(1));

        // Checkpoint crosses overdue (14,050 km) -> escalates & notifies once.
        await repo.recordOdometerCheckpoint(
          bikeId: profile.id,
          newReadingKm: 14050,
          readingAt: DateTime(2026, 12, 15, 9, 0),
        );
        expect(scheduler.scheduledMaintenanceAlerts, hasLength(2));
        expect(
          scheduler.scheduledMaintenanceAlerts.last.status,
          MaintenanceStatus.overdue,
        );

        // Complete service at 14,050 km -> next due becomes 16,050 km, log preserved.
        final completed = await repo.completeMaintenanceService(
          scheduleId: schedule.id,
          serviceOdometerKm: 14050,
          serviceDate: DateTime(2026, 12, 15, 11, 0),
          note: 'Full synthetic oil',
        );
        expect(completed.lastServiceOdometerKm, 14050.0);
        expect(completed.nextDueOdometerKm, 16050.0);
        expect(completed.cachedStatus, MaintenanceStatus.ok.storageKey);

        final logs = await db.select(db.bikeMaintenanceLogs).get();
        expect(logs, hasLength(1));
        expect(logs.single.serviceOdometerKm, 14050.0);

        // Financial ledger completely untouched!
        expect(await db.select(db.wallets).get(), walletsBefore);
        expect(await db.select(db.transactions).get(), txBefore);
      },
    );
  });

  group('Weekly & Monthly Recaps (Honest Interval Labeling)', () {
    test(
      'labels exact 7-day interval vs missed 10-day interval accurately',
      () {
        final cp0 = OdometerCheckpointRecord(
          id: 1,
          bikeId: 1,
          previousReadingKm: 12500,
          newReadingKm: 12500,
          distanceDeltaKm: 0,
          readingAt: DateTime(2026, 12, 1, 9, 0),
          source: OdometerCheckpointSource.initialSetup,
        );
        final cp7 = OdometerCheckpointRecord(
          id: 2,
          bikeId: 1,
          previousReadingKm: 12500,
          newReadingKm: 12780,
          distanceDeltaKm: 280,
          readingAt: DateTime(2026, 12, 8, 9, 0),
          source: OdometerCheckpointSource.weeklyManual,
        );

        final weekly = MyBikeCalculator.computeWeeklyRecap(
          checkpoints: [cp0, cp7],
          rides: [
            BikeGpsRideRecord(
              id: 1,
              bikeId: 1,
              startedAt: DateTime(2026, 12, 4, 8, 0),
              endedAt: DateTime(2026, 12, 4, 10, 0),
              distanceKm: 200,
              durationSeconds: 7200,
            ),
          ],
        );
        expect(weekly.isStandardSevenDayInterval, isTrue);
        expect(weekly.isExtendedInterval, isFalse);
        expect(weekly.intervalLabel, '7-day confirmed interval');
        expect(weekly.confirmedDistanceKm, 280.0);
        expect(weekly.gpsTrackedDistanceKm, 200.0);
        expect(weekly.untrackedDistanceKm, 80.0);

        // Late checkpoint 10 days after cp7 -> must NOT claim 7-day total!
        final cp17 = OdometerCheckpointRecord(
          id: 3,
          bikeId: 1,
          previousReadingKm: 12780,
          newReadingKm: 13180,
          distanceDeltaKm: 400,
          readingAt: DateTime(2026, 12, 18, 9, 0),
          source: OdometerCheckpointSource.weeklyManual,
        );
        final lateRecap = MyBikeCalculator.computeWeeklyRecap(
          checkpoints: [cp0, cp7, cp17],
          rides: const [],
        );
        expect(lateRecap.isStandardSevenDayInterval, isFalse);
        expect(lateRecap.isExtendedInterval, isTrue);
        expect(lateRecap.calendarDaysCovered, 10);
        expect(lateRecap.intervalLabel, contains('10-day interval'));
        expect(lateRecap.intervalLabel, isNot(contains('7-day')));
      },
    );

    test(
      'monthly recap refuses to fabricate exact calendar-month totals when checkpoints do not align',
      () {
        final cpMid1 = OdometerCheckpointRecord(
          id: 1,
          bikeId: 1,
          previousReadingKm: 12500,
          newReadingKm: 12500,
          distanceDeltaKm: 0,
          readingAt: DateTime(2026, 12, 5, 9, 0),
          source: OdometerCheckpointSource.initialSetup,
        );
        final cpMid2 = OdometerCheckpointRecord(
          id: 2,
          bikeId: 1,
          previousReadingKm: 12500,
          newReadingKm: 12800,
          distanceDeltaKm: 300,
          readingAt: DateTime(2026, 12, 19, 9, 0),
          source: OdometerCheckpointSource.weeklyManual,
        );

        final unaligned = MyBikeCalculator.computeMonthlyRecap(
          year: 2026,
          month: 12,
          lastConfirmedOdometerKm: 12800,
          checkpoints: [cpMid1, cpMid2],
          rides: [
            BikeGpsRideRecord(
              id: 1,
              bikeId: 1,
              startedAt: DateTime(2026, 12, 10, 8, 0),
              endedAt: DateTime(2026, 12, 10, 9, 0),
              distanceKm: 110,
              durationSeconds: 3600,
            ),
          ],
        );
        expect(unaligned.alignsWithCalendarMonth, isFalse);
        expect(unaligned.isIntervalEstimate, isTrue);
        expect(unaligned.odometerConfirmedIntervalDistanceKm, 300.0);
        expect(unaligned.gpsRecordedDistanceKm, 110.0);
        expect(unaligned.untrackedDistanceKm, 190.0);
        expect(unaligned.coveredIntervalStart, DateTime(2026, 12, 5, 9, 0));
        expect(unaligned.coveredIntervalEnd, DateTime(2026, 12, 19, 9, 0));

        // When checkpoints align with Dec 1 and Dec 31, report exact month total.
        final cpStartMonth = OdometerCheckpointRecord(
          id: 10,
          bikeId: 1,
          previousReadingKm: 12000,
          newReadingKm: 12000,
          distanceDeltaKm: 0,
          readingAt: DateTime(2026, 12, 1, 8, 0),
          source: OdometerCheckpointSource.initialSetup,
        );
        final cpEndMonth = OdometerCheckpointRecord(
          id: 11,
          bikeId: 1,
          previousReadingKm: 12000,
          newReadingKm: 12950,
          distanceDeltaKm: 950,
          readingAt: DateTime(2026, 12, 31, 21, 0),
          source: OdometerCheckpointSource.monthEndManual,
        );
        final aligned = MyBikeCalculator.computeMonthlyRecap(
          year: 2026,
          month: 12,
          lastConfirmedOdometerKm: 12950,
          checkpoints: [cpStartMonth, cpEndMonth],
          rides: const [],
        );
        expect(aligned.alignsWithCalendarMonth, isTrue);
        expect(aligned.odometerConfirmedIntervalDistanceKm, 950.0);
      },
    );
  });

  group('Database Migration v15 -> v16 & Backup Compatibility', () {
    test(
      'upgrades v15 database to v16 additively and round-trips My Bike data via PulseBackupCodec',
      () async {
        SharedPreferences.setMockInitialValues({});
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();

        final tempDir = await Directory.systemTemp.createTemp(
          'pulse_v16_migration_test_',
        );
        final dbFile = File(
          '${tempDir.path}${Platform.pathSeparator}pulse_v16.sqlite',
        );

        AppDatabase? oldDb;
        AppDatabase? migratedDb;
        AppDatabase? restoredDb;
        try {
          oldDb = AppDatabase.forTesting(NativeDatabase(dbFile));
          await oldDb.select(oldDb.wallets).get();

          // Simulate v15 by dropping the 5 new My Bike tables and setting user_version = 15.
          await oldDb.customStatement('DROP TABLE bike_maintenance_logs');
          await oldDb.customStatement('DROP TABLE bike_maintenance_schedules');
          await oldDb.customStatement('DROP TABLE bike_gps_rides');
          await oldDb.customStatement('DROP TABLE bike_odometer_checkpoints');
          await oldDb.customStatement('DROP TABLE bike_profiles');
          await oldDb.customStatement('PRAGMA user_version = 15');
          await oldDb.close();
          oldDb = null;

          // Re-open -> runs onUpgrade(15 -> 16) non-destructively.
          migratedDb = AppDatabase.forTesting(NativeDatabase(dbFile));
          final repo = MyBikeRepository(
            migratedDb,
            reminderScheduler: _RecordingBikeReminderScheduler(),
          );
          final bike = await repo.setupInitialOdometer(
            initialOdometerKm: 15000,
            readingAt: DateTime(2026, 12, 1, 9, 0),
          );
          await repo.recordOdometerCheckpoint(
            bikeId: bike.id,
            newReadingKm: 15250,
            readingAt: DateTime(2026, 12, 8, 9, 0),
          );
          await repo.saveGpsRide(
            bikeId: bike.id,
            startedAt: DateTime(2026, 12, 4, 8, 0),
            endedAt: DateTime(2026, 12, 4, 9, 0),
            distanceKm: 60,
            durationSeconds: 3600,
          );
          final schedule = await repo.createMaintenanceSchedule(
            bikeId: bike.id,
            title: 'Engine Oil',
            intervalKm: 2000,
            lastServiceOdometerKm: 15000,
          );
          await repo.completeMaintenanceService(
            scheduleId: schedule.id,
            serviceOdometerKm: 15250,
          );

          // Backup & restore roundtrip via shared PulseBackupCodec.
          final payload = await PulseBackupCodec.buildBackupPayload(
            migratedDb,
            exportedAt: DateTime.now().toUtc(),
            includeProfileMedia: false,
          );

          restoredDb = AppDatabase.forTesting(NativeDatabase.memory());
          await PulseBackupCodec.restorePayload(
            restoredDb,
            Map<String, dynamic>.from(payload),
          );

          expect(
            await restoredDb.select(restoredDb.bikeProfiles).get(),
            hasLength(1),
          );
          expect(
            await restoredDb.select(restoredDb.bikeOdometerCheckpoints).get(),
            hasLength(2),
          );
          expect(
            await restoredDb.select(restoredDb.bikeGpsRides).get(),
            hasLength(1),
          );
          expect(
            await restoredDb.select(restoredDb.bikeMaintenanceSchedules).get(),
            hasLength(1),
          );
          expect(
            await restoredDb.select(restoredDb.bikeMaintenanceLogs).get(),
            hasLength(1),
          );
        } finally {
          await oldDb?.close();
          await migratedDb?.close();
          await restoredDb?.close();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        }
      },
    );
  });
}
