import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/features/backup/application/pulse_local_backup_service.dart';
import 'package:myfinance/features/backup/domain/pulse_backup_crypto.dart';
import 'package:myfinance/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:myfinance/features/demon_court/data/demon_court_exp_engine.dart';
import 'package:myfinance/features/demon_court/data/demon_court_progression_engine.dart';
import 'package:myfinance/features/demon_court/domain/demon_court_achievement_models.dart';
import 'package:myfinance/features/demon_court/domain/demon_court_cosmetic_models.dart';
import 'package:myfinance/features/demon_court/domain/demon_court_quest_models.dart';
import 'package:myfinance/features/demon_court/domain/demon_court_streak_models.dart';
import 'package:myfinance/features/demon_court/presentation/pages/demon_court_hub_page.dart';
import 'package:myfinance/features/demon_court/presentation/widgets/demon_court_achievement_share_card.dart';
import 'package:myfinance/features/demon_court/presentation/widgets/demon_court_share_card.dart';
import 'package:myfinance/features/insights/presentation/pages/insights_page.dart';
import 'package:myfinance/features/loans/application/loan_reminder_scheduler.dart';
import 'package:myfinance/features/loans/data/loan_repository.dart';
import 'package:myfinance/features/loans/domain/loan_models.dart';
import 'package:myfinance/features/savings/data/savings_repository.dart';
import 'package:myfinance/features/transactions/data/transaction_repository.dart';
import 'package:myfinance/features/transactions/presentation/pages/activity_page.dart';
import 'package:myfinance/features/wallets/data/transfer_repository.dart';
import 'package:myfinance/features/wallets/data/wallet_repository.dart';

class _NoOpLoanReminderScheduler implements LoanReminderScheduler {
  @override
  Future<void> cancelForLoan(int loanId) async {}

  @override
  Future<void> resyncAll(List<LoanDetails> loans, {DateTime? now}) async {}

  @override
  Future<bool> scheduleForLoan(LoanDetails details, {DateTime? now}) async =>
      true;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Demon Court Quest System — Daily, Weekly, Resets & Safeguards', () {
    late AppDatabase db;
    late WalletRepository walletRepo;
    late TransactionRepository txRepo;
    late SavingsRepository savingsRepo;
    late int mainWalletId;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      walletRepo = WalletRepository(db);
      txRepo = TransactionRepository(db);
      savingsRepo = SavingsRepository(db);

      mainWalletId = (await db.select(db.wallets).get()).single.id;
      await walletRepo.updateWallet(
        id: mainWalletId,
        name: 'Cash',
        type: 'cash',
        currentBalance: 20000000,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'hides Savings Habit when no active Savings Wallet exists, shows it once enabled, and never rewards withdrawals or allocation-only changes',
      () async {
        final day = DateTime(2026, 12, 14, 10, 0); // Monday
        final boardNoSavings = DemonCourtQuestCalculator.buildBoard(
          records: await db.select(db.demonCourtQuestRecords).get(),
          hasActiveSavingsWallet: false,
          now: day,
        );
        expect(boardNoSavings.dailyQuests.map((q) => q.definition.id), [
          'keeper_of_records',
          'daily_reflection',
        ]);

        // Create an active Savings Wallet -> Savings Habit becomes visible!
        final savingsWalletId = await walletRepo.addWallet(
          name: 'Vault Savings',
          type: 'bank',
          initialBalance: 1000000,
          isSavingsWallet: true,
        );
        final goalId = await savingsRepo.createGoal(
          name: 'Emergency Fund',
          targetAmount: 5000000,
          savingsWalletId: savingsWalletId,
        );

        final boardWithSavings = DemonCourtQuestCalculator.buildBoard(
          records: await db.select(db.demonCourtQuestRecords).get(),
          hasActiveSavingsWallet: true,
          now: day,
        );
        expect(boardWithSavings.dailyQuests.map((q) => q.definition.id), [
          'keeper_of_records',
          'daily_reflection',
          'savings_habit',
        ]);

        // Withdrawal and goal allocation-only MUST NOT complete Savings Habit!
        await savingsRepo.allocateUnallocatedToGoal(
          goalId: goalId,
          amount: 200000,
        );
        await savingsRepo.withdrawTransfer(
          sourceSavingsWalletId: savingsWalletId,
          destinationWalletId: mainWalletId,
          amount: 100000,
        );
        final recordsAfterExcluded = await db
            .select(db.demonCourtQuestRecords)
            .get();
        expect(recordsAfterExcluded, isEmpty);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 0);

        // Real contribution transfer completes Savings Habit (+5) & First Contribution (+25).
        await savingsRepo.contributeTransfer(
          sourceWalletId: mainWalletId,
          destinationSavingsWalletId: savingsWalletId,
          amount: 300000,
          goalId: goalId,
        );
        final todayBoard = DemonCourtQuestCalculator.buildBoard(
          records: await db.select(db.demonCourtQuestRecords).get(),
          hasActiveSavingsWallet: true,
          now: DateTime.now(),
        );
        final savingsQuest = todayBoard.dailyQuests.firstWhere(
          (q) => q.definition.id == 'savings_habit',
        );
        expect(savingsQuest.isCompleted, isTrue);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 30);

