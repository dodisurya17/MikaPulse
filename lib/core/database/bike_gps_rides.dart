import 'package:drift/drift.dart';

import 'bike_profiles.dart';

/// Supplementary GPS-tracked ride sessions explicitly started by the user.
///
/// GPS rides are never added to confirmed odometer readings and are never
/// altered or fabricated to match odometer deltas.
@DataClassName('BikeGpsRideEntry')
@TableIndex(name: 'idx_bike_gps_rides_bike', columns: {#bikeId})
@TableIndex(name: 'idx_bike_gps_rides_started_at', columns: {#startedAt})
@TableIndex(name: 'idx_bike_gps_rides_ended_at', columns: {#endedAt})
class BikeGpsRides extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get bikeId => integer().references(BikeProfiles, #id)();

  DateTimeColumn get startedAt => dateTime()();

  DateTimeColumn get endedAt => dateTime()();

  /// GPS-measured ride distance in kilometers (>= 0).
  RealColumn get distanceKm => real()();

  /// Total tracked ride duration in seconds (>= 0).
  IntColumn get durationSeconds => integer()();

  /// Number of accepted GPS location samples in this session.
  IntColumn get pointCount => integer().withDefault(const Constant(0))();

  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
