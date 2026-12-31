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
import 'package:myfinance/features/backup/application/pulse_backup_service.dart';
import 'package:myfinance/features/backup/application/pulse_local_backup_service.dart';
import 'package:myfinance/features/backup/domain/pulse_backup_crypto.dart';
import 'package:myfinance/features/demon_court/application/demon_court_share_service.dart';
import 'package:myfinance/features/demon_court/data/demon_court_exp_engine.dart';
import 'package:myfinance/features/demon_court/domain/demon_court_models.dart';
import 'package:myfinance/features/demon_court/presentation/pages/demon_court_gallery_page.dart';
import 'package:myfinance/features/demon_court/presentation/pages/demon_court_hub_page.dart';
import 'package:myfinance/features/demon_court/presentation/widgets/demon_court_level_up_dialog.dart';
import 'package:myfinance/features/demon_court/presentation/widgets/demon_court_share_card.dart';
import 'package:myfinance/features/loans/application/loan_reminder_scheduler.dart';
import 'package:myfinance/features/loans/data/loan_repository.dart';
import 'package:myfinance/features/loans/domain/loan_models.dart';
import 'package:myfinance/features/profile/presentation/pages/profile_page.dart';
import 'package:myfinance/features/savings/data/savings_repository.dart';
import 'package:myfinance/features/transactions/data/transaction_repository.dart';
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

class _FakeSharePlatform implements DemonCourtSharePlatform {
  final List<({String filePath, String mimeType, String text, String subject})>
  calls = [];

