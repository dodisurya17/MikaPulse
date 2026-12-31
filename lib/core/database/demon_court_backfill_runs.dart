import 'package:drift/drift.dart';

/// Persistent one-time execution & acknowledgement metadata for Demon Court
/// historical EXP backfills.
///
/// Keyed by a stable [backfillVersion] so each backfill policy executes
/// successfully at most once, survives app restarts and backup restores, and
/// displays its consolidated catch-up summary dialog at most once.
@DataClassName('DemonCourtBackfillRunEntry')
class DemonCourtBackfillRuns extends Table {
  TextColumn get backfillVersion => text().withLength(min: 1, max: 64)();

  /// Execution status (`completed`). Only persisted after full atomic commit.
  TextColumn get status => text().withLength(min: 1, max: 24)();

  /// Net historical EXP added by this backfill run.
  IntColumn get historicalExpEarned =>
      integer().withDefault(const Constant(0))();

  /// Historical fixed (+10) EXP added by this backfill run.
  IntColumn get fixedExpEarned => integer().withDefault(const Constant(0))();

  /// Historical progressive monthly income EXP added by this backfill run.
  IntColumn get incomeExpEarned => integer().withDefault(const Constant(0))();

  /// Lifetime EXP before backfill started.
  IntColumn get previousLifetimeExp =>
      integer().withDefault(const Constant(0))();

  /// Final reconciled lifetime EXP after backfill completed.
  IntColumn get finalLifetimeExp => integer().withDefault(const Constant(0))();

  /// Demon Court rank level before backfill (1..10).
  IntColumn get previousRankLevel => integer().withDefault(const Constant(1))();

  /// Demon Court rank level after backfill (1..10).
  IntColumn get newRankLevel => integer().withDefault(const Constant(1))();

  /// Comma-separated newly unlocked rank levels (e.g. `2,3,4`), empty if none.
  TextColumn get newlyUnlockedLevelsCsv =>
      text().withDefault(const Constant(''))();

  /// Number of eligible records processed during backfill.
  IntColumn get processedEligibleCount =>
      integer().withDefault(const Constant(0))();

  DateTimeColumn get completedAt => dateTime()();

  /// Non-null once the consolidated historical catch-up presentation has been
  /// acknowledged (or suppressed when [historicalExpEarned] == 0).
  DateTimeColumn get acknowledgedAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {backfillVersion};
}
