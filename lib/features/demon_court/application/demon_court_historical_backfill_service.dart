import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';
import '../data/demon_court_exp_engine.dart';
import '../domain/demon_court_models.dart';

/// Monthly progressive income reconciliation breakdown produced by
/// [DemonCourtHistoricalBackfillService].
@immutable
class HistoricalMonthlyIncomeSummary {
  const HistoricalMonthlyIncomeSummary({
    required this.rewardMonth,
    required this.eligibleIncomeTotal,
    required this.targetMonthlyExp,
    required this.previouslyGrantedExp,
    required this.addedExp,
    required this.transactionCount,
  });

  final String rewardMonth;
  final int eligibleIncomeTotal;
  final int targetMonthlyExp;
  final int previouslyGrantedExp;
  final int addedExp;
  final int transactionCount;
}

/// Complete, auditable report of a one-time historical EXP backfill execution.
@immutable
class DemonCourtBackfillReport {
  const DemonCourtBackfillReport({
    required this.backfillVersion,
    required this.alreadyCompleted,
    required this.inspectedTransactions,
    required this.inspectedLoans,
    required this.inspectedRepayments,
    required this.inspectedTransfers,
    required this.inspectedSavingsMovements,
    required this.eligibleExpenses,
    required this.eligibleIncomes,
    required this.eligibleLoans,
    required this.eligibleRepayments,
    required this.eligibleLegacySavings,
    required this.excludedTransfers,
    required this.excludedVoidedLoans,
    required this.excludedVoidedRepayments,
    required this.excludedSavingsAllocations,
    required this.alreadyRewardedFixed,
    required this.usedFallbackTimestampCount,
    required this.fixedExpEarned,
    required this.incomeExpEarned,
    required this.historicalExpEarned,
    required this.previousLifetimeExp,
    required this.finalLifetimeExp,
    required this.previousRank,
    required this.newRank,
    required this.newlyUnlockedRanks,
    required this.newlyUnlockedDates,
    required this.monthlyIncomeSummaries,
  });

  final String backfillVersion;
  final bool alreadyCompleted;

  final int inspectedTransactions;
  final int inspectedLoans;
  final int inspectedRepayments;
  final int inspectedTransfers;
  final int inspectedSavingsMovements;

  final int eligibleExpenses;
  final int eligibleIncomes;
  final int eligibleLoans;
  final int eligibleRepayments;
  final int eligibleLegacySavings;

  final int excludedTransfers;
  final int excludedVoidedLoans;
  final int excludedVoidedRepayments;
  final int excludedSavingsAllocations;
  final int alreadyRewardedFixed;
  final int usedFallbackTimestampCount;

  final int fixedExpEarned;
  final int incomeExpEarned;
  final int historicalExpEarned;
  final int previousLifetimeExp;
  final int finalLifetimeExp;

  final DemonCourtRank previousRank;
  final DemonCourtRank newRank;
  final List<DemonCourtRank> newlyUnlockedRanks;
  final Map<int, DateTime> newlyUnlockedDates;
  final List<HistoricalMonthlyIncomeSummary> monthlyIncomeSummaries;

  int get totalInspected =>
      inspectedTransactions +
      inspectedLoans +
      inspectedRepayments +
      inspectedTransfers +
      inspectedSavingsMovements;

  int get totalEligible =>
      eligibleExpenses +
      eligibleIncomes +
      eligibleLoans +
      eligibleRepayments +
      eligibleLegacySavings;
}

/// One-time, atomic, idempotent historical EXP backfill and Demon Court rank
/// reconciliation service.
///
/// Evaluates all pre-existing eligible financial records (`transactions`,
/// `loans`, `loan_repayments`, and legacy non-transfer `savings_movements`)
/// using the exact same approved live EXP rules:
/// - `+10 EXP` per unique eligible non-income record.
/// - Progressive monthly income EXP:
///   `floor(10 + 20 * log10(1 + monthlyEligibleIncome / 100000))`.
///
/// Strictly excludes internal wallet transfers, Savings Wallet transfers,
/// wallet edits, goal allocations, voided records, and already-rewarded items.
/// Never modifies wallet balances, transaction amounts, or original dates.
class DemonCourtHistoricalBackfillService {
  const DemonCourtHistoricalBackfillService();

