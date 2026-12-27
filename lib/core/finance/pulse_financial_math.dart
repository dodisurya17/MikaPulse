import 'dart:math' as math;

import '../database/app_database.dart';

/// Immutable reporting period with half-open local boundaries:
/// `[currentStart, currentEnd)` and `[previousStart, previousEnd)`.
class PulsePeriodRange {
  const PulsePeriodRange({
    required this.currentStart,
    required this.currentEnd,
    required this.previousStart,
    required this.previousEnd,
    required this.isCurrentMonth,
    required this.referenceDate,
  });

  final DateTime currentStart;
  final DateTime currentEnd;
  final DateTime previousStart;
  final DateTime previousEnd;
  final bool isCurrentMonth;
  final DateTime referenceDate;

  /// Resolves the reporting and comparison windows for [selectedMonth].
  ///
  /// - When [selectedMonth] is the active calendar month, uses month-to-date
  ///   `[1st, today + 1 day)` compared against the equivalent elapsed days in
  ///   the previous month, clamped to the previous month's actual length
  ///   (handling 28/29/30/31-day months, leap years, and Jan -> Dec rollovers).
  /// - When [selectedMonth] is a historical month, compares the complete
  ///   calendar month `[1st, next 1st)` against the complete previous month.
  factory PulsePeriodRange.forMonth(
    DateTime selectedMonth, {
    DateTime? referenceDate,
  }) {
    final now = PulseFinancialMath.toLocalTimestamp(
      referenceDate ?? DateTime.now(),
    );
    final selectedLocal = PulseFinancialMath.toLocalTimestamp(selectedMonth);
    final currentStart = DateTime(selectedLocal.year, selectedLocal.month, 1);
    final nextMonthStart = DateTime(
      selectedLocal.year,
      selectedLocal.month + 1,
      1,
    );
    final isCurrentMonth =
        currentStart.year == now.year && currentStart.month == now.month;

    final currentEnd = isCurrentMonth
        ? DateTime(now.year, now.month, now.day + 1)
        : nextMonthStart;

    final previousStart = DateTime(
      selectedLocal.year,
      selectedLocal.month - 1,
      1,
    );
    final previousMonthDays = DateTime(
      previousStart.year,
      previousStart.month + 1,
      0,
    ).day;

    final previousEnd = isCurrentMonth
        ? DateTime(
            previousStart.year,
            previousStart.month,
            math.min(now.day, previousMonthDays) + 1,
          )
        : currentStart;

    return PulsePeriodRange(
      currentStart: currentStart,
      currentEnd: currentEnd,
      previousStart: previousStart,
      previousEnd: previousEnd,
      isCurrentMonth: isCurrentMonth,
      referenceDate: now,
    );
  }
}

/// Centralized single-source-of-truth financial calculation helpers used across
/// Dashboard, Insights, Financial Health, Budgets, Wallets, and Activity.
abstract final class PulseFinancialMath {
  /// Ensures timestamps (including UTC ISO strings from backups) are evaluated
  /// in local wall-clock time so calendar-day boundaries stay consistent.
  static DateTime toLocalTimestamp(DateTime value) =>
      value.isUtc ? value.toLocal() : value;

  /// Strips the time component in local wall-clock time.
  static DateTime toLocalDay(DateTime value) {
    final local = toLocalTimestamp(value);
    return DateTime(local.year, local.month, local.day);
  }

  /// DST-safe integer day difference between two local calendar dates.
  static int calendarDayOffset(DateTime from, DateTime to) {
    final fromLocal = toLocalTimestamp(from);
    final toLocal = toLocalTimestamp(to);
    final fromUtc = DateTime.utc(
      fromLocal.year,
      fromLocal.month,
      fromLocal.day,
    );
    final toUtc = DateTime.utc(toLocal.year, toLocal.month, toLocal.day);
    return toUtc.difference(fromUtc).inDays;
  }

  /// Half-open interval membership check `[startInclusive, endExclusive)` in
  /// local wall-clock time.
  static bool isWithinRange(
    DateTime timestamp,
    DateTime startInclusive,
    DateTime endExclusive,
  ) {
    final local = toLocalTimestamp(timestamp);
    return !local.isBefore(startInclusive) && local.isBefore(endExclusive);
  }

  static bool isIncomeType(String type) =>
      type.trim().toLowerCase() == 'income';

  static bool isExpenseType(String type) =>
      type.trim().toLowerCase() == 'expense';

  static String normalizeCategory(String category) => category.trim();

  /// Computes `((current - previous) / previous) * 100` safely.
  ///
  /// - `previous == 0 && current == 0` -> `0.0`
  /// - `previous == 0 && current != 0` -> `null` (undefined / new activity)
  /// - `previous > 0 && current == 0`  -> `-100.0`
  /// - Never divides by zero or returns `NaN`/`Infinity`/`-0.0`.
  /// - Never caps or distorts legitimate non-zero percentages.
  static double? percentageChange({
    required int current,
    required int previous,
  }) {
    if (previous == 0) {
      return current == 0 ? 0.0 : null;
    }
    if (current == previous) {
      return 0.0;
    }
    final raw = ((current - previous) / previous) * 100.0;
    if (!raw.isFinite) return null;
    return raw == 0 ? 0.0 : raw;
  }

  /// Aggregates expense totals by normalized category within `[start, end)`.
  static Map<String, int> aggregateCategoryExpenses(
    Iterable<TransactionEntry> transactions, {
    required DateTime startInclusive,
    required DateTime endExclusive,
  }) {
    final totals = <String, int>{};
    for (final transaction in transactions) {
      if (!isExpenseType(transaction.type)) continue;
      if (!isWithinRange(
        transaction.transactionDate,
        startInclusive,
        endExclusive,
      )) {
        continue;
      }
      final category = normalizeCategory(transaction.category);
      totals.update(
        category,
        (current) => current + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }
    return totals;
  }
}
