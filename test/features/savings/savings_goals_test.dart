import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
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
import 'package:myfinance/features/backup/application/pulse_backup_service.dart';
import 'package:myfinance/features/backup/application/pulse_local_backup_service.dart';
import 'package:myfinance/features/backup/domain/pulse_backup_crypto.dart';
import 'package:myfinance/features/dashboard/data/dashboard_summary_provider.dart';
import 'package:myfinance/features/loans/application/loan_reminder_scheduler.dart';
import 'package:myfinance/features/loans/data/loan_provider.dart';
import 'package:myfinance/features/loans/data/loan_repository.dart';
import 'package:myfinance/features/loans/domain/loan_models.dart';
import 'package:myfinance/features/savings/data/savings_provider.dart';
import 'package:myfinance/features/savings/data/savings_repository.dart';
import 'package:myfinance/features/savings/domain/savings_models.dart';
import 'package:myfinance/features/savings/presentation/pages/savings_goal_detail_page.dart';
import 'package:myfinance/features/savings/presentation/pages/savings_page.dart';
import 'package:myfinance/features/transactions/data/transaction_repository.dart';
import 'package:myfinance/features/transactions/presentation/widgets/add_transaction_sheet.dart';
import 'package:myfinance/features/wallets/data/transfer_repository.dart';
import 'package:myfinance/features/wallets/data/wallet_provider.dart';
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

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('SavingsCalculator — Pure Domain & Percentage Rules', () {
    test(
      'calculates suggested amount cleanly for preset and custom percentages',
      () {
        expect(
          SavingsCalculator.calculateSuggestedAmount(
            incomeAmount: 5000000,
            percentage: 10,
          ),
          500000,
        );
        expect(
          SavingsCalculator.calculateSuggestedAmount(
            incomeAmount: 5000000,
            percentage: 5,
          ),
          250000,
        );
        expect(
          SavingsCalculator.calculateSuggestedAmount(
            incomeAmount: 5000000,
            percentage: 15,
          ),
          750000,
        );
        expect(
          SavingsCalculator.calculateSuggestedAmount(
            incomeAmount: 5000000,
            percentage: 20,
          ),
          1000000,
        );
        expect(
          SavingsCalculator.calculateSuggestedAmount(
            incomeAmount: 2000000,
            percentage: 12.5,
          ),
          250000,
        );
        expect(SavingsCalculator.formatPercentage(10.0), '10%');
        expect(SavingsCalculator.formatPercentage(12.5), '12.5%');
      },
    );
  });

  group('SavingsRepository — Goal Management, Accounting, Withdrawals & Safety', () {
    late AppDatabase db;
    late WalletRepository walletRepo;
    late SavingsRepository savingsRepo;
    late TransactionRepository txRepo;
    late TransferRepository transferRepo;
    late LoanRepository loanRepo;
    late int cashWalletId;
    late int bankWalletId;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      walletRepo = WalletRepository(db);
      savingsRepo = SavingsRepository(db);
      txRepo = TransactionRepository(db);
      transferRepo = TransferRepository(db);
      loanRepo = LoanRepository(
        db,
        reminderScheduler: _NoOpLoanReminderScheduler(),
      );

      cashWalletId = (await db.select(db.wallets).get()).single.id;
      await walletRepo.updateWallet(
        id: cashWalletId,
        name: 'Cash',
        type: 'cash',
        currentBalance: 2000000,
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
      'creates, edits, archives, and reopens multiple savings goals with validation',
      () async {
        await expectLater(
          () => savingsRepo.createGoal(
            name: '   ',
            targetAmount: 1000000,
            fundingWalletId: cashWalletId,
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => savingsRepo.createGoal(
            name: 'Invalid Target',
            targetAmount: 0,
            fundingWalletId: cashWalletId,
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => savingsRepo.createGoal(
            name: 'Bad Wallet',
            targetAmount: 500000,
            fundingWalletId: 99999,
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => savingsRepo.createGoal(
            name: 'Bad Percent 0',
            targetAmount: 500000,
            fundingWalletId: cashWalletId,
            contributionPercentage: 0,
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => savingsRepo.createGoal(
            name: 'Bad Percent > 100',
            targetAmount: 500000,
            fundingWalletId: cashWalletId,
            contributionPercentage: 105,
          ),
          throwsArgumentError,
        );

        final goal1 = await savingsRepo.createGoal(
          name: 'Emergency Fund',
          targetAmount: 1000000,
          fundingWalletId: cashWalletId,
          contributionPercentage: 15,
          description: 'Rainy day reserve',
        );
        final goal2 = await savingsRepo.createGoal(
          name: 'New Laptop',
          targetAmount: 3000000,
          fundingWalletId: bankWalletId,
          contributionPercentage: 12.5,
        );

        // Wallet linked to active goal cannot be archived until reassigned.
        await expectLater(
          () => walletRepo.setArchived(id: bankWalletId, archived: true),
          throwsStateError,
        );

        // Edit goal preserves existing settings & updates cleanly.
        await savingsRepo.updateGoal(
          goalId: goal1,
          name: 'Emergency Reserve',
          targetAmount: 1500000,
          fundingWalletId: cashWalletId,
          contributionPercentage: 20,
          reminderEnabled: false,
        );

        final goals = await db.select(db.savingsGoals).get();
        expect(goals, hasLength(2));
        final updated1 = goals.singleWhere((g) => g.id == goal1);
        expect(updated1.name, 'Emergency Reserve');
        expect(updated1.targetAmount, 1500000);
        expect(updated1.contributionPercentage, 20);
        expect(updated1.reminderEnabled, isFalse);

        // Archive and reopen goal2.
        await savingsRepo.setArchived(goalId: goal2, archived: true);
        var goal2Row = (await db.select(db.savingsGoals).get()).singleWhere(
          (g) => g.id == goal2,
        );
        expect(goal2Row.isArchived, isTrue);

        await expectLater(
          () => savingsRepo.contribute(goalId: goal2, amount: 100000),
          throwsStateError,
        );

        await savingsRepo.setArchived(goalId: goal2, archived: false);
        goal2Row = (await db.select(db.savingsGoals).get()).singleWhere(
          (g) => g.id == goal2,
        );
        expect(goal2Row.isArchived, isFalse);
      },
    );

    test(
      'enforces exact accounting: contributions reduce wallet without inflating expenses; withdrawals restore wallet without inflating income',
      () async {
        final goalId = await savingsRepo.createGoal(
          name: 'Emergency Fund',
          targetAmount: 1000000,
          fundingWalletId: cashWalletId,
        );

        // Reject 0, negative, and insufficient balance contributions.
        await expectLater(
          () => savingsRepo.contribute(goalId: goalId, amount: 0),
          throwsArgumentError,
        );
        await expectLater(
          () => savingsRepo.contribute(goalId: goalId, amount: -50000),
          throwsArgumentError,
        );
        await expectLater(
          () => savingsRepo.contribute(goalId: goalId, amount: 2500000),
          throwsArgumentError,
        );

        // Contribute Rp 300,000 from Cash (Rp 2,000,000 -> Rp 1,700,000).
        await savingsRepo.contribute(goalId: goalId, amount: 300000);
        expect(
          await savingsRepo.computeAvailableWalletBalance(cashWalletId),
          1700000,
        );

        // Lending validation respects the reduced wallet balance (1.7M available, not 2.0M).
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: 'Teman',
            amount: 1800000,
            sourceWalletId: cashWalletId,
            loanDate: DateTime(2026, 12, 20),
          ),
          throwsArgumentError,
        );

        // Verify Riverpod WalletBalance, Total Balance, Savings Overview, and Dashboard.
        final container = ProviderContainer(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
        );
        addTearDown(container.dispose);

        final subWalletBalances = container.listen(
          walletBalancesProvider,
          (_, _) {},
        );
        final subSavingsOverview = container.listen(
          savingsOverviewProvider,
          (_, _) {},
        );
        final subDashboard = container.listen(
          dashboardSummaryProvider,
          (_, _) {},
        );
        addTearDown(subWalletBalances.close);
        addTearDown(subSavingsOverview.close);
        addTearDown(subDashboard.close);

        Future<void> settleStreams() async {
          for (var i = 0; i < 40; i++) {
            await Future<void>.delayed(const Duration(milliseconds: 20));
            if (container.read(walletBalancesProvider).hasValue &&
                container.read(savingsOverviewProvider).hasValue &&
                container.read(dashboardSummaryProvider).hasValue) {
              break;
            }
          }
        }

        await settleStreams();

        final walletBalances = container
            .read(walletBalancesProvider)
            .requireValue;
        final cashBalance = walletBalances.singleWhere(
          (wb) => wb.wallet.id == cashWalletId,
        );
        expect(cashBalance.balance, 1700000);
        expect(cashBalance.totalSavingsOut, 300000);
        expect(cashBalance.totalSavingsIn, 0);

        // Total Balance = available cash across wallets (1.7M + 5M = 6.7M).
        // Total Savings = 300k tracked separately (combined assets = 7.0M, no double-counting!).
        expect(
          container.read(totalWalletBalanceProvider).requireValue,
          6700000,
        );
        final overview = container.read(savingsOverviewProvider).requireValue;
        expect(overview.totalSavings, 300000);
        expect(overview.activeCount, 1);
        expect(overview.completedCount, 0);

        // Dashboard ordinary income and expenses must both remain Rp 0!
        final dashboard = container.read(dashboardSummaryProvider).requireValue;
        expect(dashboard.totalIncome, 0);
        expect(dashboard.totalExpense, 0);
        expect(dashboard.totalBalance, 6700000);

        // Contribute remaining Rp 700,000 -> goal reaches Rp 1,000,000 (Completed!).
        await savingsRepo.contribute(goalId: goalId, amount: 700000);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        var goalDetails = container
            .read(savingsGoalDetailsProvider(goalId))
            .requireValue!;
        expect(goalDetails.currentSaved, 1000000);
        expect(goalDetails.status, SavingsGoalStatus.completed);
        expect(goalDetails.progressPercentage, closeTo(100.0, 0.001));

        // Cannot withdraw more than saved balance.
        await expectLater(
          () => savingsRepo.withdraw(goalId: goalId, amount: 1100000),
          throwsArgumentError,
        );

        // Partial withdrawal Rp 400,000 into Bank BCA -> goal drops to 600k (In Progress)
        // and Bank BCA rises from 5,000,000 to 5,400,000 without counting as income.
        await savingsRepo.withdraw(
          goalId: goalId,
          destinationWalletId: bankWalletId,
          amount: 400000,
        );
        await Future<void>.delayed(const Duration(milliseconds: 30));

        goalDetails = container
            .read(savingsGoalDetailsProvider(goalId))
            .requireValue!;
        expect(goalDetails.currentSaved, 600000);
        expect(goalDetails.status, SavingsGoalStatus.inProgress);
        expect(
          await savingsRepo.computeAvailableWalletBalance(bankWalletId),
          5400000,
        );
        expect(
          await savingsRepo.computeAvailableWalletBalance(cashWalletId),
          1000000,
        );
        expect(
          container.read(dashboardSummaryProvider).requireValue.totalIncome,
          0,
        );
        expect(
          container.read(dashboardSummaryProvider).requireValue.totalExpense,
          0,
        );

        // Wallet balance reconciliation (updateWallet) accounts for savings movements.
        await walletRepo.updateWallet(
          id: cashWalletId,
          name: 'Cash',
          type: 'cash',
          currentBalance: 1200000,
        );
        expect(
          await savingsRepo.computeAvailableWalletBalance(cashWalletId),
          1200000,
        );

        // Full withdrawal of remaining Rp 600,000 -> goal returns to Rp 0 (Not Started).
        await savingsRepo.withdraw(goalId: goalId, amount: 600000);
        await Future<void>.delayed(const Duration(milliseconds: 30));
        goalDetails = container
            .read(savingsGoalDetailsProvider(goalId))
            .requireValue!;
        expect(goalDetails.currentSaved, 0);
        expect(goalDetails.status, SavingsGoalStatus.notStarted);
        expect(
          await savingsRepo.computeAvailableWalletBalance(cashWalletId),
          1800000,
        );
      },
    );

    test(
      'supports safe movement edit and soft-void reversal while preserving audit trail',
      () async {
        final goalId = await savingsRepo.createGoal(
          name: 'Vacation',
          targetAmount: 1000000,
          fundingWalletId: cashWalletId,
        );

        final movementId = await savingsRepo.contribute(
          goalId: goalId,
          amount: 400000,
          note: 'Initial save',
        );
        expect(
          await savingsRepo.computeAvailableWalletBalance(cashWalletId),
          1600000,
        );

        // Edit contribution from 400k -> 500k.
        await savingsRepo.updateMovement(
          movementId: movementId,
          amount: 500000,
          walletId: cashWalletId,
          movementDate: DateTime(2026, 12, 22),
          note: 'Adjusted save',
        );
        expect(
          await savingsRepo.computeAvailableWalletBalance(cashWalletId),
          1500000,
        );

        // Reverse (soft-void) contribution -> restores Cash to 2,000,000 and keeps history row.
        await savingsRepo.voidMovement(movementId);
        expect(
          await savingsRepo.computeAvailableWalletBalance(cashWalletId),
          2000000,
        );
        final rows = await db.select(db.savingsMovements).get();
        expect(rows, hasLength(1));
        expect(rows.single.isVoided, isTrue);
      },
    );

    test(
      'enforces income reminder eligibility, wallet matching, and idempotency',
      () async {
        final cashGoalActive = await savingsRepo.createGoal(
          name: 'Cash Goal 10%',
          targetAmount: 1000000,
          fundingWalletId: cashWalletId,
          reminderEnabled: true,
          contributionPercentage: 10,
        );
        await savingsRepo.createGoal(
          name: 'Cash Goal Disabled',
          targetAmount: 1000000,
          fundingWalletId: cashWalletId,
          reminderEnabled: false,
          contributionPercentage: 15,
        );
        await savingsRepo.createGoal(
          name: 'Bank Goal 20%',
          targetAmount: 2000000,
          fundingWalletId: bankWalletId,
          reminderEnabled: true,
          contributionPercentage: 20,
        );

        final incomeTxId = await txRepo.addTransaction(
          title: 'Salary',
          amount: 5000000,
          type: 'income',
          category: 'Salary',
          transactionDate: DateTime(2026, 12, 25),
          walletId: cashWalletId,
        );

        // Only the enabled active goal linked to Cash matches.
        final eligible = await savingsRepo.findEligibleGoalsForIncome(
          incomeTransactionId: incomeTxId,
          walletId: cashWalletId,
        );
        expect(eligible.map((g) => g.goal.id), [cashGoalActive]);

        // Confirm contribution linked to incomeTxId -> atomic + idempotent!
        await savingsRepo.contribute(
          goalId: cashGoalActive,
          amount: 500000,
          linkedIncomeTransactionId: incomeTxId,
        );

        // Repeated submission for the same income event is rejected!
        await expectLater(
          () => savingsRepo.contribute(
            goalId: cashGoalActive,
            amount: 500000,
            linkedIncomeTransactionId: incomeTxId,
          ),
          throwsStateError,
        );

        // Subsequent lookup returns empty list so no duplicate dialog can appear.
        expect(
          await savingsRepo.findEligibleGoalsForIncome(
            incomeTransactionId: incomeTxId,
            walletId: cashWalletId,
          ),
          isEmpty,
        );

        // Skipping an income reminder also persists idempotently.
        final secondIncomeTxId = await txRepo.addTransaction(
          title: 'Bonus',
          amount: 1000000,
          type: 'income',
          category: 'Salary',
          transactionDate: DateTime(2026, 12, 26),
          walletId: cashWalletId,
        );
        await savingsRepo.markIncomeReminderSkipped(secondIncomeTxId);
        await savingsRepo.markIncomeReminderSkipped(secondIncomeTxId);
        expect(
          await savingsRepo.findEligibleGoalsForIncome(
            incomeTransactionId: secondIncomeTxId,
            walletId: cashWalletId,
          ),
          isEmpty,
        );

        // Transfers and loan repayments do not create income reminder events.
        await transferRepo.addTransfer(
          sourceWalletId: bankWalletId,
          destinationWalletId: cashWalletId,
          amount: 200000,
          transferDate: DateTime(2026, 12, 26),
        );
        final loanId = await loanRepo.createLoan(
          borrowerName: 'Andi',
          amount: 100000,
          sourceWalletId: cashWalletId,
          loanDate: DateTime(2026, 12, 26),
        );
        await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: cashWalletId,
          amount: 100000,
          repaymentDate: DateTime(2026, 12, 27),
        );
        final events = await db.select(db.savingsIncomeReminderEvents).get();
        expect(events, hasLength(2));
      },
    );

    test(
      'includes savings data in Cloud & Local backups and restores older backups cleanly',
      () async {
        final goalId = await savingsRepo.createGoal(
          name: 'Education',
          targetAmount: 2000000,
          fundingWalletId: cashWalletId,
          contributionPercentage: 15,
        );
        final incomeId = await txRepo.addTransaction(
          title: 'Salary',
          amount: 1000000,
          type: 'income',
          category: 'Salary',
          transactionDate: DateTime(2026, 12, 20),
          walletId: cashWalletId,
        );
        await savingsRepo.contribute(
          goalId: goalId,
          amount: 150000,
          linkedIncomeTransactionId: incomeId,
        );

        // Cloud backup snapshot contains all 3 savings tables and passes integrity check.
        final cloudService = PulseBackupService(db, useIsolateEncoding: false);
        final bundle = await cloudService.buildValidatedSnapshot();
        final counts = bundle.payload['recordCounts'] as Map<String, int>;
        expect(counts['savings_goals'], 1);
        expect(counts['savings_movements'], 1);
        expect(counts['savings_income_reminder_events'], 1);

        // Local encrypted backup -> restore into fresh DB preserves all savings records.
        final tempDir = await Directory.systemTemp.createTemp(
          'pulse_savings_backup_test_',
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
          passphrase: 'strong-pass-123',
        );

        final restoredDb = AppDatabase.forTesting(NativeDatabase.memory());
        addTearDown(restoredDb.close);
        final restoredLocalBackup = PulseLocalBackupService(
          restoredDb,
          crypto: fastCrypto,
          backupDirectoryResolver: () async => tempDir,
        );
        await restoredLocalBackup.restoreFromBackup(
          file: backupResult.file,
          passphrase: 'strong-pass-123',
        );

        expect(
          await restoredDb.select(restoredDb.savingsGoals).get(),
          hasLength(1),
        );
        expect(
          await restoredDb.select(restoredDb.savingsMovements).get(),
          hasLength(1),
        );
        expect(
          await restoredDb.select(restoredDb.savingsIncomeReminderEvents).get(),
          hasLength(1),
        );
        final restoredSavingsRepo = SavingsRepository(restoredDb);
        expect(
          await restoredSavingsRepo.isIncomeReminderHandled(incomeId),
          isTrue,
        );

        // Backward compatibility: older JSON backup WITHOUT savings tables restores cleanly.
        final legacyPayload = <String, Object?>{
          'format': 'pulse_database_backup',
          'backupFormatVersion': 1,
          'data': <String, Object?>{
            'wallets': [
              {
                'id': 1,
                'name': 'Cash',
                'type': 'cash',
                'initialBalance': 900000,
                'isArchived': false,
                'createdAt': DateTime(2026, 1, 1).toIso8601String(),
              },
            ],
            'transactions': const <Object?>[],
            'budgets': const <Object?>[],
            'transfers': const <Object?>[],
            'mika_memories': const <Object?>[],
            'mika_conversations': const <Object?>[],
            'mika_conversation_messages': const <Object?>[],
            'app_notifications': const <Object?>[],
            'app_profiles': [
              {
                'id': 1,
                'displayName': 'Odi',
                'updatedAt': DateTime(2026, 1, 1).toIso8601String(),
              },
            ],
          },
        };
        final legacyFile = File(
          '${tempDir.path}${Platform.pathSeparator}legacy_v9.json',
        );
        await legacyFile.writeAsString(jsonEncode(legacyPayload));

        await restoredLocalBackup.restoreFromBackup(file: legacyFile);
        expect(await restoredDb.select(restoredDb.wallets).get(), hasLength(1));
        expect(await restoredDb.select(restoredDb.savingsGoals).get(), isEmpty);
        expect(
          await restoredDb.select(restoredDb.savingsMovements).get(),
          isEmpty,
        );
      },
    );
  });

  group('Savings UI & Income-Based Savings Reminder Widget Flows', () {
    late AppDatabase db;
    late int cashWalletId;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      cashWalletId = (await db.select(db.wallets).get()).single.id;
      await WalletRepository(db).updateWallet(
        id: cashWalletId,
        name: 'Cash',
        type: 'cash',
        currentBalance: 1000000,
      );
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      'Home & Activity expose Savings entry, SavingsPage creates & opens goals, and recording income prompts Time to save! without auto-deducting',
      (tester) async {
        final savingsRepo = SavingsRepository(db);
        final goalA = await savingsRepo.createGoal(
          name: 'Emergency Fund',
          targetAmount: 2000000,
          fundingWalletId: cashWalletId,
          reminderEnabled: true,
          contributionPercentage: 10,
        );
        final goalB = await savingsRepo.createGoal(
          name: 'New Motorcycle',
          targetAmount: 10000000,
          fundingWalletId: cashWalletId,
          reminderEnabled: true,
          contributionPercentage: 20,
        );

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

        // Home screen shows compact Savings Goals summary card.
        final homeCard = find.byKey(const ValueKey('home-savings-goals-card'));
        await tester.scrollUntilVisible(
          homeCard,
          200,
          scrollable: find
              .descendant(
                of: find.byKey(
                  const PageStorageKey<String>('dashboard-scroll'),
                ),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(homeCard, findsOneWidget);

        // Open Add Transaction sheet via FAB and record Rp 5,000,000 Income.
        await tester.tap(find.byIcon(Icons.add_rounded).first);
        await tester.pumpAndSettle();

        await tester.tap(
          find.descendant(
            of: find.byType(AddTransactionSheet),
            matching: find.text('Income'),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextFormField).first, '5000000');
        await tester.pumpAndSettle();

        final saveTxButton = find.text('Save Transaction');
        await tester.ensureVisible(saveTxButton);
        await tester.tap(saveTxButton);
        await tester.pumpAndSettle();

        // Contextual "Time to save!" reminder appears with BOTH eligible goals.
        expect(
          find.byKey(const ValueKey('income-savings-reminder-sheet')),
          findsOneWidget,
        );
        expect(find.text('Time to save!'), findsOneWidget);
        expect(
          find.text(
            'You received Rp 5.000.000. Would you like to save 10% (Rp 500.000)?',
          ),
          findsOneWidget,
        );

        // Before user taps confirm, NO money has been moved to savings!
        expect(await db.select(db.savingsMovements).get(), isEmpty);

        // Select second goal (20% -> Rp 1,000,000) and verify suggestion recalculates!
        await tester.tap(find.byKey(ValueKey('reminder-goal-option-$goalB')));
        await tester.pumpAndSettle();
        expect(find.textContaining('20%'), findsWidgets);
        expect(find.text('1000000'), findsOneWidget);

        // Switch back to goalA (10% -> Rp 500,000) and explicitly confirm.
        await tester.tap(find.byKey(ValueKey('reminder-goal-option-$goalA')));
        await tester.pumpAndSettle();
        expect(find.text('500000'), findsOneWidget);

        final confirmBtn = find.byKey(
          const ValueKey('reminder-confirm-button'),
        );
        await tester.ensureVisible(confirmBtn);
        await tester.tap(confirmBtn);
        await tester.pumpAndSettle();

        // Exactly 1 contribution of Rp 500,000 recorded to goalA.
        final movements = await db.select(db.savingsMovements).get();
        expect(movements, hasLength(1));
        expect(movements.single.goalId, goalA);
        expect(movements.single.amount, 500000);
        expect(movements.single.linkedIncomeTransactionId, isNotNull);

        // Cash wallet: 1M initial + 5M income - 500k savings = 5.5M.
        expect(
          await savingsRepo.computeAvailableWalletBalance(cashWalletId),
          5500000,
        );

        // Wait for toast auto-dismiss cleanly.
        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();

        // Navigate to Activity and verify compact Savings entry exists.
        await tester.tap(find.text('Activity'));
        await tester.pumpAndSettle();
        final activitySavings = find.byKey(
          const ValueKey('activity-savings-entry-card'),
        );
        expect(activitySavings, findsOneWidget);

        // Tap Savings entry -> opens SavingsPage -> opens Goal Detail page.
        await tester.tap(activitySavings);
        await tester.pumpAndSettle();
        expect(find.byType(SavingsPage), findsOneWidget);
        expect(find.text('Emergency Fund'), findsOneWidget);

        await tester.tap(find.byKey(ValueKey('savings-goal-card-$goalA')));
        await tester.pumpAndSettle();
        expect(find.byType(SavingsGoalDetailPage), findsOneWidget);
        expect(
          find.byKey(const ValueKey('goal-detail-saved-amount')),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  });
}
