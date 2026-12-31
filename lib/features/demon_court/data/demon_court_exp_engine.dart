import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../domain/demon_court_models.dart';

/// Transactional EXP ledger and rank unlock engine.
///
/// Designed to run inside the caller's existing SQLite transaction so every
/// financial write, monthly income bucket update, ledger entry, and badge
/// unlock commit atomically together.
abstract final class DemonCourtExpEngine {
  static const String categoryFixed = 'non_income_fixed';
  static const String categoryMonthlyIncome = 'monthly_income_progressive';
  static const String categoryCompensating = 'compensating_adjustment';
  static const String categoryQuestReward = 'quest_reward';
  static const String categoryAchievementReward = 'achievement_reward';
  static const String categoryStreakMilestone = 'streak_milestone';

  /// Stable event key builders for fixed non-income records.
  static String expenseEventKey(int txId) => 'expense:$txId';
  static String expenseReversalKey(int txId) => 'expense_reversal:$txId';
  static String loanEventKey(int loanId) => 'loan:$loanId';
  static String loanReversalKey(int loanId) => 'loan_reversal:$loanId';
  static String repaymentEventKey(int repaymentId) => 'repayment:$repaymentId';
  static String repaymentReversalKey(int repaymentId) =>
      'repayment_reversal:$repaymentId';

