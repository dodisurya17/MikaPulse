import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/wallet_ledger_helper.dart';
import '../domain/demon_court_achievement_models.dart';
import '../domain/demon_court_cosmetic_models.dart';
import '../domain/demon_court_models.dart';
import '../domain/demon_court_quest_models.dart';
import '../domain/demon_court_streak_models.dart';
import 'demon_court_exp_engine.dart';

/// Combined result returned when a user action triggers Quest completions,
/// Achievement unlocks, or Financial Streak milestones.
@immutable
class DemonCourtProgressionOutcome {
  const DemonCourtProgressionOutcome({
    this.bonusExpAwarded = 0,
    this.completedQuests = const <DemonCourtQuestDefinition>[],
    this.unlockedAchievements = const <DemonCourtAchievementDefinition>[],
    this.reachedStreakMilestones = const <DemonCourtStreakMilestone>[],
    this.newlyUnlockedRanks = const <DemonCourtRank>[],
    this.lifetimeExpAfter = 0,
  });

  static const DemonCourtProgressionOutcome none =
      DemonCourtProgressionOutcome();

  final int bonusExpAwarded;
  final List<DemonCourtQuestDefinition> completedQuests;
  final List<DemonCourtAchievementDefinition> unlockedAchievements;
  final List<DemonCourtStreakMilestone> reachedStreakMilestones;
  final List<DemonCourtRank> newlyUnlockedRanks;
  final int lifetimeExpAfter;

  bool get hasAnyReward =>
      bonusExpAwarded > 0 ||
      completedQuests.isNotEmpty ||
      unlockedAchievements.isNotEmpty ||
      reachedStreakMilestones.isNotEmpty;
}

/// Transactional progression engine coordinating Demon Court Quests,
/// Achievement Collection, Financial Streaks, and Cosmetic unlocks inside the
/// same authoritative SQLite transaction & unified EXP ledger.
abstract final class DemonCourtProgressionEngine {
  /// Runs inside the caller's active SQLite transaction when a valid new
  /// ordinary transaction (income/expense), loan disbursement, or loan
  /// repayment is committed.
  static Future<DemonCourtProgressionOutcome> onEligibleRecordCommitted(
    AppDatabase db, {
    required String triggerSource,
    bool loanSettled = false,
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).toLocal();
    final completedQuests = <DemonCourtQuestDefinition>[];
    final unlockedAchievements = <DemonCourtAchievementDefinition>[];
    final reachedMilestones = <DemonCourtStreakMilestone>[];
    final newlyUnlockedRanks = <DemonCourtRank>[];
    var totalBonusExp = 0;

    // 1. Record qualifying streak day & check one-time streak milestones.
    final streakResult = await _recordQualifyingStreakDay(
      db,
      triggerSource: triggerSource,
      now: timestamp,
    );
    totalBonusExp += streakResult.expAwarded;
    reachedMilestones.addAll(streakResult.milestones);
    newlyUnlockedRanks.addAll(streakResult.ranks);

    // 2. Daily Quest A: Keeper of Records (+5 EXP, once per local day).
    final dailyResult = await _advanceAndCompleteQuest(
      db,
      definition: DemonCourtQuestCatalog.keeperOfRecords,
      periodKey: DemonCourtQuestCalculator.formatLocalDateKey(timestamp),
      newProgress: 1,
      now: timestamp,
    );
    if (dailyResult.justCompleted) {
      completedQuests.add(DemonCourtQuestCatalog.keeperOfRecords);
      totalBonusExp += dailyResult.expAwarded;
      newlyUnlockedRanks.addAll(dailyResult.ranks);
    }

    // 3. Weekly Quest D: Steady Keeper (+25 EXP for 3 distinct days this week).
    final distinctDaysThisWeek = await _countEligibleRecordDaysInWeek(
      db,
      now: timestamp,
    );
    final weeklyResult = await _advanceAndCompleteQuest(
      db,
      definition: DemonCourtQuestCatalog.steadyKeeper,
      periodKey: DemonCourtQuestCalculator.formatLocalWeekKey(timestamp),
      newProgress: distinctDaysThisWeek,
      now: timestamp,
    );
    if (weeklyResult.justCompleted) {
      completedQuests.add(DemonCourtQuestCatalog.steadyKeeper);
      totalBonusExp += weeklyResult.expAwarded;
      newlyUnlockedRanks.addAll(weeklyResult.ranks);
    }

    // 4. Evaluate record-keeping, loan, quest, streak, and rank achievements.
    final achResult = await _evaluateAchievements(
      db,
      checkRecordCounts: true,
      checkSavings: false,
      loanSettled: loanSettled,
      currentStreakBest: streakResult.bestStreak,
      now: timestamp,
    );
    totalBonusExp += achResult.expAwarded;
    unlockedAchievements.addAll(achResult.unlocked);
    newlyUnlockedRanks.addAll(achResult.ranks);

    final lifetimeAfter = await DemonCourtExpEngine.computeLifetimeExp(db);
    return DemonCourtProgressionOutcome(
      bonusExpAwarded: totalBonusExp,
      completedQuests: completedQuests,
      unlockedAchievements: unlockedAchievements,
      reachedStreakMilestones: reachedMilestones,
      newlyUnlockedRanks: _dedupeRanks(newlyUnlockedRanks),
      lifetimeExpAfter: lifetimeAfter,
    );
  }

