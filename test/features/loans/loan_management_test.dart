import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show Value, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/features/backup/application/pulse_local_backup_service.dart';
import 'package:myfinance/features/backup/domain/pulse_backup_crypto.dart';
import 'package:myfinance/features/dashboard/data/dashboard_summary_provider.dart';
import 'package:myfinance/features/insights/domain/financial_health_calculator.dart';
import 'package:myfinance/features/insights/domain/insights_calculator.dart';
import 'package:myfinance/features/loans/application/loan_reminder_scheduler.dart';
import 'package:myfinance/features/loans/data/loan_provider.dart';
import 'package:myfinance/features/loans/data/loan_repository.dart';
import 'package:myfinance/features/loans/domain/loan_models.dart';
import 'package:myfinance/features/loans/presentation/pages/loan_detail_page.dart';
import 'package:myfinance/features/loans/presentation/pages/loans_page.dart';
import 'package:myfinance/features/loans/presentation/widgets/outstanding_loans_card.dart';
import 'package:myfinance/features/transactions/data/transaction_repository.dart';
import 'package:myfinance/features/wallets/data/transfer_repository.dart';
import 'package:myfinance/features/wallets/data/wallet_provider.dart';
import 'package:myfinance/features/wallets/data/wallet_repository.dart';

class _FakeLoanReminderScheduler implements LoanReminderScheduler {
  final Map<int, LoanDetails> activeSchedules = <int, LoanDetails>{};
  final List<int> scheduledLoanIds = <int>[];
  final List<int> cancelledLoanIds = <int>[];
  int resyncCallCount = 0;

  @override
  Future<bool> scheduleForLoan(LoanDetails details, {DateTime? now}) async {
    activeSchedules.remove(details.loan.id);
    if (details.isSettled ||
        details.isVoided ||
        !details.loan.reminderEnabled ||
        details.loan.reminderDateTime == null) {
      cancelledLoanIds.add(details.loan.id);
      return false;
    }
    activeSchedules[details.loan.id] = details;
    scheduledLoanIds.add(details.loan.id);
    return true;
  }

  @override
  Future<void> cancelForLoan(int loanId) async {
    activeSchedules.remove(loanId);
    cancelledLoanIds.add(loanId);
  }

  @override
  Future<void> resyncAll(List<LoanDetails> loans, {DateTime? now}) async {
    resyncCallCount++;
    for (final loan in loans) {
      if (loan.isSettled ||
          loan.isVoided ||
          !loan.loan.reminderEnabled ||
          loan.loan.reminderDateTime == null) {
        await cancelForLoan(loan.loan.id);
      } else {
        await scheduleForLoan(loan, now: now);
      }
    }
  }
}

