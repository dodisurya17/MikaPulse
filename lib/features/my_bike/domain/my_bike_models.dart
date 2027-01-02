import 'package:flutter/foundation.dart';

/// Origin / audit category for an odometer checkpoint record.
enum OdometerCheckpointSource {
  initialSetup('initial_setup', 'Initial Setup'),
  weeklyManual('weekly_manual', 'Weekly Manual Input'),
  monthEndManual('month_end_manual', 'Month-End Checkpoint'),
  manualCalibration('manual_calibration', 'Initial Recalibration'),
  correctionMistake('correction_mistake', 'Entry Mistake Correction'),
  odometerReplacement('odometer_replacement', 'Odometer Replacement'),
  odometerRollover('odometer_rollover', 'Odometer Rollover'),
  dashboardChange('dashboard_change', 'Dashboard Change');

  const OdometerCheckpointSource(this.storageKey, this.label);

  final String storageKey;
  final String label;

  bool get isCorrectionOrCalibration => switch (this) {
    OdometerCheckpointSource.manualCalibration ||
    OdometerCheckpointSource.correctionMistake ||
    OdometerCheckpointSource.odometerReplacement ||
    OdometerCheckpointSource.odometerRollover ||
    OdometerCheckpointSource.dashboardChange => true,
    _ => false,
  };

  static OdometerCheckpointSource fromStorageKey(String raw) {
    for (final value in OdometerCheckpointSource.values) {
      if (value.storageKey == raw) return value;
    }
    return OdometerCheckpointSource.weeklyManual;
  }
}

/// Explicit, auditable reason required whenever a new reading is lower than
/// the previous confirmed odometer reading or when recalibrating.
enum OdometerCorrectionReason {
  odometerReplacement(
    OdometerCheckpointSource.odometerReplacement,
    'Odometer replacement',
    'The motorcycle odometer unit was replaced with a new or different unit.',
  ),
  odometerRollover(
    OdometerCheckpointSource.odometerRollover,
    'Odometer rollover',
    'The odometer wrapped around after reaching its maximum display value.',
  ),
  previousEntryMistake(
    OdometerCheckpointSource.correctionMistake,
    'Previous entry mistake',
    'The previous checkpoint value was typed incorrectly.',
  ),
  dashboardChange(
    OdometerCheckpointSource.dashboardChange,
    'Motorcycle dashboard change',
    'The instrument cluster or dashboard assembly was swapped.',
  );

  const OdometerCorrectionReason(this.source, this.label, this.description);

  final OdometerCheckpointSource source;
  final String label;
  final String description;
}

/// Maintenance urgency levels ordered from least to most urgent.
enum MaintenanceStatus {
  ok('ok', 'Good', 0),
  upcoming('upcoming', 'Upcoming', 1),
  due('due', 'Due Now', 2),
  overdue('overdue', 'Overdue', 3);

  const MaintenanceStatus(this.storageKey, this.label, this.severity);

  final String storageKey;
  final String label;
  final int severity;

  bool get needsAttention => severity >= upcoming.severity;

  static MaintenanceStatus fromStorageKey(String? raw) {
    for (final value in MaintenanceStatus.values) {
      if (value.storageKey == raw) return value;
    }
    return MaintenanceStatus.ok;
  }

  static MaintenanceStatus mostUrgent(
    MaintenanceStatus a,
    MaintenanceStatus b,
  ) => a.severity >= b.severity ? a : b;
}

/// Which rule triggered a maintenance schedule's current status.
enum MaintenanceTriggerType { none, distance, time, both }

/// Result of validating a user-typed odometer string against the last
/// confirmed reading.
enum OdometerValidationStatus { valid, invalidInput, requiresCorrection }

@immutable
class OdometerValidationResult {
  const OdometerValidationResult({
    required this.status,
    this.parsedValueKm,
    this.deltaKm,
    this.errorMessage,
  });

  final OdometerValidationStatus status;
  final double? parsedValueKm;
  final double? deltaKm;
  final String? errorMessage;

  bool get isValid => status == OdometerValidationStatus.valid;
  bool get requiresCorrection =>
      status == OdometerValidationStatus.requiresCorrection;
}

/// Lightweight domain record representing a single persisted checkpoint.
@immutable
class OdometerCheckpointRecord {
  const OdometerCheckpointRecord({
    required this.id,
    required this.bikeId,
    required this.previousReadingKm,
    required this.newReadingKm,
    required this.distanceDeltaKm,
    required this.readingAt,
    required this.source,
    this.dedupKey,
    this.note,
  });