        // Second contribution same day awards 0 duplicate quest EXP!
        await savingsRepo.contributeTransfer(
          sourceWalletId: mainWalletId,
          destinationSavingsWalletId: savingsWalletId,
          amount: 100000,
          goalId: goalId,
        );
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 30);
      },
    );

    test(
      'resets daily quests at local midnight, resets weekly quests on Monday, requires 3 distinct days for Steady Keeper, and deduplicates explicit review confirmations',
      () async {
        // Sunday 2026-12-13 (end of ISO week) -> Monday 2026-12-14 (new week!).
        final sun = DateTime(2026, 12, 13, 23, 50);
        final mon = DateTime(2026, 12, 14, 0, 5);
        final tue = DateTime(2026, 12, 15, 9, 0);
        final wed = DateTime(2026, 12, 16, 9, 0);

        expect(
          DemonCourtQuestCalculator.formatLocalWeekKey(sun),
          isNot(DemonCourtQuestCalculator.formatLocalWeekKey(mon)),
        );
        expect(DemonCourtQuestCalculator.formatLocalDateKey(sun), '2026-12-13');
        expect(DemonCourtQuestCalculator.formatLocalDateKey(mon), '2026-12-14');

        // Complete Daily Reflection & Weekly Reflection on Sunday.
        final sunDaily = await DemonCourtProgressionEngine.completeDailyReview(
          db,
          now: sun,
        );
        expect(sunDaily.completedQuests.map((q) => q.id), ['daily_reflection']);
        expect(sunDaily.bonusExpAwarded, 5);

        // Re-confirming Daily Reflection on the same Sunday -> 0 duplicate EXP!
        final sunDailyDup =
            await DemonCourtProgressionEngine.completeDailyReview(db, now: sun);
        expect(sunDailyDup.bonusExpAwarded, 0);

        final sunWeekly =
            await DemonCourtProgressionEngine.completeWeeklyReview(
              db,
              now: sun,
            );
        expect(sunWeekly.completedQuests.map((q) => q.id), [
          'weekly_reflection',
        ]);
        expect(sunWeekly.bonusExpAwarded, 25);

        // After midnight -> Monday starts fresh daily AND weekly quest periods!
        final monBoardBefore = DemonCourtQuestCalculator.buildBoard(
          records: await db.select(db.demonCourtQuestRecords).get(),
          hasActiveSavingsWallet: false,
          now: mon,
        );
        expect(monBoardBefore.isDailyReviewCompleted, isFalse);
        expect(monBoardBefore.isWeeklyReviewCompleted, isFalse);

        // 3 expenses on Monday ONLY count as 1/3 distinct days for Steady Keeper!
        for (var i = 0; i < 3; i++) {
          await txRepo.addTransaction(
            title: 'Mon Coffee $i',
            amount: 20000,
            type: 'expense',
            category: 'Food & Drink',
            transactionDate: mon.add(Duration(minutes: i)),
            walletId: mainWalletId,
            createdAtOverride: mon.add(Duration(minutes: i)),
          );
        }
        final monBoardAfter = DemonCourtQuestCalculator.buildBoard(
          records: await db.select(db.demonCourtQuestRecords).get(),
          hasActiveSavingsWallet: false,
          now: mon,
        );
        final steadyAfterMon = monBoardAfter.weeklyQuests.firstWhere(
          (q) => q.definition.id == 'steady_keeper',
        );
        expect(steadyAfterMon.progress, 1);
        expect(steadyAfterMon.isCompleted, isFalse);

        // Day 2 (Tuesday) -> 2/3.
        await txRepo.addTransaction(
          title: 'Tue Lunch',
          amount: 35000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: tue,
          walletId: mainWalletId,
          createdAtOverride: tue,
        );
        final tueBoard = DemonCourtQuestCalculator.buildBoard(
          records: await db.select(db.demonCourtQuestRecords).get(),
          hasActiveSavingsWallet: false,
          now: tue,
        );
        expect(
          tueBoard.weeklyQuests
              .firstWhere((q) => q.definition.id == 'steady_keeper')
              .progress,
          2,
        );

        // Day 3 (Wednesday) -> 3/3 COMPLETED (+25 EXP)!
        await txRepo.addTransaction(
          title: 'Wed Dinner',
          amount: 45000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: wed,
          walletId: mainWalletId,
          createdAtOverride: wed,
        );
        final wedBoard = DemonCourtQuestCalculator.buildBoard(
          records: await db.select(db.demonCourtQuestRecords).get(),
          hasActiveSavingsWallet: false,
          now: wed,
        );
        final steadyAfterWed = wedBoard.weeklyQuests.firstWhere(
          (q) => q.definition.id == 'steady_keeper',
        );
        expect(steadyAfterWed.progress, 3);
        expect(steadyAfterWed.isCompleted, isTrue);

        // Confirm Steady Keeper EXP was written into unified exp_ledger exactly once.
        final steadyLedger = (await db.select(db.expLedger).get())
            .where((e) => e.eventKey.contains('steady_keeper'))
            .toList();
        expect(steadyLedger, hasLength(1));
        expect(steadyLedger.single.expAmount, 25);
      },
    );
  });

  group(
    'Achievement Collection — All 13 Achievements, Zero Double-Counting & Permanence',
    () {
      late AppDatabase db;
      late WalletRepository walletRepo;
      late TransactionRepository txRepo;
      late LoanRepository loanRepo;
      late SavingsRepository savingsRepo;
      late int mainWalletId;

      setUp(() async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        db = AppDatabase.forTesting(NativeDatabase.memory());
        walletRepo = WalletRepository(db);
        txRepo = TransactionRepository(db);
        loanRepo = LoanRepository(
          db,
          reminderScheduler: _NoOpLoanReminderScheduler(),
        );
        savingsRepo = SavingsRepository(db);

        mainWalletId = (await db.select(db.wallets).get()).single.id;
        await walletRepo.updateWallet(
          id: mainWalletId,
          name: 'Cash',
          type: 'cash',
          currentBalance: 50000000,
        );
      });

      tearDown(() async {
        await db.close();
      });

      test(
        'unlocks Savings achievements accurately without double-counting goal allocations (Treasure Keeper = Rp10M actual Savings Wallet balance)',
        () async {
          expect(DemonCourtAchievementCatalog.all, hasLength(13));
          expect(DemonCourtAchievementCategory.values, hasLength(6));

          final savingsWalletId = await walletRepo.addWallet(
            name: 'Vault A',
            type: 'bank',
            initialBalance: 0,
            isSavingsWallet: true,
          );
          final goalId = await savingsRepo.createGoal(
            name: 'New Laptop',
            targetAmount: 6000000,
            savingsWalletId: savingsWalletId,
          );

          // Contribute Rp6,000,000 directly into the goal ->
          // Actual Savings Wallet balance = Rp6,000,000 (allocated Rp6,000,000).
          // MUST unlock First Contribution (+25) and Goal Guardian (+75),
          // and MUST NOT unlock Treasure Keeper (which would only falsely unlock if
          // Rp6M wallet + Rp6M goal allocation were double-counted as Rp12M!).
          await savingsRepo.contributeTransfer(
            sourceWalletId: mainWalletId,
            destinationSavingsWalletId: savingsWalletId,
            amount: 6000000,
            goalId: goalId,
          );

          var unlockedIds = (await db.select(db.demonCourtAchievements).get())
              .map((a) => a.achievementId)
              .toSet();
          expect(
            unlockedIds,
            containsAll(<String>['first_contribution', 'goal_guardian']),
          );
          expect(unlockedIds, isNot(contains('treasure_keeper')));

          // Second Savings Wallet with Rp4,000,000 -> combined actual balance = Rp10,000,000 -> unlocks Treasure Keeper (+100)!
          final secondSavingsId = await walletRepo.addWallet(
            name: 'Vault B',
            type: 'bank',
            initialBalance: 0,
            isSavingsWallet: true,
          );
          await savingsRepo.contributeTransfer(
            sourceWalletId: mainWalletId,
            destinationSavingsWalletId: secondSavingsId,
            amount: 4000000,
          );

          unlockedIds = (await db.select(db.demonCourtAchievements).get())
              .map((a) => a.achievementId)
              .toSet();
          expect(unlockedIds, contains('treasure_keeper'));

          // Verify exact achievement EXP entries in unified exp_ledger.
          final achLedger = (await db.select(db.expLedger).get())
              .where(
                (e) =>
                    e.rewardCategory ==
                    DemonCourtExpEngine.categoryAchievementReward,
              )
              .toList();
          expect(
            achLedger.fold<int>(0, (s, e) => s + e.expAmount),
            25 + 75 + 100,
          );
        },
      );

      test(
        'unlocks Trust Returned only on settled repayment (never on void/delete), unlocks Record/Quest/Streak/Rank achievements, and preserves achievements permanently',
        () async {
          // 1. Loan deleted/voided does NOT unlock Trust Returned.
          final voidedLoanId = await loanRepo.createLoan(
            borrowerName: 'Budi',
            amount: 200000,
            sourceWalletId: mainWalletId,
            loanDate: DateTime(2026, 12, 10),
          );
          await loanRepo.voidLoan(voidedLoanId);
          expect(
            (await db.select(db.demonCourtAchievements).get()).map(
              (a) => a.achievementId,
            ),
            isNot(contains('trust_returned')),
          );

          // 2. Loan repaid in full unlocks Trust Returned (+50).
          final settledLoanId = await loanRepo.createLoan(
            borrowerName: 'Faisal',
            amount: 300000,
            sourceWalletId: mainWalletId,
            loanDate: DateTime(2026, 12, 10),
          );
          await loanRepo.recordRepayment(
            loanId: settledLoanId,
            destinationWalletId: mainWalletId,
            amount: 300000,
            repaymentDate: DateTime(2026, 12, 11),
          );
          expect(
            (await db.select(db.demonCourtAchievements).get()).map(
              (a) => a.achievementId,
            ),
            contains('trust_returned'),
          );

          // 3. Seed 49 expenses + 1 live expense -> 50 records -> Ledger Keeper (+50),
          // then seed 200 more + 1 live expense -> 250+ records -> Master Archivist (+100).
          await db.batch((b) {
            b.insertAll(db.transactions, [
              for (var i = 0; i < 47; i++)
                TransactionsCompanion.insert(
                  title: 'Seed $i',
                  amount: 10000,
                  type: 'expense',
                  category: 'Food & Drink',
                  transactionDate: DateTime(2026, 11, 1),
                  walletId: Value(mainWalletId),
                ),
            ]);
          });
          final tx50 = await txRepo.addTransaction(
            title: 'Record 50',
            amount: 10000,
            type: 'expense',
            category: 'Food & Drink',
            transactionDate: DateTime(2026, 12, 12),
            walletId: mainWalletId,
            createdAtOverride: DateTime(2026, 12, 12),
          );
          expect(
            (await db.select(db.demonCourtAchievements).get()).map(
              (a) => a.achievementId,
            ),
            containsAll(<String>['first_ledger', 'ledger_keeper']),
          );

          // Deleting record #50 preserves permanent achievement unlock!
          await txRepo.deleteTransaction(tx50);
          expect(
            (await db.select(db.demonCourtAchievements).get()).map(
              (a) => a.achievementId,
            ),
            contains('ledger_keeper'),
          );

          await db.batch((b) {
            b.insertAll(db.transactions, [
              for (var i = 0; i < 201; i++)
                TransactionsCompanion.insert(
                  title: 'Archive $i',
                  amount: 10000,
                  type: 'expense',
                  category: 'Food & Drink',
                  transactionDate: DateTime(2026, 10, 1),
                  walletId: Value(mainWalletId),
                ),
            ]);
          });
          await txRepo.addTransaction(
            title: 'Record 250+',
            amount: 10000,
            type: 'expense',
            category: 'Food & Drink',
            transactionDate: DateTime(2026, 12, 13),
            walletId: mainWalletId,
            createdAtOverride: DateTime(2026, 12, 13),
          );
          expect(
            (await db.select(db.demonCourtAchievements).get()).map(
              (a) => a.achievementId,
            ),
            contains('master_archivist'),
          );

          // 4. Quest Initiate (10) & Quest Veteran (50).
          final baseDate = DateTime(2026, 1, 1);
          await db.batch((b) {
            b.insertAll(db.demonCourtQuestRecords, [
              for (var i = 0; i < 49; i++)
                DemonCourtQuestRecordsCompanion.insert(
                  instanceKey: 'daily_reflection:2026-01-${i + 1}',
                  questId: 'daily_reflection',
                  periodType: 'daily',
                  periodKey: '2026-01-${i + 1}',
                  progress: const Value(1),
                  target: 1,
                  rewardExp: 5,
                  completedAt: Value(baseDate.add(Duration(days: i))),
                  claimedAt: Value(baseDate.add(Duration(days: i))),
                ),
            ]);
          });
          await DemonCourtProgressionEngine.completeDailyReview(
            db,
            now: DateTime(2026, 12, 14),
          );
          expect(
            (await db.select(db.demonCourtAchievements).get()).map(
              (a) => a.achievementId,
            ),
            containsAll(<String>['quest_initiate', 'quest_veteran']),
          );

          // 5. Rank-based cosmetic achievements: Archdemon (20,000 EXP -> 0 EXP) & Abyssal Monarch (38,000 EXP -> 0 EXP).
          final expBeforeRankSync =
              await DemonCourtExpEngine.computeLifetimeExp(db);
          await db
              .into(db.expLedger)
              .insert(
                ExpLedgerCompanion.insert(
                  eventKey: 'seed:abyssal',
                  sourceEventType: 'expense',
                  expAmount: 38000,
                  rewardCategory: DemonCourtExpEngine.categoryFixed,
                ),
              );
          final expBeforeCosmeticUnlock =
              await DemonCourtExpEngine.computeLifetimeExp(db);
          expect(expBeforeCosmeticUnlock, expBeforeRankSync + 38000);

          await DemonCourtProgressionEngine.syncRankAchievements(db);
          final allUnlocked = (await db.select(db.demonCourtAchievements).get())
              .map((a) => a.achievementId)
              .toSet();
          expect(
            allUnlocked,
            containsAll(<String>['court_ascendant', 'abyssal_sovereign']),
          );
          // Cosmetic-only rank achievements award 0 additional EXP!
          expect(
            await DemonCourtExpEngine.computeLifetimeExp(db),
            expBeforeCosmeticUnlock,
          );
        },
      );
    },
  );

  group(
    'Financial Streak System — Calendar Boundaries, Milestones & Non-Qualifying Exclusions',
    () {
      late AppDatabase db;
      late WalletRepository walletRepo;
      late TransferRepository transferRepo;
      late TransactionRepository txRepo;
      late int mainWalletId;
      late int bankWalletId;

      setUp(() async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        SharedPreferencesAsyncPlatform.instance =
            InMemorySharedPreferencesAsync.empty();
        db = AppDatabase.forTesting(NativeDatabase.memory());
        walletRepo = WalletRepository(db);
        transferRepo = TransferRepository(db);
        txRepo = TransactionRepository(db);

        mainWalletId = (await db.select(db.wallets).get()).single.id;
        await walletRepo.updateWallet(
          id: mainWalletId,
          name: 'Cash',
          type: 'cash',
          currentBalance: 10000000,
        );
        bankWalletId = await walletRepo.addWallet(
          name: 'Bank BCA',
          type: 'bank',
          initialBalance: 5000000,
        );
      });

      tearDown(() async {
        await db.close();
      });

      test(
        'tracks consecutive local days across year-end, ignores non-qualifying actions, preserves bestStreak on reset without deducting EXP, and awards all 6 milestones strictly once',
        () async {
          // Excluded actions: internal wallet transfer & wallet edit -> 0 streak days.
          await transferRepo.addTransfer(
            sourceWalletId: mainWalletId,
            destinationWalletId: bankWalletId,
            amount: 50000,
            transferDate: DateTime(2026, 12, 30),
          );
          await walletRepo.updateWallet(
            id: bankWalletId,
            name: 'Bank BCA Primary',
            type: 'bank',
            currentBalance: 5050000,
          );
          expect(await db.select(db.demonCourtStreakDays).get(), isEmpty);

          // Year-end boundary: Dec 30, Dec 31 (x2 events = 1 day!), Jan 1 -> 3-day streak (+10 milestone)!
          final d1 = DateTime(2026, 12, 30, 23, 55);
          final d2a = DateTime(2026, 12, 31, 0, 5);
          final d2b = DateTime(2026, 12, 31, 18, 0);
          final d3 = DateTime(2027, 1, 1, 8, 0);

          await txRepo.addTransaction(
            title: 'Day 1',
            amount: 10000,
            type: 'expense',
            category: 'Food & Drink',
            transactionDate: d1,
            walletId: mainWalletId,
            createdAtOverride: d1,
          );
          await txRepo.addTransaction(
            title: 'Day 2a',
            amount: 10000,
            type: 'expense',
            category: 'Food & Drink',
            transactionDate: d2a,
            walletId: mainWalletId,
            createdAtOverride: d2a,
          );
          final expId2b = await txRepo.addTransaction(
            title: 'Day 2b',
            amount: 10000,
            type: 'expense',
            category: 'Food & Drink',
            transactionDate: d2b,
            walletId: mainWalletId,
            createdAtOverride: d2b,
          );
          // Editing Day 2b does not add a streak day.
          await txRepo.updateTransaction(
            id: expId2b,
            title: 'Day 2b edited',
            amount: 12000,
            type: 'expense',
            category: 'Food & Drink',
            transactionDate: d2b,
            walletId: mainWalletId,
          );

          // On Jan 1 before recording: yesterday qualified -> awaitingToday with streak == 2!
          final awaitingSummary = DemonCourtStreakCalculator.compute(
            qualifyingDays: await db.select(db.demonCourtStreakDays).get(),
            storedState:
                (await db.select(db.demonCourtStreakState).get()).singleOrNull,
            now: d3,
          );
          expect(awaitingSummary.status, DemonCourtStreakStatus.awaitingToday);
          expect(awaitingSummary.currentStreak, 2);

          // Record Day 3 (Jan 1) -> 3-day streak active + 3-day milestone (+10 EXP)!
          await txRepo.addTransaction(
            title: 'Day 3',
            amount: 10000,
            type: 'expense',
            category: 'Food & Drink',
            transactionDate: d3,
            walletId: mainWalletId,
            createdAtOverride: d3,
          );
          final day3Summary = DemonCourtStreakCalculator.compute(
            qualifyingDays: await db.select(db.demonCourtStreakDays).get(),
            storedState:
                (await db.select(db.demonCourtStreakState).get()).singleOrNull,
            now: d3,
          );
          expect(day3Summary.currentStreak, 3);
          expect(day3Summary.bestStreak, 3);
          expect(day3Summary.status, DemonCourtStreakStatus.activeToday);

          final expAtDay3 = await DemonCourtExpEngine.computeLifetimeExp(db);
          final milestone3Ledger = (await db.select(db.expLedger).get())
              .where((e) => e.eventKey == 'streak:milestone:3')
              .toList();
          expect(milestone3Ledger, hasLength(1));
          expect(milestone3Ledger.single.expAmount, 10);

          // Miss Jan 2 -> on Jan 3 streak resets to 0, bestStreak stays 3, 0 EXP deducted!
          final missedSummary = DemonCourtStreakCalculator.compute(
            qualifyingDays: await db.select(db.demonCourtStreakDays).get(),
            storedState:
                (await db.select(db.demonCourtStreakState).get()).singleOrNull,
            now: DateTime(2027, 1, 3, 12, 0),
          );
          expect(missedSummary.currentStreak, 0);
          expect(missedSummary.bestStreak, 3);
          expect(missedSummary.status, DemonCourtStreakStatus.inactive);
          expect(await DemonCourtExpEngine.computeLifetimeExp(db), expAtDay3);

          // Rebuild 100 consecutive days starting Jan 5, 2027:
          // Milestone 3 MUST NOT be awarded a second time; 7, 14, 30, 60, 100 ARE awarded once each,
          // AND Steady Hand (7d, +50) + Iron Resolve (30d, +150) achievements unlock!
          final startRebuild = DateTime(2027, 1, 5, 10, 0);
          await db.batch((b) {
            b.insertAll(db.demonCourtStreakDays, [
              for (var i = 0; i < 99; i++)
                DemonCourtStreakDaysCompanion.insert(
                  dateKey: DemonCourtQuestCalculator.formatLocalDateKey(
                    startRebuild.add(Duration(days: i)),
                  ),
                  triggerSource: 'transaction',
                  qualifiedAt: startRebuild.add(Duration(days: i)),
                ),
            ], mode: InsertMode.insertOrIgnore);
          });
          await DemonCourtProgressionEngine.completeDailyReview(
            db,
            now: startRebuild.add(const Duration(days: 99)),
          );

          final allMilestoneRows = (await db.select(db.expLedger).get())
              .where(
                (e) =>
                    e.rewardCategory ==
                    DemonCourtExpEngine.categoryStreakMilestone,
              )
              .toList();
          expect(allMilestoneRows, hasLength(6));
          expect(
            allMilestoneRows.fold<int>(0, (s, e) => s + e.expAmount),
            10 + 25 + 50 + 100 + 150 + 250,
          );
          final achIds = (await db.select(db.demonCourtAchievements).get())
              .map((a) => a.achievementId)
              .toSet();
          expect(achIds, containsAll(<String>['steady_hand', 'iron_resolve']));
        },
      );
    },
  );

  group('Titles, Profile Customization, Privacy-Safe Share & Backup/Restore', () {
    late AppDatabase db;
    late WalletRepository walletRepo;
    late TransactionRepository txRepo;
    late int mainWalletId;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      walletRepo = WalletRepository(db);
      txRepo = TransactionRepository(db);
      mainWalletId = (await db.select(db.wallets).get()).single.id;
      await walletRepo.updateWallet(
        id: mainWalletId,
        name: 'Cash',
        type: 'cash',
        currentBalance: 10000000,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'enforces locked title/frame/featured rejection, persists equipped cosmetics across encrypted backup & restore with zero duplicate EXP',
      () async {
        expect(DemonCourtCosmeticCatalog.titles, hasLength(10));
        expect(DemonCourtCosmeticCatalog.frames, hasLength(4));

        // Initially locked title, frame, and featured achievement are rejected.
        await expectLater(
          () => DemonCourtProgressionEngine.saveCosmetics(
            db,
            equippedTitleId: 'ledger_initiate',
            featuredAchievementId: null,
            selectedFrameId: null,
          ),
          throwsStateError,
        );
        await expectLater(
          () => DemonCourtProgressionEngine.saveCosmetics(
            db,
            equippedTitleId: null,
            featuredAchievementId: null,
            selectedFrameId: 'ember',
          ),
          throwsStateError,
        );
        await expectLater(
          () => DemonCourtProgressionEngine.saveCosmetics(
            db,
            equippedTitleId: null,
            featuredAchievementId: 'first_ledger',
            selectedFrameId: null,
          ),
          throwsStateError,
        );

        // Unlock First Ledger (unlocks Ledger Initiate title) & reach Hellion (1,500 EXP -> Ember frame).
        await db
            .into(db.expLedger)
            .insert(
              ExpLedgerCompanion.insert(
                eventKey: 'seed:1500',
                sourceEventType: 'expense',
                expAmount: 1500,
                rewardCategory: DemonCourtExpEngine.categoryFixed,
              ),
            );
        await txRepo.addTransaction(
          title: 'Unlock First Ledger',
          amount: 25000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: DateTime(2026, 12, 20),
          walletId: mainWalletId,
          createdAtOverride: DateTime(2026, 12, 20),
        );

        // Equip unlocked title, frame, and featured achievement.
        await DemonCourtProgressionEngine.saveCosmetics(
          db,
          equippedTitleId: 'ledger_initiate',
          selectedFrameId: 'ember',
          featuredAchievementId: 'first_ledger',
        );
        final storedCosmetics = await (db.select(
          db.demonCourtProfileCosmetics,
        )..where((c) => c.id.equals(1))).getSingle();
        expect(storedCosmetics.equippedTitleId, 'ledger_initiate');
        expect(storedCosmetics.selectedFrameId, 'ember');
        expect(storedCosmetics.featuredAchievementId, 'first_ledger');

        // Still rejects higher-tier locked frames (`royal` requires Level 7 Overlord).
        await expectLater(
          () => DemonCourtProgressionEngine.saveCosmetics(
            db,
            equippedTitleId: 'ledger_initiate',
            featuredAchievementId: 'first_ledger',
            selectedFrameId: 'royal',
          ),
          throwsStateError,
        );

        // Encrypted local backup & restore preserves ALL v15 tables + exact EXP (0 duplicates!).
        final expectedExp = await DemonCourtExpEngine.computeLifetimeExp(db);
        final tempDir = Directory.systemTemp.createTempSync(
          'pulse_v15_backup_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final crypto = PulseBackupCrypto(pbkdf2Iterations: 1000);
        final backupSvc = PulseLocalBackupService(
          db,
          crypto: crypto,
          backupDirectoryResolver: () async => tempDir,
        );
        final backupRes = await backupSvc.createEncryptedBackup(
          passphrase: 'v15-secret',
        );

        final restoredDb = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(restoredDb.close);
        final restoreSvc = PulseLocalBackupService(
          restoredDb,
          crypto: crypto,
          backupDirectoryResolver: () async => tempDir,
        );
        await restoreSvc.restoreFromBackup(
          file: backupRes.file,
          passphrase: 'v15-secret',
        );

        expect(
          await DemonCourtExpEngine.computeLifetimeExp(restoredDb),
          expectedExp,
        );
        expect(
          await restoredDb.select(restoredDb.demonCourtQuestRecords).get(),
          isNotEmpty,
        );
        expect(
          await restoredDb.select(restoredDb.demonCourtAchievements).get(),
          isNotEmpty,
        );
        expect(
          await restoredDb.select(restoredDb.demonCourtStreakDays).get(),
          isNotEmpty,
        );
        final restoredCosmetics = await (restoredDb.select(
          restoredDb.demonCourtProfileCosmetics,
        )..where((c) => c.id.equals(1))).getSingle();
        expect(restoredCosmetics.equippedTitleId, 'ledger_initiate');
        expect(restoredCosmetics.selectedFrameId, 'ember');
        expect(restoredCosmetics.featuredAchievementId, 'first_ledger');
      },
    );

    testWidgets(
      'privacy-safe Achievement Share Card excludes private financial data and renders 1080x1350 PNG',
      (tester) async {
        final key = GlobalKey();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: RepaintBoundary(
                  key: key,
                  child: DemonCourtAchievementShareCard(
                    achievement: DemonCourtAchievementCatalog.byId(
                      'treasure_keeper',
                    )!,
                    unlockedAt: DateTime(2026, 12, 31),
                    equippedTitle: 'Keeper of Gold',
                    displayName: 'Odi Surya',
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Treasure Keeper'), findsOneWidget);
        expect(find.text('Keeper of Gold'), findsOneWidget);
        expect(find.text('Odi Surya'), findsOneWidget);
        // Must NEVER expose financial amounts or balances!
        expect(find.textContaining('Rp'), findsNothing);
        expect(find.textContaining('Balance'), findsNothing);
        expect(find.textContaining('Income'), findsNothing);

        final size = await tester.runAsync(() async {
          final boundary =
              key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
          final img = boundary.toImageSync(
            pixelRatio: DemonCourtShareCard.exportPixelRatio,
          );
          try {
            return (width: img.width, height: img.height);
          } finally {
            img.dispose();
          }
        });
        expect(size, isNotNull);
        expect(size!.width, 1080);
        expect(size.height, 1350);
      },
    );
  });

  group('UI Integration — Home Summary, Explicit Reviews & Demon Court Hub', () {
    late AppDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.select(db.wallets).get();
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      'Home renders compact Demon Court summary card, Activity requires explicit tap for Daily Reflection (+5 EXP), Insights requires explicit tap for Weekly Reflection (+25 EXP), and Hub displays all 4 tabs',
      (tester) async {
        // 1. Home summary card renders compactly.
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: const DashboardPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(
          find.byKey(const ValueKey('home-demon-court-summary-card')),
          findsOneWidget,
        );

        // 2. Opening Activity alone does NOT complete Daily Reflection (0 EXP)!
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: const ActivityPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 0);

        final dailyBtn = find.byKey(
          const ValueKey('activity-daily-review-button'),
        );
        await tester.scrollUntilVisible(
          dailyBtn,
          200,
          scrollable: find.byType(Scrollable).first,
        );
        await tester.pumpAndSettle();
        await tester.tap(dailyBtn);
        await tester.pumpAndSettle();
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 5);
        expect(dailyBtn, findsNothing);

        // 3. Opening Insights alone does NOT complete Weekly Reflection!
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: const InsightsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 5);

        final weeklyBtn = find.byKey(
          const ValueKey('insights-weekly-review-button'),
        );
        expect(weeklyBtn, findsOneWidget);
        await tester.tap(weeklyBtn);
        await tester.pumpAndSettle();
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 30);
        expect(weeklyBtn, findsNothing);

        // 4. DemonCourtHubPage renders all 4 tabs cleanly (Quests, Achieve, Badges, Style).
        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.midnight),
              home: const DemonCourtHubPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Daily Quests'), findsOneWidget);
        expect(find.text('Weekly Quests'), findsOneWidget);

        await tester.tap(find.text('Achieve'));
        await tester.pumpAndSettle();
        expect(find.text('First Ledger'), findsOneWidget);

        await tester.tap(find.text('Badges'));
        await tester.pumpAndSettle();
        expect(find.text('Imp'), findsWidgets);

        await tester.tap(find.text('Style'));
        await tester.pumpAndSettle();
        expect(find.text('Profile Frames'), findsOneWidget);
        expect(find.text('Titles'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  });
}