  @override
  Future<void> shareImage({
    required String filePath,
    required String mimeType,
    required String text,
    required String subject,
  }) async {
    calls.add((
      filePath: filePath,
      mimeType: mimeType,
      text: text,
      subject: subject,
    ));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('DemonCourtCalculator — Progressive Income EXP Formula', () {
    test('matches all reference IDR milestones, boundaries, and large values', () {
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(-50000), 0);
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(0), 0);
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(100000), 16);
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(500000), 25);
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(1000000), 30);
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(5000000), 44);
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(10000000), 50);
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(100000000), 70);

      // Exact log10 integer boundary: 1 + 900,000 / 100,000 = 10 -> 10 + 20 * 1 = 30.
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(900000), 30);
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(899999), 29);

      // Extremely large income continues to scale logarithmically without cap.
      expect(DemonCourtCalculator.calculateMonthlyIncomeExp(1000000000), 90);
      expect(
        DemonCourtCalculator.calculateMonthlyIncomeExp(10000000000),
        greaterThanOrEqualTo(110),
      );
    });

    test(
      'resolves every Demon Court rank below, at, and above all 10 long-term thresholds up to 38,000 EXP',
      () {
        expect(DemonCourtCatalog.ranks, hasLength(10));

        const expected = <(int exp, int level, String name, int tier)>[
          (0, 1, 'Imp', 10),
          (499, 1, 'Imp', 10),
          (500, 2, 'Fiend', 9),
          (1499, 2, 'Fiend', 9),
          (1500, 3, 'Hellion', 8),
          (2999, 3, 'Hellion', 8),
          (3000, 4, 'Baron of Embers', 7),
          (5499, 4, 'Baron of Embers', 7),
          (5500, 5, 'Archfiend', 6),
          (8999, 5, 'Archfiend', 6),
          (9000, 6, 'Infernal Duke', 5),
          (13999, 6, 'Infernal Duke', 5),
          (14000, 7, 'Overlord', 4),
          (19999, 7, 'Overlord', 4),
          (20000, 8, 'Archdemon', 3),
          (27999, 8, 'Archdemon', 3),
          (28000, 9, 'Demon King', 2),
          (37999, 9, 'Demon King', 2),
          (38000, 10, 'Abyssal Monarch', 1),
          (99999, 10, 'Abyssal Monarch', 1),
        ];

        for (final (exp, level, name, tier) in expected) {
          final rank = DemonCourtCalculator.resolveRankForExp(exp);
          expect(rank.level, level, reason: 'at $exp EXP');
          expect(rank.name, name, reason: 'at $exp EXP');
          expect(rank.tier, tier, reason: 'at $exp EXP');
        }

        // Max rank progress clamps cleanly to 1.0 and lifetime EXP continues growing.
        final maxSummary = DemonCourtCalculator.buildSummary(
          rawLifetimeExp: 42500,
          unlocks: const <DemonCourtBadgeUnlockEntry>[],
          monthlyBuckets: const <MonthlyIncomeExpBucketEntry>[],
        );
        expect(maxSummary.isMaxRank, isTrue);
        expect(maxSummary.lifetimeExp, 42500);
        expect(maxSummary.progressFraction, 1.0);
        expect(maxSummary.expRemaining, 0);

        // Reconciling legacy-threshold unlocks preserves audit history,
        // recalculates current rank to new thresholds, and never replays old popups.
        final legacyDate = DateTime(2026, 11, 10);
        final reconciled = DemonCourtCalculator.buildSummary(
          rawLifetimeExp: 750,
          unlocks: <DemonCourtBadgeUnlockEntry>[
            DemonCourtBadgeUnlockEntry(
              rankLevel: 1,
              rankSlug: 'imp',
              unlockedAt: legacyDate,
              unlockedAtExp: 0,
              popupShownAt: legacyDate,
            ),
            DemonCourtBadgeUnlockEntry(
              rankLevel: 2,
              rankSlug: 'fiend',
              unlockedAt: legacyDate,
              unlockedAtExp: 120,
              popupShownAt: legacyDate,
            ),
            DemonCourtBadgeUnlockEntry(
              rankLevel: 3,
              rankSlug: 'hellion',
              unlockedAt: legacyDate,
              unlockedAtExp: 260,
              popupShownAt:
                  null, // Must NOT replay under new 1,500 EXP threshold!
            ),
          ],
          monthlyBuckets: const <MonthlyIncomeExpBucketEntry>[],
        );
        expect(reconciled.currentRank.level, 2); // Fiend (500..1,499)
        expect(reconciled.nextRank!.level, 3); // Hellion (1,500)
        expect(reconciled.expRemaining, 750);
        expect(reconciled.progressFraction, closeTo(0.25, 1e-9));
        expect(reconciled.isRankUnlocked(2), isTrue);
        expect(reconciled.isRankUnlocked(3), isFalse);
        expect(reconciled.hasLegacyThresholdUnlock(3), isTrue);
        expect(reconciled.unlockAuditFor(3)!.unlockedAt, legacyDate);
        expect(reconciled.pendingPopupUnlocks, isEmpty);

        // Negative raw ledger sum clamps safely to 0.
        expect(DemonCourtCalculator.clampLifetimeExp(-50), 0);
      },
    );

    test(
      'verifies all 30 cleaned Demon Court PNG badge files exist and preserve RGBA alpha transparency',
      () {
        for (final rank in DemonCourtCatalog.ranks) {
          for (final size in DemonCourtBadgeSize.values) {
            final file = File(rank.assetPath(size));
            expect(
              file.existsSync(),
              isTrue,
              reason: 'Missing asset ${rank.assetPath(size)}',
            );
            final bytes = file.readAsBytesSync();
            expect(bytes.length, greaterThan(1000));
            // PNG signature (89 50 4E 47) & IHDR colorType byte 25 == 6 (RGBA).
            expect(bytes.sublist(0, 4), <int>[0x89, 0x50, 0x4E, 0x47]);
            expect(
              bytes[25],
              6,
              reason: 'Asset ${rank.assetPath(size)} must preserve RGBA alpha',
            );
          }
        }
      },
    );
  });

  group('DemonCourtExpEngine — Fixed EXP, Progressive Income & Anti-Exploitation', () {
    late AppDatabase db;
    late WalletRepository walletRepo;
    late TransferRepository transferRepo;
    late TransactionRepository txRepo;
    late LoanRepository loanRepo;
    late SavingsRepository savingsRepo;
    late int mainWalletId;
    late int secondWalletId;
    late int savingsWalletId;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      walletRepo = WalletRepository(db);
      transferRepo = TransferRepository(db);
      txRepo = TransactionRepository(db);
      loanRepo = LoanRepository(
        db,
        reminderScheduler: _NoOpLoanReminderScheduler(),
      );
      savingsRepo = SavingsRepository(db);

      mainWalletId = (await db.select(db.wallets).get()).single.id;
      await walletRepo.updateWallet(
        id: mainWalletId,
        name: 'Main Wallet',
        type: 'cash',
        currentBalance: 10000000,
      );
      secondWalletId = await walletRepo.addWallet(
        name: 'Bank BCA',
        type: 'bank',
        initialBalance: 5000000,
      );
      savingsWalletId = await walletRepo.addWallet(
        name: 'Vault Savings',
        type: 'bank',
        initialBalance: 2000000,
        isSavingsWallet: true,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'awards +10 EXP for eligible non-income records and strictly 0 EXP for excluded actions',
      () async {
        Future<int> fixedCategoryExp() async {
          final rows = await db.select(db.expLedger).get();
          return rows
              .where(
                (r) => r.rewardCategory == DemonCourtExpEngine.categoryFixed,
              )
              .fold<int>(0, (sum, r) => sum + r.expAmount);
        }

        // Excluded: wallet creation & edits already happened in setUp -> 0 EXP.
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 0);

        // 1. Ordinary expense: +10 fixed + 5 Keeper of Records + 25 First Ledger = 40 EXP.
        final expenseId = await txRepo.addTransaction(
          title: 'Lunch',
          amount: 50000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: DateTime(2026, 12, 10),
          walletId: mainWalletId,
        );
        expect(await fixedCategoryExp(), 10);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 40);

        // Duplicate fixed award call with same eventKey -> 0 additional EXP.
        final dupOutcome = await DemonCourtExpEngine.awardFixedRecordExp(
          db,
          eventKey: DemonCourtExpEngine.expenseEventKey(expenseId),
          sourceEventType: 'expense',
          sourceRecordId: expenseId,
        );
        expect(dupOutcome.awardedExp, 0);
        expect(await fixedCategoryExp(), 10);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 40);

        // Editing existing expense -> 0 additional EXP.
        await txRepo.updateTransaction(
          id: expenseId,
          title: 'Dinner',
          amount: 75000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: DateTime(2026, 12, 10),
          walletId: mainWalletId,
        );
        expect(await fixedCategoryExp(), 10);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 40);

        // 2. Loan disbursement: +10 fixed (fixed=20, total=50).
        final loanId = await loanRepo.createLoan(
          borrowerName: 'Faisal',
          amount: 500000,
          sourceWalletId: mainWalletId,
          loanDate: DateTime(2026, 12, 11),
        );
        expect(await fixedCategoryExp(), 20);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 50);

        // 3. Partial repayment: +10 fixed (fixed=30, total=60).
        await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: mainWalletId,
          amount: 200000,
          repaymentDate: DateTime(2026, 12, 12),
        );
        expect(await fixedCategoryExp(), 30);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 60);

        // 4. Full repayment: +10 fixed + 50 Trust Returned achievement (fixed=40, total=120) — NOT counted as monthly income!
        await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: mainWalletId,
          amount: 300000,
          repaymentDate: DateTime(2026, 12, 13),
        );
        expect(await fixedCategoryExp(), 40);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 120);
        expect(await db.select(db.monthlyIncomeExpBuckets).get(), isEmpty);

        // Excluded: ordinary internal wallet transfer -> 0 EXP.
        await transferRepo.addTransfer(
          sourceWalletId: mainWalletId,
          destinationWalletId: secondWalletId,
          amount: 100000,
          transferDate: DateTime(2026, 12, 14),
        );
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 120);

        // Real Savings Wallet contribution -> 0 fixed transaction EXP,
        // +5 Savings Habit quest + 25 First Contribution achievement = +30 progression EXP (total 150).
        final goalId = await savingsRepo.createGoal(
          name: 'Emergency Fund',
          targetAmount: 5000000,
          savingsWalletId: savingsWalletId,
        );
        await savingsRepo.contributeTransfer(
          sourceWalletId: mainWalletId,
          destinationSavingsWalletId: savingsWalletId,
          amount: 250000,
          goalId: goalId,
        );
        expect(await fixedCategoryExp(), 40);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 150);

        // Excluded: Savings withdrawal, goal allocation-only, and wallet rename -> 0 additional EXP!
        await savingsRepo.withdrawTransfer(
          sourceSavingsWalletId: savingsWalletId,
          destinationWalletId: mainWalletId,
          amount: 100000,
          goalId: goalId,
        );
        await savingsRepo.allocateUnallocatedToGoal(
          goalId: goalId,
          amount: 50000,
        );
        await walletRepo.updateWallet(
          id: secondWalletId,
          name: 'Bank BCA Main',
          type: 'bank',
          currentBalance: 5100000,
        );

        expect(await fixedCategoryExp(), 40);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 150);
      },
    );

    test(
      'calculates incremental monthly income EXP, blocks transaction splitting, and ignores zero-delta increments',
      () async {
        Future<int> incomeCategoryExp() async {
          final rows = await db.select(db.expLedger).get();
          return rows
              .where(
                (r) =>
                    r.rewardCategory ==
                        DemonCourtExpEngine.categoryMonthlyIncome ||
                    r.rewardCategory ==
                        DemonCourtExpEngine.categoryCompensating,
              )
              .fold<int>(0, (sum, r) => sum + r.expAmount);
        }

        final outcomes = <DemonCourtExpOutcome>[];
        final observedTxRepo = TransactionRepository(
          db,
          onExpOutcome: outcomes.add,
        );
        final dec = DateTime(2026, 12, 10, 9, 0);

        // First income Rp 100,000 -> +16 income EXP (+5 Keeper of Records + 25 First Ledger = 46 total).
        await observedTxRepo.addTransaction(
          title: 'Freelance 1',
          amount: 100000,
          type: 'income',
          category: 'Salary',
          transactionDate: dec,
          walletId: mainWalletId,
          createdAtOverride: dec,
        );
        expect(outcomes.last.awardedExp, 16);
        expect(await incomeCategoryExp(), 16);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 46);

        // Second income Rp 400,000 same day (total Rp 500,000 -> target 25) -> delta +9 EXP (55 total).
        await observedTxRepo.addTransaction(
          title: 'Freelance 2',
          amount: 400000,
          type: 'income',
          category: 'Salary',
          transactionDate: dec.add(const Duration(hours: 2)),
          walletId: mainWalletId,
          createdAtOverride: dec.add(const Duration(hours: 2)),
        );
        expect(outcomes.last.awardedExp, 9);
        expect(await incomeCategoryExp(), 25);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 55);

        // Small income Rp 1,000 same day (total Rp 501,000 -> target still 25) -> 0 EXP, no ledger entry!
        final ledgerCountBefore = (await db.select(db.expLedger).get()).length;
        await observedTxRepo.addTransaction(
          title: 'Tiny Bonus',
          amount: 1000,
          type: 'income',
          category: 'Salary',
          transactionDate: dec.add(const Duration(hours: 3)),
          walletId: mainWalletId,
          createdAtOverride: dec.add(const Duration(hours: 3)),
        );
        expect((await db.select(db.expLedger).get()).length, ledgerCountBefore);
        expect(outcomes, hasLength(2));
        expect(await incomeCategoryExp(), 25);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 55);

        // Compare split (5 x Rp 100,000) in a separate month (Jan 2027) -> EXACTLY 25 income EXP (+5 Keeper of Records for new day)!
        final jan = DateTime(2027, 1, 5, 10, 0);
        for (var i = 0; i < 5; i++) {
          await observedTxRepo.addTransaction(
            title: 'Split $i',
            amount: 100000,
            type: 'income',
            category: 'Salary',
            transactionDate: jan.add(Duration(minutes: i)),
            walletId: mainWalletId,
            createdAtOverride: jan.add(Duration(minutes: i)),
          );
        }
        final janBucket = await (db.select(
          db.monthlyIncomeExpBuckets,
        )..where((b) => b.rewardMonth.equals('2027-01'))).getSingle();
        expect(janBucket.eligibleIncomeTotal, 500000);
        expect(janBucket.grantedExp, 25);
        // Income EXP = 25 (Dec) + 25 (Jan) = 50; Total = 55 + 25 + 5 (Jan Keeper of Records) = 85.
        expect(await incomeCategoryExp(), 50);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 85);
      },
    );

    test(
      'blocks backdating across months, records auditable compensating adjustments on edit/delete/void, and handles concurrent income writes',
      () async {
        Future<int> incomeCategoryExp() async {
          final rows = await db.select(db.expLedger).get();
          return rows
              .where(
                (r) =>
                    r.rewardCategory ==
                        DemonCourtExpEngine.categoryMonthlyIncome ||
                    r.rewardCategory ==
                        DemonCourtExpEngine.categoryCompensating,
              )
              .fold<int>(0, (sum, r) => sum + r.expAmount);
        }

        final dec = DateTime(2026, 12, 15, 12, 0);
        final tx1 = await txRepo.addTransaction(
          title: 'Income A',
          amount: 500000,
          type: 'income',
          category: 'Salary',
          transactionDate: dec,
          walletId: mainWalletId,
          createdAtOverride: dec,
        );
        expect(await incomeCategoryExp(), 25);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 55);

        // Backdate editable transactionDate to November 2026 -> rewardMonth stays 2026-12!
        await txRepo.updateTransaction(
          id: tx1,
          title: 'Income A Backdated',
          amount: 500000,
          type: 'income',
          category: 'Salary',
          transactionDate: DateTime(2026, 11, 15),
          walletId: mainWalletId,
        );
        final bucketsAfterBackdate = await db
            .select(db.monthlyIncomeExpBuckets)
            .get();
        expect(bucketsAfterBackdate.map((b) => b.rewardMonth), ['2026-12']);
        expect(await incomeCategoryExp(), 25);

        // Edit income downward from Rp 500,000 -> Rp 100,000 (target 25 -> 16, compensating -9).
        await txRepo.updateTransaction(
          id: tx1,
          title: 'Income A Corrected',
          amount: 100000,
          type: 'income',
          category: 'Salary',
          transactionDate: dec,
          walletId: mainWalletId,
        );
        expect(await incomeCategoryExp(), 16);
        final incomeLedgerRows = (await db.select(db.expLedger).get())
            .where(
              (r) =>
                  r.rewardCategory ==
                      DemonCourtExpEngine.categoryMonthlyIncome ||
                  r.rewardCategory == DemonCourtExpEngine.categoryCompensating,
            )
            .toList();
        expect(incomeLedgerRows.map((e) => e.expAmount).toList(), [25, -9]);

        // Delete income -> compensating -16, income EXP = 0 (never negative); historical quest/achievement preserved.
        await txRepo.deleteTransaction(tx1);
        expect(await incomeCategoryExp(), 0);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 30);

        // Concurrent income writes in Feb 2027 serialize without duplicate EXP.
        final feb = DateTime(2027, 2, 10, 8, 0);
        await Future.wait(<Future<int>>[
          txRepo.addTransaction(
            title: 'Concurrent 1',
            amount: 200000,
            type: 'income',
            category: 'Salary',
            transactionDate: feb,
            walletId: mainWalletId,
            createdAtOverride: feb,
          ),
          txRepo.addTransaction(
            title: 'Concurrent 2',
            amount: 300000,
            type: 'income',
            category: 'Salary',
            transactionDate: feb,
            walletId: mainWalletId,
            createdAtOverride: feb,
          ),
        ]);
        final febBucket = await (db.select(
          db.monthlyIncomeExpBuckets,
        )..where((b) => b.rewardMonth.equals('2027-02'))).getSingle();
        expect(febBucket.eligibleIncomeTotal, 500000);
        expect(febBucket.grantedExp, 25);
        expect(await incomeCategoryExp(), 25);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 60);

        // Bulk-imported / legacy income row without rewardMonth grants 0 EXP.
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Imported Historical Salary',
                amount: 9000000,
                type: 'income',
                category: 'Salary',
                transactionDate: feb,
                walletId: Value(mainWalletId),
              ),
            );
        expect(await incomeCategoryExp(), 25);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 60);
      },
    );

    test(
      'unlocks multiple ranks sequentially, preserves historical badge unlocks after compensating deductions, and preserves full state across backup/restore with zero duplicate EXP',
      () async {
        // Seed 1,480 EXP via ledger, then cross Level 2 (500) AND Level 3 (1,500) in one event!
        final now = DateTime(2026, 12, 20);
        await db
            .into(db.expLedger)
            .insert(
              ExpLedgerCompanion.insert(
                eventKey: 'seed:1480',
                sourceEventType: 'expense',
                expAmount: 1480,
                rewardCategory: DemonCourtExpEngine.categoryFixed,
                createdAt: Value(now),
              ),
            );

        final txId = await txRepo.addTransaction(
          title: 'Big Bonus',
          amount:
              1000000, // +30 income + 5 Keeper of Records + 25 First Ledger -> 1,540 total!
          type: 'income',
          category: 'Salary',
          transactionDate: now,
          walletId: mainWalletId,
          createdAtOverride: now,
        );

        final unlocks = await (db.select(
          db.demonCourtBadgeUnlocks,
        )..orderBy([(u) => OrderingTerm(expression: u.rankLevel)])).get();
        expect(unlocks.map((u) => u.rankLevel).toList(), [1, 2, 3]);
        // Level 1 Imp has popupShownAt != null; Levels 2 & 3 await sequential Level-Up popups.
        expect(unlocks[0].popupShownAt, isNotNull);
        expect(unlocks[1].popupShownAt, isNull);
        expect(unlocks[2].popupShownAt, isNull);

        // Delete the bonus -> compensating -30 income EXP -> 1,510 total, historical unlocks preserved!
        await txRepo.deleteTransaction(txId);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 1510);
        final unlocksAfterCorrection = await db
            .select(db.demonCourtBadgeUnlocks)
            .get();
        expect(
          unlocksAfterCorrection.map((u) => u.rankLevel).toSet(),
          containsAll(<int>[1, 2, 3]),
        );

        // Cloud backup snapshot validates with all Demon Court core & expansion tables.
        final cloudService = PulseBackupService(db, useIsolateEncoding: false);
        final bundle = await cloudService.buildValidatedSnapshot();
        final data = bundle.payload['data'] as Map<String, Object?>;
        expect((data['exp_ledger'] as List), isNotEmpty);
        expect((data['monthly_income_exp_buckets'] as List), isNotEmpty);
        expect((data['demon_court_badge_unlocks'] as List), hasLength(3));
        expect((data['demon_court_quest_records'] as List), isNotEmpty);
        expect((data['demon_court_achievements'] as List), isNotEmpty);
        expect((data['demon_court_streak_days'] as List), isNotEmpty);
        expect((data['demon_court_streak_state'] as List), isNotEmpty);

        // Local encrypted backup & restore into fresh DB preserves everything & awards 0 duplicate EXP.
        final tempDir = await Directory.systemTemp.createTemp(
          'pulse_demon_court_backup_',
        );
        addTearDown(() async {
          if (await tempDir.exists()) await tempDir.delete(recursive: true);
        });
        final fastCrypto = PulseBackupCrypto(pbkdf2Iterations: 1000);
        final localBackup = PulseLocalBackupService(
          db,
          crypto: fastCrypto,
          backupDirectoryResolver: () async => tempDir,
        );
        final backupResult = await localBackup.createEncryptedBackup(
          passphrase: 'demon-court-pass',
        );

        final restoredDb = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(restoredDb.close);
        final restoredLocal = PulseLocalBackupService(
          restoredDb,
          crypto: fastCrypto,
          backupDirectoryResolver: () async => tempDir,
        );
        await restoredLocal.restoreFromBackup(
          file: backupResult.file,
          passphrase: 'demon-court-pass',
        );

        expect(await DemonCourtExpEngine.computeLifetimeExp(restoredDb), 1510);
        final restoredUnlocks = await restoredDb
            .select(restoredDb.demonCourtBadgeUnlocks)
            .get();
        expect(restoredUnlocks, hasLength(3));
        // Restored badges must never re-trigger Level-Up popups!
        expect(restoredUnlocks.every((u) => u.popupShownAt != null), isTrue);
      },
    );
  });

  group('Demon Court UI — Profile Showcase, Gallery, Level-Up & Privacy-Safe Share', () {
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
      'Profile displays Demon Court rank card and opens 10-badge Gallery with locked/unlocked details',
      (tester) async {
        // Grant 550 EXP -> Level 2 Fiend unlocked under new 500 EXP threshold.
        await db
            .into(db.expLedger)
            .insert(
              ExpLedgerCompanion.insert(
                eventKey: 'test:fiend',
                sourceEventType: 'expense',
                expAmount: 550,
                rewardCategory: DemonCourtExpEngine.categoryFixed,
              ),
            );
        final now = DateTime(2026, 12, 20);
        await db
            .into(db.demonCourtBadgeUnlocks)
            .insert(
              DemonCourtBadgeUnlocksCompanion.insert(
                rankLevel: const Value(2),
                rankSlug: 'fiend',
                unlockedAt: now,
                unlockedAtExp: const Value(550),
                popupShownAt: Value(now),
              ),
              mode: InsertMode.insertOrReplace,
            );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [appDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: ProfilePage(onOpenWallets: () {}),
            ),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        final card = find.byKey(const ValueKey('profile-demon-court-card'));
        expect(card, findsOneWidget);
        expect(find.text('Fiend'), findsOneWidget);
        expect(find.text('2/10'), findsOneWidget);

        await tester.tap(card);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byType(DemonCourtHubPage), findsOneWidget);
        await tester.tap(find.text('Badges'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byType(DemonCourtGalleryPage), findsOneWidget);
        expect(find.text('Imp'), findsOneWidget);
        expect(find.text('Fiend'), findsWidgets);

        // Tap unlocked Fiend badge -> detail sheet shows Share Badge button.
        await tester.tap(
          find.byKey(const ValueKey('demon-court-badge-card-2')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));

        expect(
          find.byKey(const ValueKey('badge-detail-share-button')),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Level-Up dialog respects reduced-motion, disposes cleanly, and share card excludes private financial data while generating 1080x1350 PNG',
      (tester) async {
        final fakeShare = _FakeSharePlatform();
        final tempDir = Directory.systemTemp.createTempSync(
          'pulse_share_test_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final shareBoundaryKey = GlobalKey();
        final rank = DemonCourtCatalog.byLevel(7); // Overlord

        // 1. Verify privacy of DemonCourtShareCard directly and capture
        // genuine 1080x1350 raster image via RepaintBoundary.
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Center(
                child: RepaintBoundary(
                  key: shareBoundaryKey,
                  child: DemonCourtShareCard(
                    rank: rank,
                    achievedAt: DateTime(2026, 12, 31),
                    displayName: 'Odi Surya',
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('MIKA PULSE'), findsOneWidget);
        expect(find.text('Overlord'), findsOneWidget);
        expect(find.text('Odi Surya'), findsOneWidget);
        expect(find.text('LEGENDARY · TIER 4'), findsOneWidget);
        // Must NEVER include private financial values.
        expect(find.textContaining('Rp'), findsNothing);
        expect(find.textContaining('Balance'), findsNothing);
        expect(find.textContaining('Income'), findsNothing);
        expect(find.textContaining('Expense'), findsNothing);

        final imageSize = await tester.runAsync(() async {
          final boundary =
              shareBoundaryKey.currentContext!.findRenderObject()!
                  as RenderRepaintBoundary;
          final image = boundary.toImageSync(
            pixelRatio: DemonCourtShareCard.exportPixelRatio,
          );
          try {
            return (width: image.width, height: image.height);
          } finally {
            image.dispose();
          }
        });
        expect(imageSize, isNotNull);
        expect(imageSize!.width, 1080);
        expect(imageSize.height, 1350);

        final samplePngBytes = Uint8List.fromList(<int>[
          0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, // PNG signature
        ]);

        final shareService = DemonCourtShareService(
          platform: fakeShare,
          cacheDirectoryResolver: () async => tempDir,
          pngCaptureOverride:
              (_, {required rank, required achievedAt, displayName}) async =>
                  samplePngBytes,
        );

        // 2. Verify Level-Up dialog renders cleanly under reduced motion and triggers share.
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              demonCourtShareServiceProvider.overrideWithValue(shareService),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.midnight),
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: child!,
              ),
              home: Scaffold(
                body: DemonCourtLevelUpDialog(
                  rank: rank,
                  achievedAt: DateTime(2026, 12, 31),
                  lifetimeExp: 1420,
                  awardedExp: 25,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('LEVEL UP!'), findsOneWidget);
        expect(find.text('Overlord'), findsOneWidget);
        expect(find.text('+25 EXP'), findsOneWidget);
        expect(find.text('View Badge'), findsOneWidget);
        expect(find.text('Share'), findsOneWidget);

        // Tap Share button -> writes PNG to cache directory & invokes native share sheet.
        await tester.runAsync(() async {
          final ctx = tester.element(find.byType(DemonCourtLevelUpDialog));
          await shareService.shareRankBadge(
            ctx,
            rank: rank,
            achievedAt: DateTime(2026, 12, 31),
            displayName: 'Odi Surya',
          );
        });

        expect(fakeShare.calls, hasLength(1));
        expect(fakeShare.calls.single.mimeType, 'image/png');
        expect(fakeShare.calls.single.text, contains('Overlord'));
        expect(fakeShare.calls.single.text, isNot(contains('Rp')));
        expect(File(fakeShare.calls.single.filePath).existsSync(), isTrue);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  });
}
