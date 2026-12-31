import 'package:drift/drift.dart';

/// Persistent historical record of unlocked Demon Court badges.
///
/// Historical unlock entries are preserved even if subsequent financial
/// corrections reduce current lifetime EXP, and [popupShownAt] guarantees
/// each Level-Up popup appears at most once.
@DataClassName('DemonCourtBadgeUnlockEntry')
class DemonCourtBadgeUnlocks extends Table {
  /// Demon Court rank level (1..10).
  IntColumn get rankLevel => integer()();

  /// Stable rank slug (e.g. `imp`, `fiend`, `abyssal_monarch`).
  TextColumn get rankSlug => text().withLength(min: 1, max: 50)();

  /// Timestamp when the rank was first unlocked.
  DateTimeColumn get unlockedAt => dateTime()();

  /// Lifetime EXP at the moment the rank was unlocked.
  IntColumn get unlockedAtExp => integer().withDefault(const Constant(0))();

  /// Non-null once the Level-Up popup has been presented (or suppressed for
  /// the initial rank). Null indicates a pending Level-Up celebration.
  DateTimeColumn get popupShownAt => dateTime().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {rankLevel};
}
