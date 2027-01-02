import 'package:drift/drift.dart';

import 'bike_profiles.dart';

/// Append-only audit log of every confirmed motorcycle odometer checkpoint,
/// calibration, and explicit correction event.
@DataClassName('BikeOdometerCheckpointEntry')
@TableIndex(name: 'idx_bike_checkpoints_bike', columns: {#bikeId})
@TableIndex(name: 'idx_bike_checkpoints_reading_at', columns: {#readingAt})
@TableIndex(name: 'idx_bike_checkpoints_source', columns: {#source})
class BikeOdometerCheckpoints extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get bikeId => integer().references(BikeProfiles, #id)();

  /// Confirmed odometer reading before this checkpoint (km).
  RealColumn get previousReadingKm => real()();

  /// Confirmed odometer reading recorded by this checkpoint (km).
  RealColumn get newReadingKm => real()();

  /// Authoritative distance travelled since the previous checkpoint (km).
  /// For normal checkpoints: `newReadingKm - previousReadingKm`.
  RealColumn get distanceDeltaKm => real()();

  /// Local timestamp when the reading was confirmed.
  DateTimeColumn get readingAt => dateTime()();

  /// Origin of this checkpoint:
  /// `initial_setup`, `weekly_manual`, `month_end_manual`,
  /// `manual_calibration`, `correction_mistake`, `odometer_replacement`,
  /// `odometer_rollover`, or `dashboard_change`.
  TextColumn get source => text()();

  /// Optional unique key preventing duplicate checkpoint insertions.
  TextColumn get dedupKey => text().nullable().unique()();

  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
