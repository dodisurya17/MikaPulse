import 'package:drift/drift.dart';

/// Authoritative monthly bucket tracking cumulative eligible ordinary income
/// and total net EXP granted for each local calendar month (`YYYY-MM`).
@DataClassName('MonthlyIncomeExpBucketEntry')
class MonthlyIncomeExpBuckets extends Table {
  /// Local calendar month key formatted as `YYYY-MM`.
  TextColumn get rewardMonth => text().withLength(min: 7, max: 7)();

  /// Cumulative eligible ordinary income in IDR for [rewardMonth].
  IntColumn get eligibleIncomeTotal =>
      integer().withDefault(const Constant(0))();

  /// Net monthly income EXP granted so far for [rewardMonth].
  IntColumn get grantedExp => integer().withDefault(const Constant(0))();

  /// Monotonic per-month ledger sequence counter for deterministic event keys.
  IntColumn get adjustmentSeq => integer().withDefault(const Constant(0))();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {rewardMonth};
}
