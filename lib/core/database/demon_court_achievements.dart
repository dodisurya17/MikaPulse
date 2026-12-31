import 'package:drift/drift.dart';

/// Permanent historical record of unlocked Demon Court achievements.
///
/// Preserved for auditability even if subsequent financial corrections reduce
/// current counts.
@DataClassName('DemonCourtAchievementEntry')
@TableIndex(name: 'idx_dc_achievements_category', columns: {#category})
class DemonCourtAchievements extends Table {
  TextColumn get achievementId => text().withLength(min: 1, max: 64)();

  TextColumn get category => text().withLength(min: 1, max: 32)();

  IntColumn get rewardExp => integer().withDefault(const Constant(0))();

  IntColumn get progressValue => integer().withDefault(const Constant(0))();

  DateTimeColumn get unlockedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {achievementId};
}
