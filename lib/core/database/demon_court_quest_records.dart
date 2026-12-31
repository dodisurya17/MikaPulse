import 'package:drift/drift.dart';

/// Persistent Demon Court daily & weekly quest progression and completion log.
///
/// Keyed by deterministic [instanceKey] (`<questId>:<periodKey>`) so each
/// quest instance can be completed and rewarded at most once per period.
@DataClassName('DemonCourtQuestRecordEntry')
@TableIndex(name: 'idx_dc_quests_period', columns: {#periodType, #periodKey})
@TableIndex(name: 'idx_dc_quests_completed', columns: {#completedAt})
class DemonCourtQuestRecords extends Table {
  TextColumn get instanceKey => text().withLength(min: 1, max: 96)();

  TextColumn get questId => text().withLength(min: 1, max: 48)();

  /// `daily` or `weekly`.
  TextColumn get periodType => text().withLength(min: 1, max: 16)();

  /// Local calendar period identifier (`YYYY-MM-DD` for daily,
  /// `week:YYYY-MM-DD` anchored to local Monday for weekly).
  TextColumn get periodKey => text().withLength(min: 1, max: 32)();

  IntColumn get progress => integer().withDefault(const Constant(0))();

  IntColumn get target => integer()();

  IntColumn get rewardExp => integer()();

  DateTimeColumn get completedAt => dateTime().nullable()();

  DateTimeColumn get claimedAt => dateTime().nullable()();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {instanceKey};
}