  /// Stable backfill version identifier persisted in `demon_court_backfill_runs`.
  static const String currentBackfillVersion = 'v1_progressive_income_2026';

  static const String _legacySavingsPrefix = 'savings_legacy:';
  static final Map<int, Future<DemonCourtBackfillReport>> _inFlightByDb =
      <int, Future<DemonCourtBackfillReport>>{};

  /// Resolves the chronological local timestamp for a historical record without
  /// ever mutating persisted timestamps.
  ///
  /// Policy:
  /// 1. Prefer the persisted [createdAt] in the device's local timezone.
  /// 2. Fall back to [fallbackDate] when [createdAt] is untrustworthy:
  ///    - in the future (> 5 minutes ahead of [now]),
  ///    - earlier than year 2020 (epoch/uninitialized), or
  ///    - more than 30 days after [fallbackDate] (typical of migration/import
  ///      timestamps backfilled long after the genuine historical transaction).
  /// 3. Clamp fallback timestamps above [now] so future timestamps are never
  ///    fabricated.
  static ({DateTime timestamp, bool usedFallback}) resolveHistoricalTimestamp({
    required DateTime createdAt,
    required DateTime fallbackDate,
    required DateTime now,
  }) {
    final localNow = now.toLocal();
    final localCreated = createdAt.toLocal();
    final localFallback = fallbackDate.toLocal();

    final isFuture = localCreated.isAfter(
      localNow.add(const Duration(minutes: 5)),
    );
    final isTooOld = localCreated.year < 2020;
    final looksMigratedOrImported =
        localCreated.difference(localFallback).inDays > 30;

    if (isFuture || isTooOld || looksMigratedOrImported) {
      final safeFallback = localFallback.isAfter(localNow)
          ? localNow
          : localFallback;
      return (timestamp: safeFallback, usedFallback: true);
    }

    return (timestamp: localCreated, usedFallback: false);
  }

  /// Executes the one-time historical EXP backfill if [backfillVersion] has
  /// not yet completed for [db]. Safe against concurrent calls, retries after
  /// failure, restarts, and restored backups.
  static Future<DemonCourtBackfillReport> runIfNeeded(
    AppDatabase db, {
    String backfillVersion = currentBackfillVersion,
    DateTime? now,
    VoidCallback? onBeforeCommitForTesting,
  }) {
    final dbKey = identityHashCode(db);
    final existingFuture = _inFlightByDb[dbKey];
    if (existingFuture != null) {
      return existingFuture;
    }

    final future = _execute(
      db,
      backfillVersion: backfillVersion,
      now: now,
      onBeforeCommitForTesting: onBeforeCommitForTesting,
    );
    _inFlightByDb[dbKey] = future;
    void cleanup() {
      if (identical(_inFlightByDb[dbKey], future)) {
        _inFlightByDb.remove(dbKey);
      }
    }

    unawaited(future.then((_) => cleanup(), onError: (_) => cleanup()));
    return future;
  }