/// Helper to await the next emitted data value from a Riverpod 3 StreamProvider
/// or AsyncValue provider while keeping an active listener alive.
Future<T> _waitFor<T>(
  ProviderContainer container,
  ProviderListenable<AsyncValue<T>> provider, {
  bool Function(T value)? predicate,
}) async {
  final completer = Completer<T>();
  final sub = container.listen<AsyncValue<T>>(provider, (prev, next) {
    if (completer.isCompleted) return;
    next.whenData((value) {
      if (predicate == null || predicate(value)) {
        completer.complete(value);
      }
    });
  }, fireImmediately: true);

  try {
    return await completer.future.timeout(const Duration(seconds: 5));
  } finally {
    sub.close();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('Loan Management — Creation & Validation', () {
    late AppDatabase db;
    late _FakeLoanReminderScheduler scheduler;
    late LoanRepository loanRepo;
    late WalletRepository walletRepo;
    late int cashWalletId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _FakeLoanReminderScheduler();
      loanRepo = LoanRepository(db, reminderScheduler: scheduler);
      walletRepo = WalletRepository(db);

      final defaultWallet = (await db.select(db.wallets).get()).single;
      cashWalletId = defaultWallet.id;
      await walletRepo.updateWallet(
        id: cashWalletId,
        name: 'Cash',
        type: 'cash',
        currentBalance: 1000000,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'creates a valid loan with optional fields and trims inputs',
      () async {
        final loanDate = DateTime(2026, 12, 10, 10, 0);
        final dueDate = DateTime(2026, 12, 25, 10, 0);
        final reminderAt = DateTime(2026, 12, 24, 9, 0);

        final loanId = await loanRepo.createLoan(
          borrowerName: '  Raka Pratama  ',
          amount: 300000,
          sourceWalletId: cashWalletId,
          loanDate: loanDate,
          dueDate: dueDate,
          note: '  Bantu bayar kos  ',
          reminderEnabled: true,
          reminderDateTime: reminderAt,
          reminderRecurrence: LoanReminderRecurrence.weekly,
        );

        final saved = await (db.select(
          db.loans,
        )..where((l) => l.id.equals(loanId))).getSingle();
        expect(saved.borrowerName, 'Raka Pratama');
        expect(saved.amount, 300000);
        expect(saved.sourceWalletId, cashWalletId);
        expect(saved.note, 'Bantu bayar kos');
        expect(saved.reminderEnabled, isTrue);
        expect(saved.reminderRecurrence, 'weekly');
        expect(scheduler.activeSchedules.containsKey(loanId), isTrue);
      },
    );

    test(
      'rejects invalid borrower, amount, dates, wallet, and insufficient balance',
      () async {
        final loanDate = DateTime(2026, 12, 10, 10, 0);

        // Empty borrower
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: '   ',
            amount: 100000,
            sourceWalletId: cashWalletId,
            loanDate: loanDate,
          ),
          throwsArgumentError,
        );

        // Zero and negative amount
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: 'Budi',
            amount: 0,
            sourceWalletId: cashWalletId,
            loanDate: loanDate,
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: 'Budi',
            amount: -50000,
            sourceWalletId: cashWalletId,
            loanDate: loanDate,
          ),
          throwsArgumentError,
        );

        // Insufficient balance (> Rp 1,000,000)
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: 'Budi',
            amount: 1000001,
            sourceWalletId: cashWalletId,
            loanDate: loanDate,
          ),
          throwsArgumentError,
        );

        // Non-existent wallet
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: 'Budi',
            amount: 50000,
            sourceWalletId: 99999,
            loanDate: loanDate,
          ),
          throwsArgumentError,
        );

        // Archived wallet
        final archivedId = await walletRepo.addWallet(
          name: 'Old Bank',
          type: 'bank',
          initialBalance: 500000,
        );
        await (db.update(db.wallets)..where((w) => w.id.equals(archivedId)))
            .write(const WalletsCompanion(isArchived: Value(true)));
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: 'Budi',
            amount: 50000,
            sourceWalletId: archivedId,
            loanDate: loanDate,
          ),
          throwsStateError,
        );

        // Due date before loan date
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: 'Budi',
            amount: 50000,
            sourceWalletId: cashWalletId,
            loanDate: loanDate,
            dueDate: DateTime(2026, 12, 9),
          ),
          throwsArgumentError,
        );

        // Reminder enabled without timestamp
        await expectLater(
          () => loanRepo.createLoan(
            borrowerName: 'Budi',
            amount: 50000,
            sourceWalletId: cashWalletId,
            loanDate: loanDate,
            reminderEnabled: true,
            reminderDateTime: null,
          ),
          throwsArgumentError,
        );

        // Confirm zero loans were created after all rejected attempts.
        expect(await db.select(db.loans).get(), isEmpty);
      },
    );
  });

  group('Loan Management — Accounting & Multi-Wallet Integrity', () {
    late AppDatabase db;
    late _FakeLoanReminderScheduler scheduler;
    late ProviderContainer container;
    late LoanRepository loanRepo;
    late WalletRepository walletRepo;
    late TransferRepository transferRepo;
    late int walletAId;
    late int walletBId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _FakeLoanReminderScheduler();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          loanReminderSchedulerProvider.overrideWithValue(scheduler),
        ],
      );
      loanRepo = container.read(loanRepositoryProvider);
      walletRepo = WalletRepository(db);
      transferRepo = TransferRepository(db);

      final defaultWallet = (await db.select(db.wallets).get()).single;
      walletAId = defaultWallet.id;
      await walletRepo.updateWallet(
        id: walletAId,
        name: 'Wallet A',
        type: 'bank',
        currentBalance: 1000000,
      );
      walletBId = await walletRepo.addWallet(
        name: 'Wallet B',
        type: 'e_wallet',
        initialBalance: 500000,
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test(
      'follows exact accounting rules: lending reduces wallet balance, repayments restore it, and ordinary income/expense stay Rp 0',
      () async {
        final date = DateTime(2026, 12, 10, 11, 0);

        // Step 1: Lend Rp 300,000 from Wallet A (initial Rp 1,000,000)
        final loanId = await loanRepo.createLoan(
          borrowerName: 'Dimas',
          amount: 300000,
          sourceWalletId: walletAId,
          loanDate: date,
        );

        var balances = await _waitFor<List<WalletBalance>>(
          container,
          walletBalancesProvider,
          predicate: (list) => list.any(
            (wb) => wb.wallet.id == walletAId && wb.balance == 700000,
          ),
        );
        expect(
          balances.singleWhere((wb) => wb.wallet.id == walletAId).balance,
          700000,
        );
        expect(
          balances.singleWhere((wb) => wb.wallet.id == walletBId).balance,
          500000,
        );

        var dashboard = await _waitFor<DashboardSummary>(
          container,
          dashboardSummaryProvider,
          predicate: (s) => s.totalBalance == 1200000,
        );
        expect(dashboard.totalBalance, 1200000); // 700k + 500k
        expect(dashboard.totalIncome, 0);
        expect(dashboard.totalExpense, 0);

        var overview = await _waitFor<LoansOverviewSummary>(
          container,
          loansOverviewProvider,
          predicate: (o) => o.totalOutstanding == 300000,
        );
        expect(overview.totalLent, 300000);
        expect(overview.totalRepaid, 0);
        expect(overview.totalOutstanding, 300000);
        expect(overview.activeCount, 1);

        // Step 2: Partial repayment Rp 100,000 into Wallet A
        await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: walletAId,
          amount: 100000,
          repaymentDate: DateTime(2026, 12, 12, 15, 0),
        );

        balances = await _waitFor<List<WalletBalance>>(
          container,
          walletBalancesProvider,
          predicate: (list) => list.any(
            (wb) => wb.wallet.id == walletAId && wb.balance == 800000,
          ),
        );
        expect(
          balances.singleWhere((wb) => wb.wallet.id == walletAId).balance,
          800000,
        );

        overview = await _waitFor<LoansOverviewSummary>(
          container,
          loansOverviewProvider,
          predicate: (o) => o.totalOutstanding == 200000,
        );
        expect(overview.totalRepaid, 100000);
        expect(overview.totalOutstanding, 200000);
        expect(overview.loans.single.status, LoanStatus.partiallyRepaid);

        dashboard = await _waitFor<DashboardSummary>(
          container,
          dashboardSummaryProvider,
          predicate: (s) => s.totalBalance == 1300000,
        );
        expect(dashboard.totalIncome, 0);
        expect(dashboard.totalExpense, 0);

        // Step 3: Final repayment Rp 200,000 into Wallet A
        await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: walletAId,
          amount: 200000,
          repaymentDate: DateTime(2026, 12, 15, 16, 0),
        );

        balances = await _waitFor<List<WalletBalance>>(
          container,
          walletBalancesProvider,
          predicate: (list) => list.any(
            (wb) => wb.wallet.id == walletAId && wb.balance == 1000000,
          ),
        );
        expect(
          balances.singleWhere((wb) => wb.wallet.id == walletAId).balance,
          1000000,
        );

        overview = await _waitFor<LoansOverviewSummary>(
          container,
          loansOverviewProvider,
          predicate: (o) => o.totalOutstanding == 0 && o.settledCount == 1,
        );
        expect(overview.totalLent, 300000);
        expect(overview.totalRepaid, 300000);
        expect(overview.totalOutstanding, 0);
        expect(overview.activeCount, 0);
        expect(overview.settledCount, 1);
        expect(overview.loans.single.status, LoanStatus.settled);

        dashboard = await _waitFor<DashboardSummary>(
          container,
          dashboardSummaryProvider,
          predicate: (s) => s.totalBalance == 1500000,
        );
        expect(dashboard.totalIncome, 0);
        expect(dashboard.totalExpense, 0);

        // Verify zero ordinary transactions were fabricated.
        expect(await db.select(db.transactions).get(), isEmpty);
      },
    );

    test(
      'supports multi-wallet repayment (lend from A, repay into B & A) and coexists with transfers',
      () async {
        // Existing transfer between wallets: A -> B Rp 200,000
        await transferRepo.addTransfer(
          sourceWalletId: walletAId,
          destinationWalletId: walletBId,
          amount: 200000,
          transferDate: DateTime(2026, 12, 5, 9, 0),
        );
        // Now A = 800,000, B = 700,000, Combined = 1,500,000

        // Lend Rp 300,000 from Wallet A -> A = 500,000, B = 700,000
        final loanId = await loanRepo.createLoan(
          borrowerName: 'Siti',
          amount: 300000,
          sourceWalletId: walletAId,
          loanDate: DateTime(2026, 12, 6, 10, 0),
        );

        // Repay Rp 150,000 into Wallet B -> A = 500,000, B = 850,000
        await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: walletBId,
          amount: 150000,
          repaymentDate: DateTime(2026, 12, 8, 10, 0),
        );

        // Repay Rp 150,000 into Wallet A -> A = 650,000, B = 850,000
        await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: walletAId,
          amount: 150000,
          repaymentDate: DateTime(2026, 12, 9, 10, 0),
        );

        final balances = await _waitFor<List<WalletBalance>>(
          container,
          walletBalancesProvider,
          predicate: (list) =>
              list.any(
                (wb) => wb.wallet.id == walletAId && wb.balance == 650000,
              ) &&
              list.any(
                (wb) => wb.wallet.id == walletBId && wb.balance == 850000,
              ),
        );
        final wbA = balances.singleWhere((wb) => wb.wallet.id == walletAId);
        final wbB = balances.singleWhere((wb) => wb.wallet.id == walletBId);
        expect(wbA.balance, 650000);
        expect(wbB.balance, 850000);
        expect(wbA.balance + wbB.balance, 1500000);

        // Editing Wallet A's manual balance must reconcile loan movements too!
        await walletRepo.updateWallet(
          id: walletAId,
          name: 'Wallet A',
          type: 'bank',
          currentBalance: 700000,
        );
        final updatedBalances = await _waitFor<List<WalletBalance>>(
          container,
          walletBalancesProvider,
          predicate: (list) => list.any(
            (wb) => wb.wallet.id == walletAId && wb.balance == 700000,
          ),
        );
        expect(
          updatedBalances
              .singleWhere((wb) => wb.wallet.id == walletAId)
              .balance,
          700000,
        );
      },
    );

    test(
      'rejects overpayment, supports editing & voiding repayments, and safely voids loans',
      () async {
        final loanId = await loanRepo.createLoan(
          borrowerName: 'Andi',
          amount: 400000,
          sourceWalletId: walletAId,
          loanDate: DateTime(2026, 12, 10),
          reminderEnabled: true,
          reminderDateTime: DateTime(2026, 12, 20, 9, 0),
        );

        // Zero & negative repayment rejected
        await expectLater(
          () => loanRepo.recordRepayment(
            loanId: loanId,
            destinationWalletId: walletAId,
            amount: 0,
            repaymentDate: DateTime(2026, 12, 11),
          ),
          throwsArgumentError,
        );
        await expectLater(
          () => loanRepo.recordRepayment(
            loanId: loanId,
            destinationWalletId: walletAId,
            amount: -10000,
            repaymentDate: DateTime(2026, 12, 11),
          ),
          throwsArgumentError,
        );

        // Overpayment rejected without modifying balances
        await expectLater(
          () => loanRepo.recordRepayment(
            loanId: loanId,
            destinationWalletId: walletAId,
            amount: 450000,
            repaymentDate: DateTime(2026, 12, 11),
          ),
          throwsArgumentError,
        );
        var balances = await _waitFor<List<WalletBalance>>(
          container,
          walletBalancesProvider,
          predicate: (list) => list.any(
            (wb) => wb.wallet.id == walletAId && wb.balance == 600000,
          ),
        );
        expect(
          balances.singleWhere((wb) => wb.wallet.id == walletAId).balance,
          600000,
        );

        // Record partial repayment Rp 150,000 into Wallet B
        final repaymentId = await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: walletBId,
          amount: 150000,
          repaymentDate: DateTime(2026, 12, 11),
        );

        // Cannot edit loan principal below already repaid amount (150k)
        await expectLater(
          () => loanRepo.updateLoan(
            loanId: loanId,
            borrowerName: 'Andi',
            amount: 100000,
            sourceWalletId: walletAId,
            loanDate: DateTime(2026, 12, 10),
          ),
          throwsArgumentError,
        );

        // Edit repayment to Rp 250,000 into Wallet A
        await loanRepo.updateRepayment(
          repaymentId: repaymentId,
          destinationWalletId: walletAId,
          amount: 250000,
          repaymentDate: DateTime(2026, 12, 12),
          note: 'Adjusted',
        );

        balances = await _waitFor<List<WalletBalance>>(
          container,
          walletBalancesProvider,
          predicate: (list) =>
              list.any(
                (wb) => wb.wallet.id == walletAId && wb.balance == 850000,
              ) &&
              list.any(
                (wb) => wb.wallet.id == walletBId && wb.balance == 500000,
              ),
        );
        expect(
          balances.singleWhere((wb) => wb.wallet.id == walletAId).balance,
          850000,
        );
        expect(
          balances.singleWhere((wb) => wb.wallet.id == walletBId).balance,
          500000,
        );

        // Void repayment -> Wallet A returns to 600,000, audit record remains
        await loanRepo.voidRepayment(repaymentId);
        balances = await _waitFor<List<WalletBalance>>(
          container,
          walletBalancesProvider,
          predicate: (list) => list.any(
            (wb) => wb.wallet.id == walletAId && wb.balance == 600000,
          ),
        );
        expect(
          balances.singleWhere((wb) => wb.wallet.id == walletAId).balance,
          600000,
        );
        final allRepayments = await db.select(db.loanRepayments).get();
        expect(allRepayments, hasLength(1));
        expect(allRepayments.single.isVoided, isTrue);

        // Void entire loan -> Wallet A restored to full Rp 1,000,000, reminder cancelled
        await loanRepo.voidLoan(loanId);
        balances = await _waitFor<List<WalletBalance>>(
          container,
          walletBalancesProvider,
          predicate: (list) => list.any(
            (wb) => wb.wallet.id == walletAId && wb.balance == 1000000,
          ),
        );
        expect(
          balances.singleWhere((wb) => wb.wallet.id == walletAId).balance,
          1000000,
        );
        expect(scheduler.activeSchedules.containsKey(loanId), isFalse);
        expect(scheduler.cancelledLoanIds, contains(loanId));
      },
    );
  });

  group('Loan Management — Status Derivation & Reminders', () {
    test(
      'derives Active, Partially Repaid, Overdue, and Settled accurately',
      () {
        final baseDate = DateTime(2026, 12, 1);
        final pastDue = DateTime(2026, 12, 10);
        final futureDue = DateTime(2026, 12, 25);
        final referenceDay = DateTime(2026, 12, 15, 14, 0);

        LoanEntry makeLoan({
          required int id,
          required int amount,
          DateTime? dueDate,
        }) => LoanEntry(
          id: id,
          borrowerName: 'User $id',
          amount: amount,
          sourceWalletId: 1,
          loanDate: baseDate,
          dueDate: dueDate,
          note: null,
          reminderEnabled: false,
          reminderDateTime: null,
          reminderRecurrence: 'once',
          isVoided: false,
          createdAt: baseDate,
          updatedAt: baseDate,
        );

        LoanRepaymentEntry makeRepayment(int id, int loanId, int amount) =>
            LoanRepaymentEntry(
              id: id,
              loanId: loanId,
              destinationWalletId: 1,
              amount: amount,
              repaymentDate: DateTime(2026, 12, 5),
              note: null,
              isVoided: false,
              createdAt: DateTime(2026, 12, 5),
            );

        // 1. Active (no repayment, due in future)
        final active = LoanCalculator.buildDetails(
          makeLoan(id: 1, amount: 200000, dueDate: futureDue),
          const [],
          referenceDate: referenceDay,
        );
        expect(active.status, LoanStatus.active);
        expect(active.isOverdue, isFalse);

        // 2. Partially repaid (not past due)
        final partial = LoanCalculator.buildDetails(
          makeLoan(id: 2, amount: 200000, dueDate: futureDue),
          [makeRepayment(1, 2, 50000)],
          referenceDate: referenceDay,
        );
        expect(partial.status, LoanStatus.partiallyRepaid);
        expect(partial.outstandingAmount, 150000);
        expect(partial.isPartiallyRepaid, isTrue);

        // 3. Overdue (unsettled past due, even with partial repayment)
        final overduePartial = LoanCalculator.buildDetails(
          makeLoan(id: 3, amount: 200000, dueDate: pastDue),
          [makeRepayment(2, 3, 50000)],
          referenceDate: referenceDay,
        );
        expect(overduePartial.status, LoanStatus.overdue);
        expect(overduePartial.isOverdue, isTrue);
        expect(overduePartial.isPartiallyRepaid, isTrue);

        // 4. Settled NEVER remains overdue even when dueDate is in the past
        final settledPastDue = LoanCalculator.buildDetails(
          makeLoan(id: 4, amount: 200000, dueDate: pastDue),
          [makeRepayment(3, 4, 200000)],
          referenceDate: referenceDay,
        );
        expect(settledPastDue.status, LoanStatus.settled);
        expect(settledPastDue.isSettled, isTrue);
        expect(settledPastDue.isOverdue, isFalse);
        expect(settledPastDue.outstandingAmount, 0);
      },
    );

    test(
      'computes next reminder times for once/daily/weekly/monthly and keeps notification privacy',
      () {
        final now = DateTime(2026, 1, 31, 10, 0);

        // Once in future -> kept; once in past -> null
        expect(
          computeNextLoanReminderTime(
            configuredDateTime: DateTime(2026, 2, 1, 9, 0),
            recurrence: LoanReminderRecurrence.once,
            now: now,
          ),
          DateTime(2026, 2, 1, 9, 0),
        );
        expect(
          computeNextLoanReminderTime(
            configuredDateTime: DateTime(2026, 1, 31, 9, 0),
            recurrence: LoanReminderRecurrence.once,
            now: now,
          ),
          isNull,
        );

        // Daily past today's time -> tomorrow same hour/minute
        expect(
          computeNextLoanReminderTime(
            configuredDateTime: DateTime(2026, 1, 15, 8, 30),
            recurrence: LoanReminderRecurrence.daily,
            now: now,
          ),
          DateTime(2026, 2, 1, 8, 30),
        );

        // Weekly rolls forward to next matching weekday
        final nextWeekly = computeNextLoanReminderTime(
          configuredDateTime: DateTime(2026, 1, 24, 9, 0), // Saturday
          recurrence: LoanReminderRecurrence.weekly,
          now: now, // Saturday 10:00
        );
        expect(nextWeekly, DateTime(2026, 2, 7, 9, 0));

        // Monthly clamps Jan 31 -> Feb 28 in non-leap year 2026
        final nextMonthly = computeNextLoanReminderTime(
          configuredDateTime: DateTime(2026, 1, 31, 8, 0),
          recurrence: LoanReminderRecurrence.monthly,
          now: now,
        );
        expect(nextMonthly, DateTime(2026, 2, 28, 8, 0));

        // Notification privacy & ID namespace checks
        expect(
          AndroidLoanReminderScheduler.buildNotificationTitle(),
          'Loan Reminder',
        );
        final body = AndroidLoanReminderScheduler.buildNotificationBody('Budi');
        expect(body, contains('Budi'));
        expect(body, isNot(contains('Rp')));
        expect(body, isNot(contains('300')));
        expect(AndroidLoanReminderScheduler.notificationIdForLoan(42), 2000042);
      },
    );

    test(
      'auto-cancels reminders on settlement and resyncs accurately after restart',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        final scheduler = _FakeLoanReminderScheduler();
        final loanRepo = LoanRepository(db, reminderScheduler: scheduler);
        final walletRepo = WalletRepository(db);

        try {
          final walletId = (await db.select(db.wallets).get()).single.id;
          await walletRepo.updateWallet(
            id: walletId,
            name: 'Cash',
            type: 'cash',
            currentBalance: 2000000,
          );

          final activeLoanId = await loanRepo.createLoan(
            borrowerName: 'Nina',
            amount: 250000,
            sourceWalletId: walletId,
            loanDate: DateTime(2026, 12, 10),
            reminderEnabled: true,
            reminderDateTime: DateTime(2026, 12, 20, 9, 0),
            reminderRecurrence: LoanReminderRecurrence.daily,
          );
          final toSettleId = await loanRepo.createLoan(
            borrowerName: 'Fajar',
            amount: 150000,
            sourceWalletId: walletId,
            loanDate: DateTime(2026, 12, 10),
            reminderEnabled: true,
            reminderDateTime: DateTime(2026, 12, 21, 9, 0),
          );

          expect(
            scheduler.activeSchedules.keys,
            containsAll([activeLoanId, toSettleId]),
          );

          // Reschedule activeLoanId reminder without leaving duplicates
          await loanRepo.updateReminder(
            loanId: activeLoanId,
            enabled: true,
            reminderDateTime: DateTime(2026, 12, 22, 14, 30),
            recurrence: LoanReminderRecurrence.weekly,
          );
          expect(
            scheduler.activeSchedules[activeLoanId]!.reminderRecurrence,
            LoanReminderRecurrence.weekly,
          );

          // Full repayment on toSettleId must auto-cancel reminder & disable flag
          await loanRepo.recordRepayment(
            loanId: toSettleId,
            destinationWalletId: walletId,
            amount: 150000,
            repaymentDate: DateTime(2026, 12, 12),
          );
          expect(scheduler.activeSchedules.containsKey(toSettleId), isFalse);
          final settledRow = await (db.select(
            db.loans,
          )..where((l) => l.id.equals(toSettleId))).getSingle();
          expect(settledRow.reminderEnabled, isFalse);

          // Simulate restart: wipe in-memory scheduler state and resync
          scheduler.activeSchedules.clear();
          await loanRepo.resyncAllReminders();
          expect(scheduler.resyncCallCount, 1);
          expect(scheduler.activeSchedules.keys, [activeLoanId]);
        } finally {
          await db.close();
        }
      },
    );
  });

  group('Loan Management — Cross-Screen Financial Consistency', () {
    test(
      'Dashboard, Insights, and Financial Health reflect loans in cash balance without distorting income or expenses',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        final scheduler = _FakeLoanReminderScheduler();
        final loanRepo = LoanRepository(db, reminderScheduler: scheduler);
        final walletRepo = WalletRepository(db);
        final txRepo = TransactionRepository(db);

        try {
          final walletId = (await db.select(db.wallets).get()).single.id;
          await walletRepo.updateWallet(
            id: walletId,
            name: 'Main',
            type: 'bank',
            currentBalance: 1000000,
          );
          await (db.update(db.wallets)..where((w) => w.id.equals(walletId)))
              .write(WalletsCompanion(createdAt: Value(DateTime(2026, 11, 1))));

          // Ordinary income Rp 500,000 and expense Rp 200,000 in Dec 2026
          await txRepo.addTransaction(
            title: 'Freelance',
            amount: 500000,
            type: 'income',
            category: 'Salary',
            transactionDate: DateTime(2026, 12, 2, 10, 0),
            walletId: walletId,
          );
          await txRepo.addTransaction(
            title: 'Groceries',
            amount: 200000,
            type: 'expense',
            category: 'Food',
            transactionDate: DateTime(2026, 12, 4, 12, 0),
            walletId: walletId,
          );

          // Lend Rp 300,000 on Dec 10 and receive Rp 100,000 repayment on Dec 15
          final loanId = await loanRepo.createLoan(
            borrowerName: 'Bagas',
            amount: 300000,
            sourceWalletId: walletId,
            loanDate: DateTime(2026, 12, 10, 10, 0),
          );
          await loanRepo.recordRepayment(
            loanId: loanId,
            destinationWalletId: walletId,
            amount: 100000,
            repaymentDate: DateTime(2026, 12, 15, 10, 0),
          );

          // Expected wallet cash balance:
          // 1,000,000 + 500,000 - 200,000 - 300,000 + 100,000 = 1,100,000
          final wallets = await db.select(db.wallets).get();
          final transactions = await db.select(db.transactions).get();
          final transfers = await db.select(db.transfers).get();
          final loans = await db.select(db.loans).get();
          final repayments = await db.select(db.loanRepayments).get();

          final insights = InsightsCalculator.calculate(
            transactions,
            wallets: wallets,
            transfers: transfers,
            loans: loans,
            loanRepayments: repayments,
            referenceDate: DateTime(2026, 12, 28),
          );

          expect(insights.totalIncome, 500000);
          expect(insights.totalExpense, 200000);
          expect(insights.netCashFlow, 300000);
          expect(insights.openingBalance, 1000000);
          expect(insights.closingBalance, 1100000);

          final health = FinancialHealthCalculator.calculate(
            totalIncome: insights.totalIncome,
            totalExpense: insights.totalExpense,
            totalBudget: 400000,
            budgetedExpense: 200000,
          );
          expect(health.totalIncome, 500000);
          expect(health.totalExpense, 200000);
          expect(health.netCashFlow, 300000);
          expect(health.savingsRate, closeTo(60.0, 0.01));
          expect(health.budgetUtilization, closeTo(50.0, 0.01));
        } finally {
          await db.close();
        }
      },
    );
  });

  group('Loan Management — Local Backup & Restore Compatibility', () {
    test(
      'exports & restores loans and repayments accurately, and remains compatible with legacy backups lacking loan tables',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final tempDir = await Directory.systemTemp.createTemp(
          'pulse_loan_backup_test_',
        );

        final sourceDb = AppDatabase.forTesting(NativeDatabase.memory());
        final targetDb = AppDatabase.forTesting(NativeDatabase.memory());
        final legacyTargetDb = AppDatabase.forTesting(NativeDatabase.memory());

        try {
          final walletRepo = WalletRepository(sourceDb);
          final loanRepo = LoanRepository(
            sourceDb,
            reminderScheduler: _FakeLoanReminderScheduler(),
          );

          final walletId =
              (await sourceDb.select(sourceDb.wallets).get()).single.id;
          await walletRepo.updateWallet(
            id: walletId,
            name: 'Cash',
            type: 'cash',
            currentBalance: 1000000,
          );

          final loanId = await loanRepo.createLoan(
            borrowerName: 'Tono',
            amount: 400000,
            sourceWalletId: walletId,
            loanDate: DateTime(2026, 12, 10, 9, 0),
            dueDate: DateTime(2026, 12, 30, 9, 0),
            note: 'Pinjam modal',
            reminderEnabled: true,
            reminderDateTime: DateTime(2026, 12, 29, 8, 0),
            reminderRecurrence: LoanReminderRecurrence.weekly,
          );
          await loanRepo.recordRepayment(
            loanId: loanId,
            destinationWalletId: walletId,
            amount: 150000,
            repaymentDate: DateTime(2026, 12, 15, 11, 0),
            note: 'Cicilan 1',
          );

          final fastCrypto = PulseBackupCrypto(pbkdf2Iterations: 1000);
          final sourceBackupService = PulseLocalBackupService(
            sourceDb,
            crypto: fastCrypto,
            backupDirectoryResolver: () async => tempDir,
          );
          final backupResult = await sourceBackupService.createEncryptedBackup(
            passphrase: 'strong-passphrase-123',
          );

          // Restore into fresh target database
          final targetBackupService = PulseLocalBackupService(
            targetDb,
            crypto: fastCrypto,
            backupDirectoryResolver: () async => tempDir,
          );
          await targetBackupService.restoreFromBackup(
            file: backupResult.file,
            passphrase: 'strong-passphrase-123',
          );

          final restoredLoans = await targetDb.select(targetDb.loans).get();
          final restoredRepayments = await targetDb
              .select(targetDb.loanRepayments)
              .get();
          expect(restoredLoans, hasLength(1));
          expect(restoredLoans.single.borrowerName, 'Tono');
          expect(restoredLoans.single.amount, 400000);
          expect(restoredLoans.single.reminderRecurrence, 'weekly');
          expect(restoredRepayments, hasLength(1));
          expect(restoredRepayments.single.amount, 150000);

          // Verify wallet balance after restore matches 1,000,000 - 400,000 + 150,000 = 750,000
          final container = ProviderContainer(
            overrides: [appDatabaseProvider.overrideWithValue(targetDb)],
          );
          try {
            final balances = await _waitFor<List<WalletBalance>>(
              container,
              walletBalancesProvider,
              predicate: (list) => list.isNotEmpty,
            );
            expect(balances.single.balance, 750000);
          } finally {
            container.dispose();
          }

          // Backward compatibility: legacy plain JSON backup without loans/loan_repayments
          final legacyFile = File(
            '${tempDir.path}${Platform.pathSeparator}PULSE_Backup.json',
          );
          await legacyFile.writeAsString(
            jsonEncode({
              'format': 'pulse_database_backup',
              'version': 1,
              'data': {
                'wallets': [
                  {
                    'id': 1,
                    'name': 'Legacy Cash',
                    'type': 'cash',
                    'initialBalance': 500000,
                    'isArchived': false,
                    'createdAt': DateTime(2026, 12, 1).toIso8601String(),
                  },
                ],
                'transactions': <Object>[],
                'budgets': <Object>[],
                'transfers': <Object>[],
                'mika_memories': <Object>[],
                'mika_conversations': <Object>[],
                'mika_conversation_messages': <Object>[],
                'app_notifications': <Object>[],
                'app_profiles': [
                  {
                    'id': 1,
                    'displayName': 'Odi',
                    'updatedAt': DateTime(2026, 12, 1).toIso8601String(),
                  },
                ],
              },
            }),
          );

          final legacyRestoreService = PulseLocalBackupService(
            legacyTargetDb,
            backupDirectoryResolver: () async => tempDir,
          );
          await legacyRestoreService.restoreFromBackup(file: legacyFile);

          expect(
            (await legacyTargetDb.select(legacyTargetDb.wallets).get())
                .single
                .name,
            'Legacy Cash',
          );
          expect(
            await legacyTargetDb.select(legacyTargetDb.loans).get(),
            isEmpty,
          );
          expect(
            await legacyTargetDb.select(legacyTargetDb.loanRepayments).get(),
            isEmpty,
          );
        } finally {
          await sourceDb.close();
          await targetDb.close();
          await legacyTargetDb.close();
          if (await tempDir.exists()) {
            await tempDir.delete(recursive: true);
          }
        }
      },
    );
  });

  group('Loan Management — UI Rendering (Light & Dark Themes)', () {
    for (final presetId in [PulseThemeId.oceanMist, PulseThemeId.midnight]) {
      testWidgets(
        'renders OutstandingLoansCard, LoansPage, and LoanDetailPage cleanly in ${presetId.name}',
        (tester) async {
          final db = AppDatabase.forTesting(NativeDatabase.memory());
          final scheduler = _FakeLoanReminderScheduler();
          final walletRepo = WalletRepository(db);
          final loanRepo = LoanRepository(db, reminderScheduler: scheduler);

          final walletId = (await db.select(db.wallets).get()).single.id;
          await walletRepo.updateWallet(
            id: walletId,
            name: 'Main Bank',
            type: 'bank',
            currentBalance: 2000000,
          );
          final now = DateTime.now();
          final loanId = await loanRepo.createLoan(
            borrowerName: 'Citra Dewi',
            amount: 500000,
            sourceWalletId: walletId,
            loanDate: now.subtract(const Duration(days: 5)),
            dueDate: now.add(const Duration(days: 10)),
            note: 'Pinjam laptop repair',
          );
          await loanRepo.recordRepayment(
            loanId: loanId,
            destinationWalletId: walletId,
            amount: 200000,
            repaymentDate: now.subtract(const Duration(days: 2)),
          );

          final theme = AppTheme.themeDataFor(presetId);

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                appDatabaseProvider.overrideWithValue(db),
                loanReminderSchedulerProvider.overrideWithValue(scheduler),
              ],
              child: MaterialApp(
                theme: theme,
                home: const Scaffold(
                  body: Padding(
                    padding: EdgeInsets.all(16),
                    child: OutstandingLoansCard(),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(find.text('Outstanding Loans'), findsOneWidget);
          expect(find.text('Rp 300.000'), findsOneWidget);

          // Tap card -> navigates to LoansPage
          await tester.tap(
            find.byKey(const ValueKey('home-outstanding-loans-card')),
          );
          await tester.pumpAndSettle();

          expect(find.byType(LoansPage), findsOneWidget);
          expect(find.text('Citra Dewi'), findsOneWidget);
          expect(find.text('Partially Repaid'), findsOneWidget);

          // Tap loan card -> navigates to LoanDetailPage
          await tester.tap(find.text('Citra Dewi'));
          await tester.pumpAndSettle();

          expect(find.byType(LoanDetailPage), findsOneWidget);
          expect(find.text('Record Repayment'), findsOneWidget);
          await tester.scrollUntilVisible(
            find.text('Repayment History'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('Repayment History'), findsOneWidget);

          // Dispose widget tree cleanly before closing in-memory database
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
          await db.close();
        },
      );
    }
  });
}
