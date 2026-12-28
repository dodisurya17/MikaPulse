import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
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

Future<void> _settleSavingsProviders(ProviderContainer container) async {
  for (var i = 0; i < 40; i++) {
    await Future<void>.delayed(const Duration(milliseconds: 20));
    if (container.read(walletBalancesProvider).hasValue &&
        container.read(savingsOverviewProvider).hasValue &&
        container.read(dashboardSummaryProvider).hasValue) {
      break;
    }
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('SavingsCalculator — Pure Domain & Percentage Rules', () {
    test(
      'calculates suggested amount cleanly for preset & custom percentages',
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

  group('Dedicated Savings Wallets, Real Transfers, Reconciliation & Guards', () {
    late AppDatabase db;
    late WalletRepository walletRepo;
    late SavingsRepository savingsRepo;
    late TransactionRepository txRepo;
    late TransferRepository transferRepo;
    late LoanRepository loanRepo;
    late int mainWalletId;
    late int emergencySavingsId;
    late int holidaySavingsId;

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

      // Default Cash wallet -> Main Wallet (Ordinary, Rp 2,000,000)
      mainWalletId = (await db.select(db.wallets).get()).single.id;
      await walletRepo.updateWallet(
        id: mainWalletId,
        name: 'Main Wallet',
        type: 'cash',
        currentBalance: 2000000,
        isSavingsWallet: false,
      );

      // Multiple Dedicated Savings Wallets
      emergencySavingsId = await walletRepo.addWallet(
        name: 'Emergency Savings',
        type: 'bank',
        initialBalance: 3000000,
        isSavingsWallet: true,
      );
      holidaySavingsId = await walletRepo.addWallet(
        name: 'Holiday Savings',
        type: 'e_wallet',
        initialBalance: 0,
        isSavingsWallet: true,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'supports converting existing wallet to Savings Wallet without losing balance, multiple Savings Wallets, and blocks unsafe disabling',
      () async {
        // Create an ordinary wallet with Rp 1,000,000 and convert it to a Savings Wallet.
        final extraId = await walletRepo.addWallet(
          name: 'Bank Reserve',
          type: 'bank',
          initialBalance: 1000000,
          isSavingsWallet: false,
        );
        await walletRepo.updateWallet(
          id: extraId,
          name: 'Bank Reserve',
          type: 'bank',
          currentBalance: 1000000,
          isSavingsWallet: true,
        );

        final extraRow = (await db.select(db.wallets).get()).singleWhere(
          (w) => w.id == extraId,
        );
        expect(extraRow.isSavingsWallet, isTrue);
        expect(
          await savingsRepo.computeAvailableWalletBalance(extraId),
          1000000,
        );
        // No artificial income or expense transactions were created.
        expect(await db.select(db.transactions).get(), isEmpty);

        // Cannot disable Savings Wallet while balance > 0!
        await expectLater(
          () => walletRepo.updateWallet(
            id: extraId,
            name: 'Bank Reserve',
            type: 'bank',
            currentBalance: 1000000,
            isSavingsWallet: false,
          ),
          throwsStateError,
        );

        // Create an active goal in Holiday Savings (balance 0) -> disabling must still fail!
        final tripGoal = await savingsRepo.createGoal(
          name: 'Japan Trip',
          targetAmount: 5000000,
          savingsWalletId: holidaySavingsId,
        );
        await expectLater(
          () => walletRepo.updateWallet(
            id: holidaySavingsId,
            name: 'Holiday Savings',
            type: 'e_wallet',
            currentBalance: 0,
            isSavingsWallet: false,
          ),
          throwsStateError,
        );

        // Archive goal (0 balance, 0 allocations, 0 active goals) -> disabling succeeds!
        await savingsRepo.setArchived(goalId: tripGoal, archived: true);
        await walletRepo.updateWallet(
          id: holidaySavingsId,
          name: 'Holiday Savings',
          type: 'e_wallet',
          currentBalance: 0,
          isSavingsWallet: false,
        );
        final updatedHoliday = (await db.select(db.wallets).get()).singleWhere(
          (w) => w.id == holidaySavingsId,
        );
        expect(updatedHoliday.isSavingsWallet, isFalse);
      },
    );

    test(
      'executes real wallet-to-wallet savings transfer: updates both balances, keeps Total Wallet Balance unchanged, increases Total Savings, and excludes from Income/Expense',
      () async {
        // Reject invalid destinations (ordinary wallet), same wallet, 0, and insufficient source funds.
        await expectLater(
          () => savingsRepo.contributeTransfer(
            sourceWalletId: mainWalletId,
            destinationSavingsWalletId: mainWalletId,
            amount: 100000,
          ),
          throwsArgumentError,
        );
        final otherOrdinary = await walletRepo.addWallet(
          name: 'Daily Cash',
          type: 'cash',
          initialBalance: 500000,
          isSavingsWallet: false,
        );
        await expectLater(
          () => savingsRepo.contributeTransfer(
            sourceWalletId: mainWalletId,
            destinationSavingsWalletId: otherOrdinary,
            amount: 100000,
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => savingsRepo.contributeTransfer(
            sourceWalletId: mainWalletId,
            destinationSavingsWalletId: emergencySavingsId,
            amount: 0,
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => savingsRepo.contributeTransfer(
            sourceWalletId: mainWalletId,
            destinationSavingsWalletId: emergencySavingsId,
            amount: 2500000,
          ),
          throwsArgumentError,
        );

        // Goals inside Emergency Savings must only accept dedicated Savings Wallets.
        await expectLater(
          () => savingsRepo.createGoal(
            name: 'Bad Goal',
            targetAmount: 1000000,
            savingsWalletId: mainWalletId,
          ),
          throwsArgumentError,
        );

        final emergencyGoalId = await savingsRepo.createGoal(
          name: 'Emergency Fund',
          targetAmount: 3000000,
          savingsWalletId: emergencySavingsId,
        );
        final medicalGoalId = await savingsRepo.createGoal(
          name: 'Medical Reserve',
          targetAmount: 1000000,
          savingsWalletId: emergencySavingsId,
        );

        // Transfer Rp 500,000 from Main Wallet (2M -> 1.5M) to Emergency Savings (3M -> 3.5M),
        // assigned to Emergency Fund Goal.
        final transferId = await savingsRepo.contributeTransfer(
          sourceWalletId: mainWalletId,
          destinationSavingsWalletId: emergencySavingsId,
          amount: 500000,
          goalId: emergencyGoalId,
          note: 'Monthly reserve',
        );

        // Allocate Rp 1,000,000 of existing unallocated balance in Emergency Savings to Medical Reserve.
        await savingsRepo.allocateUnallocatedToGoal(
          goalId: medicalGoalId,
          amount: 1000000,
        );

        final container = ProviderContainer(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
        );
        addTearDown(container.dispose);
        final subWallets = container.listen(walletBalancesProvider, (_, _) {});
        final subSavings = container.listen(savingsOverviewProvider, (_, _) {});
        final subDash = container.listen(dashboardSummaryProvider, (_, _) {});
        addTearDown(subWallets.close);
        addTearDown(subSavings.close);
        addTearDown(subDash.close);
        await _settleSavingsProviders(container);

        // Exact balances:
        // Main Wallet: 2,000,000 - 500,000 = 1,500,000
        // Emergency Savings: 3,000,000 + 500,000 = 3,500,000
        // Daily Cash: 500,000, Holiday Savings: 0
        // Total Wallet Balance: 5,500,000 (UNCHANGED!)
        expect(
          await savingsRepo.computeAvailableWalletBalance(mainWalletId),
          1500000,
        );
        expect(
          await savingsRepo.computeAvailableWalletBalance(emergencySavingsId),
          3500000,
        );
        expect(
          container.read(totalWalletBalanceProvider).requireValue,
          5500000,
        );

        // Reconciliation on Emergency Savings:
        // Actual = 3,500,000
        // Goal allocations = 500,000 (Emergency) + 1,000,000 (Medical) = 1,500,000
        // Unallocated = 2,000,000
        // 1,500,000 + 2,000,000 = 3,500,000 (NO DOUBLE-COUNTING!)
        final overview = container.read(savingsOverviewProvider).requireValue;
        expect(overview.totalSavings, 3500000);
        expect(overview.totalAllocated, 1500000);
        expect(overview.totalUnallocated, 2000000);

        final emergencySummary = overview.savingsWallets.singleWhere(
          (w) => w.wallet.id == emergencySavingsId,
        );
        expect(emergencySummary.actualBalance, 3500000);
        expect(emergencySummary.totalAllocated, 1500000);
        expect(emergencySummary.unallocatedBalance, 2000000);

        // Dashboard Income & Expense remain Rp 0!
        final dash = container.read(dashboardSummaryProvider).requireValue;
        expect(dash.totalIncome, 0);
        expect(dash.totalExpense, 0);
        expect(dash.totalBalance, 5500000);

        // One logical transfer record exists in `transfers` linking both wallets.
        final transfers = await db.select(db.transfers).get();
        expect(transfers, hasLength(1));
        expect(transfers.single.id, transferId);
        expect(transfers.single.kind, 'savings_contribution');
        expect(transfers.single.savingsGoalId, emergencyGoalId);

        // Spending & generic transfer protection: cannot reduce Emergency Savings
        // below its Rp 1,500,000 allocated goals (so max unallocated outflow is 2,000,000)!
        await expectLater(
          () => txRepo.addTransaction(
            title: 'Big Expense',
            amount: 2100000,
            type: 'expense',
            category: 'Other',
            transactionDate: DateTime(2026, 12, 28),
            walletId: emergencySavingsId,
          ),
          throwsStateError,
        );
        await expectLater(
          () => transferRepo.addTransfer(
            sourceWalletId: emergencySavingsId,
            destinationWalletId: mainWalletId,
            amount: 2100000,
            transferDate: DateTime(2026, 12, 28),
          ),
          throwsStateError,
        );
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: 'Teman',
            amount: 2100000,
            sourceWalletId: emergencySavingsId,
            loanDate: DateTime(2026, 12, 28),
          ),
          throwsStateError,
        );
        await expectLater(
          () => walletRepo.updateWallet(
            id: emergencySavingsId,
            name: 'Emergency Savings',
            type: 'bank',
            currentBalance: 1400000,
          ),
          throwsStateError,
        );

        // Unallocated withdrawal cannot consume goal allocations (max 2,000,000).
        await expectLater(
          () => savingsRepo.withdrawTransfer(
            sourceSavingsWalletId: emergencySavingsId,
            destinationWalletId: mainWalletId,
            amount: 2100000,
            goalId: null,
          ),
          throwsArgumentError,
        );

        // Goal withdrawal cannot exceed goal allocation (Emergency Fund has 500,000).
        await expectLater(
          () => savingsRepo.withdrawTransfer(
            sourceSavingsWalletId: emergencySavingsId,
            destinationWalletId: mainWalletId,
            amount: 600000,
            goalId: emergencyGoalId,
          ),
          throwsArgumentError,
        );

        // Partial goal withdrawal Rp 200,000: Emergency Savings 3.5M -> 3.3M, Main 1.5M -> 1.7M.
        await savingsRepo.withdrawTransfer(
          sourceSavingsWalletId: emergencySavingsId,
          destinationWalletId: mainWalletId,
          amount: 200000,
          goalId: emergencyGoalId,
        );
        expect(
          await savingsRepo.computeAvailableWalletBalance(emergencySavingsId),
          3300000,
        );
        expect(
          await savingsRepo.computeAvailableWalletBalance(mainWalletId),
          1700000,
        );
        await _settleSavingsProviders(container);
        final updatedGoal = container
            .read(savingsGoalDetailsProvider(emergencyGoalId))
            .requireValue!;
        expect(updatedGoal.currentSaved, 300000);
        await savingsRepo.withdrawTransfer(
          sourceSavingsWalletId: emergencySavingsId,
          destinationWalletId: mainWalletId,
          amount: 300000,
          goalId: emergencyGoalId,
        );
        await _settleSavingsProviders(container);
        expect(
          container
              .read(savingsGoalDetailsProvider(emergencyGoalId))
              .requireValue!
              .status,
          SavingsGoalStatus.notStarted,
        );
      },
    );

    test(
      'fixes double-counting: legacy v10 allocations inside a Savings Wallet reconcile strictly to Total Savings = Actual Savings Wallet Balance',
      () async {
        // Reproduce exact screenshot scenario:
        // Neo Bank Savings Wallet actual balance = Rp 1,586,000
        // Goal allocation (including legacy v10 record) = Rp 1,586,000
        // Expected: Total Savings = Rp 1,586,000, Allocated = Rp 1,586,000, Unallocated = Rp 0!
        final neoBankId = await walletRepo.addWallet(
          name: 'Neo Bank',
          type: 'bank',
          initialBalance: 0,
          isSavingsWallet: true,
        );
        final neoGoalId = await savingsRepo.createGoal(
          name: 'Tabungan Neo',
          targetAmount: 5000000,
          savingsWalletId: neoBankId,
        );
        await db
            .into(db.savingsMovements)
            .insert(
              SavingsMovementsCompanion.insert(
                goalId: neoGoalId,
                walletId: neoBankId,
                type: 'contribution',
                amount: 1586000,
                movementDate: DateTime(2026, 12, 20),
                isLegacyVirtual: const Value(true),
              ),
            );
        // Set Neo Bank's actual current balance to Rp 1,586,000 (just like user's device).
        await walletRepo.updateWallet(
          id: neoBankId,
          name: 'Neo Bank',
          type: 'bank',
          currentBalance: 1586000,
          isSavingsWallet: true,
        );

        // Zero out default emergencySavingsId for a clean single-wallet assertion.
        await walletRepo.updateWallet(
          id: emergencySavingsId,
          name: 'Emergency Savings',
          type: 'bank',
          currentBalance: 0,
          isSavingsWallet: true,
        );

        final container = ProviderContainer(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
        );
        addTearDown(container.dispose);
        final subW = container.listen(walletBalancesProvider, (_, _) {});
        final subS = container.listen(savingsOverviewProvider, (_, _) {});
        addTearDown(subW.close);
        addTearDown(subS.close);
        await _settleSavingsProviders(container);

        final overview = container.read(savingsOverviewProvider).requireValue;
        expect(overview.totalSavings, 1586000);
        expect(overview.totalAllocated, 1586000);
        expect(overview.totalUnallocated, 0);
        expect(
          overview.totalSavings,
          overview.totalAllocated + overview.totalUnallocated,
        );
      },
    );

    test(
      'safely deletes a goal: releases allocation to unallocated savings without altering wallet balance or transfer history, and is idempotent',
      () async {
        // Setup matching Section 4 example:
        // Savings Wallet = Rp 2,000,000, Goal A = Rp 1,200,000, Other Goal = Rp 500,000, Unallocated = Rp 300,000.
        await walletRepo.updateWallet(
          id: emergencySavingsId,
          name: 'Emergency Savings',
          type: 'bank',
          currentBalance: 2000000,
          isSavingsWallet: true,
        );
        final goalA = await savingsRepo.createGoal(
          name: 'Goal A',
          targetAmount: 2000000,
          savingsWalletId: emergencySavingsId,
        );
        final otherGoal = await savingsRepo.createGoal(
          name: 'Other Goal',
          targetAmount: 1000000,
          savingsWalletId: emergencySavingsId,
        );
        final zeroGoal = await savingsRepo.createGoal(
          name: 'Empty Goal',
          targetAmount: 500000,
          savingsWalletId: emergencySavingsId,
        );

        await savingsRepo.allocateUnallocatedToGoal(
          goalId: goalA,
          amount: 1200000,
        );
        await savingsRepo.allocateUnallocatedToGoal(
          goalId: otherGoal,
          amount: 500000,
        );

        final transfersBefore = (await db.select(db.transfers).get()).length;

        // Delete Goal A -> releases Rp 1,200,000 back to unallocated savings.
        final released = await savingsRepo.deleteGoal(goalA);
        expect(released, 1200000);

        // Repeated delete call is idempotent (0 released, no duplicate release entry).
        final repeatedRelease = await savingsRepo.deleteGoal(goalA);
        expect(repeatedRelease, 0);

        // Delete zero-allocation goal cleanly.
        expect(await savingsRepo.deleteGoal(zeroGoal), 0);

        // Actual wallet balance and transfer table remain 100% untouched!
        expect(
          await savingsRepo.computeAvailableWalletBalance(emergencySavingsId),
          2000000,
        );
        expect((await db.select(db.transfers).get()).length, transfersBefore);

        final container = ProviderContainer(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
        );
        addTearDown(container.dispose);
        final subW = container.listen(walletBalancesProvider, (_, _) {});
        final subS = container.listen(savingsOverviewProvider, (_, _) {});
        addTearDown(subW.close);
        addTearDown(subS.close);
        await _settleSavingsProviders(container);

        final overview = container.read(savingsOverviewProvider).requireValue;
        expect(overview.totalSavings, 2000000);
        expect(overview.totalAllocated, 500000);
        expect(overview.totalUnallocated, 1500000);
        expect(overview.goals.map((g) => g.goal.id), [otherGoal]);
      },
    );

    test(
      'handles income reminders for ordinary wallet vs direct Savings Wallet income and enforces idempotency',
      () async {
        final goalId = await savingsRepo.createGoal(
          name: 'Emergency Fund',
          targetAmount: 2000000,
          savingsWalletId: emergencySavingsId,
          reminderEnabled: true,
          contributionPercentage: 10,
        );

        // 1. Income into Ordinary Wallet -> transferToSavingsWallet plan.
        final ordinaryIncomeId = await txRepo.addTransaction(
          title: 'Salary',
          amount: 5000000,
          type: 'income',
          category: 'Salary',
          transactionDate: DateTime(2026, 12, 25),
          walletId: mainWalletId,
        );
        final plan = await savingsRepo.findIncomeReminderPlan(
          incomeTransactionId: ordinaryIncomeId,
          incomeWalletId: mainWalletId,
        );
        expect(plan, isNotNull);
        expect(plan!.mode, IncomeSavingsReminderMode.transferToSavingsWallet);
        expect(plan.sourceWallet.id, mainWalletId);
        expect(plan.defaultSavingsWalletId, emergencySavingsId);
        expect(plan.defaultGoalId, goalId);

        // Confirm transfer -> idempotency prevents duplicate submission!
        await savingsRepo.contributeTransfer(
          sourceWalletId: mainWalletId,
          destinationSavingsWalletId: emergencySavingsId,
          amount: 500000,
          goalId: goalId,
          linkedIncomeTransactionId: ordinaryIncomeId,
        );
        await expectLater(
          () => savingsRepo.contributeTransfer(
            sourceWalletId: mainWalletId,
            destinationSavingsWalletId: emergencySavingsId,
            amount: 500000,
            goalId: goalId,
            linkedIncomeTransactionId: ordinaryIncomeId,
          ),
          throwsStateError,
        );
        expect(
          await savingsRepo.findIncomeReminderPlan(
            incomeTransactionId: ordinaryIncomeId,
            incomeWalletId: mainWalletId,
          ),
          isNull,
        );

        // 2. Income directly into a Savings Wallet -> allocateInSavingsWallet (NO redundant transfer!).
        final directSavingsIncomeId = await txRepo.addTransaction(
          title: 'Interest',
          amount: 1000000,
          type: 'income',
          category: 'Salary',
          transactionDate: DateTime(2026, 12, 26),
          walletId: emergencySavingsId,
        );
        final directPlan = await savingsRepo.findIncomeReminderPlan(
          incomeTransactionId: directSavingsIncomeId,
          incomeWalletId: emergencySavingsId,
        );
        expect(directPlan, isNotNull);
        expect(
          directPlan!.mode,
          IncomeSavingsReminderMode.allocateInSavingsWallet,
        );

        final transferCountBefore =
            (await db.select(db.transfers).get()).length;
        await savingsRepo.allocateUnallocatedToGoal(
          goalId: goalId,
          amount: 100000,
          linkedIncomeTransactionId: directSavingsIncomeId,
        );
        // Zero new wallet transfers created for direct Savings Wallet allocation!
        expect(
          (await db.select(db.transfers).get()).length,
          transferCountBefore,
        );
      },
    );

    test(
      'backups include isSavingsWallet, savings transfers, and goal allocations without duplicating transfers on restore, and legacy backups still restore',
      () async {
        final goalId = await savingsRepo.createGoal(
          name: 'Education',
          targetAmount: 2000000,
          savingsWalletId: emergencySavingsId,
          contributionPercentage: 15,
        );
        await savingsRepo.contributeTransfer(
          sourceWalletId: mainWalletId,
          destinationSavingsWalletId: emergencySavingsId,
          amount: 400000,
          goalId: goalId,
        );

        final cloudService = PulseBackupService(db, useIsolateEncoding: false);
        final bundle = await cloudService.buildValidatedSnapshot();
        final data = bundle.payload['data'] as Map<String, Object?>;
        final walletsJson = data['wallets'] as List;
        final emergencyJson = walletsJson
            .cast<Map<String, Object?>>()
            .singleWhere((w) => w['id'] == emergencySavingsId);
        expect(emergencyJson['isSavingsWallet'], isTrue);

        final tempDir = await Directory.systemTemp.createTemp(
          'pulse_real_savings_backup_',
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
        final restoredBackup = PulseLocalBackupService(
          restoredDb,
          crypto: fastCrypto,
          backupDirectoryResolver: () async => tempDir,
        );
        await restoredBackup.restoreFromBackup(
          file: backupResult.file,
          passphrase: 'strong-pass-123',
        );

        // No duplicate transfers or movements on restore, balances exact!
        final restoredTransfers = await restoredDb
            .select(restoredDb.transfers)
            .get();
        expect(restoredTransfers, hasLength(1));
        expect(restoredTransfers.single.kind, 'savings_contribution');
        expect(restoredTransfers.single.savingsGoalId, goalId);

        final restoredRepo = SavingsRepository(restoredDb);
        expect(
          await restoredRepo.computeAvailableWalletBalance(mainWalletId),
          1600000,
        );
        expect(
          await restoredRepo.computeAvailableWalletBalance(emergencySavingsId),
          3400000,
        );

        // Older plain JSON backup without v11 fields still restores cleanly.
        final legacyFile = File(
          '${tempDir.path}${Platform.pathSeparator}legacy.json',
        );
        await legacyFile.writeAsString(
          jsonEncode({
            'format': 'pulse_database_backup',
            'backupFormatVersion': 1,
            'data': {
              'wallets': [
                {
                  'id': 1,
                  'name': 'Old Cash',
                  'type': 'cash',
                  'initialBalance': 750000,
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
          }),
        );
        await restoredBackup.restoreFromBackup(file: legacyFile);
        final legacyWallets = await restoredDb.select(restoredDb.wallets).get();
        expect(legacyWallets, hasLength(1));
        expect(legacyWallets.single.isSavingsWallet, isFalse);
      },
    );
  });

  group('Real Savings UI, Activity Transfer Item & Income Reminder Flows', () {
    late AppDatabase db;
    late int mainWalletId;
    late int savingsWalletId;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final walletRepo = WalletRepository(db);
      mainWalletId = (await db.select(db.wallets).get()).single.id;
      await walletRepo.updateWallet(
        id: mainWalletId,
        name: 'Main Wallet',
        type: 'cash',
        currentBalance: 1000000,
        isSavingsWallet: false,
      );
      savingsWalletId = await walletRepo.addWallet(
        name: 'Emergency Savings',
        type: 'bank',
        initialBalance: 2000000,
        isSavingsWallet: true,
      );
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      'recording ordinary income triggers Time to save!, performs real transfer on confirm, and displays one logical Savings Contribution item in Activity',
      (tester) async {
        final savingsRepo = SavingsRepository(db);
        final goalId = await savingsRepo.createGoal(
          name: 'Emergency Fund',
          targetAmount: 5000000,
          savingsWalletId: savingsWalletId,
          reminderEnabled: true,
          contributionPercentage: 10,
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

        // Record Rp 5,000,000 ordinary Income into Main Wallet via FAB.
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
        final saveTxBtn = find.text('Save Transaction');
        await tester.ensureVisible(saveTxBtn);
        await tester.tap(saveTxBtn);
        await tester.pumpAndSettle();

        // Reminder sheet appears with destination Savings Wallet selector.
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
        // Zero transfers before confirmation!
        expect(await db.select(db.transfers).get(), isEmpty);

        // Explicitly confirm.
        final confirmBtn = find.byKey(
          const ValueKey('reminder-confirm-button'),
        );
        await tester.ensureVisible(confirmBtn);
        await tester.tap(confirmBtn);
        await tester.pumpAndSettle();

        // Real wallet transfer occurred:
        // Main Wallet: 1M + 5M - 500k = 5.5M
        // Emergency Savings: 2M + 500k = 2.5M
        expect(
          await savingsRepo.computeAvailableWalletBalance(mainWalletId),
          5500000,
        );
        expect(
          await savingsRepo.computeAvailableWalletBalance(savingsWalletId),
          2500000,
        );

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpAndSettle();

        // Switch to Activity -> single logical "Savings Contribution" item appears!
        await tester.tap(find.text('Activity'));
        await tester.pumpAndSettle();

        final transfers = await db.select(db.transfers).get();
        expect(transfers, hasLength(1));
        final transferTile = find.byKey(
          ValueKey('activity-savings-transfer-${transfers.single.id}'),
        );
        await tester.scrollUntilVisible(
          transferTile,
          200,
          scrollable: find
              .descendant(
                of: find.byKey(const PageStorageKey<String>('activity-list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(transferTile, findsOneWidget);
        expect(find.text('Savings Contribution'), findsOneWidget);
        expect(find.text('Main Wallet → Emergency Savings'), findsOneWidget);

        // Open SavingsPage -> verify Savings Wallets section & duplicate buttons are REMOVED,
        // and Total Savings = Rp 2,500,000 (500k allocated + 2,000k unallocated, zero double-count).
        await tester.drag(
          find.byKey(const PageStorageKey<String>('activity-list')),
          const Offset(0, 400),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('activity-savings-entry-card')),
        );
        await tester.pumpAndSettle();
        expect(find.byType(SavingsPage), findsOneWidget);

        // No Savings Wallets section, no Manage shortcut, no duplicate New Goal button.
        expect(find.text('Savings Wallets'), findsNothing);
        expect(find.text('Manage'), findsNothing);
        expect(find.text('New Goal'), findsNothing);
        expect(find.text('+ Transfer'), findsNothing);

        // Exactly ONE entrypoint for each primary action.
        expect(find.text('Add Savings'), findsOneWidget);
        expect(find.text('Withdraw'), findsOneWidget);
        expect(find.text('Create Goal'), findsOneWidget);

        // Reconciled breakdown: Total = 2.5M, Allocated = 500k, Unallocated = 2.0M.
        expect(find.text('Rp 2.500.000'), findsOneWidget);
        expect(
          find.text('Allocated: Rp 500.000 · Unallocated: Rp 2.000.000'),
          findsOneWidget,
        );

        final goalCard = find.byKey(ValueKey('savings-goal-card-$goalId'));
        await tester.ensureVisible(goalCard);
        await tester.tap(goalCard);
        await tester.pumpAndSettle();
        expect(find.byType(SavingsGoalDetailPage), findsOneWidget);

        // Delete Goal via overflow menu -> confirmation displays allocated amount ->
        // releases Rp 500,000 to unallocated while keeping Total Savings = Rp 2,500,000!
        await tester.tap(
          find.byKey(const ValueKey('goal-detail-overflow-menu')),
        );
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(const ValueKey('goal-detail-delete-menu-item')),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const ValueKey('delete-savings-goal-dialog')),
          findsOneWidget,
        );
        expect(find.textContaining('Rp 500.000'), findsWidgets);

        await tester.tap(
          find.byKey(const ValueKey('delete-goal-confirm-button')),
        );
        await tester.pumpAndSettle();

        // Back on SavingsPage: goal removed, Total Savings still Rp 2,500,000, Unallocated = Rp 2,500,000!
        expect(find.byType(SavingsPage), findsOneWidget);
        expect(goalCard, findsNothing);
        expect(
          find.text('Allocated: Rp 0 · Unallocated: Rp 2.500.000'),
          findsOneWidget,
        );
        expect(
          await savingsRepo.computeAvailableWalletBalance(savingsWalletId),
          2500000,
        );

        await tester.pump(const Duration(seconds: 4));
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  });
}
