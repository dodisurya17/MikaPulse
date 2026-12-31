import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';

enum DemonCourtQuestPeriod {
  daily('daily', 'Daily'),
  weekly('weekly', 'Weekly');

  const DemonCourtQuestPeriod(this.storageKey, this.label);

  final String storageKey;
  final String label;
}

enum DemonCourtQuestCategory {
  records('records', 'Records'),
  reflection('reflection', 'Reflection'),
  savings('savings', 'Savings');

  const DemonCourtQuestCategory(this.storageKey, this.label);

  final String storageKey;
  final String label;
}

/// Immutable centralized specification for one Demon Court quest.
@immutable
class DemonCourtQuestDefinition {
  const DemonCourtQuestDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.period,
    required this.target,
    required this.rewardExp,
    required this.icon,
    this.requiresSavingsWallet = false,
  });

  final String id;
  final String title;
  final String description;
  final DemonCourtQuestCategory category;
  final DemonCourtQuestPeriod period;
  final int target;
  final int rewardExp;
  final IconData icon;
  final bool requiresSavingsWallet;
}

/// Authoritative catalog of all five Demon Court quests (3 daily, 2 weekly).
abstract final class DemonCourtQuestCatalog {
  static const String keeperOfRecordsId = 'keeper_of_records';
  static const String dailyReflectionId = 'daily_reflection';
  static const String savingsHabitId = 'savings_habit';
  static const String steadyKeeperId = 'steady_keeper';
  static const String weeklyReflectionId = 'weekly_reflection';

  static const DemonCourtQuestDefinition keeperOfRecords =
      DemonCourtQuestDefinition(
        id: keeperOfRecordsId,
        title: 'Keeper of Records',
        description: 'Record at least one new eligible financial record today.',
        category: DemonCourtQuestCategory.records,
        period: DemonCourtQuestPeriod.daily,
        target: 1,
        rewardExp: 5,
        icon: Icons.edit_note_rounded,
      );

  static const DemonCourtQuestDefinition dailyReflection =
      DemonCourtQuestDefinition(
        id: dailyReflectionId,
        title: 'Daily Reflection',
        description: 'Open Activity and confirm today\'s financial review.',
        category: DemonCourtQuestCategory.reflection,
        period: DemonCourtQuestPeriod.daily,
        target: 1,
        rewardExp: 5,
        icon: Icons.fact_check_outlined,
      );

  static const DemonCourtQuestDefinition savingsHabit =
      DemonCourtQuestDefinition(
        id: savingsHabitId,
        title: 'Savings Habit',
        description:
            'Make at least one real contribution into a Savings Wallet today.',
        category: DemonCourtQuestCategory.savings,
        period: DemonCourtQuestPeriod.daily,
        target: 1,
        rewardExp: 5,
        icon: Icons.savings_outlined,
        requiresSavingsWallet: true,
      );

  static const DemonCourtQuestDefinition
  steadyKeeper = DemonCourtQuestDefinition(
    id: steadyKeeperId,
    title: 'Steady Keeper',
    description:
        'Record eligible financial activity on at least 3 distinct days this week.',
    category: DemonCourtQuestCategory.records,
    period: DemonCourtQuestPeriod.weekly,
    target: 3,
    rewardExp: 25,
    icon: Icons.calendar_today_rounded,
  );

  static const DemonCourtQuestDefinition weeklyReflection =
      DemonCourtQuestDefinition(
        id: weeklyReflectionId,
        title: 'Weekly Reflection',
        description: 'Open Insights and confirm your weekly financial review.',
        category: DemonCourtQuestCategory.reflection,
        period: DemonCourtQuestPeriod.weekly,
        target: 1,
        rewardExp: 25,
        icon: Icons.insights_rounded,
      );

  static const List<DemonCourtQuestDefinition> dailyQuests =
      <DemonCourtQuestDefinition>[
        keeperOfRecords,
        dailyReflection,
        savingsHabit,
      ];

  static const List<DemonCourtQuestDefinition> weeklyQuests =
      <DemonCourtQuestDefinition>[steadyKeeper, weeklyReflection];

  static const List<DemonCourtQuestDefinition> all =
      <DemonCourtQuestDefinition>[...dailyQuests, ...weeklyQuests];

  static DemonCourtQuestDefinition? byId(String id) {
    for (final def in all) {
      if (def.id == id) return def;
    }
    return null;
  }
}

/// Resolved runtime view of a quest for the active local day or week.
@immutable
class DemonCourtQuestView {
  const DemonCourtQuestView({
    required this.definition,
    required this.instanceKey,
    required this.periodKey,
    required this.startDate,
    required this.endDate,
    required this.progress,
    required this.completedAt,
    required this.claimedAt,
  });

  final DemonCourtQuestDefinition definition;
  final String instanceKey;
  final String periodKey;
  final DateTime startDate;
  final DateTime endDate;
  final int progress;
  final DateTime? completedAt;
  final DateTime? claimedAt;

  int get target => definition.target;
  int get rewardExp => definition.rewardExp;
  bool get isCompleted => completedAt != null || progress >= target;
  bool get isClaimed => claimedAt != null;

  double get progressFraction {
    if (target <= 0) return 1.0;
    return (progress / target).clamp(0.0, 1.0).toDouble();
  }
}

