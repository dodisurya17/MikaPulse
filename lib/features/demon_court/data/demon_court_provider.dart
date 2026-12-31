import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../wallets/data/wallet_provider.dart';
import '../domain/demon_court_achievement_models.dart';
import '../domain/demon_court_cosmetic_models.dart';
import '../domain/demon_court_models.dart';
import '../domain/demon_court_quest_models.dart';
import '../domain/demon_court_streak_models.dart';
import 'demon_court_progression_engine.dart';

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

  Stream<List<DemonCourtQuestRecordEntry>> watchQuestRecords() {
    return _database.select(_database.demonCourtQuestRecords).watch();
  }

  Stream<List<DemonCourtAchievementEntry>> watchAchievements() {
    return (_database.select(_database.demonCourtAchievements)..orderBy([
          (a) =>
              OrderingTerm(expression: a.unlockedAt, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  Stream<List<DemonCourtStreakDayEntry>> watchStreakDays() {
    return _database.select(_database.demonCourtStreakDays).watch();
  }

  Stream<DemonCourtStreakStateEntry?> watchStreakState() {
    return (_database.select(
      _database.demonCourtStreakState,
    )..where((s) => s.id.equals(1))).watchSingleOrNull();
  }

  Stream<DemonCourtProfileCosmeticEntry?> watchProfileCosmetics() {
    return (_database.select(
      _database.demonCourtProfileCosmetics,
    )..where((c) => c.id.equals(1))).watchSingleOrNull();
  }

  Future<DemonCourtProgressionOutcome> completeDailyReview({DateTime? now}) {
    return DemonCourtProgressionEngine.completeDailyReview(_database, now: now);
  }

  Future<DemonCourtProgressionOutcome> completeWeeklyReview({DateTime? now}) {
    return DemonCourtProgressionEngine.completeWeeklyReview(
      _database,
      now: now,
    );
  }

  Future<void> saveCosmetics({
    required String? equippedTitleId,
    required String? featuredAchievementId,
    required String? selectedFrameId,
    DateTime? now,
  }) {
    return DemonCourtProgressionEngine.saveCosmetics(
      _database,
      equippedTitleId: equippedTitleId,
      featuredAchievementId: featuredAchievementId,
      selectedFrameId: selectedFrameId,
      now: now,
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

final demonCourtQuestRecordsStreamProvider =
    StreamProvider<List<DemonCourtQuestRecordEntry>>((ref) {
      return ref.watch(demonCourtRepositoryProvider).watchQuestRecords();
    });

final demonCourtAchievementsStreamProvider =
    StreamProvider<List<DemonCourtAchievementEntry>>((ref) {
      return ref.watch(demonCourtRepositoryProvider).watchAchievements();
    });

final demonCourtStreakDaysStreamProvider =
    StreamProvider<List<DemonCourtStreakDayEntry>>((ref) {
      return ref.watch(demonCourtRepositoryProvider).watchStreakDays();
    });

final demonCourtStreakStateStreamProvider =
    StreamProvider<DemonCourtStreakStateEntry?>((ref) {
      return ref.watch(demonCourtRepositoryProvider).watchStreakState();
    });

final demonCourtProfileCosmeticsStreamProvider =
    StreamProvider<DemonCourtProfileCosmeticEntry?>((ref) {
      return ref.watch(demonCourtRepositoryProvider).watchProfileCosmetics();
    });

/// Memoized active Quest Board derived deterministically for today & this week.
/// Hides `Savings Habit` automatically when no active Savings Wallet exists.
final demonCourtQuestBoardProvider =
    Provider<AsyncValue<DemonCourtQuestBoardSummary>>((ref) {
      final recordsAsync = ref.watch(demonCourtQuestRecordsStreamProvider);
      final walletsAsync = ref.watch(walletsProvider);

      return recordsAsync.when(
        data: (records) {
          final hasActiveSavingsWallet = walletsAsync.maybeWhen(
            data: (wallets) =>
                wallets.any((w) => !w.isArchived && w.isSavingsWallet),
            orElse: () => false,
          );
          return AsyncData<DemonCourtQuestBoardSummary>(
            DemonCourtQuestCalculator.buildBoard(
              records: records,
              hasActiveSavingsWallet: hasActiveSavingsWallet,
            ),
          );
        },
        loading: () => const AsyncLoading<DemonCourtQuestBoardSummary>(),
        error: (e, st) => AsyncError<DemonCourtQuestBoardSummary>(e, st),
      );
    });

/// Memoized Achievement Collection summary across all 13 achievements.
final demonCourtAchievementsProvider =
    Provider<AsyncValue<DemonCourtAchievementSummary>>((ref) {
      return ref.watch(demonCourtAchievementsStreamProvider).whenData((rows) {
        final byId = <String, DemonCourtAchievementEntry>{
          for (final row in rows) row.achievementId: row,
        };
        final views = DemonCourtAchievementCatalog.all
            .map((def) {
              final row = byId[def.id];
              return DemonCourtAchievementView(
                definition: def,
                unlockedAt: row?.unlockedAt,
                persistedProgress: row?.progressValue ?? 0,
              );
            })
            .toList(growable: false);
        return DemonCourtAchievementSummary(
          items: List<DemonCourtAchievementView>.unmodifiable(views),
          unlockedById: Map<String, DemonCourtAchievementEntry>.unmodifiable(
            byId,
          ),
        );
      });
    });

/// Memoized Financial Streak summary computed from qualifying local dates.
final demonCourtStreakProvider = Provider<AsyncValue<DemonCourtStreakSummary>>((
  ref,
) {
  final daysAsync = ref.watch(demonCourtStreakDaysStreamProvider);
  final stateAsync = ref.watch(demonCourtStreakStateStreamProvider);

  return daysAsync.when(
    data: (days) => AsyncData<DemonCourtStreakSummary>(
      DemonCourtStreakCalculator.compute(
        qualifyingDays: days,
        storedState: stateAsync.maybeWhen(
          data: (value) => value,
          orElse: () => null,
        ),
      ),
    ),
    loading: () => const AsyncLoading<DemonCourtStreakSummary>(),
    error: (e, st) => AsyncError<DemonCourtStreakSummary>(e, st),
  );
});

/// Memoized Titles, Featured Achievement & Profile Frame customization state.
final demonCourtCosmeticsProvider =
    Provider<AsyncValue<DemonCourtCosmeticOverview>>((ref) {
      final rankAsync = ref.watch(demonCourtProgressProvider);
      final achAsync = ref.watch(demonCourtAchievementsProvider);
      final streakAsync = ref.watch(demonCourtStreakProvider);
      final questAsync = ref.watch(demonCourtQuestBoardProvider);
      final storedAsync = ref.watch(demonCourtProfileCosmeticsStreamProvider);

      return rankAsync.when(
        data: (rankSummary) => achAsync.when(
          data: (achSummary) => AsyncData<DemonCourtCosmeticOverview>(
            DemonCourtCosmeticOverview.resolve(
              stored: storedAsync.maybeWhen(data: (v) => v, orElse: () => null),
              rankSummary: rankSummary,
              achievementSummary: achSummary,
              bestStreak: streakAsync.maybeWhen(
                data: (s) => s.bestStreak,
                orElse: () => 0,
              ),
              totalCompletedQuests: questAsync.maybeWhen(
                data: (q) => q.totalCompletedAllTime,
                orElse: () => 0,
              ),
            ),
          ),
          loading: () => const AsyncLoading<DemonCourtCosmeticOverview>(),
          error: (e, st) => AsyncError<DemonCourtCosmeticOverview>(e, st),
        ),
        loading: () => const AsyncLoading<DemonCourtCosmeticOverview>(),
        error: (e, st) => AsyncError<DemonCourtCosmeticOverview>(e, st),
      );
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