  final int id;
  final int bikeId;
  final double previousReadingKm;
  final double newReadingKm;
  final double distanceDeltaKm;
  final DateTime readingAt;
  final OdometerCheckpointSource source;
  final String? dedupKey;
  final String? note;
}

/// Lightweight domain record representing one supplementary GPS ride session.
@immutable
class BikeGpsRideRecord {
  const BikeGpsRideRecord({
    required this.id,
    required this.bikeId,
    required this.startedAt,
    required this.endedAt,
    required this.distanceKm,
    required this.durationSeconds,
    this.pointCount = 0,
    this.note,
  });

  final int id;
  final int bikeId;
  final DateTime startedAt;
  final DateTime endedAt;
  final double distanceKm;
  final int durationSeconds;
  final int pointCount;
  final String? note;

  Duration get duration => Duration(seconds: durationSeconds);
}

/// Comparison between authoritative odometer distance and supplementary GPS
/// distance for a specific checkpoint interval `(startAt, endAt]`.
@immutable
class GpsReconciliationInterval {
  const GpsReconciliationInterval({
    required this.startCheckpointId,
    required this.endCheckpointId,
    required this.startAt,
    required this.endAt,
    required this.startOdometerKm,
    required this.endOdometerKm,
    required this.confirmedDistanceKm,
    required this.gpsTrackedDistanceKm,
    required this.untrackedDistanceKm,
    required this.gpsExcessDistanceKm,
    required this.gpsRideCount,
    required this.totalGpsDuration,
    required this.calendarDaysCovered,
  });

  final int startCheckpointId;
  final int endCheckpointId;
  final DateTime startAt;
  final DateTime endAt;
  final double startOdometerKm;
  final double endOdometerKm;

  /// Authoritative distance derived purely from odometer checkpoints.
  final double confirmedDistanceKm;

  /// Supplementary distance recorded via explicit GPS sessions in the interval.
  final double gpsTrackedDistanceKm;

  /// `max(0, confirmedDistanceKm - gpsTrackedDistanceKm)`.
  final double untrackedDistanceKm;

  /// `max(0, gpsTrackedDistanceKm - confirmedDistanceKm)` when GPS exceeds
  /// odometer (reported transparently without modifying GPS rides).
  final double gpsExcessDistanceKm;

  final int gpsRideCount;
  final Duration totalGpsDuration;
  final int calendarDaysCovered;
}

/// Weekly (or late/missed) checkpoint-based summary clearly distinguishing
/// authoritative odometer readings from supplementary GPS metrics.
@immutable
class BikeWeeklyRecap {
  const BikeWeeklyRecap({
    required this.hasCompletedInterval,
    required this.isStandardSevenDayInterval,
    required this.isExtendedInterval,
    required this.intervalLabel,
    required this.confirmedDistanceKm,
    required this.gpsTrackedDistanceKm,
    required this.untrackedDistanceKm,
    required this.gpsExcessDistanceKm,
    required this.gpsRideCount,
    required this.totalGpsDuration,
    required this.startDate,
    required this.endDate,
    required this.calendarDaysCovered,
    required this.gpsDistanceSinceLatestCheckpointKm,
  });

  final bool hasCompletedInterval;
  final bool isStandardSevenDayInterval;
  final bool isExtendedInterval;
  final String intervalLabel;
  final double confirmedDistanceKm;
  final double gpsTrackedDistanceKm;
  final double untrackedDistanceKm;
  final double gpsExcessDistanceKm;
  final int gpsRideCount;
  final Duration totalGpsDuration;
  final DateTime? startDate;
  final DateTime? endDate;
  final int calendarDaysCovered;
  final double gpsDistanceSinceLatestCheckpointKm;
}

/// Monthly summary that differentiates exact calendar-month GPS metrics from
/// checkpoint-interval odometer totals and never fabricates proportional splits.
@immutable
class BikeMonthlyRecap {
  const BikeMonthlyRecap({
    required this.year,
    required this.month,
    required this.gpsRecordedDistanceKm,
    required this.odometerConfirmedIntervalDistanceKm,
    required this.untrackedDistanceKm,
    required this.gpsExcessDistanceKm,
    required this.gpsRideCount,
    required this.totalGpsDuration,
    required this.lastConfirmedOdometerKm,
    required this.alignsWithCalendarMonth,
    required this.coveredIntervalStart,
    required this.coveredIntervalEnd,
    required this.reconciledCheckpointCount,
    required this.summaryLabel,
  });

