import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/demon_court_models.dart';

/// Reactive repository exposing SQLite-aggregated EXP state, monthly income
/// buckets, and persistent badge unlock history.
class DemonCourtRepository {
  const DemonCourtRepository(this._database);

  final AppDatabase _database;

  /// Watches cumulative lifetime EXP via SQLite `SUM(exp_amount)` so the UI
  /// never loads the entire EXP ledger into memory just to render rank cards.
  Stream<int> watchLifetimeExp() {
    return _database
        .customSelect(
          'SELECT COALESCE(SUM(exp_amount), 0) AS total FROM exp_ledger',
          readsFrom: {_database.expLedger},
        )
        .watchSingle()
        .map(
          (row) =>
              DemonCourtCalculator.clampLifetimeExp(row.read<int>('total')),
        );
  }

  Stream<List<DemonCourtBadgeUnlockEntry>> watchBadgeUnlocks() {
    return (_database.select(
      _database.demonCourtBadgeUnlocks,
    )..orderBy([(u) => OrderingTerm(expression: u.rankLevel)])).watch();
  }

  Stream<List<MonthlyIncomeExpBucketEntry>> watchMonthlyIncomeBuckets() {
    return (_database.select(_database.monthlyIncomeExpBuckets)..orderBy([
          (b) =>
              OrderingTerm(expression: b.rewardMonth, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<List<ExpLedgerEntry>> watchRecentLedger({int limit = 50}) {
    return (_database.select(_database.expLedger)
          ..orderBy([
            (e) =>
                OrderingTerm(expression: e.createdAt, mode: OrderingMode.desc),
            (e) => OrderingTerm(expression: e.id, mode: OrderingMode.desc),
          ])
          ..limit(limit))
        .watch();
  }

  /// Marks a newly unlocked badge's Level-Up popup as shown so it will never
  /// retrigger across rebuilds, restarts, or navigation.
  Future<void> markPopupShown(int rankLevel, {DateTime? now}) async {
    final timestamp = now ?? DateTime.now();
    await (_database.update(_database.demonCourtBadgeUnlocks)
          ..where((u) => u.rankLevel.equals(rankLevel)))
        .write(DemonCourtBadgeUnlocksCompanion(popupShownAt: Value(timestamp)));
  }

  /// Watches any unacknowledged completed historical backfill that earned
  /// positive EXP so the consolidated catch-up presentation renders once.
  Stream<DemonCourtBackfillRunEntry?> watchPendingBackfillRun() {
    return (_database.select(_database.demonCourtBackfillRuns)
          ..where(
            (r) =>
                r.status.equals('completed') &
                r.historicalExpEarned.isBiggerThanValue(0) &
                r.acknowledgedAt.isNull(),
          )
          ..orderBy([
            (r) => OrderingTerm(
              expression: r.completedAt,
              mode: OrderingMode.desc,
            ),
          ])
          ..limit(1))
        .watchSingleOrNull();
  }

  /// Persists one-time acknowledgement for a completed historical backfill run.
  Future<void> markBackfillAcknowledged(
    String backfillVersion, {
    DateTime? now,
  }) async {
    final timestamp = now ?? DateTime.now();
    await (_database.update(
      _database.demonCourtBackfillRuns,
    )..where((r) => r.backfillVersion.equals(backfillVersion))).write(
      DemonCourtBackfillRunsCompanion(acknowledgedAt: Value(timestamp)),
    );
  }
}

final demonCourtRepositoryProvider = Provider<DemonCourtRepository>((ref) {
  return DemonCourtRepository(ref.watch(appDatabaseProvider));
});

final demonCourtLifetimeExpProvider = StreamProvider<int>((ref) {
  return ref.watch(demonCourtRepositoryProvider).watchLifetimeExp();
});

final demonCourtBadgeUnlocksProvider =
    StreamProvider<List<DemonCourtBadgeUnlockEntry>>((ref) {
      return ref.watch(demonCourtRepositoryProvider).watchBadgeUnlocks();
    });

final demonCourtMonthlyBucketsProvider =
    StreamProvider<List<MonthlyIncomeExpBucketEntry>>((ref) {
      return ref
          .watch(demonCourtRepositoryProvider)
          .watchMonthlyIncomeBuckets();
    });

/// Single cached, reactive source of truth for Demon Court rank progression
/// across Profile, Badge Collection, and celebration popups.
final demonCourtProgressProvider =
    Provider<AsyncValue<DemonCourtProgressSummary>>((ref) {
      final lifetimeAsync = ref.watch(demonCourtLifetimeExpProvider);
      final unlocksAsync = ref.watch(demonCourtBadgeUnlocksProvider);
      final bucketsAsync = ref.watch(demonCourtMonthlyBucketsProvider);

      return lifetimeAsync.when(
        data: (lifetimeExp) => unlocksAsync.when(
          data: (unlocks) => bucketsAsync.when(
            data: (buckets) => AsyncData<DemonCourtProgressSummary>(
              DemonCourtCalculator.buildSummary(
                rawLifetimeExp: lifetimeExp,
                unlocks: unlocks,
                monthlyBuckets: buckets,
              ),
            ),
            loading: () => const AsyncLoading<DemonCourtProgressSummary>(),
            error: (e, st) => AsyncError<DemonCourtProgressSummary>(e, st),
          ),
          loading: () => const AsyncLoading<DemonCourtProgressSummary>(),
          error: (e, st) => AsyncError<DemonCourtProgressSummary>(e, st),
        ),
        loading: () => const AsyncLoading<DemonCourtProgressSummary>(),
        error: (e, st) => AsyncError<DemonCourtProgressSummary>(e, st),
      );
    });

/// Pending Level-Up popups ordered from lowest newly unlocked rank to highest.
final demonCourtPendingPopupsProvider =
    Provider<List<DemonCourtBadgeUnlockEntry>>((ref) {
      return ref
          .watch(demonCourtProgressProvider)
          .maybeWhen(
            data: (summary) => summary.pendingPopupUnlocks,
            orElse: () => const <DemonCourtBadgeUnlockEntry>[],
          );
    });

/// Pending unacknowledged historical backfill catch-up run (if any).
final demonCourtPendingBackfillProvider =
    StreamProvider<DemonCourtBackfillRunEntry?>((ref) {
      return ref.watch(demonCourtRepositoryProvider).watchPendingBackfillRun();
    });

/// Lightweight transient notification payload emitted after an eligible record
/// awards positive EXP so UI feedback (`+10 EXP` or `Income EXP +9`) stays
/// compact and prioritizes the Level-Up popup when a rank threshold is crossed.
class DemonCourtRewardFeedback {
  const DemonCourtRewardFeedback({
    required this.sequence,
    required this.outcome,
  });

  final int sequence;
  final DemonCourtExpOutcome outcome;
}

class DemonCourtFeedbackNotifier extends Notifier<DemonCourtRewardFeedback?> {
  int _sequence = 0;

  @override
  DemonCourtRewardFeedback? build() => null;

  void emit(DemonCourtExpOutcome outcome) {
    if (!outcome.hasPositiveReward) return;
    _sequence++;
    state = DemonCourtRewardFeedback(sequence: _sequence, outcome: outcome);
  }

  void clear() {
    state = null;
  }
}

final demonCourtFeedbackProvider =
    NotifierProvider<DemonCourtFeedbackNotifier, DemonCourtRewardFeedback?>(
      DemonCourtFeedbackNotifier.new,
    );
