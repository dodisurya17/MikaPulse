import 'package:drift/drift.dart';

/// Authoritative log of local calendar dates (`YYYY-MM-DD`) on which the user
/// performed at least one meaningful qualifying financial activity.
///
/// Primary key on [dateKey] enforces at most one qualifying day per local date.
@DataClassName('DemonCourtStreakDayEntry')
class DemonCourtStreakDays extends Table {
  TextColumn get dateKey => text().withLength(min: 10, max: 10)();

  /// Meaningful trigger source (`transaction`, `loan`, `repayment`,
  /// `savings_contribution`, `daily_review`, `weekly_review`).
  TextColumn get triggerSource => text().withLength(min: 1, max: 32)();

  DateTimeColumn get qualifiedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {dateKey};
}