  final int year;
  final int month;
  final double gpsRecordedDistanceKm;
  final double? odometerConfirmedIntervalDistanceKm;
  final double? untrackedDistanceKm;
  final double? gpsExcessDistanceKm;
  final int gpsRideCount;
  final Duration totalGpsDuration;
  final double lastConfirmedOdometerKm;

  /// True only when confirmed checkpoints align with the calendar month start
  /// and end boundaries.
  final bool alignsWithCalendarMonth;

  final DateTime? coveredIntervalStart;
  final DateTime? coveredIntervalEnd;
  final int reconciledCheckpointCount;

  /// Honest label clarifying whether this is an exact month-aligned total or
  /// an interval-based summary / estimate.
  final String summaryLabel;

  bool get isIntervalEstimate => !alignsWithCalendarMonth;
}

/// Evaluated state for one motorcycle maintenance schedule.
@immutable
class MaintenanceEvaluation {
  const MaintenanceEvaluation({
    required this.scheduleId,
    required this.title,
    required this.status,
    required this.triggerType,
    required this.distanceStatus,
    required this.timeStatus,
    required this.confirmedOdometerKm,
    required this.estimatedOdometerKm,
    required this.intervalKm,
    required this.intervalDays,
    required this.lastServiceOdometerKm,
    required this.lastServiceAt,
    required this.nextDueOdometerKm,
    required this.nextDueAt,
    required this.remainingKm,
    required this.estimatedRemainingKm,
    required this.remainingDays,
    required this.distanceProgress,
    required this.timeProgress,
    required this.hasGpsEstimateEarlyWarning,
    required this.gpsEstimatedStatus,
    required this.reminderEnabled,
  });

  final int scheduleId;
  final String title;
  final MaintenanceStatus status;
  final MaintenanceTriggerType triggerType;
  final MaintenanceStatus distanceStatus;
  final MaintenanceStatus timeStatus;
  final double confirmedOdometerKm;
  final double estimatedOdometerKm;
  final double? intervalKm;
  final int? intervalDays;
  final double? lastServiceOdometerKm;
  final DateTime? lastServiceAt;
  final double? nextDueOdometerKm;
  final DateTime? nextDueAt;
  final double? remainingKm;
  final double? estimatedRemainingKm;
  final int? remainingDays;
  final double? distanceProgress;
  final double? timeProgress;

  /// True when GPS estimate crosses upcoming/due/overdue threshold before
  /// the next confirmed manual odometer checkpoint.
  final bool hasGpsEstimateEarlyWarning;
  final MaintenanceStatus gpsEstimatedStatus;
  final bool reminderEnabled;
}

/// Formatting helpers for kilometer readings and ride durations.
abstract final class BikeMetricsFormatter {
  static double roundKm(double value) => (value * 100).roundToDouble() / 100;

  /// Formats kilometers cleanly with thousands separator and up to 1-2 decimals
  /// only when non-integer (e.g. `12,500 km`, `280.5 km`).
  static String formatKm(double km, {bool includeUnit = true}) {
    final rounded = roundKm(km);
    final isNegative = rounded < 0;
    final absVal = rounded.abs();
    final isWhole = (absVal - absVal.roundToDouble()).abs() < 0.005;

    String formatted;
    if (isWhole) {
      formatted = _groupThousands(absVal.round().toString());
    } else {
      final fixed = absVal.toStringAsFixed(2);
      final trimmed = fixed.endsWith('0')
          ? fixed.substring(0, fixed.length - 1)
          : fixed;
      final parts = trimmed.split('.');
      formatted = '${_groupThousands(parts[0])}.${parts[1]}';
    }

    final signed = isNegative ? '-$formatted' : formatted;
    return includeUnit ? '$signed km' : signed;
  }

  static String formatSignedKm(double km) {
    final rounded = roundKm(km);
    if (rounded > 0) return '+${formatKm(rounded)}';
    return formatKm(rounded);
  }

  static String formatDuration(Duration duration) {
    final totalMinutes = duration.inMinutes;
    if (totalMinutes < 1) {
      return '${duration.inSeconds}s';
    }
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours == 0) return '${minutes}m';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}m';
  }

  static String _groupThousands(String digits) {
    final buffer = StringBuffer();
    for (var i = 0; i < digits.length; i++) {
      final positionFromEnd = digits.length - i;
      buffer.write(digits[i]);
      if (positionFromEnd > 1 && positionFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }
}
