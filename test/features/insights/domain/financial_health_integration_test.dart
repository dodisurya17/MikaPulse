import 'package:flutter_test/flutter_test.dart';

import 'package:finance_pulse/core/database/app_database.dart';
import 'package:finance_pulse/features/insights/domain/financial_health_calculator.dart';

TransactionEntry createTransaction({
  required int id,
  required String type,
  required int amount,
  required String category,
  required DateTime date,
}) {
  return TransactionEntry(
    id: id,
    title: 'Test Transaction',
    amount: amount,
    type: type,
    category: category,
    transactionDate: date,
    note: null,
    walletId: 1,
    createdAt: date,
  );
}

BudgetEntry createBudget({
  required int id,
  required String category,
  required int amount,
}) {
  return BudgetEntry(
    id: id,
    category: category,
    amount: amount,
    budgetMonth: DateTime(2026, 11),
    createdAt: DateTime(2026, 11, 1),
  );
}

void main() {
  group('FinancialHealthCalculator monthly integration', () {
    test('only counts budgeted categories in budget utilization', () {
      final transactions = [
        createTransaction(
          id: 1,
          type: 'income',
          amount: 500000,
          category: 'Salary',
          date: DateTime(2026, 11, 5),
        ),
        createTransaction(
          id: 2,
          type: 'expense',
          amount: 80000,
          category: 'Food & Drink',
          date: DateTime(2026, 11, 6),
        ),
        createTransaction(
          id: 3,
          type: 'expense',
          amount: 20000,
          category: 'Transport',
          date: DateTime(2026, 11, 7),
        ),
        createTransaction(
          id: 4,
          type: 'expense',
          amount: 50000,
          category: 'Shopping',
          date: DateTime(2026, 11, 8),
        ),

        // Future transactions must be excluded.
        createTransaction(
          id: 5,
          type: 'expense',
          amount: 90000,
          category: 'Food & Drink',
          date: DateTime(2026, 11, 28),
        ),
        createTransaction(
          id: 6,
          type: 'income',
          amount: 700000,
          category: 'Salary',
          date: DateTime(2026, 11, 28),
        ),
      ];

      final budgets = [
        createBudget(id: 1, category: 'Food & Drink', amount: 100000),
        createBudget(id: 2, category: 'Transport', amount: 200000),
      ];

      final result = FinancialHealthCalculator.calculateForMonth(
        transactions: transactions,
        budgets: budgets,
        referenceDate: DateTime(2026, 11, 27, 12),
      );

      // Income and all expenses.
      expect(result.totalIncome, 500000);
      expect(result.totalExpense, 150000);
      expect(result.netCashFlow, 350000);

      // Total budget.
      expect(result.totalBudget, 300000);

      // Only Food & Drink and Transport are budgeted.
      // Shopping is excluded from budget utilization.
      expect(result.budgetedExpense, 100000);

      expect(result.savingsRate, 70.0);
      expect(result.expenseRatio, 30.0);

      expect(result.budgetUtilization, closeTo(33.3333, 0.001));
    });

    test('returns null utilization when no monthly budget exists', () {
      final transactions = [
        createTransaction(
          id: 1,
          type: 'income',
          amount: 500000,
          category: 'Salary',
          date: DateTime(2026, 11, 5),
        ),
        createTransaction(
          id: 2,
          type: 'expense',
          amount: 50000,
          category: 'Shopping',
          date: DateTime(2026, 11, 6),
        ),
      ];

      final result = FinancialHealthCalculator.calculateForMonth(
        transactions: transactions,
        budgets: const [],
        referenceDate: DateTime(2026, 11, 27),
      );

      expect(result.totalIncome, 500000);
      expect(result.totalExpense, 50000);
      expect(result.totalBudget, 0);
      expect(result.budgetedExpense, 0);

      expect(result.budgetUtilization, isNull);
      expect(result.expenseRatio, 10.0);
    });
  });
}
