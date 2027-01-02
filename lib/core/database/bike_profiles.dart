import 'package:drift/drift.dart';

/// Stores the authoritative motorcycle odometer baseline, latest confirmed
/// reading, and weekly odometer checkpoint reminder configuration.
@DataClassName('BikeProfileEntry')
class BikeProfiles extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text()
      .withLength(min: 1, max: 80)
      .withDefault(const Constant('My Bike'))();

  TextColumn get plateNumber => text().nullable()();

  /// Initial baseline odometer reading configured during first setup (km).
  /// Never assumed to be 0.
  RealColumn get initialOdometerKm => real()();

  /// Timestamp of the initial odometer baseline reading.
  DateTimeColumn get initialReadingAt => dateTime()();

  /// Authoritative current confirmed odometer reading (km).
  RealColumn get currentConfirmedOdometerKm => real()();

  /// Previously confirmed odometer reading (km) prior to the most recent
  /// checkpoint (equals [initialOdometerKm] on initial setup).
  RealColumn get lastConfirmedOdometerKm => real()();

  /// Timestamp of the most recent confirmed odometer checkpoint.
  DateTimeColumn get lastCheckpointAt => dateTime()();

  /// Whether local odometer reminders are enabled.
  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(true))();

  /// Local hour (0..23) for scheduled odometer reminders.
  IntColumn get reminderHour => integer().withDefault(const Constant(9))();

  /// Local minute (0..59) for scheduled odometer reminders.
  IntColumn get reminderMinute => integer().withDefault(const Constant(0))();

  /// Reminder interval in days (default: 7 for weekly).
  IntColumn get reminderFrequencyDays =>
      integer().withDefault(const Constant(7))();

  /// Snooze duration in hours when the user defers a reminder.
  IntColumn get snoozeHours => integer().withDefault(const Constant(24))();

  /// Next scheduled local reminder date/time (null if reminders disabled).
  DateTimeColumn get nextReminderAt => dateTime().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
