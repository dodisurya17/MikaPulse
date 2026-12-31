import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import 'demon_court_quest_models.dart';

/// One-time financial streak milestone reward definition.
@immutable
class DemonCourtStreakMilestone {
  const DemonCourtStreakMilestone({
    required this.days,
    required this.rewardExp,
  });

  final int days;
  final int rewardExp;

  String get ledgerEventKey => 'streak:milestone:$days';
}

abstract final class DemonCourtStreakCatalog {
  static const List<DemonCourtStreakMilestone> milestones =
      <DemonCourtStreakMilestone>[
        DemonCourtStreakMilestone(days: 3, rewardExp: 10),
        DemonCourtStreakMilestone(days: 7, rewardExp: 25),
        DemonCourtStreakMilestone(days: 14, rewardExp: 50),
        DemonCourtStreakMilestone(days: 30, rewardExp: 100),
        DemonCourtStreakMilestone(days: 60, rewardExp: 150),
        DemonCourtStreakMilestone(days: 100, rewardExp: 250),
      ];
}

enum DemonCourtStreakStatus {
  /// No qualifying activity yesterday or today.
  inactive,

  /// Qualified yesterday and awaiting today's activity without declaring the
  /// streak broken yet.
  awaitingToday,

  /// Qualified today.
  activeToday,
}

/// Derived financial streak overview for Home, Profile, and Demon Court Hub.
@immutable
class DemonCourtStreakSummary {
  const DemonCourtStreakSummary({
    required this.currentStreak,
    required this.bestStreak,
    required this.status,
    required this.lastQualifyingDate,
    required this.nextMilestone,
    required this.progressToNextMilestone,
    required this.totalQualifyingDays,
  });

  final int currentStreak;
  final int bestStreak;
  final DemonCourtStreakStatus status;
  final String? lastQualifyingDate;
  final DemonCourtStreakMilestone? nextMilestone;
  final double progressToNextMilestone;
  final int totalQualifyingDays;

  bool get qualifiedToday => status == DemonCourtStreakStatus.activeToday;
  bool get awaitingToday => status == DemonCourtStreakStatus.awaitingToday;
}

/// Pure, calendar-date-based streak calculator immune to 24-hour drift,
/// midnight edge cases, month/year rollovers, and timezone shifts.
abstract final class DemonCourtStreakCalculator {
  /// Parses a local `YYYY-MM-DD` date key into a local date-only [DateTime].
  static DateTime? parseDateKey(String raw) {
    final parts = raw.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    return DateTime(y, m, d);
  }

  static String formatDateOnly(DateTime dateOnly) =>
      DemonCourtQuestCalculator.formatLocalDateKey(dateOnly);

  /// Computes consecutive local calendar streak metrics from [qualifyingDays]
  /// and persisted [storedState].
  static DemonCourtStreakSummary compute({
    required List<DemonCourtStreakDayEntry> qualifyingDays,
    DemonCourtStreakStateEntry? storedState,
    DateTime? now,
  }) {
    final localNow = (now ?? DateTime.now()).toLocal();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final todayKey = formatDateOnly(today);
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final yesterdayKey = formatDateOnly(yesterday);

    final validDates = <DateTime>[];
    final dateKeySet = <String>{};
    for (final entry in qualifyingDays) {
      final parsed = parseDateKey(entry.dateKey);
      if (parsed == null) continue;
      final normalized = formatDateOnly(parsed);
      if (dateKeySet.add(normalized)) {
        validDates.add(parsed);
      }
    }
    validDates.sort();

    // Compute historical maximum consecutive run across all recorded dates.
    var computedBest = storedState?.bestStreak ?? 0;
    var run = 0;
    DateTime? prev;
    for (final date in validDates) {
      if (prev != null &&
          DateTime(prev.year, prev.month, prev.day + 1) == date) {
        run++;
      } else {
        run = 1;
      }
      if (run > computedBest) computedBest = run;
      prev = date;
    }

    // Compute active streak anchored at today or yesterday (awaiting today).
    final DemonCourtStreakStatus status;
    var currentStreak = 0;
    DateTime? cursor;

    if (dateKeySet.contains(todayKey)) {
      status = DemonCourtStreakStatus.activeToday;
      cursor = today;
    } else if (dateKeySet.contains(yesterdayKey)) {
      status = DemonCourtStreakStatus.awaitingToday;
      cursor = yesterday;
    } else {
      status = DemonCourtStreakStatus.inactive;
    }

    while (cursor != null && dateKeySet.contains(formatDateOnly(cursor))) {
      currentStreak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }

    if (currentStreak > computedBest) {
      computedBest = currentStreak;
    }

    final lastQualifyingDate = validDates.isEmpty
        ? storedState?.lastQualifyingDate
        : formatDateOnly(validDates.last);

    DemonCourtStreakMilestone? nextMilestone;
    var previousMilestoneDays = 0;
    for (final milestone in DemonCourtStreakCatalog.milestones) {
      if (currentStreak < milestone.days) {
        nextMilestone = milestone;
        break;
      }
      previousMilestoneDays = milestone.days;
    }

    final double progress;
    if (nextMilestone == null) {
      progress = 1.0;
    } else {
      final span = nextMilestone.days - previousMilestoneDays;
      progress = span <= 0
          ? 1.0
          : ((currentStreak - previousMilestoneDays) / span)
                .clamp(0.0, 1.0)
                .toDouble();
    }

    return DemonCourtStreakSummary(
      currentStreak: currentStreak,
      bestStreak: computedBest,
      status: status,
      lastQualifyingDate: lastQualifyingDate,
      nextMilestone: nextMilestone,
      progressToNextMilestone: progress,
      totalQualifyingDays: validDates.length,
    );
  }
}
