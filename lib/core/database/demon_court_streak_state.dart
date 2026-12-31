import 'package:drift/drift.dart';

/// Singleton summary row (`id = 1`) preserving permanent [bestStreak] and
/// cached current streak metadata across restarts and backups.
@DataClassName('DemonCourtStreakStateEntry')
class DemonCourtStreakState extends Table {
  IntColumn get id => integer()();

  IntColumn get currentStreak => integer().withDefault(const Constant(0))();

  IntColumn get bestStreak => integer().withDefault(const Constant(0))();

  TextColumn get lastQualifyingDate => text().nullable()();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
