import '../../../core/database/app_database.dart';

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

  // Percentage change compared with the same period last month.
  // Null means last month's expense was zero but this month's is not.
  double? get expenseChangePercentage {
    if (previousMonthExpense == 0) {
      return totalExpense == 0 ? 0.0 : null;
    }

    return ((totalExpense - previousMonthExpense) / previousMonthExpense) * 100;
  }

  int get expenseDifference => totalExpense - previousMonthExpense;
}

class InsightsCalculator {
  static InsightsSummary calculate(
    List<TransactionEntry> transactions, {
    List<WalletEntry> wallets = const [],
    List<TransferEntry> transfers = const [],
    DateTime? referenceDate,
    int monthCount = 6,
  }) {
    if (monthCount <= 0) {
      throw ArgumentError('Month count must be greater than zero');
    }

    final now = referenceDate ?? DateTime.now();

    final currentMonthStart = DateTime(now.year, now.month);
    final currentPeriodEnd = DateTime(now.year, now.month, now.day + 1);

    // Opening and closing balances are snapshots of all wallets at two
    // points in time. Transfers move money between wallets, so they must be
    // applied to each wallet but cancel out in the combined total.
    final openingBalance = _calculateBalanceAt(
      wallets: wallets,
      transactions: transactions,
      transfers: transfers,
      cutoff: currentMonthStart,
    );
    final closingBalance = _calculateBalanceAt(
      wallets: wallets,
      transactions: transactions,
      transfers: transfers,
      cutoff: currentPeriodEnd,
    );

    // Current month, up to today's date.
    final currentMonthTransactions = transactions.where((transaction) {
      final date = transaction.transactionDate;

      return !date.isBefore(currentMonthStart) &&
          date.isBefore(currentPeriodEnd);
    }).toList();

    var totalIncome = 0;
    var totalExpense = 0;

    for (final transaction in currentMonthTransactions) {
      if (transaction.type.toLowerCase() == 'income') {
        totalIncome += transaction.amount;
      } else if (transaction.type.toLowerCase() == 'expense') {
        totalExpense += transaction.amount;
      }
    }

    // Previous month, up to the same day number.
    final previousMonthStart = DateTime(now.year, now.month - 1);

    final previousMonthLastDay = DateTime(now.year, now.month, 0).day;

    final comparisonDay = now.day < previousMonthLastDay
        ? now.day
        : previousMonthLastDay;

    final previousPeriodEnd = DateTime(
      previousMonthStart.year,
      previousMonthStart.month,
      comparisonDay + 1,
    );

    var previousMonthExpense = 0;

    for (final transaction in transactions) {
      final date = transaction.transactionDate;

      final isPreviousPeriod =
          transaction.type.toLowerCase() == 'expense' &&
          !date.isBefore(previousMonthStart) &&
          date.isBefore(previousPeriodEnd);

      if (isPreviousPeriod) {
        previousMonthExpense += transaction.amount;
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
      previousMonthExpense: previousMonthExpense,
      transactionCount: currentMonthTransactions.length,
      openingBalance: openingBalance,
      closingBalance: closingBalance,
      currentPeriodStart: currentMonthStart,
      currentPeriodEnd: currentPeriodEnd,
      previousPeriodStart: previousMonthStart,
      previousPeriodEnd: previousPeriodEnd,
      monthlyCashFlow: monthlyCashFlow,
      categorySpending: categorySpending,
    );
  }

  /// Calculates the combined wallet balance immediately before [cutoff].
  ///
  /// Wallets created after [cutoff] are excluded. For eligible wallets, all
  /// dated transactions and transfers before the cutoff are applied, matching
  /// the existing wallet balance provider (including backdated records).
  /// Transfers are not income/expense and therefore do not change the sum of
  /// all wallets when both sides exist.
  static int _calculateBalanceAt({
    required List<WalletEntry> wallets,
    required List<TransactionEntry> transactions,
    required List<TransferEntry> transfers,
    required DateTime cutoff,
  }) {
    final eligibleWallets = wallets
        .where((wallet) => wallet.createdAt.isBefore(cutoff))
        .toList();

    final balances = <int, int>{
      for (final wallet in eligibleWallets) wallet.id: wallet.initialBalance,
    };

    for (final transaction in transactions) {
      final walletId = transaction.walletId;
      if (walletId == null || !balances.containsKey(walletId)) continue;

      if (!transaction.transactionDate.isBefore(cutoff)) continue;

      final type = transaction.type.toLowerCase();
      if (type == 'income') {
        balances[walletId] = balances[walletId]! + transaction.amount;
      } else if (type == 'expense') {
        balances[walletId] = balances[walletId]! - transaction.amount;
      }
    }

    for (final transfer in transfers) {
      if (!transfer.transferDate.isBefore(cutoff)) continue;

      if (balances.containsKey(transfer.sourceWalletId)) {
        balances[transfer.sourceWalletId] =
            balances[transfer.sourceWalletId]! - transfer.amount;
      }

      if (balances.containsKey(transfer.destinationWalletId)) {
        balances[transfer.destinationWalletId] =
            balances[transfer.destinationWalletId]! + transfer.amount;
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

    // End of the current reporting period: tomorrow at 00:00.
    // This keeps the current month's chart consistent with the summary.
    final currentPeriodEnd = DateTime(now.year, now.month, now.day + 1);

    for (var i = monthCount - 1; i >= 0; i--) {
      final monthStart = DateTime(now.year, now.month - i);

      final nextMonthStart = DateTime(monthStart.year, monthStart.month + 1);

      // Historical months use the full month.
      // Current month only includes transactions through today.
      final periodEnd =
          monthStart.year == now.year && monthStart.month == now.month
          ? currentPeriodEnd
          : nextMonthStart;

      var income = 0;
      var expense = 0;

      for (final transaction in transactions) {
        final date = transaction.transactionDate;

        final isWithinPeriod =
            !date.isBefore(monthStart) && date.isBefore(periodEnd);

        if (!isWithinPeriod) continue;

        if (transaction.type.toLowerCase() == 'income') {
          income += transaction.amount;
        } else if (transaction.type.toLowerCase() == 'expense') {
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
      if (transaction.type.toLowerCase() != 'expense') {
        continue;
      }

      categoryTotals.update(
        transaction.category,
        (value) => value + transaction.amount,
        ifAbsent: () => transaction.amount,
      );
    }

    final result = categoryTotals.entries.map((entry) {
      final percentage = totalExpense > 0
          ? (entry.value / totalExpense) * 100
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