  /// Runs inside the caller's active SQLite transaction when a real wallet-to-
  /// wallet Savings contribution (`ordinary -> Savings Wallet`) commits.
  static Future<DemonCourtProgressionOutcome> onSavingsContributionCommitted(
    AppDatabase db, {
    int? goalId,
    DateTime? now,
  }) async {
    final timestamp = (now ?? DateTime.now()).toLocal();
    final completedQuests = <DemonCourtQuestDefinition>[];
    final unlockedAchievements = <DemonCourtAchievementDefinition>[];
    final reachedMilestones = <DemonCourtStreakMilestone>[];
    final newlyUnlockedRanks = <DemonCourtRank>[];
    var totalBonusExp = 0;

    // 1. Record qualifying streak day.
    final streakResult = await _recordQualifyingStreakDay(
      db,
      triggerSource: 'savings_contribution',
      now: timestamp,
    );
    totalBonusExp += streakResult.expAwarded;
    reachedMilestones.addAll(streakResult.milestones);
    newlyUnlockedRanks.addAll(streakResult.ranks);

    // 2. Daily Quest C: Savings Habit (+5 EXP, once per local day).
    final questResult = await _advanceAndCompleteQuest(
      db,
      definition: DemonCourtQuestCatalog.savingsHabit,
      periodKey: DemonCourtQuestCalculator.formatLocalDateKey(timestamp),
      newProgress: 1,
      now: timestamp,
    );
    if (questResult.justCompleted) {
      completedQuests.add(DemonCourtQuestCatalog.savingsHabit);
      totalBonusExp += questResult.expAwarded;
      newlyUnlockedRanks.addAll(questResult.ranks);
    }

    // 3. Evaluate savings, quest, streak, and rank achievements.
    final achResult = await _evaluateAchievements(
      db,
      checkRecordCounts: false,
      checkSavings: true,
      savingsGoalIdHint: goalId,
      loanSettled: false,
      currentStreakBest: streakResult.bestStreak,
      now: timestamp,
    );
    totalBonusExp += achResult.expAwarded;
    unlockedAchievements.addAll(achResult.unlocked);
    newlyUnlockedRanks.addAll(achResult.ranks);

    final lifetimeAfter = await DemonCourtExpEngine.computeLifetimeExp(db);
    return DemonCourtProgressionOutcome(
      bonusExpAwarded: totalBonusExp,
      completedQuests: completedQuests,
      unlockedAchievements: unlockedAchievements,
      reachedStreakMilestones: reachedMilestones,
      newlyUnlockedRanks: _dedupeRanks(newlyUnlockedRanks),
      lifetimeExpAfter: lifetimeAfter,
    );
  }

