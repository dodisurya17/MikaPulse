import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';

class MonthlyCashFlow {
  final DateTime month;
  final int income;
  final int expense;

  const MonthlyCashFlow({
    required this.month,
    required this.income,
    required this.expense,
  });
}

class CategorySpending {
  final String category;
  final int amount;
  final double percentage;

  const CategorySpending({
    required this.category,
    required this.amount,
    required this.percentage,
  });
}

class InsightsSummary {
  final int totalIncome;
  final int totalExpense;
  final int previousMonthIncome;
  final int previousMonthExpense;
  final int transactionCount;
  final int openingBalance;
  final int closingBalance;
  final DateTime currentPeriodStart;

  /// Exclusive end boundary for the current reporting period.
  final DateTime currentPeriodEnd;
  final DateTime previousPeriodStart;

  /// Exclusive end boundary for the comparable period last month.
  final DateTime previousPeriodEnd;
  final List<MonthlyCashFlow> monthlyCashFlow;
  final List<CategorySpending> categorySpending;

  const InsightsSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.previousMonthExpense,
    required this.transactionCount,
    this.previousMonthIncome = 0,
    this.openingBalance = 0,
    this.closingBalance = 0,
    required this.currentPeriodStart,
    required this.currentPeriodEnd,
    required this.previousPeriodStart,
    required this.previousPeriodEnd,
    required this.monthlyCashFlow,
    required this.categorySpending,
  });

  // Monthly movement only. This is deliberately not the accumulated balance.
  int get netCashFlow => totalIncome - totalExpense;

  // Backward-compatible alias used by existing consumers.
  int get balance => netCashFlow;

  // Percentage change in income compared with the same period last month.
  double? get incomeChangePercentage => PulseFinancialMath.percentageChange(
    current: totalIncome,
    previous: previousMonthIncome,
  );

  // Percentage change in expenses compared with the same period last month.
  // Null means last month's expense was zero but this month's is not.
  double? get expenseChangePercentage => PulseFinancialMath.percentageChange(
    current: totalExpense,
    previous: previousMonthExpense,
  );

  int get expenseDifference => totalExpense - previousMonthExpense;
}

class InsightsCalculator {
  static InsightsSummary calculate(
    List<TransactionEntry> transactions, {
    List<WalletEntry> wallets = const [],
    List<TransferEntry> transfers = const [],
    List<LoanEntry> loans = const [],
    List<LoanRepaymentEntry> loanRepayments = const [],
    DateTime? referenceDate,
    int monthCount = 6,
  }) {
    if (monthCount <= 0) {
      throw ArgumentError('Month count must be greater than zero');
    }

    final now = PulseFinancialMath.toLocalTimestamp(
      referenceDate ?? DateTime.now(),
    );
    final period = PulsePeriodRange.forMonth(now, referenceDate: now);

    // Opening and closing balances are snapshots of all wallets at two
    // points in time. Transfers cancel out across wallets; outgoing loans
    // reduce wallet cash and repayments restore it without affecting income/expense.
    final openingBalance = _calculateBalanceAt(
      wallets: wallets,
      transactions: transactions,
      transfers: transfers,
      loans: loans,
      loanRepayments: loanRepayments,
      cutoff: period.currentStart,
    );
    final closingBalance = _calculateBalanceAt(
      wallets: wallets,
      transactions: transactions,
      transfers: transfers,
      loans: loans,
      loanRepayments: loanRepayments,
      cutoff: period.currentEnd,
    );

    var totalIncome = 0;
    var totalExpense = 0;
    var previousMonthIncome = 0;
    var previousMonthExpense = 0;
    var transactionCount = 0;
    final currentMonthTransactions = <TransactionEntry>[];

    for (final transaction in transactions) {
      final isIncome = PulseFinancialMath.isIncomeType(transaction.type);
      final isExpense = PulseFinancialMath.isExpenseType(transaction.type);
      if (!isIncome && !isExpense) continue;

      if (PulseFinancialMath.isWithinRange(
        transaction.transactionDate,
        period.currentStart,
        period.currentEnd,
      )) {
        transactionCount++;
        currentMonthTransactions.add(transaction);
        if (isIncome) {
          totalIncome += transaction.amount;
        } else {
          totalExpense += transaction.amount;
        }
      } else if (PulseFinancialMath.isWithinRange(
        transaction.transactionDate,
        period.previousStart,
        period.previousEnd,
      )) {
        if (isIncome) {
          previousMonthIncome += transaction.amount;
        } else {
          previousMonthExpense += transaction.amount;
        }
      }
    }

    final monthlyCashFlow = _calculateMonthlyCashFlow(
      transactions,
      now,
      monthCount,
    );

    final categorySpending = _calculateCategorySpending(
      currentMonthTransactions,
      totalExpense,
    );

    return InsightsSummary(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      previousMonthIncome: previousMonthIncome,
      previousMonthExpense: previousMonthExpense,
      transactionCount: transactionCount,
      openingBalance: openingBalance,
      closingBalance: closingBalance,
      currentPeriodStart: period.currentStart,
      currentPeriodEnd: period.currentEnd,
      previousPeriodStart: period.previousStart,
      previousPeriodEnd: period.previousEnd,
      monthlyCashFlow: monthlyCashFlow,
      categorySpending: categorySpending,
    );
  }

