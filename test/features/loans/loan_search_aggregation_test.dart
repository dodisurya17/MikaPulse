import 'dart:async';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/features/loans/application/loan_reminder_scheduler.dart';
import 'package:myfinance/features/loans/data/loan_provider.dart';
import 'package:myfinance/features/loans/data/loan_repository.dart';
import 'package:myfinance/features/loans/domain/loan_models.dart';
import 'package:myfinance/features/loans/presentation/pages/loan_detail_page.dart';
import 'package:myfinance/features/loans/presentation/pages/loans_page.dart';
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

LoanDetails _buildLoanDetails({
  required int id,
  required String borrowerName,
  required int amount,
  List<int> repaymentAmounts = const <int>[],
  DateTime? loanDate,
  DateTime? dueDate,
  bool isVoided = false,
  DateTime? referenceDate,
}) {
  final effectiveLoanDate = loanDate ?? DateTime(2026, 12, 1, 9, 0);
  final loan = LoanEntry(
    id: id,
    borrowerName: borrowerName,
    amount: amount,
    sourceWalletId: 1,
    loanDate: effectiveLoanDate,
    dueDate: dueDate,
    note: null,
    isVoided: isVoided,
    reminderEnabled: false,
    reminderDateTime: null,
    reminderRecurrence: 'once',
    createdAt: effectiveLoanDate,
    updatedAt: effectiveLoanDate,
  );

  final repayments = <LoanRepaymentEntry>[
    for (var i = 0; i < repaymentAmounts.length; i++)
      LoanRepaymentEntry(
        id: id * 100 + i + 1,
        loanId: id,
        destinationWalletId: 1,
        amount: repaymentAmounts[i],
        repaymentDate: effectiveLoanDate.add(Duration(days: i + 1)),
        note: null,
        isVoided: false,
        createdAt: effectiveLoanDate.add(Duration(days: i + 1)),
      ),
  ];

  return LoanCalculator.buildDetails(
    loan,
    repayments,
    referenceDate: referenceDate ?? DateTime(2026, 12, 20),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  group('LoanCalculator.searchAndAggregate — Search & Identity', () {
    final refDate = DateTime(2026, 12, 20);

    final sampleLoans = <LoanDetails>[
      // Borrower "Faisal": 3 loans with mixed capitalization & whitespace
      // Total Original = 500,000; Total Repaid = 150,000; Total Outstanding = 350,000
      _buildLoanDetails(
        id: 1,
        borrowerName: 'Faisal',
        amount: 200000,
        repaymentAmounts: [50000, 50000],
        dueDate: DateTime(2026, 12, 28), // Partially Repaid
        referenceDate: refDate,
      ),
      _buildLoanDetails(
        id: 2,
        borrowerName: '  faisal  ',
        amount: 250000,
        repaymentAmounts: [],
        dueDate: DateTime(2026, 12, 10), // Overdue
        referenceDate: refDate,
      ),
      _buildLoanDetails(
        id: 3,
        borrowerName: 'FAISAL',
        amount: 50000,
        repaymentAmounts: [50000],
        dueDate: DateTime(2026, 12, 5), // Settled
        referenceDate: refDate,
      ),
      // Distinct borrower with similar name — MUST NOT merge with "Faisal"
      _buildLoanDetails(
        id: 4,
        borrowerName: 'Faisal Ahmad',
        amount: 300000,
        repaymentAmounts: [100000],
        dueDate: DateTime(2026, 12, 30),
        referenceDate: refDate,
      ),
      // Another distinct borrower with similar name & extra internal whitespace
      _buildLoanDetails(
        id: 5,
        borrowerName: 'Faisal   Ahmad',
        amount: 100000,
        repaymentAmounts: [],
        dueDate: DateTime(2026, 12, 31),
        referenceDate: refDate,
      ),
      // Unrelated borrower
      _buildLoanDetails(
        id: 6,
        borrowerName: 'Budi Santoso',
        amount: 150000,
        repaymentAmounts: [150000],
        referenceDate: refDate,
      ),
      // Voided loan for Faisal — MUST NOT affect any totals
      _buildLoanDetails(
        id: 7,
        borrowerName: 'Faisal',
        amount: 999000,
        isVoided: true,
        referenceDate: refDate,
      ),
    ];

    test('matches exact, partial, case-insensitive, and trimmed queries', () {
      final exact = LoanCalculator.searchAndAggregate(
        sampleLoans,
        query: '  fAiSaL  ',
      );
      expect(exact.isSearching, isTrue);
      expect(exact.hasMatches, isTrue);
      expect(exact.matchingBorrowerCount, 2);

      // Exact match "Faisal" is prioritized first; "Faisal Ahmad" is separate.
      final faisal = exact.borrowerGroups[0];
      expect(faisal.identityKey, 'faisal');
      expect(faisal.isExactMatch, isTrue);
      expect(faisal.totalLoanCount, 3);
      expect(faisal.totalOriginal, 500000);
      expect(faisal.totalRepaid, 150000);
      expect(faisal.totalOutstanding, 350000);
      expect(faisal.activeCount, 2); // 1 partially repaid + 1 overdue
      expect(faisal.overdueCount, 1);
      expect(faisal.settledCount, 1);

      final faisalAhmad = exact.borrowerGroups[1];
      expect(faisalAhmad.identityKey, 'faisal ahmad');
      expect(faisalAhmad.isExactMatch, isFalse);
      expect(faisalAhmad.totalLoanCount, 2);
      expect(faisalAhmad.totalOriginal, 400000);
      expect(faisalAhmad.totalRepaid, 100000);
      expect(faisalAhmad.totalOutstanding, 300000);

      // Partial query "ahm" matches only Faisal Ahmad
      final partial = LoanCalculator.searchAndAggregate(
        sampleLoans,
        query: 'ahm',
      );
      expect(partial.isSingleBorrowerMatch, isTrue);
      expect(partial.borrowerGroups.single.identityKey, 'faisal ahmad');

      // Combined search totals across matching borrowers
      expect(exact.matchingTotalOriginal, 900000);
      expect(exact.matchingTotalRepaid, 250000);
      expect(exact.matchingTotalOutstanding, 650000);
      expect(exact.matchingLoanCount, 5);
    });

    test(
      'returns empty result for non-matching query and whitespace-only query clears search',
      () {
        final noMatch = LoanCalculator.searchAndAggregate(
          sampleLoans,
          query: 'Nonexistent Person',
        );
        expect(noMatch.isSearching, isTrue);
        expect(noMatch.hasMatches, isFalse);
        expect(noMatch.borrowerGroups, isEmpty);

        final cleared = LoanCalculator.searchAndAggregate(
          sampleLoans,
          query: '   ',
        );
        expect(cleared.isSearching, isFalse);
      },
    );

    test(
      'handles single-loan borrower and fully settled zero-outstanding borrower accurately',
      () {
        final budiResult = LoanCalculator.searchAndAggregate(
          sampleLoans,
          query: 'budi',
        );
        expect(budiResult.isSingleBorrowerMatch, isTrue);
        final budi = budiResult.borrowerGroups.single;
        expect(budi.totalLoanCount, 1);
        expect(budi.totalOriginal, 150000);
        expect(budi.totalRepaid, 150000);
        expect(budi.totalOutstanding, 0);
        expect(budi.activeCount, 0);
        expect(budi.overdueCount, 0);
        expect(budi.settledCount, 1);
        expect(budi.isFullySettled, isTrue);
      },
    );

    test(
      'keeps different borrowers with identical names separated when primary identity resolver distinguishes them',
      () {
        final identicalNames = <LoanDetails>[
          _buildLoanDetails(
            id: 10,
            borrowerName: 'Rizky',
            amount: 100000,
            referenceDate: refDate,
          ),
          _buildLoanDetails(
            id: 11,
            borrowerName: 'Rizky',
            amount: 250000,
            referenceDate: refDate,
          ),
        ];

        final result = LoanCalculator.searchAndAggregate(
          identicalNames,
          query: 'Rizky',
          identityResolver: (details) => 'borrower-${details.loan.id}',
        );

        expect(result.matchingBorrowerCount, 2);
        expect(result.borrowerGroups[0].totalOriginal, 250000);
        expect(result.borrowerGroups[1].totalOriginal, 100000);
      },
    );

    test(
      'preserves full borrower totals across Active, Overdue, Settled, and All filters while filtering only individual items',
      () {
        for (final filter in LoanFilter.values) {
          final result = LoanCalculator.searchAndAggregate(
            sampleLoans,
            query: 'Faisal',
            filter: filter,
          );
          final faisal = result.borrowerGroups.firstWhere(
            (g) => g.identityKey == 'faisal',
          );

          // Full borrower totals NEVER change when switching filter tab.
          expect(faisal.totalOriginal, 500000);
          expect(faisal.totalRepaid, 150000);
          expect(faisal.totalOutstanding, 350000);
          expect(faisal.totalLoanCount, 3);
          expect(faisal.activeCount, 2);
          expect(faisal.overdueCount, 1);
          expect(faisal.settledCount, 1);

          final expectedFilteredIds = switch (filter) {
            LoanFilter.active => [2, 1], // overdue + partially repaid
            LoanFilter.overdue => [2],
            LoanFilter.settled => [3],
            LoanFilter.all => [2, 1, 3],
          };
          expect(
            faisal.filteredLoans.map((l) => l.loan.id).toList(),
            expectedFilteredIds,
          );
        }
      },
    );
  });

  group('Loan Search & Aggregation — Live Data Updates & UI', () {
    late AppDatabase db;
    late _NoOpLoanReminderScheduler scheduler;
    late ProviderContainer container;
    late LoanRepository loanRepo;
    late WalletRepository walletRepo;
    late int walletId;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      scheduler = _NoOpLoanReminderScheduler();
      container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          loanReminderSchedulerProvider.overrideWithValue(scheduler),
        ],
      );
      loanRepo = container.read(loanRepositoryProvider);
      walletRepo = WalletRepository(db);

      walletId = (await db.select(db.wallets).get()).single.id;
      await walletRepo.updateWallet(
        id: walletId,
        name: 'Cash',
        type: 'cash',
        currentBalance: 5000000,
      );
    });

    tearDown(() async {
      container.dispose();
      await db.close();
    });

    test(
      'updates borrower aggregate totals live after loan creation, repayments, edits, and voiding',
      () async {
        final loan1Id = await loanRepo.createLoan(
          borrowerName: 'Faisal',
          amount: 200000,
          sourceWalletId: walletId,
          loanDate: DateTime(2026, 12, 1),
        );
        final loan2Id = await loanRepo.createLoan(
          borrowerName: 'faisal',
          amount: 300000,
          sourceWalletId: walletId,
          loanDate: DateTime(2026, 12, 5),
        );

        var overview = await _waitFor<LoansOverviewSummary>(
          container,
          loansOverviewProvider,
          predicate: (o) => o.loans.length == 2,
        );
        var search = LoanCalculator.searchAndAggregate(
          overview.loans,
          query: 'faisal',
        );
        expect(search.isSingleBorrowerMatch, isTrue);
        expect(search.borrowerGroups.single.totalOriginal, 500000);
        expect(search.borrowerGroups.single.totalOutstanding, 500000);

        // Record partial repayment -> aggregate updates automatically.
        await loanRepo.recordRepayment(
          loanId: loan1Id,
          destinationWalletId: walletId,
          amount: 150000,
          repaymentDate: DateTime(2026, 12, 10),
        );
        overview = await _waitFor<LoansOverviewSummary>(
          container,
          loansOverviewProvider,
          predicate: (o) => o.totalRepaid == 150000,
        );
        search = LoanCalculator.searchAndAggregate(
          overview.loans,
          query: 'faisal',
        );
        expect(search.borrowerGroups.single.totalOriginal, 500000);
        expect(search.borrowerGroups.single.totalRepaid, 150000);
        expect(search.borrowerGroups.single.totalOutstanding, 350000);

        // Edit loan2 amount to 350,000 -> aggregate updates automatically.
        await loanRepo.updateLoan(
          loanId: loan2Id,
          borrowerName: 'Faisal',
          amount: 350000,
          sourceWalletId: walletId,
          loanDate: DateTime(2026, 12, 5),
        );
        overview = await _waitFor<LoansOverviewSummary>(
          container,
          loansOverviewProvider,
          predicate: (o) => o.totalLent == 550000,
        );
        search = LoanCalculator.searchAndAggregate(
          overview.loans,
          query: 'faisal',
        );
        expect(search.borrowerGroups.single.totalOriginal, 550000);
        expect(search.borrowerGroups.single.totalOutstanding, 400000);

        // Void loan2 -> excluded cleanly from borrower totals.
        await loanRepo.voidLoan(loan2Id);
        overview = await _waitFor<LoansOverviewSummary>(
          container,
          loansOverviewProvider,
          predicate: (o) => o.loans.length == 1,
        );
        search = LoanCalculator.searchAndAggregate(
          overview.loans,
          query: 'faisal',
        );
        expect(search.borrowerGroups.single.totalLoanCount, 1);
        expect(search.borrowerGroups.single.totalOriginal, 200000);
        expect(search.borrowerGroups.single.totalRepaid, 150000);
        expect(search.borrowerGroups.single.totalOutstanding, 50000);
      },
    );

    for (final preset in [PulseThemeId.oceanMist, PulseThemeId.midnight]) {
      testWidgets(
        'LoansPage searches borrowers, preserves filter, navigates to detail, and clears search in ${preset.name}',
        (tester) async {
          final faisalLoan1 = await loanRepo.createLoan(
            borrowerName: 'Faisal',
            amount: 200000,
            sourceWalletId: walletId,
            loanDate: DateTime(2026, 12, 1),
            dueDate: DateTime(2026, 12, 30),
          );
          final faisalLoan2 = await loanRepo.createLoan(
            borrowerName: 'FAISAL',
            amount: 300000,
            sourceWalletId: walletId,
            loanDate: DateTime(2026, 12, 3),
            dueDate: DateTime(2026, 12, 31),
          );
          await loanRepo.recordRepayment(
            loanId: faisalLoan1,
            destinationWalletId: walletId,
            amount: 150000,
            repaymentDate: DateTime(2026, 12, 5),
          );
          await loanRepo.createLoan(
            borrowerName: 'Faisal Rahman',
            amount: 100000,
            sourceWalletId: walletId,
            loanDate: DateTime(2026, 12, 4),
          );
          await loanRepo.createLoan(
            borrowerName: 'Budi',
            amount: 75000,
            sourceWalletId: walletId,
            loanDate: DateTime(2026, 12, 6),
          );

          await tester.pumpWidget(
            ProviderScope(
              overrides: [
                appDatabaseProvider.overrideWithValue(db),
                loanReminderSchedulerProvider.overrideWithValue(scheduler),
              ],
              child: MaterialApp(
                theme: AppTheme.themeDataFor(preset),
                home: const LoansPage(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // Search "faisal" -> shows 2 distinct borrower groups + combined strip.
          await tester.enterText(
            find.byKey(const ValueKey('loans-search-field')),
            '  faisal ',
          );
          await tester.pumpAndSettle();

          expect(
            find.byKey(const ValueKey('loans-multi-borrower-summary')),
            findsOneWidget,
          );
          final faisalCard = find.byKey(
            const ValueKey('borrower-summary-faisal'),
          );
          expect(faisalCard, findsOneWidget);
          expect(
            find.descendant(of: faisalCard, matching: find.text('Rp 350.000')),
            findsOneWidget,
          );
          expect(
            find.descendant(of: faisalCard, matching: find.text('Rp 500.000')),
            findsOneWidget,
          );
          expect(
            find.descendant(of: faisalCard, matching: find.text('Rp 150.000')),
            findsOneWidget,
          );

          // Scroll down to verify the second distinct borrower group ("Faisal Rahman").
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('borrower-summary-faisal rahman')),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(
            find.byKey(const ValueKey('borrower-summary-faisal rahman')),
            findsOneWidget,
          );

          // Scroll back to top so filter tabs & search field are visible.
          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('loans-search-field')),
            -250,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();

          // Switch to Settled tab while search stays active -> borrower totals
          // stay visible (Rp 350.000), while individual settled list is empty.
          await tester.tap(find.text('Settled'));
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('borrower-summary-faisal')),
            findsOneWidget,
          );
          expect(find.text('Rp 350.000'), findsOneWidget);

          // Switch back to All and open an individual loan detail page.
          await tester.tap(find.text('All'));
          await tester.pumpAndSettle();
          final targetLoanItem = find.byKey(ValueKey('loan-item-$faisalLoan2'));
          await tester.scrollUntilVisible(
            targetLoanItem,
            120,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.ensureVisible(targetLoanItem);
          await tester.pumpAndSettle();
          await tester.tap(targetLoanItem);
          await tester.pumpAndSettle();
          expect(find.byType(LoanDetailPage), findsOneWidget);

          // Navigate back and test non-matching query + clear button.
          await tester.pageBack();
          await tester.pumpAndSettle();

          await tester.scrollUntilVisible(
            find.byKey(const ValueKey('loans-search-field')),
            -250,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.enterText(
            find.byKey(const ValueKey('loans-search-field')),
            'UnknownBorrower',
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('loans-search-empty-state')),
            findsOneWidget,
          );

          await tester.tap(
            find.byKey(const ValueKey('loans-search-clear-btn')),
          );
          await tester.pumpAndSettle();
          expect(
            find.byKey(const ValueKey('loans-search-empty-state')),
            findsNothing,
          );
          await tester.scrollUntilVisible(
            find.text('Budi'),
            200,
            scrollable: find.byType(Scrollable).first,
          );
          expect(find.text('Budi'), findsOneWidget);

          // Dispose tree before tearDown closes in-memory DB.
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pumpAndSettle();
        },
      );
    }
  });
}
