import 'dart:math' as math;

import '../../../core/finance/pulse_financial_math.dart';
import 'my_bike_models.dart';

/// Pure, deterministic calculation engine for My Bike authoritative odometer
/// checkpoints, GPS reconciliation, weekly/monthly recaps, and maintenance.
///
/// Key invariants:
/// 1. Manual odometer checkpoints are the sole authoritative source of truth.
/// 2. GPS distance is NEVER added to odometer-confirmed distance.
/// 3. Historical GPS rides are NEVER altered or fabricated.
/// 4. Calendar-month totals are NEVER fabricated via proportional splitting.
abstract final class MyBikeCalculator {
  static const double maxReasonableOdometerKm = 9999999.99;

  /// Parses a user-entered odometer reading supporting `.` or `,` decimal
  /// separator (for example `12780.5` or `12780,5`) while rejecting empty,
  /// negative, NaN, or non-numeric strings.
  static double? parseOdometerInput(String raw) {
    final cleaned = raw.trim().replaceAll(' ', '');
    if (cleaned.isEmpty) return null;

    String normalized = cleaned;
    final hasComma = normalized.contains(',');
    final hasDot = normalized.contains('.');

    if (hasComma && hasDot) {
      // Treat whichever appears last as decimal separator and strip the other
      // as thousands grouping.
      if (normalized.lastIndexOf(',') > normalized.lastIndexOf('.')) {
        normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
      } else {
        normalized = normalized.replaceAll(',', '');
      }
    } else if (hasComma) {
      final parts = normalized.split(',');
      if (parts.length == 2 && parts[1].length <= 2) {
        normalized = '${parts[0]}.${parts[1]}';
      } else if (parts.length >= 2 &&
          parts.skip(1).every((part) => part.length == 3)) {
        normalized = parts.join();
      } else {
        return null;
      }
    }

    final parsed = double.tryParse(normalized);
    if (parsed == null || !parsed.isFinite) return null;
    return BikeMetricsFormatter.roundKm(parsed);
  }

  /// Validates an initial baseline odometer input.
  /// Rejects empty, invalid numeric, and negative readings.
  static OdometerValidationResult validateInitialOdometer(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) {
      return const OdometerValidationResult(
        status: OdometerValidationStatus.invalidInput,
        errorMessage: 'Enter your motorcycle\'s current odometer reading.',
      );
    }

    final parsed = parseOdometerInput(trimmed);
    if (parsed == null) {
      return const OdometerValidationResult(
        status: OdometerValidationStatus.invalidInput,
        errorMessage: 'Enter a valid numeric odometer reading (e.g. 12500).',
      );
    }

    if (parsed < 0) {
      return const OdometerValidationResult(
        status: OdometerValidationStatus.invalidInput,
        errorMessage: 'Odometer reading cannot be negative.',
      );
    }

    if (parsed > maxReasonableOdometerKm) {
      return const OdometerValidationResult(
        status: OdometerValidationStatus.invalidInput,
        errorMessage: 'Odometer reading exceeds the supported limit.',
      );
    }

