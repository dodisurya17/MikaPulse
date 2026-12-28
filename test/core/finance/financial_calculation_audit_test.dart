import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/core/finance/pulse_financial_math.dart';
import 'package:myfinance/core/utils/currency_formatter.dart';
import 'package:myfinance/features/budget/data/budget_provider.dart';
import 'package:myfinance/features/dashboard/data/dashboard_summary_provider.dart';
import 'package:myfinance/features/dashboard/presentation/widgets/dashboard_section_widgets.dart';
import 'package:myfinance/features/insights/domain/financial_health_calculator.dart';
import 'package:myfinance/features/insights/domain/insights_calculator.dart';
import 'package:myfinance/features/transactions/data/transaction_provider.dart';
import 'package:myfinance/features/wallets/data/wallet_provider.dart';

TransactionEntry _tx({
  required int id,
  required int amount,
  required String type,
  required DateTime date,
  String category = 'Food & Drink',
  int? walletId = 1,
}) {
  return TransactionEntry(
    id: id,
    title: category,
    amount: amount,
    type: type,
    category: category,
    transactionDate: date,
    walletId: walletId,
    createdAt: date,
  );
}

void main() {
  group('PulseFinancialMath percentage change & formatting', () {
    test('handles zero, near-zero, normal, and very large baselines safely', () {
      // Both zero -> 0.0 -> "0%"
      final bothZero = PulseFinancialMath.percentageChange(
        current: 0,
        previous: 0,
      );
      expect(bothZero, 0.0);
      expect(PulseFormatter.percentageChange(bothZero), '0%');

      // Zero previous, positive current -> null -> "New" (never Infinity/NaN)
      final zeroPrev = PulseFinancialMath.percentageChange(
        current: 9025950,
        previous: 0,
      );
      expect(zeroPrev, isNull);
      expect(PulseFormatter.percentageChange(zeroPrev), 'New');

      // Positive previous, zero current -> -100.0 -> "-100%"
      final dropToZero = PulseFinancialMath.percentageChange(
        current: 500000,
        previous: 500000,
      );
      expect(dropToZero, 0.0);
      final toZero = PulseFinancialMath.percentageChange(
        current: 0,
        previous: 500000,
      );
      expect(toZero, -100.0);
      expect(PulseFormatter.percentageChange(toZero), '-100%');

      // Tiny negative difference that rounds to 0.0 must never format as "-0.0%"
      final negligible = PulseFinancialMath.percentageChange(
        current: 9998000,
        previous: 10000000,
      );
      expect(negligible, closeTo(-0.02, 0.0001));
      expect(PulseFormatter.percentageChange(negligible), '0%');

      // Screenshot verification: +4,845.7% ONLY occurs when previous baseline
      // mathematically supports it (~Rp 182,500 vs Rp 9,025,950).
      final screenshotExpense = PulseFinancialMath.percentageChange(
        current: 9025950,
        previous: 182500,
      );
      expect(screenshotExpense, closeTo(4845.726, 0.01));
      expect(PulseFormatter.percentageChange(screenshotExpense), '+4,845.7%');

      // Screenshot income: Rp 7,147,000 vs Rp 7,785,000 -> -8.2%
      final screenshotIncome = PulseFinancialMath.percentageChange(
        current: 7147000,
        previous: 7785000,
      );
      expect(screenshotIncome, closeTo(-8.195, 0.01));
      expect(PulseFormatter.percentageChange(screenshotIncome), '-8.2%');

      // When previous expense is similar (Rp 9,000,000), percentage is +0.3%,
      // never an inflated percentage.
      final similarExpense = PulseFinancialMath.percentageChange(
        current: 9025950,
        previous: 9000000,
      );
      expect(similarExpense, closeTo(0.288, 0.01));
      expect(PulseFormatter.percentageChange(similarExpense), '+0.3%');

      // Extreme Rupiah values remain finite and accurate.
      final veryLarge = PulseFinancialMath.percentageChange(
        current: 2500000000,
        previous: 1000000000,
      );
      expect(veryLarge, 150.0);
      expect(PulseFormatter.percentageChange(veryLarge), '+150.0%');

      // Guard non-finite formatting
      expect(PulseFormatter.percentageChange(double.infinity), 'New');
      expect(PulseFormatter.percentageChange(double.nan), 'New');

      // Indonesian Rupiah formatting preserves negative sign cleanly
      expect(PulseFormatter.rupiah(9025950), 'Rp 9.025.950');
      expect(PulseFormatter.rupiah(-50000), '-Rp 50.000');
      expect(
        PulseFormatter.signedRupiah(7147000, isIncome: true),
        '+Rp 7.147.000',
      );
      expect(
        PulseFormatter.signedRupiah(9025950, isIncome: false),
        '-Rp 9.025.950',
      );
    });
  });

  group('PulsePeriodRange date boundaries, leap years, year rollover & UTC', () {
    test(
      'compares current partial month MTD against equivalent elapsed days',
      () {
        final range = PulsePeriodRange.forMonth(
          DateTime(2026, 12),
          referenceDate: DateTime(2026, 12, 28, 14, 30),
        );
        expect(range.isCurrentMonth, isTrue);
        expect(range.currentStart, DateTime(2026, 12, 1));
        expect(range.currentEnd, DateTime(2026, 12, 29));
        expect(range.previousStart, DateTime(2026, 11, 1));
        expect(range.previousEnd, DateTime(2026, 11, 29));
      },
    );

    test('compares historical month using complete calendar months', () {
      final range = PulsePeriodRange.forMonth(
        DateTime(2026, 10),
        referenceDate: DateTime(2026, 12, 28),
      );
      expect(range.isCurrentMonth, isFalse);
      expect(range.currentStart, DateTime(2026, 10, 1));
      expect(range.currentEnd, DateTime(2026, 11, 1));
      expect(range.previousStart, DateTime(2026, 9, 1));
      expect(range.previousEnd, DateTime(2026, 10, 1));
    });

    test('handles leap year Feb 29 and March 31 clamping properly', () {
      // Leap year 2024: March 31 compares against Feb 1..29 (exclusive Mar 1)
      final leapMarch = PulsePeriodRange.forMonth(
        DateTime(2024, 3),
        referenceDate: DateTime(2024, 3, 31, 23, 59),
      );
      expect(leapMarch.previousStart, DateTime(2024, 2, 1));
      expect(leapMarch.previousEnd, DateTime(2024, 3, 1));

      // Non-leap year 2026: March 31 compares against Feb 1..28 (exclusive Mar 1)
      final nonLeapMarch = PulsePeriodRange.forMonth(
        DateTime(2026, 3),
        referenceDate: DateTime(2026, 3, 31, 10),
      );
      expect(nonLeapMarch.previousStart, DateTime(2026, 2, 1));
      expect(nonLeapMarch.previousEnd, DateTime(2026, 3, 1));
    });

    test('handles year transition January -> December accurately', () {
      final janMtd = PulsePeriodRange.forMonth(
        DateTime(2027, 1),
        referenceDate: DateTime(2027, 1, 15, 8),
      );
      expect(janMtd.currentStart, DateTime(2027, 1, 1));
      expect(janMtd.currentEnd, DateTime(2027, 1, 16));
      expect(janMtd.previousStart, DateTime(2026, 12, 1));
      expect(janMtd.previousEnd, DateTime(2026, 12, 16));
    });

    test(
      'respects midnight boundaries and converts UTC timestamps to local',
      () {
        final start = DateTime(2026, 12, 1, 0, 0, 0);
        final end = DateTime(2027, 1, 1, 0, 0, 0);

        // Exact start midnight is inclusive; exact end midnight is exclusive.
        expect(PulseFinancialMath.isWithinRange(start, start, end), isTrue);
        expect(PulseFinancialMath.isWithinRange(end, start, end), isFalse);
        expect(
          PulseFinancialMath.isWithinRange(
            DateTime(2026, 12, 31, 23, 59, 59, 999),
            start,
            end,
          ),
          isTrue,
        );

        // UTC timestamp that equals local Dec 1 00:30 must land inside Dec 1.
        final localDec1 = DateTime(2026, 12, 1, 0, 30);
        final utcEquivalent = localDec1.toUtc();
        expect(
          PulseFinancialMath.isWithinRange(utcEquivalent, start, end),
          isTrue,
        );
        expect(
          PulseFinancialMath.calendarDayOffset(
            DateTime(2026, 12, 1),
            utcEquivalent,
          ),
          0,
        );
      },
    );
  });

  group('Cross-screen consistency: Dashboard, Insights, Health & Budgets', () {
    test(
      'produces identical totals, percentages, and category breakdowns for identical data',
      () {
        final refDate = DateTime(2026, 12, 28, 12, 0);
        final wallets = <WalletEntry>[
          WalletEntry(
            id: 1,
            name: 'Bank BCA',
            type: 'bank',
            initialBalance: 5000000,
            isArchived: false,
            isSavingsWallet: false,
            createdAt: DateTime(2026, 10, 1),
          ),
          WalletEntry(
            id: 2,
            name: 'GoPay',
            type: 'e_wallet',
            initialBalance: 1000000,
            isArchived: false,
            isSavingsWallet: false,
            createdAt: DateTime(2026, 10, 1),
          ),
        ];

        final transfers = <TransferEntry>[
          TransferEntry(
            id: 1,
            sourceWalletId: 1,
            destinationWalletId: 2,
            amount: 1500000,
            transferDate: DateTime(2026, 12, 5, 10),
            kind: 'standard',
            isVoided: false,
            createdAt: DateTime(2026, 12, 5, 10),
          ),
        ];

        final transactions = <TransactionEntry>[
          // Previous period (Nov 1..28)
          _tx(
            id: 1,
            amount: 7785000,
            type: 'Income', // Mixed case normalized cleanly
            category: 'Salary',
            date: DateTime(2026, 11, 25, 9),
          ),
          _tx(
            id: 2,
            amount: 182500,
            type: 'expense',
            category: 'Food & Drink',
            date: DateTime(2026, 11, 28, 20),
          ),
          // Outside Nov MTD comparable window (Nov 29) -> MUST be excluded from MTD comparison
          _tx(
            id: 3,
            amount: 2000000,
            type: 'expense',
            category: 'Shopping',
            date: DateTime(2026, 11, 29, 12),
          ),
          // Current period (Dec 1..28)
          _tx(
            id: 4,
            amount: 7147000,
            type: 'income',
            category: 'Salary',
            date: DateTime(2026, 12, 25, 9).toUtc(), // UTC timestamp!
          ),
          _tx(
            id: 5,
            amount: 6000000,
            type: 'EXPENSE', // Uppercase normalized cleanly
            category: ' Food & Drink ', // Whitespace normalized cleanly
            date: DateTime(2026, 12, 10, 13),
          ),
          _tx(
            id: 6,
            amount: 3025950,
            type: 'expense',
            category: 'Bills',
            date: DateTime(2026, 12, 28, 0, 15).toUtc(), // UTC near midnight!
          ),
          // Future date inside December (Dec 30) -> MUST be excluded from current MTD
          _tx(
            id: 7,
            amount: 999999,
            type: 'expense',
            category: 'Food & Drink',
            date: DateTime(2026, 12, 30, 12),
          ),
        ];

        final budgets = <BudgetEntry>[
          BudgetEntry(
            id: 1,
            category: 'Food & Drink',
            amount: 5000000,
            budgetMonth: DateTime(2026, 12, 1),
            createdAt: DateTime(2026, 12, 1),
          ),
        ];

        final dashboard = DashboardCalculator.calculate(
          transactions: transactions,
          totalWalletBalance: 9723550,
          selectedMonth: DateTime(2026, 12, 1),
          referenceDate: refDate,
        );

        final insights = InsightsCalculator.calculate(
          transactions,
          wallets: wallets,
          transfers: transfers,
          referenceDate: refDate,
        );

        final health = FinancialHealthCalculator.calculateForMonth(
          transactions: transactions,
          budgets: budgets,
          referenceDate: refDate,
        );

        final period = PulsePeriodRange.forMonth(
          DateTime(2026, 12, 1),
          referenceDate: refDate,
        );
        final budgetExpenses = PulseFinancialMath.aggregateCategoryExpenses(
          transactions,
          startInclusive: period.currentStart,
          endExclusive: period.currentEnd,
        );

        // 1. Income & Expenses identical across Dashboard, Insights, and Health
        expect(dashboard.totalIncome, 7147000);
        expect(insights.totalIncome, dashboard.totalIncome);
        expect(health.totalIncome, dashboard.totalIncome);

        expect(dashboard.totalExpense, 9025950);
        expect(insights.totalExpense, dashboard.totalExpense);
        expect(health.totalExpense, dashboard.totalExpense);

        // 2. Previous-period baselines & percentages identical across Dashboard & Insights
        expect(dashboard.previousMonthIncome, 7785000);
        expect(insights.previousMonthIncome, dashboard.previousMonthIncome);
        expect(dashboard.previousMonthExpense, 182500);
        expect(insights.previousMonthExpense, dashboard.previousMonthExpense);
        expect(
          dashboard.incomeChangePercentage,
          insights.incomeChangePercentage,
        );
        expect(
          dashboard.expenseChangePercentage,
          insights.expenseChangePercentage,
        );

        // 3. Budgeted category totals identical between Budget aggregator & Health
        expect(budgetExpenses['Food & Drink'], 6000000);
        expect(health.budgetedExpense, 6000000);
        expect(health.budgetUtilization, 120.0);

        // 4. Category breakdown identical between Dashboard & Insights
        expect(
          dashboard.categorySpending.length,
          insights.categorySpending.length,
        );
        for (var i = 0; i < dashboard.categorySpending.length; i++) {
          expect(
            dashboard.categorySpending[i].category,
            insights.categorySpending[i].category,
          );
          expect(
            dashboard.categorySpending[i].amount,
            insights.categorySpending[i].amount,
          );
          expect(
            dashboard.categorySpending[i].percentage,
            closeTo(insights.categorySpending[i].percentage, 0.0001),
          );
        }

        // 5. Internal transfer does NOT affect income, expenses, or net combined balance
        // Opening balance (before Dec 1): 5M + 1M + 7,785,000 - 182,500 - 2,000,000 = 11,602,500
        expect(insights.openingBalance, 11602500);
        // Closing balance (through Dec 28): 11,602,500 + 7,147,000 - 9,025,950 = 9,723,550
        expect(insights.closingBalance, 9723550);
      },
    );

    test(
      'editing and deleting transactions updates wallet balances, dashboard, and budgets consistently',
      () async {
        final db = AppDatabase.forTesting(NativeDatabase.memory());
        final container = ProviderContainer(
          overrides: [appDatabaseProvider.overrideWithValue(db)],
        );
        addTearDown(() async {
          container.dispose();
          await db.close();
        });

        final wallets = await db.select(db.wallets).get();
        final cashId = wallets.single.id;
        await (db.update(db.wallets)..where((w) => w.id.equals(cashId))).write(
          const WalletsCompanion(initialBalance: Value(1000000)),
        );

        final txRepo = container.read(transactionRepositoryProvider);
        final now = DateTime.now();
        final currentMonth = DateTime(now.year, now.month);
        final today = DateTime(now.year, now.month, now.day, 10);

        Future<T> waitFor<T>(
          ProviderListenable<AsyncValue<T>> provider,
          bool Function(T value) predicate,
        ) async {
          final completer = Completer<T>();
          final sub = container.listen<AsyncValue<T>>(provider, (_, next) {
            if (completer.isCompleted) return;
            if (next.hasValue && predicate(next.requireValue)) {
              completer.complete(next.requireValue);
            }
          }, fireImmediately: true);
          try {
            return await completer.future.timeout(const Duration(seconds: 5));
          } finally {
            sub.close();
          }
        }

        final txId = await txRepo.addTransaction(
          title: 'Lunch',
          amount: 150000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: today,
          walletId: cashId,
        );

        expect(
          await waitFor(totalWalletBalanceProvider, (v) => v == 850000),
          850000,
        );
        expect(
          (await waitFor(
            dashboardSummaryProvider,
            (v) => v.totalExpense == 150000,
          )).totalExpense,
          150000,
        );
        expect(
          (await waitFor(
            monthlyExpenseTotalsProvider(currentMonth),
            (v) => v['Food & Drink'] == 150000,
          ))['Food & Drink'],
          150000,
        );

        // Edit transaction amount from 150,000 -> 250,000
        await txRepo.updateTransaction(
          id: txId,
          title: 'Team Lunch',
          amount: 250000,
          type: 'expense',
          category: 'Food & Drink',
          transactionDate: today,
          walletId: cashId,
        );

        expect(
          await waitFor(totalWalletBalanceProvider, (v) => v == 750000),
          750000,
        );
        expect(
          (await waitFor(
            dashboardSummaryProvider,
            (v) => v.totalExpense == 250000,
          )).totalExpense,
          250000,
        );

        // Delete transaction -> restores original balance & zeros expense
        await txRepo.deleteTransaction(txId);

        expect(
          await waitFor(totalWalletBalanceProvider, (v) => v == 1000000),
          1000000,
        );
        expect(
          (await waitFor(
            dashboardSummaryProvider,
            (v) => v.totalExpense == 0,
          )).totalExpense,
          0,
        );
      },
    );
  });

  group('DashboardSummaryCard percentage UI presentation', () {
    testWidgets(
      'displays New, 0%, -100%, and formatted percentages with correct directional semantics',
      (tester) async {
        final theme = AppTheme.themeDataFor(PulseThemeId.oceanMist);

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Scaffold(
              body: Column(
                children: const [
                  DashboardSummaryCard(
                    title: 'Income',
                    amount: 'Rp 7.147.000',
                    icon: Icons.arrow_downward_rounded,
                    color: Color(0xFF157A56),
                    background: Color(0xFFE7F6EF),
                    changePercentage: null,
                    isExpense: false,
                  ),
                  DashboardSummaryCard(
                    title: 'Expenses',
                    amount: 'Rp 9.025.950',
                    icon: Icons.arrow_upward_rounded,
                    color: Color(0xFFC93C32),
                    background: Color(0xFFFDECEB),
                    changePercentage: 4845.726,
                    isExpense: true,
                  ),
                  DashboardSummaryCard(
                    title: 'Expenses',
                    amount: 'Rp 0',
                    icon: Icons.arrow_upward_rounded,
                    color: Color(0xFFC93C32),
                    background: Color(0xFFFDECEB),
                    changePercentage: -100.0,
                    isExpense: true,
                  ),
                  DashboardSummaryCard(
                    title: 'Income',
                    amount: 'Rp 0',
                    icon: Icons.arrow_downward_rounded,
                    color: Color(0xFF157A56),
                    background: Color(0xFFE7F6EF),
                    changePercentage: -0.02,
                    isExpense: false,
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('New vs prev period'), findsOneWidget);
        expect(find.text('+4,845.7% vs prev'), findsOneWidget);
        expect(find.text('-100% vs prev'), findsOneWidget);
        expect(find.text('0% vs prev'), findsOneWidget);
        expect(find.textContaining('-0.0%'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });
}