  /// Explicitly completes Daily Quest B (`Daily Reflection`, +5 EXP) and
  /// qualifies today's Financial Streak when the user confirms a daily review
  /// inside Activity.
  static Future<DemonCourtProgressionOutcome> completeDailyReview(
    AppDatabase db, {
    DateTime? now,
  }) {
    return db.transaction<DemonCourtProgressionOutcome>(() async {
      final timestamp = (now ?? DateTime.now()).toLocal();
      final completedQuests = <DemonCourtQuestDefinition>[];
      final unlockedAchievements = <DemonCourtAchievementDefinition>[];
      final reachedMilestones = <DemonCourtStreakMilestone>[];
      final newlyUnlockedRanks = <DemonCourtRank>[];
      var totalBonusExp = 0;

      final streakResult = await _recordQualifyingStreakDay(
        db,
        triggerSource: 'daily_review',
        now: timestamp,
      );
      totalBonusExp += streakResult.expAwarded;
      reachedMilestones.addAll(streakResult.milestones);
      newlyUnlockedRanks.addAll(streakResult.ranks);

      final questResult = await _advanceAndCompleteQuest(
        db,
        definition: DemonCourtQuestCatalog.dailyReflection,
        periodKey: DemonCourtQuestCalculator.formatLocalDateKey(timestamp),
        newProgress: 1,
        now: timestamp,
      );
      if (questResult.justCompleted) {
        completedQuests.add(DemonCourtQuestCatalog.dailyReflection);
        totalBonusExp += questResult.expAwarded;
        newlyUnlockedRanks.addAll(questResult.ranks);
      }

      final achResult = await _evaluateAchievements(
        db,
        checkRecordCounts: false,
        checkSavings: false,
        loanSettled: false,
        currentStreakBest: streakResult.bestStreak,
        now: timestamp,
      );
      totalBonusExp += achResult.expAwarded;
      unlockedAchievements.addAll(achResult.unlocked);
      newlyUnlockedRanks.addAll(achResult.ranks);

      final lifetimeAfter = await DemonCourtExpEngine.computeLifetimeExp(db);
      return DemonCourtProgressionOutcome(
        bonusExpAwarded: totalBonusExp,
        completedQuests: completedQuests,
        unlockedAchievements: unlockedAchievements,
        reachedStreakMilestones: reachedMilestones,
        newlyUnlockedRanks: _dedupeRanks(newlyUnlockedRanks),
        lifetimeExpAfter: lifetimeAfter,
      );
    });
  }

  /// Explicitly completes Weekly Quest E (`Weekly Reflection`, +25 EXP) and
  /// qualifies today's Financial Streak when the user confirms a weekly review
  /// inside Insights.
  static Future<DemonCourtProgressionOutcome> completeWeeklyReview(
    AppDatabase db, {
    DateTime? now,
  }) {
    return db.transaction<DemonCourtProgressionOutcome>(() async {
      final timestamp = (now ?? DateTime.now()).toLocal();
      final completedQuests = <DemonCourtQuestDefinition>[];
      final unlockedAchievements = <DemonCourtAchievementDefinition>[];
      final reachedMilestones = <DemonCourtStreakMilestone>[];
      final newlyUnlockedRanks = <DemonCourtRank>[];
      var totalBonusExp = 0;

      final streakResult = await _recordQualifyingStreakDay(
        db,
        triggerSource: 'weekly_review',
        now: timestamp,
      );
      totalBonusExp += streakResult.expAwarded;
      reachedMilestones.addAll(streakResult.milestones);
      newlyUnlockedRanks.addAll(streakResult.ranks);

      final questResult = await _advanceAndCompleteQuest(
        db,
        definition: DemonCourtQuestCatalog.weeklyReflection,
        periodKey: DemonCourtQuestCalculator.formatLocalWeekKey(timestamp),
        newProgress: 1,
        now: timestamp,
      );
      if (questResult.justCompleted) {
        completedQuests.add(DemonCourtQuestCatalog.weeklyReflection);
        totalBonusExp += questResult.expAwarded;
        newlyUnlockedRanks.addAll(questResult.ranks);
      }

      final achResult = await _evaluateAchievements(
        db,
        checkRecordCounts: false,
        checkSavings: false,
        loanSettled: false,
        currentStreakBest: streakResult.bestStreak,
        now: timestamp,
      );
      totalBonusExp += achResult.expAwarded;
      unlockedAchievements.addAll(achResult.unlocked);
      newlyUnlockedRanks.addAll(achResult.ranks);

      final lifetimeAfter = await DemonCourtExpEngine.computeLifetimeExp(db);
      return DemonCourtProgressionOutcome(
        bonusExpAwarded: totalBonusExp,
        completedQuests: completedQuests,
        unlockedAchievements: unlockedAchievements,
        reachedStreakMilestones: reachedMilestones,
        newlyUnlockedRanks: _dedupeRanks(newlyUnlockedRanks),
        lifetimeExpAfter: lifetimeAfter,
      );
    });
  }