  static Future<DemonCourtBackfillReport> _execute(
    AppDatabase db, {
    required String backfillVersion,
    DateTime? now,
    VoidCallback? onBeforeCommitForTesting,
  }) async {
    final effectiveNow = (now ?? DateTime.now()).toLocal();

    // Fast-path: check persistent completion flag before touching financial tables.
    final completedRun =
        await (db.select(db.demonCourtBackfillRuns)
              ..where((r) => r.backfillVersion.equals(backfillVersion)))
            .getSingleOrNull();
    if (completedRun != null && completedRun.status == 'completed') {
      final lifetime = await DemonCourtExpEngine.computeLifetimeExp(db);
      final rank = DemonCourtCalculator.resolveRankForExp(lifetime);
      return DemonCourtBackfillReport(
        backfillVersion: backfillVersion,
        alreadyCompleted: true,
        inspectedTransactions: 0,
        inspectedLoans: 0,
        inspectedRepayments: 0,
        inspectedTransfers: 0,
        inspectedSavingsMovements: 0,
        eligibleExpenses: 0,
        eligibleIncomes: 0,
        eligibleLoans: 0,
        eligibleRepayments: 0,
        eligibleLegacySavings: 0,
        excludedTransfers: 0,
        excludedVoidedLoans: 0,
        excludedVoidedRepayments: 0,
        excludedSavingsAllocations: 0,
        alreadyRewardedFixed: 0,
        usedFallbackTimestampCount: 0,
        fixedExpEarned: 0,
        incomeExpEarned: 0,
        historicalExpEarned: 0,
        previousLifetimeExp: lifetime,
        finalLifetimeExp: lifetime,
        previousRank: rank,
        newRank: rank,
        newlyUnlockedRanks: const <DemonCourtRank>[],
        newlyUnlockedDates: const <int, DateTime>{},
        monthlyIncomeSummaries: const <HistoricalMonthlyIncomeSummary>[],
      );
    }

    return db.transaction<DemonCourtBackfillReport>(() async {
      // Re-verify inside the serialized SQLite transaction to eliminate races.
      final completedInTx =
          await (db.select(db.demonCourtBackfillRuns)
                ..where((r) => r.backfillVersion.equals(backfillVersion)))
              .getSingleOrNull();
      if (completedInTx != null && completedInTx.status == 'completed') {
        final lifetime = await DemonCourtExpEngine.computeLifetimeExp(db);
        final rank = DemonCourtCalculator.resolveRankForExp(lifetime);
        return DemonCourtBackfillReport(
          backfillVersion: backfillVersion,
          alreadyCompleted: true,
          inspectedTransactions: 0,
          inspectedLoans: 0,
          inspectedRepayments: 0,
          inspectedTransfers: 0,
          inspectedSavingsMovements: 0,
          eligibleExpenses: 0,
          eligibleIncomes: 0,
          eligibleLoans: 0,
          eligibleRepayments: 0,
          eligibleLegacySavings: 0,
          excludedTransfers: 0,
          excludedVoidedLoans: 0,
          excludedVoidedRepayments: 0,
          excludedSavingsAllocations: 0,
          alreadyRewardedFixed: 0,
          usedFallbackTimestampCount: 0,
          fixedExpEarned: 0,
          incomeExpEarned: 0,
          historicalExpEarned: 0,
          previousLifetimeExp: lifetime,
          finalLifetimeExp: lifetime,
          previousRank: rank,
          newRank: rank,
          newlyUnlockedRanks: const <DemonCourtRank>[],
          newlyUnlockedDates: const <int, DateTime>{},
          monthlyIncomeSummaries: const <HistoricalMonthlyIncomeSummary>[],
        );
      }

      // 1. Capture pre-backfill EXP, rank, ledger keys, monthly buckets, and unlocks.
      final previousLifetimeExp = await DemonCourtExpEngine.computeLifetimeExp(
        db,
      );
      final previousRank = DemonCourtCalculator.resolveRankForExp(
        previousLifetimeExp,
      );

      final existingLedgerKeyRows = await db
          .customSelect(
            'SELECT event_key FROM exp_ledger',
            readsFrom: {db.expLedger},
          )
          .get();
      final existingEventKeys = <String>{
        for (final row in existingLedgerKeyRows) row.read<String>('event_key'),
      };

      final existingBucketRows = await db
          .select(db.monthlyIncomeExpBuckets)
          .get();
      final existingBucketsByMonth = <String, MonthlyIncomeExpBucketEntry>{
        for (final row in existingBucketRows) row.rewardMonth: row,
      };

      final existingUnlockRows = await db
          .select(db.demonCourtBadgeUnlocks)
          .get();
      final existingUnlocksByLevel = <int, DemonCourtBadgeUnlockEntry>{
        for (final row in existingUnlockRows) row.rankLevel: row,
      };

      // 2. Read authoritative financial tables once inside the transaction.
      final allTransactions = await db.select(db.transactions).get();
      final allLoans = await db.select(db.loans).get();
      final allRepayments = await db.select(db.loanRepayments).get();
      final allSavingsMovements = await db.select(db.savingsMovements).get();
      final transferCountRow = await db
          .customSelect(
            'SELECT COUNT(*) AS cnt FROM transfers',
            readsFrom: {db.transfers},
          )
          .getSingle();
      final inspectedTransfers = transferCountRow.read<int>('cnt');

      final pendingLedgerInserts = <ExpLedgerCompanion>[];
      final incomeRewardMonthBackfills = <({int txId, String rewardMonth})>[];
      final incomeRecordsByMonth =
          <String, List<({int txId, int amount, DateTime timestamp})>>{};

      var eligibleExpenses = 0;
      var eligibleIncomes = 0;
      var eligibleLoans = 0;
      var eligibleRepayments = 0;
      var eligibleLegacySavings = 0;
      var excludedVoidedLoans = 0;
      var excludedVoidedRepayments = 0;
      var excludedSavingsAllocations = 0;
      var alreadyRewardedFixed = 0;
      var usedFallbackTimestampCount = 0;
      var fixedExpEarned = 0;

      // 3A. Transactions: separate ordinary expenses (+10 fixed) & ordinary
      // income (monthly progressive aggregation).
      for (final tx in allTransactions) {
        if (tx.amount <= 0) continue;

        final isExpense = PulseFinancialMath.isExpenseType(tx.type);
        final isIncome = PulseFinancialMath.isIncomeType(tx.type);

        if (isExpense) {
          eligibleExpenses++;
          final eventKey = DemonCourtExpEngine.expenseEventKey(tx.id);
          final reversalKey = DemonCourtExpEngine.expenseReversalKey(tx.id);
          if (existingEventKeys.contains(eventKey) ||
              existingEventKeys.contains(reversalKey)) {
            alreadyRewardedFixed++;
            continue;
          }

          final resolved = resolveHistoricalTimestamp(
            createdAt: tx.createdAt,
            fallbackDate: tx.transactionDate,
            now: effectiveNow,
          );
          if (resolved.usedFallback) usedFallbackTimestampCount++;

          existingEventKeys.add(eventKey);
          fixedExpEarned += DemonCourtCatalog.fixedNonIncomeExp;
          pendingLedgerInserts.add(
            ExpLedgerCompanion.insert(
              eventKey: eventKey,
              sourceEventType: 'expense',
              sourceRecordId: Value(tx.id),
              expAmount: DemonCourtCatalog.fixedNonIncomeExp,
              rewardCategory: DemonCourtExpEngine.categoryFixed,
              createdAt: Value(resolved.timestamp),
            ),
          );
        } else if (isIncome) {
          eligibleIncomes++;
          final resolved = resolveHistoricalTimestamp(
            createdAt: tx.createdAt,
            fallbackDate: tx.transactionDate,
            now: effectiveNow,
          );
          if (resolved.usedFallback) usedFallbackTimestampCount++;

          final assignedMonth =
              tx.rewardMonth ??
              DemonCourtCalculator.formatLocalMonthKey(resolved.timestamp);
          if (tx.rewardMonth == null) {
            incomeRewardMonthBackfills.add((
              txId: tx.id,
              rewardMonth: assignedMonth,
            ));
          }

          incomeRecordsByMonth
              .putIfAbsent(
                assignedMonth,
                () => <({int txId, int amount, DateTime timestamp})>[],
              )
              .add((
                txId: tx.id,
                amount: tx.amount,
                timestamp: resolved.timestamp,
              ));
        }
      }

      // 3B. Loans (non-voided only): +10 EXP per unique disbursement.
      final activeLoanIds = <int>{};
      for (final loan in allLoans) {
        if (loan.isVoided) {
          excludedVoidedLoans++;
          continue;
        }
        activeLoanIds.add(loan.id);
        eligibleLoans++;

        final eventKey = DemonCourtExpEngine.loanEventKey(loan.id);
        final reversalKey = DemonCourtExpEngine.loanReversalKey(loan.id);
        if (existingEventKeys.contains(eventKey) ||
            existingEventKeys.contains(reversalKey)) {
          alreadyRewardedFixed++;
          continue;
        }

        final resolved = resolveHistoricalTimestamp(
          createdAt: loan.createdAt,
          fallbackDate: loan.loanDate,
          now: effectiveNow,
        );
        if (resolved.usedFallback) usedFallbackTimestampCount++;

        existingEventKeys.add(eventKey);
        fixedExpEarned += DemonCourtCatalog.fixedNonIncomeExp;
        pendingLedgerInserts.add(
          ExpLedgerCompanion.insert(
            eventKey: eventKey,
            sourceEventType: 'loan_disbursement',
            sourceRecordId: Value(loan.id),
            expAmount: DemonCourtCatalog.fixedNonIncomeExp,
            rewardCategory: DemonCourtExpEngine.categoryFixed,
            createdAt: Value(resolved.timestamp),
          ),
        );
      }

      // 3C. Loan Repayments (non-voided & belonging to an active loan):
      // +10 EXP per partial or full repayment (never classified as income).
      for (final repayment in allRepayments) {
        if (repayment.isVoided || !activeLoanIds.contains(repayment.loanId)) {
          excludedVoidedRepayments++;
          continue;
        }
        eligibleRepayments++;

        final eventKey = DemonCourtExpEngine.repaymentEventKey(repayment.id);
        final reversalKey = DemonCourtExpEngine.repaymentReversalKey(
          repayment.id,
        );
        if (existingEventKeys.contains(eventKey) ||
            existingEventKeys.contains(reversalKey)) {
          alreadyRewardedFixed++;
          continue;
        }

        final resolved = resolveHistoricalTimestamp(
          createdAt: repayment.createdAt,
          fallbackDate: repayment.repaymentDate,
          now: effectiveNow,
        );
        if (resolved.usedFallback) usedFallbackTimestampCount++;

        existingEventKeys.add(eventKey);
        fixedExpEarned += DemonCourtCatalog.fixedNonIncomeExp;
        pendingLedgerInserts.add(
          ExpLedgerCompanion.insert(
            eventKey: eventKey,
            sourceEventType: 'loan_repayment',
            sourceRecordId: Value(repayment.id),
            expAmount: DemonCourtCatalog.fixedNonIncomeExp,
            rewardCategory: DemonCourtExpEngine.categoryFixed,
            createdAt: Value(resolved.timestamp),
          ),
        );
      }

      // 3D. Legacy pre-v11 standalone virtual savings movements (non-transfer,
      // non-allocation, non-voided). Internal transfers & allocations excluded.
      for (final movement in allSavingsMovements) {
        final normalizedType = movement.type.trim().toLowerCase();
        final isEligibleLegacy =
            !movement.isVoided &&
            movement.isLegacyVirtual &&
            movement.transferId == null &&
            (normalizedType == 'contribution' ||
                normalizedType == 'withdrawal');
        if (!isEligibleLegacy) {
          excludedSavingsAllocations++;
          continue;
        }

        eligibleLegacySavings++;
        final eventKey = '$_legacySavingsPrefix${movement.id}';
        if (existingEventKeys.contains(eventKey)) {
          alreadyRewardedFixed++;
          continue;
        }

        final resolved = resolveHistoricalTimestamp(
          createdAt: movement.createdAt,
          fallbackDate: movement.movementDate,
          now: effectiveNow,
        );
        if (resolved.usedFallback) usedFallbackTimestampCount++;

        existingEventKeys.add(eventKey);
        fixedExpEarned += DemonCourtCatalog.fixedNonIncomeExp;
        pendingLedgerInserts.add(
          ExpLedgerCompanion.insert(
            eventKey: eventKey,
            sourceEventType: 'savings_legacy',
            sourceRecordId: Value(movement.id),
            expAmount: DemonCourtCatalog.fixedNonIncomeExp,
            rewardCategory: DemonCourtExpEngine.categoryFixed,
            createdAt: Value(resolved.timestamp),
          ),
        );
      }

      // 3E. Progressive monthly income reconciliation, sorted chronologically
      // by reward month and by record timestamp within each month.
      final sortedMonths = incomeRecordsByMonth.keys.toList()..sort();
      final pendingBucketUpserts = <MonthlyIncomeExpBucketsCompanion>[];
      final monthlyIncomeSummaries = <HistoricalMonthlyIncomeSummary>[];
      var incomeExpEarned = 0;

      for (final rewardMonth in sortedMonths) {
        final records =
            List<({int txId, int amount, DateTime timestamp})>.of(
              incomeRecordsByMonth[rewardMonth]!,
            )..sort((a, b) {
              final byTime = a.timestamp.compareTo(b.timestamp);
              if (byTime != 0) return byTime;
              return a.txId.compareTo(b.txId);
            });

        final existingBucket = existingBucketsByMonth[rewardMonth];
        final previouslyGranted = existingBucket?.grantedExp ?? 0;
        var runningGranted = previouslyGranted;
        var seq = existingBucket?.adjustmentSeq ?? 0;
        var cumulativeIncome = 0;
        var addedForMonth = 0;

        for (final record in records) {
          cumulativeIncome += record.amount;
          final targetExp = DemonCourtCalculator.calculateMonthlyIncomeExp(
            cumulativeIncome,
          );
          final delta = targetExp - runningGranted;
          if (delta <= 0) continue;

          seq++;
          var eventKey = 'income_month:$rewardMonth:seq:$seq';
          while (existingEventKeys.contains(eventKey)) {
            seq++;
            eventKey = 'income_month:$rewardMonth:seq:$seq';
          }
          existingEventKeys.add(eventKey);

          runningGranted += delta;
          addedForMonth += delta;
          incomeExpEarned += delta;

          pendingLedgerInserts.add(
            ExpLedgerCompanion.insert(
              eventKey: eventKey,
              sourceEventType: 'income',
              sourceRecordId: Value(record.txId),
              expAmount: delta,
              rewardCategory: DemonCourtExpEngine.categoryMonthlyIncome,
              rewardMonth: Value(rewardMonth),
              createdAt: Value(record.timestamp),
            ),
          );
        }

        final finalTargetExp = DemonCourtCalculator.calculateMonthlyIncomeExp(
          cumulativeIncome,
        );
        final finalGrantedExp = runningGranted > previouslyGranted
            ? runningGranted
            : previouslyGranted;

        pendingBucketUpserts.add(
          MonthlyIncomeExpBucketsCompanion.insert(
            rewardMonth: rewardMonth,
            eligibleIncomeTotal: Value(cumulativeIncome),
            grantedExp: Value(finalGrantedExp),
            adjustmentSeq: Value(seq),
            updatedAt: Value(effectiveNow),
          ),
        );

        monthlyIncomeSummaries.add(
          HistoricalMonthlyIncomeSummary(
            rewardMonth: rewardMonth,
            eligibleIncomeTotal: cumulativeIncome,
            targetMonthlyExp: finalTargetExp,
            previouslyGrantedExp: previouslyGranted,
            addedExp: addedForMonth,
            transactionCount: records.length,
          ),
        );
      }

      // 4. Commit metadata reward_month tags, ledger rows, and monthly buckets
      // in batches without altering any financial amounts or dates.
      if (incomeRewardMonthBackfills.isNotEmpty ||
          pendingLedgerInserts.isNotEmpty ||
          pendingBucketUpserts.isNotEmpty) {
        await db.batch((batch) {
          for (final tag in incomeRewardMonthBackfills) {
            batch.update(
              db.transactions,
              TransactionsCompanion(rewardMonth: Value(tag.rewardMonth)),
              where: (t) => t.id.equals(tag.txId),
            );
          }
          if (pendingLedgerInserts.isNotEmpty) {
            batch.insertAll(
              db.expLedger,
              pendingLedgerInserts,
              mode: InsertMode.insertOrIgnore,
            );
          }
          if (pendingBucketUpserts.isNotEmpty) {
            batch.insertAll(
              db.monthlyIncomeExpBuckets,
              pendingBucketUpserts,
              mode: InsertMode.insertOrReplace,
            );
          }
        });
      }

      // Optional fault-injection hook for testing atomic rollback + retry.
      onBeforeCommitForTesting?.call();

      // 5. Reconstruct chronological historical badge unlock dates from the
      // complete sorted EXP ledger in a single linear pass.
      final fullLedger =
          await (db.select(db.expLedger)..orderBy([
                (e) => OrderingTerm(expression: e.createdAt),
                (e) => OrderingTerm(expression: e.id),
              ]))
              .get();

      final pendingUnlockInserts = <DemonCourtBadgeUnlocksCompanion>[];
      final newlyUnlockedRanks = <DemonCourtRank>[];
      final newlyUnlockedDates = <int, DateTime>{};

      // Guarantee initial rank 1 (Imp) exists silently.
      if (!existingUnlocksByLevel.containsKey(1)) {
        final impDate = fullLedger.isNotEmpty
            ? fullLedger.first.createdAt
            : effectiveNow;
        pendingUnlockInserts.add(
          DemonCourtBadgeUnlocksCompanion.insert(
            rankLevel: const Value(1),
            rankSlug: DemonCourtCatalog.byLevel(1).slug,
            unlockedAt: impDate,
            unlockedAtExp: const Value(0),
            popupShownAt: Value(effectiveNow),
          ),
        );
      }

      final recordedLevels = <int>{...existingUnlocksByLevel.keys, 1};
      var runningExp = 0;
      for (final entry in fullLedger) {
        runningExp += entry.expAmount;
        final effectiveRunningExp = DemonCourtCalculator.clampLifetimeExp(
          runningExp,
        );
        for (final rank in DemonCourtCatalog.ranks) {
          if (rank.level == 1) continue;
          if (effectiveRunningExp < rank.requiredExp) break;
          if (recordedLevels.contains(rank.level)) continue;

          recordedLevels.add(rank.level);
          newlyUnlockedRanks.add(rank);
          newlyUnlockedDates[rank.level] = entry.createdAt;

          // Mark popupShownAt = effectiveNow so historical catches never spam
          // individual Level-Up dialogs; one consolidated catch-up summary
          // handles the entire backfill presentation instead.
          pendingUnlockInserts.add(
            DemonCourtBadgeUnlocksCompanion.insert(
              rankLevel: Value(rank.level),
              rankSlug: rank.slug,
              unlockedAt: entry.createdAt,
              unlockedAtExp: Value(effectiveRunningExp),
              popupShownAt: Value(effectiveNow),
            ),
          );
        }
      }

      if (pendingUnlockInserts.isNotEmpty) {
        await db.batch((batch) {
          batch.insertAll(
            db.demonCourtBadgeUnlocks,
            pendingUnlockInserts,
            mode: InsertMode.insertOrIgnore,
          );
        });
      }

      final finalLifetimeExp = await DemonCourtExpEngine.computeLifetimeExp(db);
      final newRank = DemonCourtCalculator.resolveRankForExp(finalLifetimeExp);
      final historicalExpEarned = (finalLifetimeExp - previousLifetimeExp)
          .clamp(0, finalLifetimeExp);

      final newlyUnlockedCsv = newlyUnlockedRanks
          .map((r) => r.level.toString())
          .join(',');

      // 6. Persist one-time completion metadata atomically inside the same
      // transaction. Suppress catch-up dialog when zero historical EXP was added.
      await db
          .into(db.demonCourtBackfillRuns)
          .insert(
            DemonCourtBackfillRunsCompanion.insert(
              backfillVersion: backfillVersion,
              status: 'completed',
              historicalExpEarned: Value(historicalExpEarned),
              fixedExpEarned: Value(fixedExpEarned),
              incomeExpEarned: Value(incomeExpEarned),
              previousLifetimeExp: Value(previousLifetimeExp),
              finalLifetimeExp: Value(finalLifetimeExp),
              previousRankLevel: Value(previousRank.level),
              newRankLevel: Value(newRank.level),
              newlyUnlockedLevelsCsv: Value(newlyUnlockedCsv),
              processedEligibleCount: Value(
                eligibleExpenses +
                    eligibleIncomes +
                    eligibleLoans +
                    eligibleRepayments +
                    eligibleLegacySavings,
              ),
              completedAt: effectiveNow,
              acknowledgedAt: Value(
                historicalExpEarned > 0 ? null : effectiveNow,
              ),
            ),
            mode: InsertMode.insertOrReplace,
          );

      // 7. Record one concise deduplicated notification if historical rewards
      // were earned.
      if (historicalExpEarned > 0) {
        final dedupKey = 'demon_court_backfill:$backfillVersion';
        final existingNotif = await (db.select(
          db.appNotifications,
        )..where((n) => n.deduplicationKey.equals(dedupKey))).getSingleOrNull();
        if (existingNotif == null) {
          final unlockedSuffix = newlyUnlockedRanks.isEmpty
              ? ''
              : ' · ${newlyUnlockedRanks.length} badge${newlyUnlockedRanks.length == 1 ? '' : 's'} unlocked';
          await db
              .into(db.appNotifications)
              .insert(
                AppNotificationsCompanion.insert(
                  title: 'Historical Demon Court Rewards',
                  message:
                      '+$historicalExpEarned EXP reconciled · Rank ${newRank.name}$unlockedSuffix',
                  type: 'system',
                  deduplicationKey: Value(dedupKey),
                ),
              );
        }
      }

      return DemonCourtBackfillReport(
        backfillVersion: backfillVersion,
        alreadyCompleted: false,
        inspectedTransactions: allTransactions.length,
        inspectedLoans: allLoans.length,
        inspectedRepayments: allRepayments.length,
        inspectedTransfers: inspectedTransfers,
        inspectedSavingsMovements: allSavingsMovements.length,
        eligibleExpenses: eligibleExpenses,
        eligibleIncomes: eligibleIncomes,
        eligibleLoans: eligibleLoans,
        eligibleRepayments: eligibleRepayments,
        eligibleLegacySavings: eligibleLegacySavings,
        excludedTransfers: inspectedTransfers,
        excludedVoidedLoans: excludedVoidedLoans,
        excludedVoidedRepayments: excludedVoidedRepayments,
        excludedSavingsAllocations: excludedSavingsAllocations,
        alreadyRewardedFixed: alreadyRewardedFixed,
        usedFallbackTimestampCount: usedFallbackTimestampCount,
        fixedExpEarned: fixedExpEarned,
        incomeExpEarned: incomeExpEarned,
        historicalExpEarned: historicalExpEarned,
        previousLifetimeExp: previousLifetimeExp,
        finalLifetimeExp: finalLifetimeExp,
        previousRank: previousRank,
        newRank: newRank,
        newlyUnlockedRanks: List<DemonCourtRank>.unmodifiable(
          newlyUnlockedRanks,
        ),
        newlyUnlockedDates: Map<int, DateTime>.unmodifiable(newlyUnlockedDates),
        monthlyIncomeSummaries:
            List<HistoricalMonthlyIncomeSummary>.unmodifiable(
              monthlyIncomeSummaries,
            ),
      );
    });
  }
}