  /// Calculates the combined wallet balance immediately before [cutoff].
  ///
  /// Wallets created after [cutoff] are excluded. For eligible wallets, all
  /// dated transactions and transfers before the cutoff are applied in local
  /// time, matching the existing wallet balance provider.
  static int _calculateBalanceAt({
    required List<WalletEntry> wallets,
    required List<TransactionEntry> transactions,
    required List<TransferEntry> transfers,
    required List<LoanEntry> loans,
    required List<LoanRepaymentEntry> loanRepayments,
    required DateTime cutoff,
  }) {
    final eligibleWallets = wallets
        .where(
          (wallet) => PulseFinancialMath.toLocalTimestamp(
            wallet.createdAt,
          ).isBefore(cutoff),
        )
        .toList();

    final balances = <int, int>{
      for (final wallet in eligibleWallets) wallet.id: wallet.initialBalance,
    };

    for (final transaction in transactions) {
      final walletId = transaction.walletId;
      if (walletId == null || !balances.containsKey(walletId)) continue;

      final localDate = PulseFinancialMath.toLocalTimestamp(
        transaction.transactionDate,
      );
      if (!localDate.isBefore(cutoff)) continue;

      if (PulseFinancialMath.isIncomeType(transaction.type)) {
        balances[walletId] = balances[walletId]! + transaction.amount;
      } else if (PulseFinancialMath.isExpenseType(transaction.type)) {
        balances[walletId] = balances[walletId]! - transaction.amount;
      }
    }

    for (final transfer in transfers) {
      final localTransferDate = PulseFinancialMath.toLocalTimestamp(
        transfer.transferDate,
      );
      if (!localTransferDate.isBefore(cutoff)) continue;

      if (balances.containsKey(transfer.sourceWalletId)) {
        balances[transfer.sourceWalletId] =
            balances[transfer.sourceWalletId]! - transfer.amount;
      }

      if (balances.containsKey(transfer.destinationWalletId)) {
        balances[transfer.destinationWalletId] =
            balances[transfer.destinationWalletId]! + transfer.amount;
      }
    }

    for (final loan in loans) {
      if (loan.isVoided) continue;
      final localLoanDate = PulseFinancialMath.toLocalTimestamp(loan.loanDate);
      if (!localLoanDate.isBefore(cutoff)) continue;
      if (balances.containsKey(loan.sourceWalletId)) {
        balances[loan.sourceWalletId] =
            balances[loan.sourceWalletId]! - loan.amount;
      }
    }

    for (final repayment in loanRepayments) {
      if (repayment.isVoided) continue;
      final localRepaymentDate = PulseFinancialMath.toLocalTimestamp(
        repayment.repaymentDate,
      );
      if (!localRepaymentDate.isBefore(cutoff)) continue;
      if (balances.containsKey(repayment.destinationWalletId)) {
        balances[repayment.destinationWalletId] =
            balances[repayment.destinationWalletId]! + repayment.amount;
      }
    }

    return balances.values.fold<int>(0, (total, balance) => total + balance);
  }

  static List<MonthlyCashFlow> _calculateMonthlyCashFlow(
    List<TransactionEntry> transactions,
    DateTime now,
    int monthCount,
  ) {
    final result = <MonthlyCashFlow>[];
    final currentPeriodEnd = DateTime(now.year, now.month, now.day + 1);

    for (var i = monthCount - 1; i >= 0; i--) {
      final monthStart = DateTime(now.year, now.month - i, 1);
      final nextMonthStart = DateTime(monthStart.year, monthStart.month + 1, 1);

      // Historical months use the full month; current month runs through today.
      final periodEnd =
          monthStart.year == now.year && monthStart.month == now.month
          ? currentPeriodEnd
          : nextMonthStart;

      var income = 0;
      var expense = 0;

      for (final transaction in transactions) {
        if (!PulseFinancialMath.isWithinRange(
          transaction.transactionDate,
          monthStart,
          periodEnd,
        )) {
          continue;
        }

        if (PulseFinancialMath.isIncomeType(transaction.type)) {
          income += transaction.amount;
        } else if (PulseFinancialMath.isExpenseType(transaction.type)) {
          expense += transaction.amount;
        }
      }

      result.add(
        MonthlyCashFlow(month: monthStart, income: income, expense: expense),
      );
    }

    return result;
  }

  static List<CategorySpending> _calculateCategorySpending(
    List<TransactionEntry> transactions,
    int totalExpense,
  ) {
    final categoryTotals = <String, int>{};

    for (final transaction in transactions) {
      if (!PulseFinancialMath.isExpenseType(transaction.type)) {
        continue;
      }

      final category = PulseFinancialMath.normalizeCategory(
        transaction.category,
      );
      categoryTotals.update(
        category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    final result = categoryTotals.entries.map((entry) {
      final percentage = totalExpense > 0
          ? (entry.value / totalExpense) * 100.0
          : 0.0;

      return CategorySpending(
        category: entry.key,
        amount: entry.value,
        percentage: percentage,
      );
    }).toList();

    result.sort((a, b) => b.amount.compareTo(a.amount));

    return result;
  }
}
