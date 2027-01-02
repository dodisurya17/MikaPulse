import 'package:drift/drift.dart';

import 'bike_maintenance_schedules.dart';
import 'bike_profiles.dart';

/// Immutable history of completed motorcycle maintenance services.
///
/// Never alters financial transactions or wallet balances.
@DataClassName('BikeMaintenanceLogEntry')
@TableIndex(name: 'idx_bike_maint_logs_schedule', columns: {#scheduleId})
@TableIndex(name: 'idx_bike_maint_logs_bike', columns: {#bikeId})
@TableIndex(name: 'idx_bike_maint_logs_date', columns: {#serviceDate})
class BikeMaintenanceLogs extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get scheduleId =>
      integer().references(BikeMaintenanceSchedules, #id)();

  IntColumn get bikeId => integer().references(BikeProfiles, #id)();

  /// Actual odometer reading at service completion (km).
  RealColumn get serviceOdometerKm => real()();

  DateTimeColumn get serviceDate => dateTime()();

  /// Optional informational cost memo (Rupiah). Never alters financial ledger.
  IntColumn get costAmount => integer().nullable()();

  TextColumn get note => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
