import 'package:drift/drift.dart';

@DataClassName('AppProfileEntry')
class AppProfiles extends Table {
  // PULSE currently has one local profile, stored as row 1.
  IntColumn get id => integer().withDefault(const Constant(1))();
  TextColumn get displayName =>
      text().withLength(min: 0, max: 50).withDefault(const Constant(''))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column> get primaryKey => {id};
}
