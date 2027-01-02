import 'package:drift/drift.dart';

import 'bike_profiles.dart';

/// Kilometer-based and/or time-based motorcycle maintenance schedules.
///
/// Kilometer progress always uses the bike's confirmed odometer as the
/// authoritative reference.
@DataClassName('BikeMaintenanceScheduleEntry')
@TableIndex(name: 'idx_bike_maint_schedules_bike', columns: {#bikeId})
@TableIndex(name: 'idx_bike_maint_schedules_archived', columns: {#isArchived})
class BikeMaintenanceSchedules extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get bikeId => integer().references(BikeProfiles, #id)();

  TextColumn get title => text().withLength(min: 1, max: 100)();

  /// Service interval in kilometers (nullable if time-only).
  RealColumn get intervalKm => real().nullable()();

  /// Service interval in calendar days (nullable if distance-only).
  IntColumn get intervalDays => integer().nullable()();

  /// Distance threshold before due odometer to show upcoming state (km).
  RealColumn get warningBeforeKm => real().withDefault(const Constant(200.0))();

  /// Days before due date to show upcoming state.
  IntColumn get warningBeforeDays => integer().withDefault(const Constant(7))();

  /// Authoritative odometer reading when this item was last serviced (km).
  RealColumn get lastServiceOdometerKm => real().nullable()();

  /// Date when this item was last serviced.
  DateTimeColumn get lastServiceAt => dateTime().nullable()();

  /// Calculated next service due odometer (lastServiceOdometerKm + intervalKm).
  RealColumn get nextDueOdometerKm => real().nullable()();

  /// Calculated next service due date (lastServiceAt + intervalDays).
  DateTimeColumn get nextDueAt => dateTime().nullable()();

  /// Cached authoritative status: `ok`, `upcoming`, `due`, or `overdue`.
  TextColumn get cachedStatus => text().withDefault(const Constant('ok'))();

  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Last status for which a reminder was scheduled/sent to prevent duplicates.
  TextColumn get lastNotifiedStatus => text().nullable()();

  DateTimeColumn get lastNotifiedAt => dateTime().nullable()();

  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
