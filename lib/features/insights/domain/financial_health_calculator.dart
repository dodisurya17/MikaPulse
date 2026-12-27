import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';

class FinancialHealthSummary {
  final int totalIncome;
  final int totalExpense;
  final int netCashFlow;

  final int totalBudget;
  final int budgetedExpense;

  final double? savingsRate;
  final double? expenseRatio;
  final double? budgetUtilization;

  const FinancialHealthSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.netCashFlow,
    required this.totalBudget,
    required this.budgetedExpense,
    required this.savingsRate,
    required this.expenseRatio,
    required this.budgetUtilization,
  });

  bool get hasIncome => totalIncome > 0;

  bool get hasBudget => totalBudget > 0;

  bool get hasPositiveCashFlow => netCashFlow > 0;

  bool get isOverBudget =>
      budgetUtilization != null && budgetUtilization! > 100;
}

class FinancialHealthCalculator {
  // Calculate metrics from already aggregated values.
  static FinancialHealthSummary calculate({
    required int totalIncome,
    required int totalExpense,
    required int totalBudget,
    required int budgetedExpense,
  }) {
    if (totalIncome < 0 ||
        totalExpense < 0 ||
        totalBudget < 0 ||
        budgetedExpense < 0) {
      throw ArgumentError('Financial amounts cannot be negative.');
    }

    if (budgetedExpense > totalExpense) {
      throw ArgumentError('Budgeted expense cannot exceed total expense.');
    }

    final netCashFlow = totalIncome - totalExpense;

    final double? savingsRate = totalIncome > 0
        ? (netCashFlow / totalIncome) * 100
        : null;

    final double? expenseRatio = totalIncome > 0
        ? (totalExpense / totalIncome) * 100
        : null;

    final double? budgetUtilization = totalBudget > 0
        ? (budgetedExpense / totalBudget) * 100
        : null;

    return FinancialHealthSummary(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      netCashFlow: netCashFlow,
      totalBudget: totalBudget,
      budgetedExpense: budgetedExpense,
      savingsRate: savingsRate,
      expenseRatio: expenseRatio,
      budgetUtilization: budgetUtilization,
    );
  }

  // Calculate Financial Health directly from monthly transactions
  // and monthly budgets using shared PulsePeriodRange boundaries.
  static FinancialHealthSummary calculateForMonth({
    required List<TransactionEntry> transactions,
    required List<BudgetEntry> budgets,
    DateTime? referenceDate,
  }) {
    final now = PulseFinancialMath.toLocalTimestamp(
      referenceDate ?? DateTime.now(),
    );
    final period = PulsePeriodRange.forMonth(now, referenceDate: now);

    final totalBudget = budgets.fold<int>(
      0,
      (total, budget) => total + budget.amount,
    );

    final budgetedCategories = budgets
        .map((budget) => PulseFinancialMath.normalizeCategory(budget.category))
        .toSet();

    var totalIncome = 0;
    var totalExpense = 0;
    var budgetedExpense = 0;

    for (final transaction in transactions) {
      if (!PulseFinancialMath.isWithinRange(
        transaction.transactionDate,
        period.currentStart,
        period.currentEnd,
      )) {
        continue;
      }

      if (PulseFinancialMath.isIncomeType(transaction.type)) {
        totalIncome += transaction.amount;
      } else if (PulseFinancialMath.isExpenseType(transaction.type)) {
        totalExpense += transaction.amount;

        final category = PulseFinancialMath.normalizeCategory(
          transaction.category,
        );
        if (budgetedCategories.contains(category)) {
          budgetedExpense += transaction.amount;
        }
      }
    }

    return calculate(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      totalBudget: totalBudget,
      budgetedExpense: budgetedExpense,
    );
  }
}
