import 'package:drift/drift.dart';

/// Singleton cosmetic customization preferences (`id = 1`) for the user's
/// Demon Court profile showcase.
@DataClassName('DemonCourtProfileCosmeticEntry')
class DemonCourtProfileCosmetics extends Table {
  IntColumn get id => integer()();

  TextColumn get equippedTitleId => text().nullable()();

  TextColumn get featuredAchievementId => text().nullable()();

  TextColumn get selectedFrameId => text().nullable()();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
