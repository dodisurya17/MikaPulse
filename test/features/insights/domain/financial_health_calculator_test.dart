import 'package:flutter_test/flutter_test.dart';

import 'package:finance_pulse/features/insights/domain/financial_health_calculator.dart';

void main() {
  group('FinancialHealthCalculator', () {
    // TEST 1
    test('calculates normal financial health correctly', () {
      final result = FinancialHealthCalculator.calculate(
        totalIncome: 1000000,
        totalExpense: 600000,
        totalBudget: 500000,
        budgetedExpense: 450000,
      );

      expect(result.totalIncome, 1000000);
      expect(result.totalExpense, 600000);
      expect(result.netCashFlow, 400000);

      expect(result.savingsRate, 40.0);
      expect(result.expenseRatio, 60.0);
      expect(result.budgetUtilization, 90.0);

      expect(result.hasIncome, true);
      expect(result.hasBudget, true);
      expect(result.hasPositiveCashFlow, true);
      expect(result.isOverBudget, false);
    });

    // TEST 2
    test('returns null rates when income is zero', () {
      final result = FinancialHealthCalculator.calculate(
        totalIncome: 0,
        totalExpense: 100000,
        totalBudget: 200000,
        budgetedExpense: 100000,
      );

      expect(result.netCashFlow, -100000);

      expect(result.savingsRate, isNull);
      expect(result.expenseRatio, isNull);

      expect(result.hasIncome, false);
    });

    // TEST 3
    test('calculates 100 percent savings when there are no expenses', () {
      final result = FinancialHealthCalculator.calculate(
        totalIncome: 800000,
        totalExpense: 0,
        totalBudget: 0,
        budgetedExpense: 0,
      );

      expect(result.netCashFlow, 800000);
      expect(result.savingsRate, 100.0);
      expect(result.expenseRatio, 0.0);

      expect(result.budgetUtilization, isNull);
      expect(result.hasPositiveCashFlow, true);
    });

    // TEST 4
    test('allows negative savings rate when expenses exceed income', () {
      final result = FinancialHealthCalculator.calculate(
        totalIncome: 500000,
        totalExpense: 650000,
        totalBudget: 1000000,
        budgetedExpense: 650000,
      );

      expect(result.netCashFlow, -150000);

      expect(result.savingsRate, -30.0);
      expect(result.expenseRatio, 130.0);

      expect(result.hasPositiveCashFlow, false);
    });

    // TEST 5
    test('returns null budget utilization when no budget exists', () {
      final result = FinancialHealthCalculator.calculate(
        totalIncome: 1000000,
        totalExpense: 300000,
        totalBudget: 0,
        budgetedExpense: 0,
      );

      expect(result.budgetUtilization, isNull);
      expect(result.hasBudget, false);
      expect(result.isOverBudget, false);
    });

    // TEST 6
    test('calculates budget utilization correctly', () {
      final result = FinancialHealthCalculator.calculate(
        totalIncome: 1000000,
        totalExpense: 400000,
        totalBudget: 500000,
        budgetedExpense: 400000,
      );

      expect(result.budgetUtilization, 80.0);
      expect(result.isOverBudget, false);
    });

    // TEST 7
    test('identifies when budget has been exceeded', () {
      final result = FinancialHealthCalculator.calculate(
        totalIncome: 1000000,
        totalExpense: 600000,
        totalBudget: 500000,
        budgetedExpense: 600000,
      );

      expect(result.budgetUtilization, 120.0);
      expect(result.isOverBudget, true);
    });

    // TEST 8
    test('separates total expenses from budgeted expenses', () {
      final result = FinancialHealthCalculator.calculate(
        totalIncome: 1000000,
        totalExpense: 300000,
        totalBudget: 200000,
        budgetedExpense: 150000,
      );

      // Expense ratio uses ALL expenses.
      expect(result.expenseRatio, 30.0);

      // Budget utilization only uses expenses from budgeted categories.
      expect(result.budgetUtilization, 75.0);
    });

    // TEST 9
    test('rejects negative financial amounts', () {
      expect(
        () => FinancialHealthCalculator.calculate(
          totalIncome: -100000,
          totalExpense: 0,
          totalBudget: 0,
          budgetedExpense: 0,
        ),
        throwsArgumentError,
      );

      expect(
        () => FinancialHealthCalculator.calculate(
          totalIncome: 100000,
          totalExpense: -50000,
          totalBudget: 0,
          budgetedExpense: 0,
        ),
        throwsArgumentError,
      );

      expect(
        () => FinancialHealthCalculator.calculate(
          totalIncome: 100000,
          totalExpense: 50000,
          totalBudget: -200000,
          budgetedExpense: 0,
        ),
        throwsArgumentError,
      );

      expect(
        () => FinancialHealthCalculator.calculate(
          totalIncome: 100000,
          totalExpense: 50000,
          totalBudget: 200000,
          budgetedExpense: -10000,
        ),
        throwsArgumentError,
      );
    });
  });
}