  /// Validates and persists profile cosmetic selections (title, featured
  /// achievement, and frame) while rejecting locked items.
  static Future<void> saveCosmetics(
    AppDatabase db, {
    required String? equippedTitleId,
    required String? featuredAchievementId,
    required String? selectedFrameId,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    await db.transaction(() async {
      final lifetime = await DemonCourtExpEngine.computeLifetimeExp(db);
      final unlocks = await db.select(db.demonCourtBadgeUnlocks).get();
      final buckets = await db.select(db.monthlyIncomeExpBuckets).get();
      final rankSummary = DemonCourtCalculator.buildSummary(
        rawLifetimeExp: lifetime,
        unlocks: unlocks,
        monthlyBuckets: buckets,
        now: timestamp,
      );

      final achRows = await db.select(db.demonCourtAchievements).get();
      final achSummary = DemonCourtAchievementSummary(
        items: const <DemonCourtAchievementView>[],
        unlockedById: <String, DemonCourtAchievementEntry>{
          for (final a in achRows) a.achievementId: a,
        },
      );

      final streakDays = await db.select(db.demonCourtStreakDays).get();
      final streakState = await (db.select(
        db.demonCourtStreakState,
      )..where((s) => s.id.equals(1))).getSingleOrNull();
      final streakSummary = DemonCourtStreakCalculator.compute(
        qualifyingDays: streakDays,
        storedState: streakState,
        now: timestamp,
      );

      final completedQuestCountRow = await db
          .customSelect(
            'SELECT COUNT(*) AS cnt FROM demon_court_quest_records '
            'WHERE completed_at IS NOT NULL',
            readsFrom: {db.demonCourtQuestRecords},
          )
          .getSingle();
      final completedQuests = completedQuestCountRow.read<int>('cnt');

      final overview = DemonCourtCosmeticOverview.resolve(
        stored: null,
        rankSummary: rankSummary,
        achievementSummary: achSummary,
        bestStreak: streakSummary.bestStreak,
        totalCompletedQuests: completedQuests,
      );

      if (equippedTitleId != null &&
          !overview.isTitleUnlocked(equippedTitleId)) {
        throw StateError('Cannot equip a locked title.');
      }
      if (featuredAchievementId != null &&
          !achSummary.isUnlocked(featuredAchievementId)) {
        throw StateError('Cannot feature a locked achievement.');
      }
      if (selectedFrameId != null &&
          !overview.isFrameUnlocked(selectedFrameId)) {
        throw StateError('Cannot equip a locked profile frame.');
      }

      await db
          .into(db.demonCourtProfileCosmetics)
          .insert(
            DemonCourtProfileCosmeticsCompanion.insert(
              id: const Value(1),
              equippedTitleId: Value(equippedTitleId),
              featuredAchievementId: Value(featuredAchievementId),
              selectedFrameId: Value(selectedFrameId),
              updatedAt: Value(timestamp),
            ),
            mode: InsertMode.insertOrReplace,
          );
    });
  }

  /// Syncs cosmetic rank achievements (`court_ascendant`, `abyssal_sovereign`)
  /// safely (e.g. after historical backfill or rank jumps).
  static Future<void> syncRankAchievements(
    AppDatabase db, {
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    await _evaluateAchievements(
      db,
      checkRecordCounts: false,
      checkSavings: false,
      loanSettled: false,
      currentStreakBest: 0,
      now: timestamp,
    );
  }

  static Future<
    ({
      int expAwarded,
      int bestStreak,
      List<DemonCourtStreakMilestone> milestones,
      List<DemonCourtRank> ranks,
    })
  >
  _recordQualifyingStreakDay(
    AppDatabase db, {
    required String triggerSource,
    required DateTime now,
  }) async {
    final dateKey = DemonCourtQuestCalculator.formatLocalDateKey(now);

    await db
        .into(db.demonCourtStreakDays)
        .insert(
          DemonCourtStreakDaysCompanion.insert(
            dateKey: dateKey,
            triggerSource: triggerSource,
            qualifiedAt: now,
          ),
          mode: InsertMode.insertOrIgnore,
        );

    final allDays = await db.select(db.demonCourtStreakDays).get();
    final existingState = await (db.select(
      db.demonCourtStreakState,
    )..where((s) => s.id.equals(1))).getSingleOrNull();

    final summary = DemonCourtStreakCalculator.compute(
      qualifyingDays: allDays,
      storedState: existingState,
      now: now,
    );

    await db
        .into(db.demonCourtStreakState)
        .insert(
          DemonCourtStreakStateCompanion.insert(
            id: const Value(1),
            currentStreak: Value(summary.currentStreak),
            bestStreak: Value(summary.bestStreak),
            lastQualifyingDate: Value(summary.lastQualifyingDate),
            updatedAt: Value(now),
          ),
          mode: InsertMode.insertOrReplace,
        );

    var expAwarded = 0;
    final reached = <DemonCourtStreakMilestone>[];
    final ranks = <DemonCourtRank>[];

    for (final milestone in DemonCourtStreakCatalog.milestones) {
      if (summary.currentStreak < milestone.days &&
          summary.bestStreak < milestone.days) {
        break;
      }
      final outcome = await DemonCourtExpEngine.awardUniqueRewardExp(
        db,
        eventKey: milestone.ledgerEventKey,
        sourceEventType: 'streak_milestone',
        expAmount: milestone.rewardExp,
        rewardCategory: DemonCourtExpEngine.categoryStreakMilestone,
        sourceRecordId: milestone.days,
        now: now,
      );
      if (outcome.hasPositiveReward) {
        expAwarded += outcome.awardedExp;
        reached.add(milestone);
        ranks.addAll(outcome.newlyUnlockedRanks);
      }
    }

    return (
      expAwarded: expAwarded,
      bestStreak: summary.bestStreak,
      milestones: reached,
      ranks: ranks,
    );
  }

  static Future<
    ({bool justCompleted, int expAwarded, List<DemonCourtRank> ranks})
  >
  _advanceAndCompleteQuest(
    AppDatabase db, {
    required DemonCourtQuestDefinition definition,
    required String periodKey,
    required int newProgress,
    required DateTime now,
  }) async {
    final instanceKey = DemonCourtQuestCalculator.instanceKeyFor(
      questId: definition.id,
      periodKey: periodKey,
    );

    final existing = await (db.select(
      db.demonCourtQuestRecords,
    )..where((q) => q.instanceKey.equals(instanceKey))).getSingleOrNull();

    if (existing != null && existing.claimedAt != null) {
      return (
        justCompleted: false,
        expAwarded: 0,
        ranks: const <DemonCourtRank>[],
      );
    }

    final clampedProgress = newProgress.clamp(0, definition.target);
    final effectiveProgress =
        existing != null && existing.progress > clampedProgress
        ? existing.progress
        : clampedProgress;
    final meetsTarget = effectiveProgress >= definition.target;

    if (!meetsTarget) {
      await db
          .into(db.demonCourtQuestRecords)
          .insert(
            DemonCourtQuestRecordsCompanion.insert(
              instanceKey: instanceKey,
              questId: definition.id,
              periodType: definition.period.storageKey,
              periodKey: periodKey,
              progress: Value(effectiveProgress),
              target: definition.target,
              rewardExp: definition.rewardExp,
              updatedAt: Value(now),
            ),
            mode: InsertMode.insertOrReplace,
          );
      return (
        justCompleted: false,
        expAwarded: 0,
        ranks: const <DemonCourtRank>[],
      );
    }

    final expOutcome = await DemonCourtExpEngine.awardUniqueRewardExp(
      db,
      eventKey: DemonCourtQuestCalculator.ledgerEventKeyFor(instanceKey),
      sourceEventType: 'quest_reward',
      expAmount: definition.rewardExp,
      rewardCategory: DemonCourtExpEngine.categoryQuestReward,
      now: now,
    );

    await db
        .into(db.demonCourtQuestRecords)
        .insert(
          DemonCourtQuestRecordsCompanion.insert(
            instanceKey: instanceKey,
            questId: definition.id,
            periodType: definition.period.storageKey,
            periodKey: periodKey,
            progress: Value(definition.target),
            target: definition.target,
            rewardExp: definition.rewardExp,
            completedAt: Value(existing?.completedAt ?? now),
            claimedAt: Value(now),
            updatedAt: Value(now),
          ),
          mode: InsertMode.insertOrReplace,
        );

    return (
      justCompleted: true,
      expAwarded: expOutcome.awardedExp,
      ranks: expOutcome.newlyUnlockedRanks,
    );
  }

  /// Counts distinct local calendar days in the active Monday–Sunday week that
  /// have at least one eligible financial record (`transactions`, `loans`, or
  /// `loan_repayments`) using bounded date queries.
  static Future<int> _countEligibleRecordDaysInWeek(
    AppDatabase db, {
    required DateTime now,
  }) async {
    final weekStart = DemonCourtQuestCalculator.localWeekStart(now);
    final nextWeekStart = DateTime(
      weekStart.year,
      weekStart.month,
      weekStart.day + 7,
    );

    final dayKeys = <String>{};

    // Query transactions created in the current local week.
    final txRows =
        await (db.select(db.transactions)..where(
              (t) =>
                  (t.type.equals('income') | t.type.equals('expense')) &
                  t.createdAt.isBiggerOrEqualValue(weekStart) &
                  t.createdAt.isSmallerThanValue(nextWeekStart),
            ))
            .get();
    for (final tx in txRows) {
      dayKeys.add(DemonCourtQuestCalculator.formatLocalDateKey(tx.createdAt));
    }

    final loanRows =
        await (db.select(db.loans)..where(
              (l) =>
                  l.isVoided.equals(false) &
                  l.createdAt.isBiggerOrEqualValue(weekStart) &
                  l.createdAt.isSmallerThanValue(nextWeekStart),
            ))
            .get();
    for (final loan in loanRows) {
      dayKeys.add(DemonCourtQuestCalculator.formatLocalDateKey(loan.createdAt));
    }

    final repaymentRows =
        await (db.select(db.loanRepayments)..where(
              (r) =>
                  r.isVoided.equals(false) &
                  r.createdAt.isBiggerOrEqualValue(weekStart) &
                  r.createdAt.isSmallerThanValue(nextWeekStart),
            ))
            .get();
    for (final repayment in repaymentRows) {
      dayKeys.add(
        DemonCourtQuestCalculator.formatLocalDateKey(repayment.createdAt),
      );
    }

    return dayKeys.length;
  }

  static Future<
    ({
      int expAwarded,
      List<DemonCourtAchievementDefinition> unlocked,
      List<DemonCourtRank> ranks,
    })
  >
  _evaluateAchievements(
    AppDatabase db, {
    required bool checkRecordCounts,
    required bool checkSavings,
    int? savingsGoalIdHint,
    required bool loanSettled,
    required int currentStreakBest,
    required DateTime now,
  }) async {
    final existingRows = await db.select(db.demonCourtAchievements).get();
    final alreadyUnlocked = <String>{
      for (final row in existingRows) row.achievementId,
    };

    var expAwarded = 0;
    final unlocked = <DemonCourtAchievementDefinition>[];
    final ranks = <DemonCourtRank>[];

    Future<void> unlockIfNew(
      String achievementId, {
      required int progressValue,
    }) async {
      if (alreadyUnlocked.contains(achievementId)) return;
      final def = DemonCourtAchievementCatalog.byId(achievementId);
      if (def == null) return;

      alreadyUnlocked.add(achievementId);
      await db
          .into(db.demonCourtAchievements)
          .insert(
            DemonCourtAchievementsCompanion.insert(
              achievementId: def.id,
              category: def.category.storageKey,
              rewardExp: Value(def.rewardExp),
              progressValue: Value(progressValue),
              unlockedAt: now,
            ),
            mode: InsertMode.insertOrIgnore,
          );

      if (!def.isCosmeticOnly && def.rewardExp > 0) {
        final expOutcome = await DemonCourtExpEngine.awardUniqueRewardExp(
          db,
          eventKey: DemonCourtAchievementCatalog.ledgerEventKeyFor(def.id),
          sourceEventType: 'achievement_reward',
          expAmount: def.rewardExp,
          rewardCategory: DemonCourtExpEngine.categoryAchievementReward,
          now: now,
        );
        expAwarded += expOutcome.awardedExp;
        ranks.addAll(expOutcome.newlyUnlockedRanks);
      }

      unlocked.add(def);
    }

    // 1. Record keeping achievements (SQLite COUNT aggregates — never loads rows).
    if (checkRecordCounts &&
        (!alreadyUnlocked.contains(
              DemonCourtAchievementCatalog.firstLedgerId,
            ) ||
            !alreadyUnlocked.contains(
              DemonCourtAchievementCatalog.ledgerKeeperId,
            ) ||
            !alreadyUnlocked.contains(
              DemonCourtAchievementCatalog.masterArchivistId,
            ))) {
      final totalEligible = await _countAllValidEligibleRecords(db);
      if (totalEligible >= 1) {
        await unlockIfNew(
          DemonCourtAchievementCatalog.firstLedgerId,
          progressValue: totalEligible,
        );
      }
      if (totalEligible >= 50) {
        await unlockIfNew(
          DemonCourtAchievementCatalog.ledgerKeeperId,
          progressValue: totalEligible,
        );
      }
      if (totalEligible >= 250) {
        await unlockIfNew(
          DemonCourtAchievementCatalog.masterArchivistId,
          progressValue: totalEligible,
        );
      }
    }

    // 2. Savings achievements (canonical Savings Wallet balances only, zero double-count).
    if (checkSavings) {
      if (!alreadyUnlocked.contains(
        DemonCourtAchievementCatalog.firstContributionId,
      )) {
        final contribCountRow = await db
            .customSelect(
              "SELECT COUNT(*) AS cnt FROM transfers "
              "WHERE kind = 'savings_contribution' AND is_voided = 0",
              readsFrom: {db.transfers},
            )
            .getSingle();
        final contribCount = contribCountRow.read<int>('cnt');
        if (contribCount >= 1) {
          await unlockIfNew(
            DemonCourtAchievementCatalog.firstContributionId,
            progressValue: contribCount,
          );
        }
      }

      if (!alreadyUnlocked.contains(
        DemonCourtAchievementCatalog.goalGuardianId,
      )) {
        final hasCompletedGoal = await _hasCompletedSavingsGoal(
          db,
          goalIdHint: savingsGoalIdHint,
        );
        if (hasCompletedGoal) {
          await unlockIfNew(
            DemonCourtAchievementCatalog.goalGuardianId,
            progressValue: 1,
          );
        }
      }

      if (!alreadyUnlocked.contains(
        DemonCourtAchievementCatalog.treasureKeeperId,
      )) {
        final totalSavingsBalance = await _computeCombinedSavingsWalletBalances(
          db,
        );
        if (totalSavingsBalance >=
            DemonCourtAchievementCatalog.treasureKeeperTargetRupiah) {
          await unlockIfNew(
            DemonCourtAchievementCatalog.treasureKeeperId,
            progressValue: totalSavingsBalance,
          );
        }
      }
    }

    // 3. Loan achievement: Trust Returned (only on genuine full settlement).
    if (loanSettled &&
        !alreadyUnlocked.contains(
          DemonCourtAchievementCatalog.trustReturnedId,
        )) {
      await unlockIfNew(
        DemonCourtAchievementCatalog.trustReturnedId,
        progressValue: 1,
      );
    }

    // 4. Quest progression achievements (10 & 50 completed unique quests).
    if (!alreadyUnlocked.contains(
          DemonCourtAchievementCatalog.questInitiateId,
        ) ||
        !alreadyUnlocked.contains(
          DemonCourtAchievementCatalog.questVeteranId,
        )) {
      final questCountRow = await db
          .customSelect(
            'SELECT COUNT(*) AS cnt FROM demon_court_quest_records '
            'WHERE completed_at IS NOT NULL',
            readsFrom: {db.demonCourtQuestRecords},
          )
          .getSingle();
      final completedQuests = questCountRow.read<int>('cnt');
      if (completedQuests >= 10) {
        await unlockIfNew(
          DemonCourtAchievementCatalog.questInitiateId,
          progressValue: completedQuests,
        );
      }
      if (completedQuests >= 50) {
        await unlockIfNew(
          DemonCourtAchievementCatalog.questVeteranId,
          progressValue: completedQuests,
        );
      }
    }

    // 5. Streak achievements (7 & 30 days).
    if (currentStreakBest >= 7) {
      await unlockIfNew(
        DemonCourtAchievementCatalog.steadyHandId,
        progressValue: currentStreakBest,
      );
    }
    if (currentStreakBest >= 30) {
      await unlockIfNew(
        DemonCourtAchievementCatalog.ironResolveId,
        progressValue: currentStreakBest,
      );
    }

    // 6. Cosmetic-only Demon Court rank achievements (Level 8 & Level 10).
    // Checked last using final post-reward lifetime EXP (zero circular EXP!).
    if (!alreadyUnlocked.contains(
          DemonCourtAchievementCatalog.courtAscendantId,
        ) ||
        !alreadyUnlocked.contains(
          DemonCourtAchievementCatalog.abyssalSovereignId,
        )) {
      final lifetimeExp = await DemonCourtExpEngine.computeLifetimeExp(db);
      final currentRank = DemonCourtCalculator.resolveRankForExp(lifetimeExp);
      if (currentRank.level >= 8) {
        await unlockIfNew(
          DemonCourtAchievementCatalog.courtAscendantId,
          progressValue: currentRank.level,
        );
      }
      if (currentRank.level >= 10) {
        await unlockIfNew(
          DemonCourtAchievementCatalog.abyssalSovereignId,
          progressValue: currentRank.level,
        );
      }
    }

    return (expAwarded: expAwarded, unlocked: unlocked, ranks: ranks);
  }

  static Future<int> _countAllValidEligibleRecords(AppDatabase db) async {
    final txRow = await db
        .customSelect(
          "SELECT COUNT(*) AS cnt FROM transactions "
          "WHERE (type = 'income' OR type = 'expense') AND amount > 0",
          readsFrom: {db.transactions},
        )
        .getSingle();
    final loanRow = await db
        .customSelect(
          'SELECT COUNT(*) AS cnt FROM loans WHERE is_voided = 0',
          readsFrom: {db.loans},
        )
        .getSingle();
    final repaymentRow = await db
        .customSelect(
          'SELECT COUNT(*) AS cnt FROM loan_repayments r '
          'INNER JOIN loans l ON l.id = r.loan_id '
          'WHERE r.is_voided = 0 AND l.is_voided = 0',
          readsFrom: {db.loanRepayments, db.loans},
        )
        .getSingle();
    return txRow.read<int>('cnt') +
        loanRow.read<int>('cnt') +
        repaymentRow.read<int>('cnt');
  }

  static Future<bool> _hasCompletedSavingsGoal(
    AppDatabase db, {
    int? goalIdHint,
  }) async {
    final goalsQuery = db.select(db.savingsGoals)
      ..where((g) => g.isDeleted.equals(false));
    if (goalIdHint != null) {
      goalsQuery.where((g) => g.id.equals(goalIdHint));
    }
    final goals = await goalsQuery.get();
    for (final goal in goals) {
      if (goal.targetAmount <= 0) continue;
      final sumRow = await db
          .customSelect(
            "SELECT COALESCE(SUM(CASE "
            "WHEN type IN ('contribution', 'allocation') THEN amount "
            "WHEN type IN ('withdrawal', 'allocation_release') THEN -amount "
            "ELSE 0 END), 0) AS saved "
            'FROM savings_movements '
            'WHERE goal_id = ? AND is_voided = 0',
            variables: [Variable.withInt(goal.id)],
            readsFrom: {db.savingsMovements},
          )
          .getSingle();
      final saved = sumRow.read<int>('saved');
      if (saved >= goal.targetAmount) return true;
    }
    return false;
  }

  /// Sums actual balances of all non-archived designated Savings Wallets using
  /// canonical wallet ledger math (never adds goal allocations!).
  static Future<int> _computeCombinedSavingsWalletBalances(
    AppDatabase db,
  ) async {
    final savingsWallets =
        await (db.select(db.wallets)..where(
              (w) =>
                  w.isArchived.equals(false) & w.isSavingsWallet.equals(true),
            ))
            .get();
    var total = 0;
    for (final wallet in savingsWallets) {
      total += await WalletLedgerHelper.computeWalletBalance(db, wallet.id);
    }
    return total;
  }

  static List<DemonCourtRank> _dedupeRanks(List<DemonCourtRank> ranks) {
    final seen = <int>{};
    final result = <DemonCourtRank>[];
    for (final r in ranks) {
      if (seen.add(r.level)) result.add(r);
    }
    result.sort((a, b) => a.level.compareTo(b.level));
    return result;
  }
}