/// Aggregated active Quest Board snapshot derived deterministically for a local
/// reference timestamp.
@immutable
class DemonCourtQuestBoardSummary {
  const DemonCourtQuestBoardSummary({
    required this.dailyKey,
    required this.weeklyKey,
    required this.dailyQuests,
    required this.weeklyQuests,
    required this.totalCompletedAllTime,
  });

  final String dailyKey;
  final String weeklyKey;
  final List<DemonCourtQuestView> dailyQuests;
  final List<DemonCourtQuestView> weeklyQuests;
  final int totalCompletedAllTime;

  int get dailyCompletedCount => dailyQuests.where((q) => q.isCompleted).length;
  int get dailyTotalCount => dailyQuests.length;
  int get weeklyCompletedCount =>
      weeklyQuests.where((q) => q.isCompleted).length;
  int get weeklyTotalCount => weeklyQuests.length;

  bool get isDailyReviewCompleted => dailyQuests.any(
    (q) =>
        q.definition.id == DemonCourtQuestCatalog.dailyReflectionId &&
        q.isCompleted,
  );

  bool get isWeeklyReviewCompleted => weeklyQuests.any(
    (q) =>
        q.definition.id == DemonCourtQuestCatalog.weeklyReflectionId &&
        q.isCompleted,
  );
}

/// Pure, deterministic period-key and Quest Board derivation helper.
abstract final class DemonCourtQuestCalculator {
  /// Formats a local calendar date key as `YYYY-MM-DD`.
  static String formatLocalDateKey(DateTime timestamp) {
    final local = timestamp.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '${local.year}-$month-$day';
  }

  /// Returns local Monday `00:00:00` of the week containing [timestamp].
  static DateTime localWeekStart(DateTime timestamp) {
    final local = timestamp.toLocal();
    final dayStart = DateTime(local.year, local.month, local.day);
    final offsetDays = dayStart.weekday - DateTime.monday;
    return dayStart.subtract(Duration(days: offsetDays));
  }

  /// Returns local Sunday `23:59:59` of the week containing [timestamp].
  static DateTime localWeekEnd(DateTime timestamp) {
    final start = localWeekStart(timestamp);
    return DateTime(start.year, start.month, start.day + 6, 23, 59, 59);
  }

  /// Deterministic weekly period key anchored on local Monday (`week:YYYY-MM-DD`).
  static String formatLocalWeekKey(DateTime timestamp) {
    return 'week:${formatLocalDateKey(localWeekStart(timestamp))}';
  }

  static String instanceKeyFor({
    required String questId,
    required String periodKey,
  }) => '$questId:$periodKey';

  /// Stable EXP ledger idempotency key for a quest reward.
  static String ledgerEventKeyFor(String instanceKey) => 'quest:$instanceKey';

  /// Builds the active Quest Board for [now], omitting `savings_habit` whenever
  /// the user has no eligible active Savings Wallet.
  static DemonCourtQuestBoardSummary buildBoard({
    required List<DemonCourtQuestRecordEntry> records,
    required bool hasActiveSavingsWallet,
    DateTime? now,
  }) {
    final localNow = (now ?? DateTime.now()).toLocal();
    final dayStart = DateTime(localNow.year, localNow.month, localNow.day);
    final dayEnd = DateTime(
      localNow.year,
      localNow.month,
      localNow.day,
      23,
      59,
      59,
    );
    final weekStart = localWeekStart(localNow);
    final weekEnd = localWeekEnd(localNow);

    final dailyKey = formatLocalDateKey(localNow);
    final weeklyKey = formatLocalWeekKey(localNow);

    final byInstance = <String, DemonCourtQuestRecordEntry>{
      for (final r in records) r.instanceKey: r,
    };

    final totalCompletedAllTime = records
        .where((r) => r.completedAt != null)
        .length;

    final dailyViews = <DemonCourtQuestView>[];
    for (final def in DemonCourtQuestCatalog.dailyQuests) {
      if (def.requiresSavingsWallet && !hasActiveSavingsWallet) continue;
      final key = instanceKeyFor(questId: def.id, periodKey: dailyKey);
      final record = byInstance[key];
      dailyViews.add(
        DemonCourtQuestView(
          definition: def,
          instanceKey: key,
          periodKey: dailyKey,
          startDate: dayStart,
          endDate: dayEnd,
          progress: (record?.progress ?? 0).clamp(0, def.target),
          completedAt: record?.completedAt,
          claimedAt: record?.claimedAt,
        ),
      );
    }

    final weeklyViews = <DemonCourtQuestView>[];
    for (final def in DemonCourtQuestCatalog.weeklyQuests) {
      final key = instanceKeyFor(questId: def.id, periodKey: weeklyKey);
      final record = byInstance[key];
      weeklyViews.add(
        DemonCourtQuestView(
          definition: def,
          instanceKey: key,
          periodKey: weeklyKey,
          startDate: weekStart,
          endDate: weekEnd,
          progress: (record?.progress ?? 0).clamp(0, def.target),
          completedAt: record?.completedAt,
          claimedAt: record?.claimedAt,
        ),
      );
    }

    return DemonCourtQuestBoardSummary(
      dailyKey: dailyKey,
      weeklyKey: weeklyKey,
      dailyQuests: List<DemonCourtQuestView>.unmodifiable(dailyViews),
      weeklyQuests: List<DemonCourtQuestView>.unmodifiable(weeklyViews),
      totalCompletedAllTime: totalCompletedAllTime,
    );
  }
}
