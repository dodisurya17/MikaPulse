import 'package:flutter_test/flutter_test.dart';
import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/features/insights/domain/insights_calculator.dart';

void main() {
  group('InsightsCalculator accumulated wallet balances', () {
    final referenceDate = DateTime(2026, 12, 1, 12);

    final wallets = <WalletEntry>[
      WalletEntry(
        id: 1,
        name: 'Main Wallet',
        type: 'cash',
        initialBalance: 200000,
        isArchived: false,
        isSavingsWallet: false,
        createdAt: DateTime(2026, 11, 1),
      ),
      WalletEntry(
        id: 2,
        name: 'E-Wallet',
        type: 'e_wallet',
        initialBalance: 50000,
        isArchived: false,
        isSavingsWallet: false,
        createdAt: DateTime(2026, 11, 20),
      ),
    ];

    final transactions = <TransactionEntry>[
      TransactionEntry(
        id: 1,
        title: 'November income',
        amount: 100000,
        type: 'income',
        category: 'Salary',
        transactionDate: DateTime(2026, 11, 27),
        walletId: 1,
        createdAt: DateTime(2026, 11, 27),
      ),
      TransactionEntry(
        id: 2,
        title: 'November expense',
        amount: 10000,
        type: 'expense',
        category: 'Food',
        transactionDate: DateTime(2026, 11, 28),
        walletId: 1,
        createdAt: DateTime(2026, 11, 28),
      ),
      TransactionEntry(
        id: 3,
        title: 'December expense',
        amount: 15000,
        type: 'expense',
        category: 'Food',
        transactionDate: DateTime(2026, 12, 1, 9),
        walletId: 1,
        createdAt: DateTime(2026, 12, 1, 9),
      ),
    ];

    final transfers = <TransferEntry>[
      TransferEntry(
        id: 1,
        sourceWalletId: 1,
        destinationWalletId: 2,
        amount: 30000,
        transferDate: DateTime(2026, 11, 29),
        kind: 'standard',
        isVoided: false,
        createdAt: DateTime(2026, 11, 29),
      ),
    ];

    test('carries previous wallet balance into the new month', () {
      final summary = InsightsCalculator.calculate(
        transactions,
        wallets: wallets,
        transfers: transfers,
        referenceDate: referenceDate,
      );

      // 200,000 + 50,000 + 100,000 - 10,000.
      // The November transfer only moves money between wallets.
      expect(summary.openingBalance, 340000);

      // December's 15,000 expense reduces the carried balance.
      expect(summary.closingBalance, 325000);
      expect(summary.totalIncome, 0);
      expect(summary.totalExpense, 15000);
      expect(summary.netCashFlow, -15000);
      expect(summary.transactionCount, 1);
      // On Dec 1, the comparable period is Nov 1 only.
      expect(summary.previousMonthExpense, 0);
      expect(summary.currentPeriodStart, DateTime(2026, 12, 1));
      expect(summary.currentPeriodEnd, DateTime(2026, 12, 2));
      expect(summary.previousPeriodStart, DateTime(2026, 11, 1));
      expect(summary.previousPeriodEnd, DateTime(2026, 11, 2));
    });

    test('does not include a wallet created after the opening cutoff', () {
      final walletsWithNewWallet = [
        ...wallets,
        WalletEntry(
          id: 3,
          name: 'New Wallet',
          type: 'cash',
          initialBalance: 70000,
          isArchived: false,
          isSavingsWallet: false,
          createdAt: DateTime(2026, 12, 1, 10),
        ),
      ];

      final summary = InsightsCalculator.calculate(
        transactions,
        wallets: walletsWithNewWallet,
        transfers: transfers,
        referenceDate: referenceDate,
      );

      expect(summary.openingBalance, 340000);
      // The new wallet exists by the end-of-day closing cutoff.
      expect(summary.closingBalance, 395000);
    });

    test('compares month-to-date against the same elapsed days last month', () {
      final summary = InsightsCalculator.calculate(
        transactions,
        wallets: wallets,
        transfers: transfers,
        referenceDate: DateTime(2026, 12, 29, 12),
      );

      // Nov 1 through Nov 29 includes the Nov 28 expense of 10,000.
      expect(summary.previousMonthExpense, 10000);
      expect(summary.currentPeriodStart, DateTime(2026, 12, 1));
      expect(summary.currentPeriodEnd, DateTime(2026, 12, 30));
      expect(summary.previousPeriodStart, DateTime(2026, 11, 1));
      expect(summary.previousPeriodEnd, DateTime(2026, 11, 30));
    });

    test('clamps comparable period to the previous month length', () {
      final summary = InsightsCalculator.calculate(
        transactions,
        wallets: wallets,
        transfers: transfers,
        referenceDate: DateTime(2026, 12, 31, 12),
      );

      expect(summary.previousPeriodEnd, DateTime(2026, 12, 1));
    });

    test('keeps monthly cash flow separate from accumulated balance', () {
      final summary = InsightsCalculator.calculate(
        transactions,
        wallets: wallets,
        transfers: transfers,
        referenceDate: referenceDate,
      );

      expect(summary.netCashFlow, -15000);
      expect(summary.closingBalance, 325000);
      expect(summary.balance, summary.netCashFlow);
    });
  });
}