  /// Awards fixed `+10 EXP` for a unique eligible non-income financial record
  /// (expense, loan disbursement, or loan repayment).
  ///
  /// Idempotent: calling repeatedly with the same [eventKey] is a safe no-op.
  static Future<DemonCourtExpOutcome> awardFixedRecordExp(
    AppDatabase db, {
    required String eventKey,
    required String sourceEventType,
    required int sourceRecordId,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();

    final existing = await (db.select(
      db.expLedger,
    )..where((e) => e.eventKey.equals(eventKey))).getSingleOrNull();
    if (existing != null) {
      final lifetime = await computeLifetimeExp(db);
      return DemonCourtExpOutcome(
        awardedExp: 0,
        rewardCategory: categoryFixed,
        lifetimeExpAfter: lifetime,
      );
    }

    await db
        .into(db.expLedger)
        .insert(
          ExpLedgerCompanion.insert(
            eventKey: eventKey,
            sourceEventType: sourceEventType,
            sourceRecordId: Value(sourceRecordId),
            expAmount: DemonCourtCatalog.fixedNonIncomeExp,
            rewardCategory: categoryFixed,
            createdAt: Value(timestamp),
          ),
        );

    final lifetimeAfter = await computeLifetimeExp(db);
    final unlocked = await _syncRankUnlocks(
      db,
      lifetimeExp: lifetimeAfter,
      timestamp: timestamp,
    );

    return DemonCourtExpOutcome(
      awardedExp: DemonCourtCatalog.fixedNonIncomeExp,
      rewardCategory: categoryFixed,
      lifetimeExpAfter: lifetimeAfter,
      newlyUnlockedRanks: unlocked,
    );
  }

  /// Idempotently awards [expAmount] into the unified `exp_ledger` for a
  /// Quest, Achievement, or Streak Milestone using a stable [eventKey].
  static Future<DemonCourtExpOutcome> awardUniqueRewardExp(
    AppDatabase db, {
    required String eventKey,
    required String sourceEventType,
    required int expAmount,
    required String rewardCategory,
    int? sourceRecordId,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    if (expAmount <= 0) {
      final lifetime = await computeLifetimeExp(db);
      return DemonCourtExpOutcome(
        awardedExp: 0,
        rewardCategory: rewardCategory,
        lifetimeExpAfter: lifetime,
      );
    }

    final existing = await (db.select(
      db.expLedger,
    )..where((e) => e.eventKey.equals(eventKey))).getSingleOrNull();
    if (existing != null) {
      final lifetime = await computeLifetimeExp(db);
      return DemonCourtExpOutcome(
        awardedExp: 0,
        rewardCategory: rewardCategory,
        lifetimeExpAfter: lifetime,
      );
    }

    await db
        .into(db.expLedger)
        .insert(
          ExpLedgerCompanion.insert(
            eventKey: eventKey,
            sourceEventType: sourceEventType,
            sourceRecordId: Value(sourceRecordId),
            expAmount: expAmount,
            rewardCategory: rewardCategory,
            createdAt: Value(timestamp),
          ),
        );

    final lifetimeAfter = await computeLifetimeExp(db);
    final unlocked = await _syncRankUnlocks(
      db,
      lifetimeExp: lifetimeAfter,
      timestamp: timestamp,
    );

    return DemonCourtExpOutcome(
      awardedExp: expAmount,
      rewardCategory: rewardCategory,
      lifetimeExpAfter: lifetimeAfter,
      newlyUnlockedRanks: unlocked,
    );
  }

  /// Appends an auditable compensating `-10 EXP` ledger entry if
  /// [originalEventKey] previously awarded EXP and [reversalEventKey] has not
  /// yet been recorded.
  ///
  /// Historical badge unlocks are preserved even if current EXP drops below
  /// a previous threshold.
  static Future<DemonCourtExpOutcome> reverseFixedRecordExp(
    AppDatabase db, {
    required String originalEventKey,
    required String reversalEventKey,
    required String sourceEventType,
    required int sourceRecordId,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();

    final original = await (db.select(
      db.expLedger,
    )..where((e) => e.eventKey.equals(originalEventKey))).getSingleOrNull();
    if (original == null || original.expAmount <= 0) {
      final lifetime = await computeLifetimeExp(db);
      return DemonCourtExpOutcome(
        awardedExp: 0,
        rewardCategory: categoryCompensating,
        lifetimeExpAfter: lifetime,
      );
    }

    final existingReversal = await (db.select(
      db.expLedger,
    )..where((e) => e.eventKey.equals(reversalEventKey))).getSingleOrNull();
    if (existingReversal != null) {
      final lifetime = await computeLifetimeExp(db);
      return DemonCourtExpOutcome(
        awardedExp: 0,
        rewardCategory: categoryCompensating,
        lifetimeExpAfter: lifetime,
      );
    }

    final delta = -original.expAmount;
    await db
        .into(db.expLedger)
        .insert(
          ExpLedgerCompanion.insert(
            eventKey: reversalEventKey,
            sourceEventType: sourceEventType,
            sourceRecordId: Value(sourceRecordId),
            expAmount: delta,
            rewardCategory: categoryCompensating,
            createdAt: Value(timestamp),
          ),
        );

    final lifetimeAfter = await computeLifetimeExp(db);
    return DemonCourtExpOutcome(
      awardedExp: delta,
      rewardCategory: categoryCompensating,
      lifetimeExpAfter: lifetimeAfter,
    );
  }

  /// Recomputes the authoritative monthly eligible income aggregate for
  /// [rewardMonth] using an indexed SQLite `SUM(amount)` query and records
  /// ONLY the incremental EXP delta (`New Target EXP - Previously Granted EXP`).
  ///
  /// - Never creates zero-value or duplicate ledger entries.
  /// - Records negative compensating entries when edits/deletions reduce the
  ///   monthly aggregate.
  /// - Runs inside the caller's SQLite transaction so concurrent income writes
  ///   serialize cleanly without awarding duplicate EXP.
  static Future<DemonCourtExpOutcome> reconcileMonthlyIncomeExp(
    AppDatabase db, {
    required String rewardMonth,
    int? sourceRecordId,
    bool isCorrection = false,
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();

    final sumRow = await db
        .customSelect(
          'SELECT COALESCE(SUM(amount), 0) AS total '
          'FROM transactions '
          "WHERE type = 'income' AND reward_month = ?",
          variables: [Variable.withString(rewardMonth)],
          readsFrom: {db.transactions},
        )
        .getSingle();
    final monthlyEligibleIncome = sumRow.read<int>('total');

    final existingBucket = await (db.select(
      db.monthlyIncomeExpBuckets,
    )..where((b) => b.rewardMonth.equals(rewardMonth))).getSingleOrNull();

    final previouslyGranted = existingBucket?.grantedExp ?? 0;
    final currentSeq = existingBucket?.adjustmentSeq ?? 0;

    final targetExp = DemonCourtCalculator.calculateMonthlyIncomeExp(
      monthlyEligibleIncome,
    );
    final delta = targetExp - previouslyGranted;

    if (delta == 0) {
      await _upsertMonthlyBucket(
        db,
        rewardMonth: rewardMonth,
        eligibleIncomeTotal: monthlyEligibleIncome,
        grantedExp: targetExp,
        adjustmentSeq: currentSeq,
        updatedAt: timestamp,
      );
      final lifetime = await computeLifetimeExp(db);
      return DemonCourtExpOutcome(
        awardedExp: 0,
        rewardCategory: categoryMonthlyIncome,
        lifetimeExpAfter: lifetime,
        monthlyEligibleIncome: monthlyEligibleIncome,
        monthlyTargetExp: targetExp,
      );
    }

    final nextSeq = currentSeq + 1;
    final eventKey = 'income_month:$rewardMonth:seq:$nextSeq';
    final isPositiveAward = delta > 0;
    final sourceType = (isPositiveAward && !isCorrection)
        ? 'income'
        : 'income_adjustment';
    final rewardCategory = isPositiveAward
        ? categoryMonthlyIncome
        : categoryCompensating;

    await db
        .into(db.expLedger)
        .insert(
          ExpLedgerCompanion.insert(
            eventKey: eventKey,
            sourceEventType: sourceType,
            sourceRecordId: Value(sourceRecordId),
            expAmount: delta,
            rewardCategory: rewardCategory,
            rewardMonth: Value(rewardMonth),
            createdAt: Value(timestamp),
          ),
        );

    await _upsertMonthlyBucket(
      db,
      rewardMonth: rewardMonth,
      eligibleIncomeTotal: monthlyEligibleIncome,
      grantedExp: targetExp,
      adjustmentSeq: nextSeq,
      updatedAt: timestamp,
    );

    final lifetimeAfter = await computeLifetimeExp(db);
    final unlocked = isPositiveAward
        ? await _syncRankUnlocks(
            db,
            lifetimeExp: lifetimeAfter,
            timestamp: timestamp,
          )
        : const <DemonCourtRank>[];

    return DemonCourtExpOutcome(
      awardedExp: delta,
      rewardCategory: rewardCategory,
      lifetimeExpAfter: lifetimeAfter,
      monthlyEligibleIncome: monthlyEligibleIncome,
      monthlyTargetExp: targetExp,
      newlyUnlockedRanks: unlocked,
    );
  }

  /// Computes authoritative clamped lifetime EXP directly in SQLite via `SUM`.
  static Future<int> computeLifetimeExp(AppDatabase db) async {
    final row = await db
        .customSelect(
          'SELECT COALESCE(SUM(exp_amount), 0) AS total FROM exp_ledger',
          readsFrom: {db.expLedger},
        )
        .getSingle();
    return DemonCourtCalculator.clampLifetimeExp(row.read<int>('total'));
  }

  /// Persists any newly crossed rank thresholds in ascending order without
  /// skipping intermediate ranks, and records deduplicated unlock notifications.
  static Future<List<DemonCourtRank>> _syncRankUnlocks(
    AppDatabase db, {
    required int lifetimeExp,
    required DateTime timestamp,
  }) async {
    final existingRows = await db.select(db.demonCourtBadgeUnlocks).get();
    final existingByLevel = <int, DemonCourtBadgeUnlockEntry>{
      for (final row in existingRows) row.rankLevel: row,
    };

    // Ensure initial rank 1 (Imp) is recorded silently without triggering a
    // Level-Up celebration popup.
    if (!existingByLevel.containsKey(1)) {
      await db
          .into(db.demonCourtBadgeUnlocks)
          .insert(
            DemonCourtBadgeUnlocksCompanion.insert(
              rankLevel: const Value(1),
              rankSlug: DemonCourtCatalog.byLevel(1).slug,
              unlockedAt: timestamp,
              unlockedAtExp: const Value(0),
              popupShownAt: Value(timestamp),
            ),
            mode: InsertMode.insertOrIgnore,
          );
    }

    final newlyUnlocked = <DemonCourtRank>[];
    for (final rank in DemonCourtCatalog.ranks) {
      if (rank.level == 1) continue;
      if (lifetimeExp < rank.requiredExp) break;
      final existing = existingByLevel[rank.level];
      if (existing != null && existing.unlockedAtExp >= rank.requiredExp) {
        continue;
      }

      if (existing == null) {
        await db
            .into(db.demonCourtBadgeUnlocks)
            .insert(
              DemonCourtBadgeUnlocksCompanion.insert(
                rankLevel: Value(rank.level),
                rankSlug: rank.slug,
                unlockedAt: timestamp,
                unlockedAtExp: Value(lifetimeExp),
                popupShownAt: const Value(null),
              ),
              mode: InsertMode.insertOrIgnore,
            );
      } else {
        // Reconcile a legacy-threshold audit row once the user genuinely
        // reaches the new long-term threshold.
        await (db.update(
          db.demonCourtBadgeUnlocks,
        )..where((u) => u.rankLevel.equals(rank.level))).write(
          DemonCourtBadgeUnlocksCompanion(
            unlockedAt: Value(timestamp),
            unlockedAtExp: Value(lifetimeExp),
            popupShownAt: const Value(null),
          ),
        );
      }

      // Deduplicated in-app notification for the newly unlocked badge.
      final dedupKey = 'demon_court_unlock:level_${rank.level}';
      final existingNotification = await (db.select(
        db.appNotifications,
      )..where((n) => n.deduplicationKey.equals(dedupKey))).getSingleOrNull();
      if (existingNotification == null) {
        await db
            .into(db.appNotifications)
            .insert(
              AppNotificationsCompanion.insert(
                title: 'New Demon Court Rank: ${rank.name}',
                message:
                    'Level ${rank.level} · ${rank.rarity.label} · Tier ${rank.tier} unlocked!',
                type: 'system',
                deduplicationKey: Value(dedupKey),
              ),
            );
      }

      newlyUnlocked.add(rank);
    }

    return newlyUnlocked;
  }

  static Future<void> _upsertMonthlyBucket(
    AppDatabase db, {
    required String rewardMonth,
    required int eligibleIncomeTotal,
    required int grantedExp,
    required int adjustmentSeq,
    required DateTime updatedAt,
  }) async {
    await db
        .into(db.monthlyIncomeExpBuckets)
        .insert(
          MonthlyIncomeExpBucketsCompanion.insert(
            rewardMonth: rewardMonth,
            eligibleIncomeTotal: Value(eligibleIncomeTotal),
            grantedExp: Value(grantedExp),
            adjustmentSeq: Value(adjustmentSeq),
            updatedAt: Value(updatedAt),
          ),
          mode: InsertMode.insertOrReplace,
        );
  }
}
