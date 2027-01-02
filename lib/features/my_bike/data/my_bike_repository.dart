import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';
import '../application/my_bike_reminder_scheduler.dart';
import '../domain/my_bike_calculator.dart';
import '../domain/my_bike_models.dart';

/// Thrown when a user attempts to save an odometer value lower than the
/// previous confirmed reading without using the explicit correction workflow.
class OdometerRequiresCorrectionException implements Exception {
  const OdometerRequiresCorrectionException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Thrown when a duplicate checkpoint submission is detected.
class DuplicateOdometerCheckpointException implements Exception {
  const DuplicateOdometerCheckpointException([
    this.message = 'This odometer checkpoint has already been recorded.',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// Result returned after recording a confirmed odometer checkpoint.
@immutable
class OdometerCheckpointCommitResult {
  const OdometerCheckpointCommitResult({
    required this.checkpoint,
    required this.updatedProfile,
    required this.maintenanceEvaluations,
    required this.nextReminderAt,
  });

  final BikeOdometerCheckpointEntry checkpoint;
  final BikeProfileEntry updatedProfile;
  final List<MaintenanceEvaluation> maintenanceEvaluations;
  final DateTime? nextReminderAt;
}

/// Authoritative persistence repository for My Bike odometer checkpoints,
/// supplementary GPS ride sessions, and kilometer/time maintenance schedules.
///
/// Hard isolation guarantee: this repository NEVER reads or writes financial
/// tables (`transactions`, `wallets`, `transfers`, `loans`, `savings_*`).
class MyBikeRepository {
  MyBikeRepository(this._db, {MyBikeReminderScheduler? reminderScheduler})
    : _scheduler = reminderScheduler ?? AndroidMyBikeReminderScheduler.instance;

  final AppDatabase _db;
  final MyBikeReminderScheduler _scheduler;

  Stream<BikeProfileEntry?> watchPrimaryBike() {
    return (_db.select(_db.bikeProfiles)
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(1))
        .watchSingleOrNull();
  }

  Future<BikeProfileEntry?> getPrimaryBike() {
    return (_db.select(_db.bikeProfiles)
          ..orderBy([(t) => OrderingTerm.asc(t.id)])
          ..limit(1))
        .getSingleOrNull();
  }

  Stream<List<BikeOdometerCheckpointEntry>> watchCheckpoints(int bikeId) {
    return (_db.select(_db.bikeOdometerCheckpoints)
          ..where((t) => t.bikeId.equals(bikeId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.readingAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .watch();
  }

  Future<List<BikeOdometerCheckpointEntry>> getCheckpoints(int bikeId) {
    return (_db.select(_db.bikeOdometerCheckpoints)
          ..where((t) => t.bikeId.equals(bikeId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.readingAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Stream<List<BikeGpsRideEntry>> watchGpsRides(int bikeId) {
    return (_db.select(_db.bikeGpsRides)
          ..where((t) => t.bikeId.equals(bikeId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.endedAt),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .watch();
  }

  Future<List<BikeGpsRideEntry>> getGpsRides(int bikeId) {
    return (_db.select(_db.bikeGpsRides)
          ..where((t) => t.bikeId.equals(bikeId))
          ..orderBy([
            (t) => OrderingTerm.asc(t.endedAt),
            (t) => OrderingTerm.asc(t.id),
          ]))
        .get();
  }

  Stream<List<BikeMaintenanceScheduleEntry>> watchMaintenanceSchedules(
    int bikeId,
  ) {
    return (_db.select(_db.bikeMaintenanceSchedules)
          ..where((t) => t.bikeId.equals(bikeId) & t.isArchived.equals(false))
          ..orderBy([(t) => OrderingTerm.asc(t.id)]))
        .watch();
  }

  Stream<List<BikeMaintenanceLogEntry>> watchMaintenanceLogs(int bikeId) {
    return (_db.select(_db.bikeMaintenanceLogs)
          ..where((t) => t.bikeId.equals(bikeId))
          ..orderBy([
            (t) => OrderingTerm.desc(t.serviceDate),
            (t) => OrderingTerm.desc(t.id),
          ]))
        .watch();
  }

  /// First-time My Bike setup requiring an explicit initial odometer baseline.
  /// Never assumes 0 km; schedules the first reminder 7 days later by default.
  Future<BikeProfileEntry> setupInitialOdometer({
    required double initialOdometerKm,
    String name = 'My Bike',
    String? plateNumber,
    DateTime? readingAt,
    bool reminderEnabled = true,
    int reminderHour = 9,
    int reminderMinute = 0,
    int reminderFrequencyDays = 7,
    int snoozeHours = 24,
  }) async {
    if (!initialOdometerKm.isFinite ||
        initialOdometerKm < 0 ||
        initialOdometerKm > MyBikeCalculator.maxReasonableOdometerKm) {
      throw ArgumentError(
        'Initial odometer reading must be a valid number >= 0.',
      );
    }

    final cleanName = name.trim().isEmpty ? 'My Bike' : name.trim();
    final cleanPlate = plateNumber?.trim().isEmpty == true
        ? null
        : plateNumber?.trim();
    final roundedKm = BikeMetricsFormatter.roundKm(initialOdometerKm);
    final timestamp = PulseFinancialMath.toLocalTimestamp(
      readingAt ?? DateTime.now(),
    );
    final safeFrequency = reminderFrequencyDays < 1 ? 7 : reminderFrequencyDays;
    final nextReminderAt = reminderEnabled
        ? MyBikeCalculator.computeNextReminderAt(
            referenceCheckpointAt: timestamp,
            frequencyDays: safeFrequency,
            reminderHour: reminderHour,
            reminderMinute: reminderMinute,
          )
        : null;

    final profile = await _db.transaction(() async {
      final existing = await getPrimaryBike();
      if (existing != null) {
        throw StateError(
          'My Bike is already configured. Use recalibration instead.',
        );
      }

      final bikeId = await _db
          .into(_db.bikeProfiles)
          .insert(
            BikeProfilesCompanion.insert(
              name: Value(cleanName),
              plateNumber: Value(cleanPlate),
              initialOdometerKm: roundedKm,
              initialReadingAt: timestamp,
              currentConfirmedOdometerKm: roundedKm,
              lastConfirmedOdometerKm: roundedKm,
              lastCheckpointAt: timestamp,
              reminderEnabled: Value(reminderEnabled),
              reminderHour: Value(reminderHour.clamp(0, 23)),
              reminderMinute: Value(reminderMinute.clamp(0, 59)),
              reminderFrequencyDays: Value(safeFrequency),
              snoozeHours: Value(snoozeHours.clamp(1, 168)),
              nextReminderAt: Value(nextReminderAt),
              createdAt: Value(timestamp),
              updatedAt: Value(timestamp),
            ),
          );

      await _db
          .into(_db.bikeOdometerCheckpoints)
          .insert(
            BikeOdometerCheckpointsCompanion.insert(
              bikeId: bikeId,
              previousReadingKm: roundedKm,
              newReadingKm: roundedKm,
              distanceDeltaKm: 0.0,
              readingAt: timestamp,
              source: OdometerCheckpointSource.initialSetup.storageKey,
              dedupKey: Value('initial:$bikeId'),
              note: const Value('Initial motorcycle odometer baseline'),
              createdAt: Value(timestamp),
            ),
          );

      return (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();
    });

    if (reminderEnabled && nextReminderAt != null) {
      await _scheduler.scheduleOdometerReminder(
        scheduledAt: nextReminderAt,
        now: timestamp,
      );
    } else {
      await _scheduler.cancelOdometerReminder();
    }

    return profile;
  }

  /// Safely edits / recalibrates the initial baseline reading while appending
  /// an auditable calibration record without deleting previous history.
  Future<BikeProfileEntry> recalibrateInitialOdometer({
    required int bikeId,
    required double newInitialOdometerKm,
    String? name,
    String? plateNumber,
    String? note,
    DateTime? now,
  }) async {
    if (!newInitialOdometerKm.isFinite ||
        newInitialOdometerKm < 0 ||
        newInitialOdometerKm > MyBikeCalculator.maxReasonableOdometerKm) {
      throw ArgumentError('Odometer reading must be a valid number >= 0.');
    }

    final timestamp = PulseFinancialMath.toLocalTimestamp(
      now ?? DateTime.now(),
    );
    final roundedKm = BikeMetricsFormatter.roundKm(newInitialOdometerKm);

    final result = await _db.transaction(() async {
      final profile = await (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();

      final checkpoints = await getCheckpoints(bikeId);
      final hasWeeklyCheckpoint = checkpoints.any(
        (cp) =>
            cp.source == OdometerCheckpointSource.weeklyManual.storageKey ||
            cp.source == OdometerCheckpointSource.monthEndManual.storageKey,
      );

      final previousInitial = profile.initialOdometerKm;
      final newCurrentConfirmed = hasWeeklyCheckpoint
          ? profile.currentConfirmedOdometerKm
          : roundedKm;
      final newLastConfirmed = hasWeeklyCheckpoint
          ? profile.lastConfirmedOdometerKm
          : roundedKm;

      await (_db.update(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).write(
        BikeProfilesCompanion(
          name: name == null || name.trim().isEmpty
              ? const Value.absent()
              : Value(name.trim()),
          plateNumber: plateNumber == null
              ? const Value.absent()
              : Value(plateNumber.trim().isEmpty ? null : plateNumber.trim()),
          initialOdometerKm: Value(roundedKm),
          currentConfirmedOdometerKm: Value(newCurrentConfirmed),
          lastConfirmedOdometerKm: Value(newLastConfirmed),
          updatedAt: Value(timestamp),
        ),
      );

      await _db
          .into(_db.bikeOdometerCheckpoints)
          .insert(
            BikeOdometerCheckpointsCompanion.insert(
              bikeId: bikeId,
              previousReadingKm: previousInitial,
              newReadingKm: roundedKm,
              distanceDeltaKm: 0.0,
              readingAt: timestamp,
              source: OdometerCheckpointSource.manualCalibration.storageKey,
              dedupKey: Value(
                'calibration:$bikeId:${timestamp.microsecondsSinceEpoch}',
              ),
              note: Value(
                note?.trim().isNotEmpty == true
                    ? note!.trim()
                    : 'Initial baseline recalibrated from '
                          '${BikeMetricsFormatter.formatKm(previousInitial)} to '
                          '${BikeMetricsFormatter.formatKm(roundedKm)}',
              ),
              createdAt: Value(timestamp),
            ),
          );

      final updated = await (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();

      final evals = await _recalculateMaintenanceInTx(
        bikeId: bikeId,
        confirmedOdometerKm: updated.currentConfirmedOdometerKm,
        lastCheckpointAt: updated.lastCheckpointAt,
        now: timestamp,
      );

      return (profile: updated, evals: evals);
    });

    await _syncMaintenanceNotifications(result.evals, now: timestamp);
    return result.profile;
  }

  /// Records a confirmed manual odometer checkpoint (weekly or month-end).
  ///
  /// Rejects negative values and unexplained decreases. Prevents duplicates,
  /// preserves all historical checkpoints, updates maintenance schedules, and
  /// reschedules the next reminder 7 days (or configured frequency) later.
  Future<OdometerCheckpointCommitResult> recordOdometerCheckpoint({
    required int bikeId,
    required double newReadingKm,
    OdometerCheckpointSource source = OdometerCheckpointSource.weeklyManual,
    DateTime? readingAt,
    String? note,
    String? dedupKey,
  }) async {
    if (!newReadingKm.isFinite ||
        newReadingKm < 0 ||
        newReadingKm > MyBikeCalculator.maxReasonableOdometerKm) {
      throw ArgumentError('Odometer reading must be a valid number >= 0.');
    }

    final timestamp = PulseFinancialMath.toLocalTimestamp(
      readingAt ?? DateTime.now(),
    );
    final roundedNew = BikeMetricsFormatter.roundKm(newReadingKm);

    final effectiveDedupKey =
        dedupKey ??
        'cp:$bikeId:${source.storageKey}:${roundedNew.toStringAsFixed(2)}:'
            '${timestamp.year}-${timestamp.month}-${timestamp.day}-'
            '${timestamp.hour}-${timestamp.minute}';

    final commit = await _db.transaction(() async {
      final existingDup = await (_db.select(
        _db.bikeOdometerCheckpoints,
      )..where((t) => t.dedupKey.equals(effectiveDedupKey))).getSingleOrNull();
      if (existingDup != null) {
        throw const DuplicateOdometerCheckpointException();
      }

      // Guard against duplicate submissions with identical reading and source
      // within a 60-second window even when callers omit or vary dedupKey.
      final windowStart = timestamp.subtract(const Duration(seconds: 60));
      final windowEnd = timestamp.add(const Duration(seconds: 60));
      final recentSame =
          await (_db.select(_db.bikeOdometerCheckpoints)..where(
                (t) =>
                    t.bikeId.equals(bikeId) &
                    t.source.equals(source.storageKey) &
                    t.newReadingKm.equals(roundedNew) &
                    t.readingAt.isBiggerOrEqualValue(windowStart) &
                    t.readingAt.isSmallerOrEqualValue(windowEnd),
              ))
              .get();
      if (recentSame.isNotEmpty) {
        throw const DuplicateOdometerCheckpointException();
      }

      final profile = await (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();

      final previousConfirmed = profile.currentConfirmedOdometerKm;
      if (roundedNew < previousConfirmed) {
        throw OdometerRequiresCorrectionException(
          'New reading (${BikeMetricsFormatter.formatKm(roundedNew)}) is lower '
          'than previous confirmed odometer '
          '(${BikeMetricsFormatter.formatKm(previousConfirmed)}). '
          'Use the explicit correction workflow instead.',
        );
      }

      final delta = MyBikeCalculator.computeAuthoritativeDelta(
        previousConfirmedKm: previousConfirmed,
        newConfirmedKm: roundedNew,
      );

      final checkpointId = await _db
          .into(_db.bikeOdometerCheckpoints)
          .insert(
            BikeOdometerCheckpointsCompanion.insert(
              bikeId: bikeId,
              previousReadingKm: previousConfirmed,
              newReadingKm: roundedNew,
              distanceDeltaKm: delta,
              readingAt: timestamp,
              source: source.storageKey,
              dedupKey: Value(effectiveDedupKey),
              note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
              createdAt: Value(timestamp),
            ),
          );

      final nextReminderAt = profile.reminderEnabled
          ? MyBikeCalculator.computeNextReminderAt(
              referenceCheckpointAt: timestamp,
              frequencyDays: profile.reminderFrequencyDays,
              reminderHour: profile.reminderHour,
              reminderMinute: profile.reminderMinute,
              now: timestamp,
            )
          : null;

      await (_db.update(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).write(
        BikeProfilesCompanion(
          lastConfirmedOdometerKm: Value(previousConfirmed),
          currentConfirmedOdometerKm: Value(roundedNew),
          lastCheckpointAt: Value(timestamp),
          nextReminderAt: Value(nextReminderAt),
          updatedAt: Value(timestamp),
        ),
      );

      final checkpoint = await (_db.select(
        _db.bikeOdometerCheckpoints,
      )..where((t) => t.id.equals(checkpointId))).getSingle();
      final updatedProfile = await (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();

      final evals = await _recalculateMaintenanceInTx(
        bikeId: bikeId,
        confirmedOdometerKm: updatedProfile.currentConfirmedOdometerKm,
        lastCheckpointAt: updatedProfile.lastCheckpointAt,
        now: timestamp,
      );

      return OdometerCheckpointCommitResult(
        checkpoint: checkpoint,
        updatedProfile: updatedProfile,
        maintenanceEvaluations: evals,
        nextReminderAt: nextReminderAt,
      );
    });

    if (commit.updatedProfile.reminderEnabled &&
        commit.nextReminderAt != null) {
      await _scheduler.scheduleOdometerReminder(
        scheduledAt: commit.nextReminderAt!,
        now: timestamp,
      );
    }
    await _syncMaintenanceNotifications(
      commit.maintenanceEvaluations,
      now: timestamp,
    );

    return commit;
  }

  /// Explicit, auditable correction workflow for odometer replacement,
  /// odometer rollover, previous entry mistake, or dashboard swap.
  ///
  /// Never rewrites or deletes prior checkpoints.
  Future<OdometerCheckpointCommitResult> recordOdometerCorrection({
    required int bikeId,
    required double newReadingKm,
    required OdometerCorrectionReason reason,
    double? rolloverMaxKm,
    String? note,
    DateTime? readingAt,
  }) async {
    if (!newReadingKm.isFinite ||
        newReadingKm < 0 ||
        newReadingKm > MyBikeCalculator.maxReasonableOdometerKm) {
      throw ArgumentError('Corrected odometer reading must be >= 0.');
    }

    final timestamp = PulseFinancialMath.toLocalTimestamp(
      readingAt ?? DateTime.now(),
    );
    final roundedNew = BikeMetricsFormatter.roundKm(newReadingKm);

    final commit = await _db.transaction(() async {
      final profile = await (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();
      final previousConfirmed = profile.currentConfirmedOdometerKm;

      final double delta;
      if (reason == OdometerCorrectionReason.odometerRollover &&
          rolloverMaxKm != null) {
        delta = MyBikeCalculator.computeRolloverDelta(
          previousConfirmedKm: previousConfirmed,
          newReadingKm: roundedNew,
          rolloverMaxKm: rolloverMaxKm,
        );
      } else {
        delta = 0.0;
      }

      final auditNote = note?.trim().isNotEmpty == true
          ? '${reason.label}: ${note!.trim()}'
          : reason.label;

      final checkpointId = await _db
          .into(_db.bikeOdometerCheckpoints)
          .insert(
            BikeOdometerCheckpointsCompanion.insert(
              bikeId: bikeId,
              previousReadingKm: previousConfirmed,
              newReadingKm: roundedNew,
              distanceDeltaKm: delta,
              readingAt: timestamp,
              source: reason.source.storageKey,
              dedupKey: Value(
                'correction:$bikeId:${reason.source.storageKey}:'
                '${timestamp.microsecondsSinceEpoch}',
              ),
              note: Value(auditNote),
              createdAt: Value(timestamp),
            ),
          );

      final nextReminderAt = profile.reminderEnabled
          ? MyBikeCalculator.computeNextReminderAt(
              referenceCheckpointAt: timestamp,
              frequencyDays: profile.reminderFrequencyDays,
              reminderHour: profile.reminderHour,
              reminderMinute: profile.reminderMinute,
              now: timestamp,
            )
          : null;

      await (_db.update(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).write(
        BikeProfilesCompanion(
          lastConfirmedOdometerKm: Value(previousConfirmed),
          currentConfirmedOdometerKm: Value(roundedNew),
          lastCheckpointAt: Value(timestamp),
          nextReminderAt: Value(nextReminderAt),
          updatedAt: Value(timestamp),
        ),
      );

      final checkpoint = await (_db.select(
        _db.bikeOdometerCheckpoints,
      )..where((t) => t.id.equals(checkpointId))).getSingle();
      final updatedProfile = await (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();

      final evals = await _recalculateMaintenanceInTx(
        bikeId: bikeId,
        confirmedOdometerKm: updatedProfile.currentConfirmedOdometerKm,
        lastCheckpointAt: updatedProfile.lastCheckpointAt,
        now: timestamp,
      );

      return OdometerCheckpointCommitResult(
        checkpoint: checkpoint,
        updatedProfile: updatedProfile,
        maintenanceEvaluations: evals,
        nextReminderAt: nextReminderAt,
      );
    });

    if (commit.updatedProfile.reminderEnabled &&
        commit.nextReminderAt != null) {
      await _scheduler.scheduleOdometerReminder(
        scheduledAt: commit.nextReminderAt!,
        now: timestamp,
      );
    }
    await _syncMaintenanceNotifications(
      commit.maintenanceEvaluations,
      now: timestamp,
    );

    return commit;
  }

  /// Updates reminder preferences (enabled, time, frequency, snooze duration)
  /// and reschedules or cancels the local odometer notification accordingly.
  Future<BikeProfileEntry> updateReminderSettings({
    required int bikeId,
    required bool reminderEnabled,
    required int reminderHour,
    required int reminderMinute,
    required int reminderFrequencyDays,
    required int snoozeHours,
    DateTime? now,
  }) async {
    final current = PulseFinancialMath.toLocalTimestamp(now ?? DateTime.now());
    final safeFrequency = reminderFrequencyDays < 1 ? 7 : reminderFrequencyDays;
    final safeHour = reminderHour.clamp(0, 23);
    final safeMinute = reminderMinute.clamp(0, 59);
    final safeSnooze = snoozeHours.clamp(1, 168);

    final updated = await _db.transaction(() async {
      final profile = await (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();

      final nextReminderAt = reminderEnabled
          ? MyBikeCalculator.computeNextReminderAt(
              referenceCheckpointAt: profile.lastCheckpointAt,
              frequencyDays: safeFrequency,
              reminderHour: safeHour,
              reminderMinute: safeMinute,
              now: current,
            )
          : null;

      await (_db.update(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).write(
        BikeProfilesCompanion(
          reminderEnabled: Value(reminderEnabled),
          reminderHour: Value(safeHour),
          reminderMinute: Value(safeMinute),
          reminderFrequencyDays: Value(safeFrequency),
          snoozeHours: Value(safeSnooze),
          nextReminderAt: Value(nextReminderAt),
          updatedAt: Value(current),
        ),
      );

      return (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();
    });

    if (updated.reminderEnabled && updated.nextReminderAt != null) {
      await _scheduler.scheduleOdometerReminder(
        scheduledAt: updated.nextReminderAt!,
        now: current,
      );
    } else {
      await _scheduler.cancelOdometerReminder();
    }

    return updated;
  }

  /// Snoozes the upcoming/overdue odometer reminder by [overrideHours] (or the
  /// bike's configured `snoozeHours`) without resetting the odometer baseline.
  Future<DateTime?> snoozeOdometerReminder({
    required int bikeId,
    int? overrideHours,
    DateTime? now,
  }) async {
    final current = PulseFinancialMath.toLocalTimestamp(now ?? DateTime.now());
    final profile = await (_db.select(
      _db.bikeProfiles,
    )..where((t) => t.id.equals(bikeId))).getSingle();
    if (!profile.reminderEnabled) return null;

    final hours = (overrideHours ?? profile.snoozeHours).clamp(1, 168);
    final snoozedUntil = current.add(Duration(hours: hours));

    await (_db.update(
      _db.bikeProfiles,
    )..where((t) => t.id.equals(bikeId))).write(
      BikeProfilesCompanion(
        nextReminderAt: Value(snoozedUntil),
        updatedAt: Value(current),
      ),
    );

    await _scheduler.scheduleOdometerReminder(
      scheduledAt: snoozedUntil,
      now: current,
    );
    return snoozedUntil;
  }

  /// Resyncs persisted My Bike reminder on app startup without duplicating
  /// notifications or requesting location permissions.
  Future<void> resyncReminders({DateTime? now}) async {
    final profile = await getPrimaryBike();
    if (profile == null) return;
    final current = PulseFinancialMath.toLocalTimestamp(now ?? DateTime.now());
    if (profile.reminderEnabled && profile.nextReminderAt != null) {
      if (profile.nextReminderAt!.isAfter(current)) {
        await _scheduler.scheduleOdometerReminder(
          scheduledAt: profile.nextReminderAt!,
          now: current,
        );
      }
    } else {
      await _scheduler.cancelOdometerReminder();
    }
  }

  /// Persists a supplementary GPS ride session. Never alters confirmed
  /// odometer readings or checkpoints.
  Future<BikeGpsRideEntry> saveGpsRide({
    required int bikeId,
    required DateTime startedAt,
    required DateTime endedAt,
    required double distanceKm,
    required int durationSeconds,
    int pointCount = 0,
    String? note,
  }) async {
    if (!distanceKm.isFinite || distanceKm < 0) {
      throw ArgumentError('GPS ride distance must be >= 0.');
    }
    final localStart = PulseFinancialMath.toLocalTimestamp(startedAt);
    final localEnd = PulseFinancialMath.toLocalTimestamp(endedAt);
    final safeDuration = durationSeconds < 0 ? 0 : durationSeconds;

    final id = await _db
        .into(_db.bikeGpsRides)
        .insert(
          BikeGpsRidesCompanion.insert(
            bikeId: bikeId,
            startedAt: localStart,
            endedAt: localEnd,
            distanceKm: BikeMetricsFormatter.roundKm(distanceKm),
            durationSeconds: safeDuration,
            pointCount: Value(pointCount < 0 ? 0 : pointCount),
            note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
            createdAt: Value(localEnd),
          ),
        );

    return (_db.select(
      _db.bikeGpsRides,
    )..where((t) => t.id.equals(id))).getSingle();
  }

  /// Creates a kilometer-based, time-based, or combined maintenance schedule.
  Future<BikeMaintenanceScheduleEntry> createMaintenanceSchedule({
    required int bikeId,
    required String title,
    double? intervalKm,
    int? intervalDays,
    double warningBeforeKm = 200.0,
    int warningBeforeDays = 7,
    double? lastServiceOdometerKm,
    DateTime? lastServiceAt,
    bool reminderEnabled = true,
    DateTime? now,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) {
      throw ArgumentError('Maintenance item title cannot be empty.');
    }
    if ((intervalKm == null || intervalKm <= 0) &&
        (intervalDays == null || intervalDays <= 0)) {
      throw ArgumentError(
        'Provide a kilometer interval, a time interval, or both.',
      );
    }

    final current = PulseFinancialMath.toLocalTimestamp(now ?? DateTime.now());

    final result = await _db.transaction(() async {
      final profile = await (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(bikeId))).getSingle();

      final effectiveLastKm = intervalKm != null && intervalKm > 0
          ? BikeMetricsFormatter.roundKm(
              lastServiceOdometerKm ?? profile.currentConfirmedOdometerKm,
            )
          : null;
      final effectiveLastDate = intervalDays != null && intervalDays > 0
          ? PulseFinancialMath.toLocalTimestamp(lastServiceAt ?? current)
          : null;

      final nextDueKm = effectiveLastKm != null && intervalKm != null
          ? BikeMetricsFormatter.roundKm(effectiveLastKm + intervalKm)
          : null;
      final nextDueAt = effectiveLastDate != null && intervalDays != null
          ? DateTime(
              effectiveLastDate.year,
              effectiveLastDate.month,
              effectiveLastDate.day + intervalDays,
              effectiveLastDate.hour,
              effectiveLastDate.minute,
            )
          : null;

      final id = await _db
          .into(_db.bikeMaintenanceSchedules)
          .insert(
            BikeMaintenanceSchedulesCompanion.insert(
              bikeId: bikeId,
              title: cleanTitle,
              intervalKm: Value(
                intervalKm != null && intervalKm > 0
                    ? BikeMetricsFormatter.roundKm(intervalKm)
                    : null,
              ),
              intervalDays: Value(
                intervalDays != null && intervalDays > 0 ? intervalDays : null,
              ),
              warningBeforeKm: Value(warningBeforeKm.clamp(0.0, 50000.0)),
              warningBeforeDays: Value(warningBeforeDays.clamp(0, 365)),
              lastServiceOdometerKm: Value(effectiveLastKm),
              lastServiceAt: Value(effectiveLastDate),
              nextDueOdometerKm: Value(nextDueKm),
              nextDueAt: Value(nextDueAt),
              reminderEnabled: Value(reminderEnabled),
              createdAt: Value(current),
              updatedAt: Value(current),
            ),
          );

      final evals = await _recalculateMaintenanceInTx(
        bikeId: bikeId,
        confirmedOdometerKm: profile.currentConfirmedOdometerKm,
        lastCheckpointAt: profile.lastCheckpointAt,
        now: current,
      );

      final created = await (_db.select(
        _db.bikeMaintenanceSchedules,
      )..where((t) => t.id.equals(id))).getSingle();
      return (schedule: created, evals: evals);
    });

    await _syncMaintenanceNotifications(result.evals, now: current);
    return result.schedule;
  }

  /// Marks a maintenance schedule as completed at [serviceOdometerKm] and
  /// [serviceDate], logs the immutable service history record, and
  /// recalculates the next service odometer and date.
  Future<BikeMaintenanceScheduleEntry> completeMaintenanceService({
    required int scheduleId,
    required double serviceOdometerKm,
    DateTime? serviceDate,
    int? costAmount,
    String? note,
  }) async {
    if (!serviceOdometerKm.isFinite || serviceOdometerKm < 0) {
      throw ArgumentError('Service odometer reading must be >= 0.');
    }

    final completedAt = PulseFinancialMath.toLocalTimestamp(
      serviceDate ?? DateTime.now(),
    );
    final roundedKm = BikeMetricsFormatter.roundKm(serviceOdometerKm);

    final result = await _db.transaction(() async {
      final schedule = await (_db.select(
        _db.bikeMaintenanceSchedules,
      )..where((t) => t.id.equals(scheduleId))).getSingle();
      final profile = await (_db.select(
        _db.bikeProfiles,
      )..where((t) => t.id.equals(schedule.bikeId))).getSingle();

      await _db
          .into(_db.bikeMaintenanceLogs)
          .insert(
            BikeMaintenanceLogsCompanion.insert(
              scheduleId: schedule.id,
              bikeId: schedule.bikeId,
              serviceOdometerKm: roundedKm,
              serviceDate: completedAt,
              costAmount: Value(costAmount),
              note: Value(note?.trim().isEmpty == true ? null : note?.trim()),
              createdAt: Value(completedAt),
            ),
          );

      final nextDueKm = schedule.intervalKm != null
          ? BikeMetricsFormatter.roundKm(roundedKm + schedule.intervalKm!)
          : null;
      final nextDueAt = schedule.intervalDays != null
          ? DateTime(
              completedAt.year,
              completedAt.month,
              completedAt.day + schedule.intervalDays!,
              completedAt.hour,
              completedAt.minute,
            )
          : null;

      await (_db.update(
        _db.bikeMaintenanceSchedules,
      )..where((t) => t.id.equals(scheduleId))).write(
        BikeMaintenanceSchedulesCompanion(
          lastServiceOdometerKm: Value(roundedKm),
          lastServiceAt: Value(completedAt),
          nextDueOdometerKm: Value(nextDueKm),
          nextDueAt: Value(nextDueAt),
          lastNotifiedStatus: const Value(null),
          lastNotifiedAt: const Value(null),
          updatedAt: Value(completedAt),
        ),
      );

      final evals = await _recalculateMaintenanceInTx(
        bikeId: schedule.bikeId,
        confirmedOdometerKm: profile.currentConfirmedOdometerKm,
        lastCheckpointAt: profile.lastCheckpointAt,
        now: completedAt,
      );

      final updated = await (_db.select(
        _db.bikeMaintenanceSchedules,
      )..where((t) => t.id.equals(scheduleId))).getSingle();

      return (schedule: updated, evals: evals);
    });

    await _syncMaintenanceNotifications(result.evals, now: completedAt);
    return result.schedule;
  }

  Future<void> archiveMaintenanceSchedule(int scheduleId) async {
    await (_db.update(
      _db.bikeMaintenanceSchedules,
    )..where((t) => t.id.equals(scheduleId))).write(
      BikeMaintenanceSchedulesCompanion(
        isArchived: const Value(true),
        updatedAt: Value(DateTime.now()),
      ),
    );
    await _scheduler.cancelMaintenanceReminder(scheduleId);
  }

  /// Recalculates every active maintenance schedule for [bikeId] inside an
  /// active SQLite transaction and returns only evaluations that changed
  /// urgency status or need notification review.
  Future<List<MaintenanceEvaluation>> _recalculateMaintenanceInTx({
    required int bikeId,
    required double confirmedOdometerKm,
    required DateTime lastCheckpointAt,
    required DateTime now,
  }) async {
    final schedules =
        await (_db.select(_db.bikeMaintenanceSchedules)..where(
              (t) => t.bikeId.equals(bikeId) & t.isArchived.equals(false),
            ))
            .get();
    if (schedules.isEmpty) return const <MaintenanceEvaluation>[];

    final recentRides =
        await (_db.select(_db.bikeGpsRides)..where(
              (t) =>
                  t.bikeId.equals(bikeId) &
                  t.endedAt.isBiggerThanValue(lastCheckpointAt),
            ))
            .get();
    final gpsSinceCheckpoint = recentRides.fold<double>(
      0.0,
      (sum, r) => sum + r.distanceKm,
    );

    final evaluations = <MaintenanceEvaluation>[];
    for (final s in schedules) {
      final eval = MyBikeCalculator.evaluateMaintenance(
        scheduleId: s.id,
        title: s.title,
        confirmedOdometerKm: confirmedOdometerKm,
        gpsDistanceSinceLastCheckpointKm: gpsSinceCheckpoint,
        intervalKm: s.intervalKm,
        intervalDays: s.intervalDays,
        warningBeforeKm: s.warningBeforeKm,
        warningBeforeDays: s.warningBeforeDays,
        lastServiceOdometerKm: s.lastServiceOdometerKm,
        lastServiceAt: s.lastServiceAt,
        reminderEnabled: s.reminderEnabled,
        now: now,
      );
      evaluations.add(eval);

      if (s.cachedStatus != eval.status.storageKey ||
          s.nextDueOdometerKm != eval.nextDueOdometerKm ||
          s.nextDueAt != eval.nextDueAt) {
        await (_db.update(
          _db.bikeMaintenanceSchedules,
        )..where((t) => t.id.equals(s.id))).write(
          BikeMaintenanceSchedulesCompanion(
            cachedStatus: Value(eval.status.storageKey),
            nextDueOdometerKm: Value(eval.nextDueOdometerKm),
            nextDueAt: Value(eval.nextDueAt),
            updatedAt: Value(now),
          ),
        );
      }
    }
    return evaluations;
  }

  /// Dispatches maintenance alerts only when an item enters or escalates to
  /// `upcoming` / `due` / `overdue`, preventing duplicate notifications.
  Future<void> _syncMaintenanceNotifications(
    List<MaintenanceEvaluation> evaluations, {
    required DateTime now,
  }) async {
    for (final eval in evaluations) {
      final row = await (_db.select(
        _db.bikeMaintenanceSchedules,
      )..where((t) => t.id.equals(eval.scheduleId))).getSingleOrNull();
      if (row == null) continue;

      if (!eval.reminderEnabled || !eval.status.needsAttention) {
        await _scheduler.cancelMaintenanceReminder(eval.scheduleId);
        continue;
      }

      if (row.lastNotifiedStatus == eval.status.storageKey) {
        // Already notified for this exact status — avoid duplicate alerts.
        continue;
      }

      final scheduled = await _scheduler.scheduleMaintenanceReminder(
        evaluation: eval,
        now: now,
      );
      if (scheduled) {
        await (_db.update(
          _db.bikeMaintenanceSchedules,
        )..where((t) => t.id.equals(eval.scheduleId))).write(
          BikeMaintenanceSchedulesCompanion(
            lastNotifiedStatus: Value(eval.status.storageKey),
            lastNotifiedAt: Value(now),
          ),
        );
      }
    }
  }
}