    return OdometerValidationResult(
      status: OdometerValidationStatus.valid,
      parsedValueKm: parsed,
      deltaKm: 0.0,
    );
  }

  /// Validates a regular odometer checkpoint reading against
  /// [previousConfirmedKm].
  ///
  /// Readings lower than [previousConfirmedKm] are NEVER silently accepted;
  /// they return [OdometerValidationStatus.requiresCorrection].
  static OdometerValidationResult validateCheckpointReading({
    required String rawInput,
    required double previousConfirmedKm,
  }) {
    final base = validateInitialOdometer(rawInput);
    if (!base.isValid) return base;

    final parsed = base.parsedValueKm!;
    final delta = computeAuthoritativeDelta(
      previousConfirmedKm: previousConfirmedKm,
      newConfirmedKm: parsed,
    );

    if (parsed < previousConfirmedKm) {
      return OdometerValidationResult(
        status: OdometerValidationStatus.requiresCorrection,
        parsedValueKm: parsed,
        deltaKm: delta,
        errorMessage:
            'New reading (${BikeMetricsFormatter.formatKm(parsed)}) is lower '
            'than the last confirmed odometer '
            '(${BikeMetricsFormatter.formatKm(previousConfirmedKm)}). '
            'Use the correction workflow if the odometer was replaced, '
            'rolled over, or entered incorrectly.',
      );
    }

    return OdometerValidationResult(
      status: OdometerValidationStatus.valid,
      parsedValueKm: parsed,
      deltaKm: delta,
    );
  }

  /// Authoritative distance formula:
  /// `Actual Distance = New Confirmed Odometer - Previous Confirmed Odometer`.
  static double computeAuthoritativeDelta({
    required double previousConfirmedKm,
    required double newConfirmedKm,
  }) {
    return BikeMetricsFormatter.roundKm(newConfirmedKm - previousConfirmedKm);
  }

  /// Computes rollover distance when the motorcycle odometer wraps past
  /// [rolloverMaxKm] (for example `99,999.9` or `100,000`) to [newReadingKm].
  static double computeRolloverDelta({
    required double previousConfirmedKm,
    required double newReadingKm,
    required double rolloverMaxKm,
  }) {
    if (rolloverMaxKm <= 0 || rolloverMaxKm < previousConfirmedKm) {
      throw ArgumentError(
        'Rollover maximum must be >= previous confirmed odometer.',
      );
    }
    return BikeMetricsFormatter.roundKm(
      (rolloverMaxKm - previousConfirmedKm) + newReadingKm,
    );
  }

  /// Computes the next scheduled local reminder date/time [frequencyDays] days
  /// after [referenceCheckpointAt] at the configured local [reminderHour] and
  /// [reminderMinute].
  static DateTime computeNextReminderAt({
    required DateTime referenceCheckpointAt,
    int frequencyDays = 7,
    int reminderHour = 9,
    int reminderMinute = 0,
    DateTime? now,
  }) {
    final localRef = PulseFinancialMath.toLocalTimestamp(referenceCheckpointAt);
    final safeDays = frequencyDays < 1 ? 7 : frequencyDays;
    final targetDate = DateTime(
      localRef.year,
      localRef.month,
      localRef.day + safeDays,
      reminderHour.clamp(0, 23),
      reminderMinute.clamp(0, 59),
    );

    if (now == null) return targetDate;
    final localNow = PulseFinancialMath.toLocalTimestamp(now);
    if (!targetDate.isAfter(localNow)) {
      // If a checkpoint was backdated in the past, still schedule forward at
      // the configured clock time rather than firing in the past.
      final candidateToday = DateTime(
        localNow.year,
        localNow.month,
        localNow.day,
        reminderHour.clamp(0, 23),
        reminderMinute.clamp(0, 59),
      );
      if (candidateToday.isAfter(localNow)) return candidateToday;
      return DateTime(
        localNow.year,
        localNow.month,
        localNow.day + 1,
        reminderHour.clamp(0, 23),
        reminderMinute.clamp(0, 59),
      );
    }
    return targetDate;
  }

  /// Computes supplementary GPS-recorded distance since [lastCheckpointAt].
  /// Used ONLY for clearly-labeled GPS estimates prior to the next manual
  /// checkpoint; NEVER added to authoritative checkpoint deltas.
  static double computeGpsDistanceSince({
    required Iterable<BikeGpsRideRecord> rides,
    required DateTime lastCheckpointAt,
  }) {
    final localCutoff = PulseFinancialMath.toLocalTimestamp(lastCheckpointAt);
    var total = 0.0;
    for (final ride in rides) {
      final rideEnd = PulseFinancialMath.toLocalTimestamp(ride.endedAt);
      if (rideEnd.isAfter(localCutoff) && ride.distanceKm > 0) {
        total += ride.distanceKm;
      }
    }
    return BikeMetricsFormatter.roundKm(total);
  }

  /// Computes clearly-labeled GPS estimated odometer reading:
  /// `confirmedOdometerKm + gpsDistanceSinceLastCheckpoint`.
  static double computeEstimatedOdometerKm({
    required double confirmedOdometerKm,
    required double gpsDistanceSinceLastCheckpointKm,
  }) {
    return BikeMetricsFormatter.roundKm(
      confirmedOdometerKm + math.max(0.0, gpsDistanceSinceLastCheckpointKm),
    );
  }

  /// Reconciles one interval between [startCheckpoint] and [endCheckpoint]
  /// against supplementary GPS rides whose [endedAt] falls in
  /// `(startCheckpoint.readingAt, endCheckpoint.readingAt]`.
  static GpsReconciliationInterval reconcileInterval({
    required OdometerCheckpointRecord startCheckpoint,
    required OdometerCheckpointRecord endCheckpoint,
    required Iterable<BikeGpsRideRecord> rides,
  }) {
    final startLocal = PulseFinancialMath.toLocalTimestamp(
      startCheckpoint.readingAt,
    );
    final endLocal = PulseFinancialMath.toLocalTimestamp(
      endCheckpoint.readingAt,
    );

    final confirmedDistance = BikeMetricsFormatter.roundKm(
      math.max(0.0, endCheckpoint.distanceDeltaKm),
    );

    var gpsDistance = 0.0;
    var rideCount = 0;
    var durationSeconds = 0;

    for (final ride in rides) {
      final rideEnd = PulseFinancialMath.toLocalTimestamp(ride.endedAt);
      if (rideEnd.isAfter(startLocal) && !rideEnd.isAfter(endLocal)) {
        gpsDistance += math.max(0.0, ride.distanceKm);
        rideCount++;
        durationSeconds += math.max(0, ride.durationSeconds);
      }
    }

    gpsDistance = BikeMetricsFormatter.roundKm(gpsDistance);
    final untracked = BikeMetricsFormatter.roundKm(
      math.max(0.0, confirmedDistance - gpsDistance),
    );
    final gpsExcess = BikeMetricsFormatter.roundKm(
      math.max(0.0, gpsDistance - confirmedDistance),
    );
    final calendarDays = math.max(
      0,
      PulseFinancialMath.calendarDayOffset(startLocal, endLocal),
    );

    return GpsReconciliationInterval(
      startCheckpointId: startCheckpoint.id,
      endCheckpointId: endCheckpoint.id,
      startAt: startLocal,
      endAt: endLocal,
      startOdometerKm: startCheckpoint.newReadingKm,
      endOdometerKm: endCheckpoint.newReadingKm,
      confirmedDistanceKm: confirmedDistance,
      gpsTrackedDistanceKm: gpsDistance,
      untrackedDistanceKm: untracked,
      gpsExcessDistanceKm: gpsExcess,
      gpsRideCount: rideCount,
      totalGpsDuration: Duration(seconds: durationSeconds),
      calendarDaysCovered: calendarDays,
    );
  }

  /// Builds consecutive reconciliation intervals from chronologically ordered
  /// checkpoints. Calibration/correction events that carry 0 distance delta
  /// still serve as boundary markers without fabricating distances.
  static List<GpsReconciliationInterval> buildReconciliationIntervals({
    required List<OdometerCheckpointRecord> checkpoints,
    required Iterable<BikeGpsRideRecord> rides,
  }) {
    if (checkpoints.length < 2) return const <GpsReconciliationInterval>[];
    final sorted = List<OdometerCheckpointRecord>.from(checkpoints)
      ..sort((a, b) {
        final cmp = a.readingAt.compareTo(b.readingAt);
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });

    final intervals = <GpsReconciliationInterval>[];
    for (var i = 1; i < sorted.length; i++) {
      final start = sorted[i - 1];
      final end = sorted[i];
      if (end.source == OdometerCheckpointSource.manualCalibration ||
          end.source == OdometerCheckpointSource.correctionMistake ||
          end.source == OdometerCheckpointSource.odometerReplacement ||
          end.source == OdometerCheckpointSource.dashboardChange) {
        // Explicit recalibration resets the baseline without claiming riding
        // distance for the adjustment itself.
        continue;
      }
      intervals.add(
        reconcileInterval(
          startCheckpoint: start,
          endCheckpoint: end,
          rides: rides,
        ),
      );
    }
    return intervals;
  }

  /// Builds the weekly recap from the most recent completed checkpoint
  /// interval, honestly labeling intervals longer than 7 days when a weekly
  /// checkpoint was missed.
  static BikeWeeklyRecap computeWeeklyRecap({
    required List<OdometerCheckpointRecord> checkpoints,
    required Iterable<BikeGpsRideRecord> rides,
  }) {
    final sorted = List<OdometerCheckpointRecord>.from(checkpoints)
      ..sort((a, b) {
        final cmp = a.readingAt.compareTo(b.readingAt);
        return cmp != 0 ? cmp : a.id.compareTo(b.id);
      });

    final latestCheckpointAt = sorted.isEmpty ? null : sorted.last.readingAt;
    final gpsSinceLatest = latestCheckpointAt == null
        ? 0.0
        : computeGpsDistanceSince(
            rides: rides,
            lastCheckpointAt: latestCheckpointAt,
          );

    final intervals = buildReconciliationIntervals(
      checkpoints: sorted,
      rides: rides,
    );

    if (intervals.isEmpty) {
      final sinceBaselineRides = latestCheckpointAt == null
          ? rides.toList(growable: false)
          : rides
                .where(
                  (r) => PulseFinancialMath.toLocalTimestamp(r.endedAt).isAfter(
                    PulseFinancialMath.toLocalTimestamp(latestCheckpointAt),
                  ),
                )
                .toList(growable: false);
      final totalSeconds = sinceBaselineRides.fold<int>(
        0,
        (sum, r) => sum + math.max(0, r.durationSeconds),
      );
      return BikeWeeklyRecap(
        hasCompletedInterval: false,
        isStandardSevenDayInterval: false,
        isExtendedInterval: false,
        intervalLabel: 'Awaiting first weekly checkpoint',
        confirmedDistanceKm: 0.0,
        gpsTrackedDistanceKm: gpsSinceLatest,
        untrackedDistanceKm: 0.0,
        gpsExcessDistanceKm: 0.0,
        gpsRideCount: sinceBaselineRides.length,
        totalGpsDuration: Duration(seconds: totalSeconds),
        startDate: latestCheckpointAt,
        endDate: null,
        calendarDaysCovered: 0,
        gpsDistanceSinceLatestCheckpointKm: gpsSinceLatest,
      );
    }

    final latest = intervals.last;
    final days = latest.calendarDaysCovered;
    final isSevenDay = days == 7;
    final isExtended = days > 7;

    final String label;
    if (isSevenDay) {
      label = '7-day confirmed interval';
    } else if (isExtended) {
      label = '$days-day interval (missed weekly checkpoint)';
    } else if (days == 1) {
      label = '1-day confirmed interval';
    } else {
      label = '$days-day confirmed interval';
    }

    return BikeWeeklyRecap(
      hasCompletedInterval: true,
      isStandardSevenDayInterval: isSevenDay,
      isExtendedInterval: isExtended,
      intervalLabel: label,
      confirmedDistanceKm: latest.confirmedDistanceKm,
      gpsTrackedDistanceKm: latest.gpsTrackedDistanceKm,
      untrackedDistanceKm: latest.untrackedDistanceKm,
      gpsExcessDistanceKm: latest.gpsExcessDistanceKm,
      gpsRideCount: latest.gpsRideCount,
      totalGpsDuration: latest.totalGpsDuration,
      startDate: latest.startAt,
      endDate: latest.endAt,
      calendarDaysCovered: days,
      gpsDistanceSinceLatestCheckpointKm: gpsSinceLatest,
    );
  }

  /// Builds an honest monthly recap for ([year], [month]).
  ///
  /// - GPS rides are aggregated strictly over `[monthStart, nextMonthStart)`.
  /// - Odometer-confirmed distance sums only actual checkpoint intervals
  ///   whose end date falls inside the month (never proportional fabrication).
  /// - [alignsWithCalendarMonth] is true ONLY when checkpoint coverage starts
  ///   on the month boundary (day 1 or last day of previous month) AND ends on
  ///   the month boundary (last day of month or day 1 of next month).
  static BikeMonthlyRecap computeMonthlyRecap({
    required int year,
    required int month,
    required double lastConfirmedOdometerKm,
    required List<OdometerCheckpointRecord> checkpoints,
    required Iterable<BikeGpsRideRecord> rides,
  }) {
    final monthStart = DateTime(year, month, 1);
    final nextMonthStart = DateTime(year, month + 1, 1);
    final lastDayOfMonth = DateTime(year, month + 1, 0);
    final prevMonthLastDay = DateTime(year, month, 0);

    var monthGpsDistance = 0.0;
    var monthRideCount = 0;
    var monthDurationSeconds = 0;

    for (final ride in rides) {
      final rideEnd = PulseFinancialMath.toLocalTimestamp(ride.endedAt);
      if (PulseFinancialMath.isWithinRange(
        rideEnd,
        monthStart,
        nextMonthStart,
      )) {
        monthGpsDistance += math.max(0.0, ride.distanceKm);
        monthRideCount++;
        monthDurationSeconds += math.max(0, ride.durationSeconds);
      }
    }
    monthGpsDistance = BikeMetricsFormatter.roundKm(monthGpsDistance);

    final allIntervals = buildReconciliationIntervals(
      checkpoints: checkpoints,
      rides: rides,
    );

    final monthIntervals = allIntervals
        .where((interval) {
          final endLocal = PulseFinancialMath.toLocalTimestamp(interval.endAt);
          return PulseFinancialMath.isWithinRange(
                endLocal,
                monthStart,
                nextMonthStart,
              ) ||
              (PulseFinancialMath.toLocalDay(endLocal) == nextMonthStart &&
                  PulseFinancialMath.toLocalTimestamp(
                    interval.startAt,
                  ).isBefore(nextMonthStart) &&
                  !PulseFinancialMath.toLocalTimestamp(
                    interval.startAt,
                  ).isBefore(monthStart));
        })
        .toList(growable: false);

    if (monthIntervals.isEmpty) {
      return BikeMonthlyRecap(
        year: year,
        month: month,
        gpsRecordedDistanceKm: monthGpsDistance,
        odometerConfirmedIntervalDistanceKm: null,
        untrackedDistanceKm: null,
        gpsExcessDistanceKm: null,
        gpsRideCount: monthRideCount,
        totalGpsDuration: Duration(seconds: monthDurationSeconds),
        lastConfirmedOdometerKm: lastConfirmedOdometerKm,
        alignsWithCalendarMonth: false,
        coveredIntervalStart: null,
        coveredIntervalEnd: null,
        reconciledCheckpointCount: 0,
        summaryLabel:
            'GPS only — no completed odometer checkpoint interval yet',
      );
    }

    final coveredStart = monthIntervals.first.startAt;
    final coveredEnd = monthIntervals.last.endAt;
    final confirmedTotal = BikeMetricsFormatter.roundKm(
      monthIntervals.fold<double>(
        0.0,
        (sum, interval) => sum + interval.confirmedDistanceKm,
      ),
    );
    final intervalGpsTotal = BikeMetricsFormatter.roundKm(
      monthIntervals.fold<double>(
        0.0,
        (sum, interval) => sum + interval.gpsTrackedDistanceKm,
      ),
    );
    final untrackedTotal = BikeMetricsFormatter.roundKm(
      math.max(0.0, confirmedTotal - intervalGpsTotal),
    );
    final gpsExcessTotal = BikeMetricsFormatter.roundKm(
      math.max(0.0, intervalGpsTotal - confirmedTotal),
    );

    final startDay = PulseFinancialMath.toLocalDay(coveredStart);
    final endDay = PulseFinancialMath.toLocalDay(coveredEnd);
    final alignedStart = startDay == monthStart || startDay == prevMonthLastDay;
    final alignedEnd = endDay == lastDayOfMonth || endDay == nextMonthStart;
    final alignsWithCalendarMonth = alignedStart && alignedEnd;

    final label = alignsWithCalendarMonth
        ? 'Calendar-month confirmed total'
        : 'Interval-based summary (does not align with month boundaries)';

    return BikeMonthlyRecap(
      year: year,
      month: month,
      gpsRecordedDistanceKm: monthGpsDistance,
      odometerConfirmedIntervalDistanceKm: confirmedTotal,
      untrackedDistanceKm: untrackedTotal,
      gpsExcessDistanceKm: gpsExcessTotal,
      gpsRideCount: monthRideCount,
      totalGpsDuration: Duration(seconds: monthDurationSeconds),
      lastConfirmedOdometerKm: lastConfirmedOdometerKm,
      alignsWithCalendarMonth: alignsWithCalendarMonth,
      coveredIntervalStart: coveredStart,
      coveredIntervalEnd: coveredEnd,
      reconciledCheckpointCount: monthIntervals.length,
      summaryLabel: label,
    );
  }

  /// Evaluates a single maintenance schedule using [confirmedOdometerKm] as
  /// authoritative reference, plus optional GPS-estimated early warning and
  /// independent calendar time thresholds.
  static MaintenanceEvaluation evaluateMaintenance({
    required int scheduleId,
    required String title,
    required double confirmedOdometerKm,
    required double gpsDistanceSinceLastCheckpointKm,
    required double? intervalKm,
    required int? intervalDays,
    required double warningBeforeKm,
    required int warningBeforeDays,
    required double? lastServiceOdometerKm,
    required DateTime? lastServiceAt,
    required bool reminderEnabled,
    DateTime? now,
  }) {
    final currentLocal = PulseFinancialMath.toLocalTimestamp(
      now ?? DateTime.now(),
    );
    final estimatedOdometerKm = computeEstimatedOdometerKm(
      confirmedOdometerKm: confirmedOdometerKm,
      gpsDistanceSinceLastCheckpointKm: gpsDistanceSinceLastCheckpointKm,
    );

    // 1. Authoritative kilometer rule
    double? nextDueKm;
    double? remainingKm;
    double? estimatedRemainingKm;
    double? distanceProgress;
    var distanceStatus = MaintenanceStatus.ok;
    var gpsEstimatedStatus = MaintenanceStatus.ok;

    if (intervalKm != null && intervalKm > 0 && lastServiceOdometerKm != null) {
      nextDueKm = BikeMetricsFormatter.roundKm(
        lastServiceOdometerKm + intervalKm,
      );
      remainingKm = BikeMetricsFormatter.roundKm(
        nextDueKm - confirmedOdometerKm,
      );
      estimatedRemainingKm = BikeMetricsFormatter.roundKm(
        nextDueKm - estimatedOdometerKm,
      );

      final drivenSinceService = math.max(
        0.0,
        confirmedOdometerKm - lastServiceOdometerKm,
      );
      distanceProgress = (drivenSinceService / intervalKm).clamp(0.0, 1.0);

      distanceStatus = _classifyDistanceStatus(
        remainingKm: remainingKm,
        warningBeforeKm: warningBeforeKm,
      );
      gpsEstimatedStatus = _classifyDistanceStatus(
        remainingKm: estimatedRemainingKm,
        warningBeforeKm: warningBeforeKm,
      );
    }

    // 2. Independent time rule
    DateTime? nextDueAt;
    int? remainingDays;
    double? timeProgress;
    var timeStatus = MaintenanceStatus.ok;

    if (intervalDays != null && intervalDays > 0 && lastServiceAt != null) {
      final lastLocal = PulseFinancialMath.toLocalTimestamp(lastServiceAt);
      nextDueAt = DateTime(
        lastLocal.year,
        lastLocal.month,
        lastLocal.day + intervalDays,
        lastLocal.hour,
        lastLocal.minute,
      );
      remainingDays = PulseFinancialMath.calendarDayOffset(
        currentLocal,
        nextDueAt,
      );

      final elapsedDays = math.max(
        0,
        PulseFinancialMath.calendarDayOffset(lastLocal, currentLocal),
      );
      timeProgress = (elapsedDays / intervalDays).clamp(0.0, 1.0);

      if (remainingDays < 0) {
        timeStatus = MaintenanceStatus.overdue;
      } else if (remainingDays == 0) {
        timeStatus = MaintenanceStatus.due;
      } else if (remainingDays <= warningBeforeDays) {
        timeStatus = MaintenanceStatus.upcoming;
      } else {
        timeStatus = MaintenanceStatus.ok;
      }
    }

    // 3. Combined urgency (whichever threshold is reached first)
    final combinedStatus = MaintenanceStatus.mostUrgent(
      distanceStatus,
      timeStatus,
    );

    final MaintenanceTriggerType triggerType;
    if (!combinedStatus.needsAttention) {
      triggerType = MaintenanceTriggerType.none;
    } else if (distanceStatus.severity == combinedStatus.severity &&
        timeStatus.severity == combinedStatus.severity &&
        distanceStatus.needsAttention &&
        timeStatus.needsAttention) {
      triggerType = MaintenanceTriggerType.both;
    } else if (distanceStatus.severity >= timeStatus.severity &&
        distanceStatus.needsAttention) {
      triggerType = MaintenanceTriggerType.distance;
    } else {
      triggerType = MaintenanceTriggerType.time;
    }

    final hasGpsEstimateWarning =
        gpsDistanceSinceLastCheckpointKm > 0 &&
        gpsEstimatedStatus.severity > distanceStatus.severity &&
        gpsEstimatedStatus.needsAttention;

    return MaintenanceEvaluation(
      scheduleId: scheduleId,
      title: title,
      status: combinedStatus,
      triggerType: triggerType,
      distanceStatus: distanceStatus,
      timeStatus: timeStatus,
      confirmedOdometerKm: confirmedOdometerKm,
      estimatedOdometerKm: estimatedOdometerKm,
      intervalKm: intervalKm,
      intervalDays: intervalDays,
      lastServiceOdometerKm: lastServiceOdometerKm,
      lastServiceAt: lastServiceAt,
      nextDueOdometerKm: nextDueKm,
      nextDueAt: nextDueAt,
      remainingKm: remainingKm,
      estimatedRemainingKm: estimatedRemainingKm,
      remainingDays: remainingDays,
      distanceProgress: distanceProgress,
      timeProgress: timeProgress,
      hasGpsEstimateEarlyWarning: hasGpsEstimateWarning,
      gpsEstimatedStatus: gpsEstimatedStatus,
      reminderEnabled: reminderEnabled,
    );
  }

  static MaintenanceStatus _classifyDistanceStatus({
    required double remainingKm,
    required double warningBeforeKm,
  }) {
    if (remainingKm < 0) return MaintenanceStatus.overdue;
    if (remainingKm <= 0.005) return MaintenanceStatus.due;
    if (remainingKm <= warningBeforeKm) return MaintenanceStatus.upcoming;
    return MaintenanceStatus.ok;
  }
}
