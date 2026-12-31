import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:myfinance/app/pulse_shell.dart';
import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/core/finance/wallet_ledger_helper.dart';
import 'package:myfinance/features/backup/application/pulse_backup_service.dart';
import 'package:myfinance/features/backup/application/pulse_local_backup_service.dart';
import 'package:myfinance/features/backup/domain/pulse_backup_crypto.dart';
import 'package:myfinance/features/demon_court/application/demon_court_historical_backfill_service.dart';
import 'package:myfinance/features/demon_court/data/demon_court_exp_engine.dart';
import 'package:myfinance/features/demon_court/presentation/pages/demon_court_gallery_page.dart';
import 'package:myfinance/features/demon_court/presentation/widgets/demon_court_backfill_summary_dialog.dart';
import 'package:myfinance/features/demon_court/presentation/widgets/demon_court_level_up_dialog.dart';
import 'package:myfinance/features/loans/application/loan_reminder_scheduler.dart';
import 'package:myfinance/features/loans/data/loan_provider.dart';
import 'package:myfinance/features/loans/domain/loan_models.dart';
import 'package:myfinance/features/transactions/data/transaction_repository.dart';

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

  group('DemonCourtHistoricalBackfillService — Rules, Chronology & Safety', () {
    late AppDatabase db;
    late int mainWalletId;
    late int bankWalletId;
    late int savingsWalletId;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());

      mainWalletId = (await db.select(db.wallets).get()).single.id;
      await (db.update(
        db.wallets,
      )..where((w) => w.id.equals(mainWalletId))).write(
        const WalletsCompanion(
          name: Value('Cash'),
          initialBalance: Value(2000000),
        ),
      );
      bankWalletId = await db
          .into(db.wallets)
          .insert(
            WalletsCompanion.insert(
              name: 'Bank BCA',
              type: 'bank',
              initialBalance: const Value(5000000),
            ),
          );
      savingsWalletId = await db
          .into(db.wallets)
          .insert(
            WalletsCompanion.insert(
              name: 'Vault Savings',
              type: 'bank',
              initialBalance: const Value(1000000),
              isSavingsWallet: const Value(true),
            ),
          );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'backfills historical fixed EXP and progressive monthly income, excludes transfers/voids/allocations, and leaves all financial balances untouched',
      () async {
        final referenceNow = DateTime(2026, 12, 31, 14, 0);

        // --- Historical records inserted directly into DB (pre-Demon Court) ---
        // 1. January 2026 income: Rp2M + Rp1M + Rp2M = Rp5M -> 44 EXP (Section 2 example).
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Jan Salary',
                amount: 2000000,
                type: 'income',
                category: 'Salary',
                transactionDate: DateTime(2026, 1, 5, 9, 0),
                walletId: Value(bankWalletId),
                createdAt: Value(DateTime(2026, 1, 5, 9, 5)),
              ),
            );
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Jan Freelance',
                amount: 1000000,
                type: 'income',
                category: 'Salary',
                transactionDate: DateTime(2026, 1, 12, 11, 0),
                walletId: Value(bankWalletId),
                createdAt: Value(DateTime(2026, 1, 12, 11, 2)),
              ),
            );
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Jan Bonus',
                amount: 2000000,
                type: 'income',
                category: 'Salary',
                transactionDate: DateTime(2026, 1, 25, 16, 0),
                walletId: Value(bankWalletId),
                createdAt: Value(DateTime(2026, 1, 25, 16, 1)),
              ),
            );

        // 2. February 2026 split income: 100k + 100k + 300k = 500k -> 16 + 4 + 5 = 25 EXP (Section 3 example).
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Feb Part 1',
                amount: 100000,
                type: 'income',
                category: 'Salary',
                transactionDate: DateTime(2026, 2, 2, 10, 0),
                walletId: Value(mainWalletId),
                createdAt: Value(DateTime(2026, 2, 2, 10, 0)),
              ),
            );
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Feb Part 2',
                amount: 100000,
                type: 'income',
                category: 'Salary',
                transactionDate: DateTime(2026, 2, 10, 10, 0),
                walletId: Value(mainWalletId),
                createdAt: Value(DateTime(2026, 2, 10, 10, 0)),
              ),
            );
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Feb Part 3',
                amount: 300000,
                type: 'income',
                category: 'Salary',
                transactionDate: DateTime(2026, 2, 20, 10, 0),
                walletId: Value(mainWalletId),
                createdAt: Value(DateTime(2026, 2, 20, 10, 0)),
              ),
            );

        // 3. March 2026 income with unreliable migrated createdAt (Dec 2026 -> >30d after txDate)
        // must fall back to March 2026 without mutating createdAt or transactionDate!
        final migratedCreatedAt = DateTime(2026, 12, 1, 8, 0);
        final marchTxDate = DateTime(2026, 3, 15, 9, 0);
        final marchIncomeId = await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Legacy March Income',
                amount: 1000000, // 30 EXP in 2026-03
                type: 'income',
                category: 'Salary',
                transactionDate: marchTxDate,
                walletId: Value(bankWalletId),
                createdAt: Value(migratedCreatedAt),
              ),
            );

        // 4. Historical expenses (3 x +10 = 30 EXP).
        for (var i = 1; i <= 3; i++) {
          await db
              .into(db.transactions)
              .insert(
                TransactionsCompanion.insert(
                  title: 'Historical Expense $i',
                  amount: 45000 * i,
                  type: 'expense',
                  category: 'Food & Drink',
                  transactionDate: DateTime(2026, 2, i, 12, 0),
                  walletId: Value(mainWalletId),
                  createdAt: Value(DateTime(2026, 2, i, 12, 0)),
                ),
              );
        }

        // 5. Historical valid loan (+10) + partial repayment (+10) + full repayment (+10) = 30 EXP.
        final validLoanId = await db
            .into(db.loans)
            .insert(
              LoansCompanion.insert(
                borrowerName: 'Faisal',
                amount: 500000,
                sourceWalletId: bankWalletId,
                loanDate: DateTime(2026, 4, 1, 10, 0),
                createdAt: Value(DateTime(2026, 4, 1, 10, 0)),
              ),
            );
        await db
            .into(db.loanRepayments)
            .insert(
              LoanRepaymentsCompanion.insert(
                loanId: validLoanId,
                destinationWalletId: mainWalletId,
                amount: 200000,
                repaymentDate: DateTime(2026, 4, 10, 14, 0),
                createdAt: Value(DateTime(2026, 4, 10, 14, 0)),
              ),
            );
        await db
            .into(db.loanRepayments)
            .insert(
              LoanRepaymentsCompanion.insert(
                loanId: validLoanId,
                destinationWalletId: bankWalletId,
                amount: 300000,
                repaymentDate: DateTime(2026, 4, 20, 15, 0),
                createdAt: Value(DateTime(2026, 4, 20, 15, 0)),
              ),
            );

        // 6. Excluded records: voided loan, voided repayment, internal transfers, savings allocation.
        final voidedLoanId = await db
            .into(db.loans)
            .insert(
              LoansCompanion.insert(
                borrowerName: 'Cancelled',
                amount: 200000,
                sourceWalletId: bankWalletId,
                loanDate: DateTime(2026, 4, 2),
                isVoided: const Value(true),
                createdAt: Value(DateTime(2026, 4, 2)),
              ),
            );
        await db
            .into(db.loanRepayments)
            .insert(
              LoanRepaymentsCompanion.insert(
                loanId: voidedLoanId,
                destinationWalletId: bankWalletId,
                amount: 100000,
                repaymentDate: DateTime(2026, 4, 3),
                isVoided: const Value(true),
                createdAt: Value(DateTime(2026, 4, 3)),
              ),
            );
        await db
            .into(db.transfers)
            .insert(
              TransfersCompanion.insert(
                sourceWalletId: mainWalletId,
                destinationWalletId: bankWalletId,
                amount: 150000,
                transferDate: DateTime(2026, 4, 4),
              ),
            );
        await db
            .into(db.transfers)
            .insert(
              TransfersCompanion.insert(
                sourceWalletId: bankWalletId,
                destinationWalletId: savingsWalletId,
                amount: 300000,
                transferDate: DateTime(2026, 4, 5),
                kind: const Value('savings_contribution'),
              ),
            );
        final goalId = await db
            .into(db.savingsGoals)
            .insert(
              SavingsGoalsCompanion.insert(
                name: 'Emergency',
                targetAmount: 3000000,
                fundingWalletId: savingsWalletId,
              ),
            );
        await db
            .into(db.savingsMovements)
            .insert(
              SavingsMovementsCompanion.insert(
                goalId: goalId,
                walletId: savingsWalletId,
                type: 'allocation',
                amount: 300000,
                movementDate: DateTime(2026, 4, 5),
              ),
            );

        // Snapshot wallet balances BEFORE backfill.
        final mainBefore = await WalletLedgerHelper.computeWalletBalance(
          db,
          mainWalletId,
        );
        final bankBefore = await WalletLedgerHelper.computeWalletBalance(
          db,
          bankWalletId,
        );
        final savingsBefore = await WalletLedgerHelper.computeWalletBalance(
          db,
          savingsWalletId,
        );

        // Execute historical backfill!
        final report = await DemonCourtHistoricalBackfillService.runIfNeeded(
          db,
          now: referenceNow,
        );

        expect(report.alreadyCompleted, isFalse);
        expect(report.eligibleExpenses, 3);
        expect(report.eligibleIncomes, 7);
        expect(report.eligibleLoans, 1);
        expect(report.eligibleRepayments, 2);
        expect(report.excludedTransfers, 2);
        expect(report.excludedVoidedLoans, 1);
        expect(report.excludedVoidedRepayments, 1);
        expect(report.excludedSavingsAllocations, 1);
        expect(report.usedFallbackTimestampCount, 1);

        // Fixed EXP = (3 expenses + 1 loan + 2 repayments) * 10 = 60 EXP.
        expect(report.fixedExpEarned, 60);
        // Monthly income EXP = Jan (44) + Feb (25) + Mar (30) = 99 EXP.
        expect(report.incomeExpEarned, 99);
        // Total Lifetime EXP = 60 + 99 = 159 EXP -> still Rank 1 Imp under new 500 EXP Fiend threshold!
        expect(report.historicalExpEarned, 159);
        expect(report.finalLifetimeExp, 159);
        expect(report.previousRank.level, 1);
        expect(report.newRank.level, 1);
        expect(report.newlyUnlockedRanks, isEmpty);

        // Verify original timestamps on March income were NOT altered!
        final marchRow = await (db.select(
          db.transactions,
        )..where((t) => t.id.equals(marchIncomeId))).getSingle();
        expect(marchRow.createdAt, migratedCreatedAt);
        expect(marchRow.transactionDate, marchTxDate);
        expect(marchRow.rewardMonth, '2026-03');

        // Verify wallet balances are 100% UNCHANGED!
        expect(
          await WalletLedgerHelper.computeWalletBalance(db, mainWalletId),
          mainBefore,
        );
        expect(
          await WalletLedgerHelper.computeWalletBalance(db, bankWalletId),
          bankBefore,
        );
        expect(
          await WalletLedgerHelper.computeWalletBalance(db, savingsWalletId),
          savingsBefore,
        );

        // Re-running backfill is an instant idempotent no-op!
        final secondRun = await DemonCourtHistoricalBackfillService.runIfNeeded(
          db,
          now: referenceNow,
        );
        expect(secondRun.alreadyCompleted, isTrue);
        expect(secondRun.historicalExpEarned, 0);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 159);
      },
    );

    test(
      'reconciles partial live EXP ledger & buckets without double-counting, survives failure + retry, and integrates seamlessly with future live EXP and backup/restore',
      () async {
        final txRepo = TransactionRepository(db);
        final dec = DateTime(2026, 12, 10, 10, 0);

        // 1. Pre-existing historical income (Rp400k, rewardMonth == null) AND
        // historical expense (no EXP ledger row yet).
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Old Dec Income',
                amount: 400000,
                type: 'income',
                category: 'Salary',
                transactionDate: DateTime(2026, 12, 1, 9, 0),
                walletId: Value(bankWalletId),
                createdAt: Value(DateTime(2026, 12, 1, 9, 0)),
              ),
            );
        await db
            .into(db.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Old Dec Expense',
                amount: 25000,
                type: 'expense',
                category: 'Food & Drink',
                transactionDate: DateTime(2026, 12, 2, 12, 0),
                walletId: Value(mainWalletId),
                createdAt: Value(DateTime(2026, 12, 2, 12, 0)),
              ),
            );

        // 2. Live transactions created AFTER Demon Court launched (already have EXP!).
        // Live income Rp100k -> already granted 16 EXP in 2026-12 bucket.
        await txRepo.addTransaction(
          title: 'Live Dec Income',
          amount: 100000,
          type: 'income',
          category: 'Salary',
          transactionDate: dec,
          walletId: bankWalletId,
          createdAtOverride: dec,
        );
        // Live expense -> already granted +10 EXP.
        // Unified ledger total = 16 (income) + 10 (expense) + 5 (Keeper of Records) + 25 (First Ledger) = 56.
        await txRepo.addTransaction(
          title: 'Live Dec Expense',
          amount: 30000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: dec,
          walletId: mainWalletId,
          createdAtOverride: dec,
        );
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 56);

        // 3. Simulate crash right before commit -> rollback cleanly, NOT marked completed!
        await expectLater(
          () => DemonCourtHistoricalBackfillService.runIfNeeded(
            db,
            now: DateTime(2026, 12, 20),
            onBeforeCommitForTesting: () => throw StateError('Simulated crash'),
          ),
          throwsStateError,
        );
        expect(await db.select(db.demonCourtBackfillRuns).get(), isEmpty);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 56);

        // 4. Retry (plus concurrent invocation) succeeds cleanly!
        // Total Dec income = 400k + 100k = 500k -> target 25 (already had 16 -> delta +9!).
        // Missing old expense -> +10 (live expense NOT double-counted!).
        // Expected added EXP = 9 + 10 = 19, final Lifetime EXP = 56 + 19 = 75!
        final results = await Future.wait([
          DemonCourtHistoricalBackfillService.runIfNeeded(
            db,
            now: DateTime(2026, 12, 20),
          ),
          DemonCourtHistoricalBackfillService.runIfNeeded(
            db,
            now: DateTime(2026, 12, 20),
          ),
        ]);
        expect(results.first.historicalExpEarned, 19);
        expect(results.first.fixedExpEarned, 10);
        expect(results.first.incomeExpEarned, 9);
        expect(results.first.alreadyRewardedFixed, 1);
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 75);

        // 5. Future live income Rp500k on new day (2026-12-25) -> total 1M -> target 30 (+5 income) + 5 Keeper of Records = +10 -> 85 EXP!
        await txRepo.addTransaction(
          title: 'Future Live Dec Income',
          amount: 500000,
          type: 'income',
          category: 'Salary',
          transactionDate: DateTime(2026, 12, 25),
          walletId: bankWalletId,
          createdAtOverride: DateTime(2026, 12, 25),
        );
        expect(await DemonCourtExpEngine.computeLifetimeExp(db), 85);

        // 6. Backup & Restore preserves backfill run & awards 0 duplicate EXP!
        final cloudService = PulseBackupService(db, useIsolateEncoding: false);
        final snapshot = await cloudService.buildValidatedSnapshot();
        final snapshotData = snapshot.payload['data'] as Map<String, Object?>;
        expect(
          (snapshotData['demon_court_backfill_runs'] as List),
          hasLength(1),
        );

        final tempDir = Directory.systemTemp.createTempSync(
          'pulse_backfill_backup_',
        );
        addTearDown(() {
          if (tempDir.existsSync()) tempDir.deleteSync(recursive: true);
        });
        final crypto = PulseBackupCrypto(pbkdf2Iterations: 1000);
        final localBackup = PulseLocalBackupService(
          db,
          crypto: crypto,
          backupDirectoryResolver: () async => tempDir,
        );
        final backupFile = await localBackup.createEncryptedBackup(
          passphrase: 'backfill-secret',
        );

        final restoredDb = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(restoredDb.close);
        final restoredLocal = PulseLocalBackupService(
          restoredDb,
          crypto: crypto,
          backupDirectoryResolver: () async => tempDir,
        );
        await restoredLocal.restoreFromBackup(
          file: backupFile.file,
          passphrase: 'backfill-secret',
        );

        final afterRestoreRun =
            await DemonCourtHistoricalBackfillService.runIfNeeded(restoredDb);
        expect(afterRestoreRun.alreadyCompleted, isTrue);
        expect(afterRestoreRun.historicalExpEarned, 0);
        expect(await DemonCourtExpEngine.computeLifetimeExp(restoredDb), 85);
      },
    );

    test(
      'suppresses catch-up popup when backfill adds zero EXP (empty or already complete history)',
      () async {
        final report = await DemonCourtHistoricalBackfillService.runIfNeeded(
          db,
        );
        expect(report.historicalExpEarned, 0);
        final runRow =
            (await db.select(db.demonCourtBackfillRuns).get()).single;
        expect(runRow.acknowledgedAt != null, isTrue);
      },
    );
  });

  group('Consolidated Historical Catch-Up Dialog Presentation', () {
    late AppDatabase db;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      'shows one consolidated catch-up dialog for multi-rank historical unlock, opens Badge Collection, and never shows again on remount',
      (tester) async {
        final walletId = (await db.select(db.wallets).get()).single.id;
        // Seed 151 historical expenses across 6 months -> 1,510 EXP -> crosses
        // Fiend (500) AND Hellion (1,500) under long-term thresholds!
        await db.batch((batch) {
          batch.insertAll(db.transactions, [
            for (var i = 1; i <= 151; i++)
              TransactionsCompanion.insert(
                title: 'Hist Expense $i',
                amount: 10000,
                type: 'expense',
                category: 'Food & Drink',
                transactionDate: DateTime(
                  2026,
                  1 + ((i - 1) ~/ 26),
                  1 + ((i - 1) % 26),
                  10,
                  0,
                ),
                walletId: Value(walletId),
                createdAt: Value(
                  DateTime(
                    2026,
                    1 + ((i - 1) ~/ 26),
                    1 + ((i - 1) % 26),
                    10,
                    0,
                  ),
                ),
              ),
          ]);
        });

        final report = await DemonCourtHistoricalBackfillService.runIfNeeded(
          db,
          now: DateTime(2026, 12, 31),
        );
        expect(report.historicalExpEarned, 1510);
        expect(report.newlyUnlockedRanks.map((r) => r.level), [2, 3]);
        // Fiend (500 EXP) unlocked at expense #50; Hellion (1,500 EXP) at expense #150.
        expect(report.newlyUnlockedDates[2], DateTime(2026, 2, 24, 10, 0));
        expect(report.newlyUnlockedDates[3], DateTime(2026, 6, 20, 10, 0));

        // Mount PulseShell -> exactly ONE consolidated catch-up dialog appears
        // (and ZERO individual Level-Up spam popups!).
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              loanReminderSchedulerProvider.overrideWithValue(
                _NoOpLoanReminderScheduler(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: const PulseShell(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DemonCourtBackfillSummaryDialog), findsOneWidget);
        expect(find.byType(DemonCourtLevelUpDialog), findsNothing);
        expect(
          find.text('Your History Has Earned You Rewards!'),
          findsOneWidget,
        );
        expect(find.text('+1510 Historical EXP'), findsOneWidget);
        expect(find.text('Imp → Hellion'), findsOneWidget);
        expect(find.text('Unlocked Badges (2)'), findsOneWidget);

        // Tap View Badges -> navigates to DemonCourtGalleryPage.
        final viewBadgesBtn = find.byKey(
          const ValueKey('backfill-view-badges-button'),
        );
        await tester.ensureVisible(viewBadgesBtn);
        await tester.pumpAndSettle();
        await tester.tap(viewBadgesBtn);
        await tester.pumpAndSettle();
        expect(find.byType(DemonCourtGalleryPage), findsOneWidget);

        // Remount PulseShell (simulating app restart) -> catch-up dialog MUST NOT appear again!
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              loanReminderSchedulerProvider.overrideWithValue(
                _NoOpLoanReminderScheduler(),
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: const PulseShell(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(DemonCourtBackfillSummaryDialog), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  });
}
