import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/features/activity/data/unified_activity_provider.dart';
import 'package:myfinance/features/activity/domain/unified_activity_models.dart';
import 'package:myfinance/features/loans/application/loan_reminder_scheduler.dart';
import 'package:myfinance/features/loans/data/loan_provider.dart';
import 'package:myfinance/features/loans/data/loan_repository.dart';
import 'package:myfinance/features/loans/domain/loan_models.dart';
import 'package:myfinance/features/loans/presentation/pages/loan_detail_page.dart';
import 'package:myfinance/features/savings/data/savings_repository.dart';
import 'package:myfinance/features/transactions/data/transaction_repository.dart';
import 'package:myfinance/features/transactions/presentation/pages/activity_page.dart';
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

Future<void> _settleActivityProviders(ProviderContainer container) async {
  for (var attempt = 0; attempt < 25; attempt++) {
    final activity = container.read(unifiedActivityItemsProvider);
    final wallets = container.read(walletsProvider);
    if (activity.hasValue && wallets.hasValue) {
      await Future<void>.delayed(const Duration(milliseconds: 15));
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 15));
  }
}

void main() {
  group('Unified Activity Coverage, Exclusions & Lifecycle', () {
    late AppDatabase db;
    late WalletRepository walletRepo;
    late TransferRepository transferRepo;
    late TransactionRepository txRepo;
    late LoanRepository loanRepo;
    late SavingsRepository savingsRepo;
    late int cashWalletId;
    late int bankWalletId;
    late int savingsWalletAId;
    late int savingsWalletBId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      walletRepo = WalletRepository(db);
      transferRepo = TransferRepository(db);
      txRepo = TransactionRepository(db);
      loanRepo = LoanRepository(
        db,
        reminderScheduler: _NoOpLoanReminderScheduler(),
      );
      savingsRepo = SavingsRepository(db);

      cashWalletId = (await db.select(db.wallets).get()).single.id;
      await walletRepo.updateWallet(
        id: cashWalletId,
        name: 'Cash Wallet',
        type: 'cash',
        currentBalance: 3000000,
        isSavingsWallet: false,
      );
      bankWalletId = await walletRepo.addWallet(
        name: 'Bank BCA',
        type: 'bank',
        initialBalance: 5000000,
        isSavingsWallet: false,
      );
      savingsWalletAId = await walletRepo.addWallet(
        name: 'Emergency Savings',
        type: 'bank',
        initialBalance: 1000000,
        isSavingsWallet: true,
      );
      savingsWalletBId = await walletRepo.addWallet(
        name: 'Holiday Savings',
        type: 'bank',
        initialBalance: 500000,
        isSavingsWallet: true,
      );
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'includes income, expense, loan disbursement, partial/full repayments, and legacy non-transfer savings while strictly excluding ALL internal transfers and wallet edits',
      () async {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day, 10, 0);

        // 1. Ordinary Income & Expense
        final incomeId = await txRepo.addTransaction(
          title: 'Monthly Salary',
          amount: 4000000,
          type: 'income',
          category: 'Salary',
          transactionDate: today.add(const Duration(minutes: 5)),
          walletId: bankWalletId,
          note: 'December payroll',
        );
        final expenseId = await txRepo.addTransaction(
          title: 'Lunch',
          amount: 75000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: today.add(const Duration(minutes: 10)),
          walletId: cashWalletId,
          note: 'Nasi Padang',
        );

        // 2. Loan Disbursement + Partial Repayment + Full Settling Repayment
        final loanId = await loanRepo.createLoan(
          borrowerName: 'Faisal',
          amount: 400000,
          sourceWalletId: bankWalletId,
          loanDate: today.add(const Duration(minutes: 15)),
          note: 'Emergency motorbike repair',
        );
        final partialRepaymentId = await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: cashWalletId,
          amount: 150000,
          repaymentDate: today.add(const Duration(minutes: 20)),
          note: 'First installment',
        );
        final fullRepaymentId = await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: bankWalletId,
          amount: 250000,
          repaymentDate: today.add(const Duration(minutes: 25)),
          note: 'Final settlement',
        );

        // 3. Excluded internal wallet-to-wallet transfers (ALL directions)
        // Standard Cash -> Bank
        await transferRepo.addTransfer(
          sourceWalletId: cashWalletId,
          destinationWalletId: bankWalletId,
          amount: 200000,
          transferDate: today.add(const Duration(minutes: 30)),
          note: 'Deposit cash',
        );
        // Main -> Savings Wallet transfer
        final goalId = await savingsRepo.createGoal(
          name: 'Emergency Fund',
          targetAmount: 3000000,
          savingsWalletId: savingsWalletAId,
        );
        await savingsRepo.contributeTransfer(
          sourceWalletId: bankWalletId,
          destinationSavingsWalletId: savingsWalletAId,
          amount: 300000,
          goalId: goalId,
          movementDate: today.add(const Duration(minutes: 35)),
        );
        // Savings Wallet -> Main Wallet transfer
        await savingsRepo.withdrawTransfer(
          sourceSavingsWalletId: savingsWalletAId,
          destinationWalletId: bankWalletId,
          amount: 100000,
          goalId: goalId,
          movementDate: today.add(const Duration(minutes: 40)),
        );
        // Savings Wallet -> Savings Wallet transfer
        await transferRepo.addTransfer(
          sourceWalletId: savingsWalletAId,
          destinationWalletId: savingsWalletBId,
          amount: 50000,
          transferDate: today.add(const Duration(minutes: 45)),
          note: 'Rebalance savings',
        );
        // Bookkeeping-only goal allocation (not a financial movement)
        await savingsRepo.allocateUnallocatedToGoal(
          goalId: goalId,
          amount: 100000,
          movementDate: today.add(const Duration(minutes: 50)),
        );

        // 4. Excluded wallet configuration edits (rename, type, savings toggle)
        await walletRepo.updateWallet(
          id: cashWalletId,
          name: 'Cash Pocket',
          type: 'cash',
          currentBalance: await savingsRepo.computeAvailableWalletBalance(
            cashWalletId,
          ),
          isSavingsWallet: false,
        );

        // 5. Legacy v10 standalone non-transfer savings movement (MUST appear)
        final legacyMovementId = await db
            .into(db.savingsMovements)
            .insert(
              SavingsMovementsCompanion.insert(
                goalId: goalId,
                walletId: savingsWalletAId,
                type: 'withdrawal',
                amount: 120000,
                movementDate: today.add(const Duration(minutes: 55)),
                isLegacyVirtual: const Value(true),
              ),
            );

        // Verify transfers table still preserves all 4 internal wallet transfers.
        final allTransfers = await transferRepo.watchTransfers().first;
        expect(allTransfers, hasLength(4));

        // Verify unified Activity projection.
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            loanReminderSchedulerProvider.overrideWithValue(
              _NoOpLoanReminderScheduler(),
            ),
          ],
        );
        addTearDown(container.dispose);
        final subA = container.listen(unifiedActivityItemsProvider, (_, _) {});
        final subW = container.listen(walletsProvider, (_, _) {});
        addTearDown(subA.close);
        addTearDown(subW.close);
        await _settleActivityProviders(container);

        final items = container.read(unifiedActivityItemsProvider).requireValue;
        expect(items.map((e) => e.id).toList(), [
          'savings_legacy:$legacyMovementId',
          'repayment:$fullRepaymentId',
          'repayment:$partialRepaymentId',
          'loan:$loanId',
          'tx:$expenseId',
          'tx:$incomeId',
        ]);

        // Verify exact semantic attributes & labels.
        final fullRepaymentItem = items.firstWhere(
          (e) => e.id == 'repayment:$fullRepaymentId',
        );
        expect(fullRepaymentItem.type, UnifiedActivityType.loanRepayment);
        expect(fullRepaymentItem.title, 'Loan Repayment');
        expect(fullRepaymentItem.subtitle, 'Faisal repaid Rp 250.000');
        expect(fullRepaymentItem.walletName, 'Bank BCA');
        expect(fullRepaymentItem.isSettledRepayment, isTrue);

        final partialRepaymentItem = items.firstWhere(
          (e) => e.id == 'repayment:$partialRepaymentId',
        );
        expect(partialRepaymentItem.isSettledRepayment, isFalse);
        expect(partialRepaymentItem.walletName, 'Cash Pocket');

        final loanItem = items.firstWhere((e) => e.id == 'loan:$loanId');
        expect(loanItem.type, UnifiedActivityType.loanDisbursement);
        expect(loanItem.subtitle, 'Lent to Faisal');

        // Verify financial accounting correctness:
        // Only ordinary Income (4,000,000) & Expense (75,000) enter totals!
        final allResult = UnifiedActivityProjector.queryAndPaginate(
          items,
          UnifiedActivityQuery(
            historyMode: UnifiedActivityHistoryMode.all,
            now: today,
          ),
        );
        expect(allResult.totalMatchingCount, 6);
        expect(allResult.totalIncome, 4000000);
        expect(allResult.totalExpense, 75000);

        // Verify each type filter independently.
        expect(
          UnifiedActivityProjector.queryAndPaginate(
            items,
            UnifiedActivityQuery(
              filter: UnifiedActivityFilter.loans,
              historyMode: UnifiedActivityHistoryMode.all,
              now: today,
            ),
          ).visibleItems.map((e) => e.id),
          ['loan:$loanId'],
        );
        expect(
          UnifiedActivityProjector.queryAndPaginate(
            items,
            UnifiedActivityQuery(
              filter: UnifiedActivityFilter.repayments,
              historyMode: UnifiedActivityHistoryMode.all,
              now: today,
            ),
          ).visibleItems.map((e) => e.id),
          ['repayment:$fullRepaymentId', 'repayment:$partialRepaymentId'],
        );

        // Search by borrower name matches loan disbursement + both repayments.
        final borrowerSearch = UnifiedActivityProjector.queryAndPaginate(
          items,
          UnifiedActivityQuery(
            historyMode: UnifiedActivityHistoryMode.all,
            searchQuery: '  faisal ',
            now: today,
          ),
        );
        expect(borrowerSearch.totalMatchingCount, 3);
        expect(borrowerSearch.totalIncome, 0);
        expect(borrowerSearch.totalExpense, 0);
      },
    );

    test(
      'editing, deleting, reversing, and voiding update Activity in real time without creating duplicates',
      () async {
        final now = DateTime.now();
        final txId = await txRepo.addTransaction(
          title: 'Coffee',
          amount: 30000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: now,
          walletId: cashWalletId,
        );
        final loanId = await loanRepo.createLoan(
          borrowerName: 'Raka',
          amount: 300000,
          sourceWalletId: bankWalletId,
          loanDate: now,
        );
        final repaymentId = await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: bankWalletId,
          amount: 100000,
          repaymentDate: now.add(const Duration(minutes: 1)),
        );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            loanReminderSchedulerProvider.overrideWithValue(
              _NoOpLoanReminderScheduler(),
            ),
          ],
        );
        addTearDown(container.dispose);
        final subA = container.listen(unifiedActivityItemsProvider, (_, _) {});
        final subW = container.listen(walletsProvider, (_, _) {});
        addTearDown(subA.close);
        addTearDown(subW.close);
        await _settleActivityProviders(container);

        expect(
          container.read(unifiedActivityItemsProvider).requireValue,
          hasLength(3),
        );

        // Edit transaction -> updates in place, zero duplicate.
        await txRepo.updateTransaction(
          id: txId,
          title: 'Iced Latte',
          amount: 45000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: now,
          walletId: cashWalletId,
        );
        await Future<void>.delayed(const Duration(milliseconds: 40));
        var items = container.read(unifiedActivityItemsProvider).requireValue;
        expect(items, hasLength(3));
        final editedTx = items.singleWhere((e) => e.id == 'tx:$txId');
        expect(editedTx.title, 'Iced Latte');
        expect(editedTx.amount, 45000);

        // Edit repayment -> updates in place, zero duplicate.
        await loanRepo.updateRepayment(
          repaymentId: repaymentId,
          destinationWalletId: cashWalletId,
          amount: 125000,
          repaymentDate: now.add(const Duration(minutes: 1)),
        );
        await Future<void>.delayed(const Duration(milliseconds: 40));
        items = container.read(unifiedActivityItemsProvider).requireValue;
        expect(items, hasLength(3));
        final editedRepayment = items.singleWhere(
          (e) => e.id == 'repayment:$repaymentId',
        );
        expect(editedRepayment.amount, 125000);
        expect(editedRepayment.subtitle, 'Raka repaid Rp 125.000');

        // Reverse repayment -> removed from Activity.
        await loanRepo.voidRepayment(repaymentId);
        await Future<void>.delayed(const Duration(milliseconds: 40));
        items = container.read(unifiedActivityItemsProvider).requireValue;
        expect(items.any((e) => e.id == 'repayment:$repaymentId'), isFalse);
        expect(items, hasLength(2));

        // Void loan -> loan disbursement removed from Activity.
        await loanRepo.voidLoan(loanId);
        await Future<void>.delayed(const Duration(milliseconds: 40));
        items = container.read(unifiedActivityItemsProvider).requireValue;
        expect(items.any((e) => e.id == 'loan:$loanId'), isFalse);
        expect(items, hasLength(1));

        // Delete transaction -> Activity empty.
        await txRepo.deleteTransaction(txId);
        await Future<void>.delayed(const Duration(milliseconds: 40));
        items = container.read(unifiedActivityItemsProvider).requireValue;
        expect(items, isEmpty);
      },
    );

    test(
      'paginates 120+ mixed items deterministically with zero duplicates across pages',
      () {
        final baseTime = DateTime(2026, 12, 30, 12, 0);
        final txs = <TransactionEntry>[];
        for (var i = 1; i <= 100; i++) {
          txs.add(
            TransactionEntry(
              id: i,
              title: 'Tx $i',
              amount: 10000 + i,
              type: i.isEven ? 'income' : 'expense',
              category: i.isEven ? 'Salary' : 'Food & Drink',
              transactionDate: baseTime.subtract(Duration(minutes: i)),
              walletId: 1,
              createdAt: baseTime,
            ),
          );
        }
        final loans = <LoanEntry>[
          for (var i = 1; i <= 15; i++)
            LoanEntry(
              id: i,
              borrowerName: 'Borrower $i',
              amount: 100000,
              sourceWalletId: 1,
              loanDate: baseTime.subtract(Duration(minutes: i * 3)),
              reminderEnabled: false,
              reminderRecurrence: 'once',
              isVoided: false,
              createdAt: baseTime,
              updatedAt: baseTime,
            ),
        ];
        final repayments = <LoanRepaymentEntry>[
          for (var i = 1; i <= 15; i++)
            LoanRepaymentEntry(
              id: i,
              loanId: i,
              destinationWalletId: 1,
              amount: 50000,
              repaymentDate: baseTime.subtract(Duration(minutes: i * 2)),
              isVoided: false,
              createdAt: baseTime,
            ),
        ];

        final projected = UnifiedActivityProjector.project(
          transactions: txs,
          loans: loans,
          loanRepayments: repayments,
          savingsMovements: const <SavingsMovementEntry>[],
          walletNames: const <int, String>{1: 'Main'},
          goalNames: const <int, String>{},
        );
        expect(projected, hasLength(130));
        expect(projected.map((e) => e.id).toSet(), hasLength(130));

        // Page 1 (40 items)
        final page1 = UnifiedActivityProjector.queryAndPaginate(
          projected,
          UnifiedActivityQuery(
            historyMode: UnifiedActivityHistoryMode.all,
            limit: 40,
            now: baseTime,
          ),
        );
        expect(page1.visibleCount, 40);
        expect(page1.totalMatchingCount, 130);
        expect(page1.hasMore, isTrue);
        expect(page1.remainingCount, 90);

        // Page 2 (80 items) preserves exact prefix of Page 1 with zero duplicates.
        final page2 = UnifiedActivityProjector.queryAndPaginate(
          projected,
          UnifiedActivityQuery(
            historyMode: UnifiedActivityHistoryMode.all,
            limit: 80,
            now: baseTime,
          ),
        );
        expect(page2.visibleCount, 80);
        expect(page2.hasMore, isTrue);
        expect(
          page2.visibleItems.take(40).map((e) => e.id).toList(),
          page1.visibleItems.map((e) => e.id).toList(),
        );
        expect(page2.visibleItems.map((e) => e.id).toSet(), hasLength(80));

        // Final page (160 limit) loads all 130 items cleanly.
        final finalPage = UnifiedActivityProjector.queryAndPaginate(
          projected,
          UnifiedActivityQuery(
            historyMode: UnifiedActivityHistoryMode.all,
            limit: 160,
            now: baseTime,
          ),
        );
        expect(finalPage.visibleCount, 130);
        expect(finalPage.hasMore, isFalse);
        expect(finalPage.remainingCount, 0);
      },
    );
  });

  group('ActivityPage Unified UI, Filtering, Navigation & Pagination', () {
    late AppDatabase db;
    late int mainWalletId;
    late int savingsWalletId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      final walletRepo = WalletRepository(db);
      mainWalletId = (await db.select(db.wallets).get()).single.id;
      await walletRepo.updateWallet(
        id: mainWalletId,
        name: 'Main Wallet',
        type: 'cash',
        currentBalance: 5000000,
        isSavingsWallet: false,
      );
      savingsWalletId = await walletRepo.addWallet(
        name: 'Vault Savings',
        type: 'bank',
        initialBalance: 1000000,
        isSavingsWallet: true,
      );
    });

    tearDown(() async {
      await db.close();
    });

    testWidgets(
      'displays Loan Disbursement & Loan Repayment, filters Repayments, excludes internal transfers, and opens LoanDetailPage on tap',
      (tester) async {
        final now = DateTime.now();
        final txRepo = TransactionRepository(db);
        final loanRepo = LoanRepository(
          db,
          reminderScheduler: _NoOpLoanReminderScheduler(),
        );
        final transferRepo = TransferRepository(db);

        await txRepo.addTransaction(
          title: 'Dinner',
          amount: 85000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: now.subtract(const Duration(minutes: 30)),
          walletId: mainWalletId,
        );
        final loanId = await loanRepo.createLoan(
          borrowerName: 'Faisal',
          amount: 250000,
          sourceWalletId: mainWalletId,
          loanDate: now.subtract(const Duration(minutes: 20)),
        );
        final repaymentId = await loanRepo.recordRepayment(
          loanId: loanId,
          destinationWalletId: mainWalletId,
          amount: 250000,
          repaymentDate: now.subtract(const Duration(minutes: 5)),
        );
        await transferRepo.addTransfer(
          sourceWalletId: mainWalletId,
          destinationWalletId: savingsWalletId,
          amount: 500000,
          transferDate: now.subtract(const Duration(minutes: 2)),
          note: 'Secret Internal Move',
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
              home: const ActivityPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Internal transfer is strictly excluded from Activity.
        expect(find.text('Secret Internal Move'), findsNothing);

        // Tap Repayments filter chip -> only Faisal's Loan Repayment is visible!
        final repaymentsChip = find.byKey(
          const ValueKey('activity-filter-repayments'),
        );
        await tester.scrollUntilVisible(
          repaymentsChip,
          120,
          scrollable: find
              .descendant(
                of: find.byKey(const PageStorageKey<String>('activity-list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await tester.tap(repaymentsChip);
        await tester.pumpAndSettle();

        final repaymentTile = find.byKey(
          ValueKey('activity-item-repayment:$repaymentId'),
        );
        await tester.scrollUntilVisible(
          repaymentTile,
          180,
          scrollable: find
              .descendant(
                of: find.byKey(const PageStorageKey<String>('activity-list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        expect(repaymentTile, findsOneWidget);
        expect(find.text('Loan Repayment'), findsOneWidget);
        expect(find.text('Faisal repaid Rp 250.000'), findsOneWidget);
        expect(find.text('Settled'), findsOneWidget);
        expect(find.text('Dinner'), findsNothing);

        // Tapping Loan Repayment opens LoanDetailPage for that loan.
        await tester.tap(repaymentTile);
        await tester.pumpAndSettle();
        expect(find.byType(LoanDetailPage), findsOneWidget);
        expect(find.text('Faisal'), findsWidgets);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'paginates large Activity histories with Load more footer without duplicates',
      (tester) async {
        final now = DateTime.now();
        final txRepo = TransactionRepository(db);
        for (var i = 1; i <= 45; i++) {
          await txRepo.addTransaction(
            title: 'Bulk Item $i',
            amount: 1000 * i,
            type: 'expense',
            category: 'Food & Drink',
            transactionDate: now.subtract(Duration(minutes: i)),
            walletId: mainWalletId,
          );
        }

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
              home: const ActivityPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Switch to All History so all 45 items match regardless of midnight rollover.
        await tester.tap(find.text('All History'));
        await tester.pumpAndSettle();

        expect(find.text('40 of 45 items'), findsOneWidget);

        // Scroll to Load more button and tap it (or auto-load near bottom).
        final loadMoreBtn = find.byKey(
          const ValueKey('activity-load-more-button'),
        );
        final listScrollable = find
            .descendant(
              of: find.byKey(const PageStorageKey<String>('activity-list')),
              matching: find.byType(Scrollable),
            )
            .first;

        // Scroll down until item #45 (the oldest item beyond initial page of 40)
        // is loaded via auto-pagination or tapping the Load more button.
        final oldestItem = find.text('Bulk Item 45');
        for (var step = 0; step < 25; step++) {
          if (oldestItem.evaluate().isNotEmpty) break;
          if (loadMoreBtn.evaluate().isNotEmpty) {
            await tester.tap(loadMoreBtn);
            await tester.pumpAndSettle();
          } else {
            await tester.drag(listScrollable, const Offset(0, -500));
            await tester.pumpAndSettle();
          }
        }
        expect(oldestItem, findsOneWidget);
        expect(loadMoreBtn, findsNothing);

        // Scroll back to top and confirm Filtered Summary reports all 45 items.
        for (var step = 0; step < 25; step++) {
          if (find.text('45 items').evaluate().isNotEmpty) break;
          await tester.drag(listScrollable, const Offset(0, 600));
          await tester.pumpAndSettle();
        }
        expect(find.text('45 items'), findsOneWidget);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pumpAndSettle();
      },
    );
  });
}
