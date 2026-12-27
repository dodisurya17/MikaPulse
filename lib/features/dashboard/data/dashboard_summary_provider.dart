import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';
import '../../transactions/data/transaction_provider.dart';
import '../../wallets/data/wallet_provider.dart';

class DashboardSelectedMonthNotifier extends Notifier<DateTime> {
  DateTime _normalizeMonth(DateTime date) {
    final local = PulseFinancialMath.toLocalTimestamp(date);
    final selected = DateTime(local.year, local.month);
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    if (selected.isAfter(currentMonth)) {
      return currentMonth;
    }
    return selected;
  }

  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void selectMonth(DateTime month) {
    state = _normalizeMonth(month);
  }

  void previousMonth() {
    state = DateTime(state.year, state.month - 1);
  }

  void nextMonth() {
    final next = DateTime(state.year, state.month + 1);
    state = _normalizeMonth(next);
  }

  bool get canGoNext {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    return state.isBefore(currentMonth);
  }
}

final dashboardSelectedMonthProvider =
    NotifierProvider<DashboardSelectedMonthNotifier, DateTime>(
      DashboardSelectedMonthNotifier.new,
    );

class DashboardCategorySpending {
  final String category;
  final int amount;
  final double percentage;

  const DashboardCategorySpending({
    required this.category,
    required this.amount,
    required this.percentage,
  });
}

class DashboardSummary {
  final int totalIncome;
  final int totalExpense;
  final int totalBalance;
  final int previousMonthIncome;
  final int previousMonthExpense;
  final double? incomeChangePercentage;
  final double? expenseChangePercentage;
  final List<DashboardCategorySpending> categorySpending;
  final int weeklyExpense;
  final List<int> weeklyExpensesByDay;
  final List<TransactionEntry> recentTransactions;
  final DateTime? referenceDate;

  const DashboardSummary({
    required this.totalIncome,
    required this.totalExpense,
    required this.totalBalance,
    required this.weeklyExpense,
    required this.weeklyExpensesByDay,
    required this.recentTransactions,
    this.previousMonthIncome = 0,
    this.previousMonthExpense = 0,
    this.incomeChangePercentage,
    this.expenseChangePercentage,
    this.categorySpending = const [],
    this.referenceDate,
  });
}

/// Pure, single-pass dashboard financial calculator shared by the Dashboard
/// provider and cross-screen regression tests.
abstract final class DashboardCalculator {
  static DashboardSummary calculate({
    required List<TransactionEntry> transactions,
    required int totalWalletBalance,
    required DateTime selectedMonth,
    DateTime? referenceDate,
  }) {
    final period = PulsePeriodRange.forMonth(
      selectedMonth,
      referenceDate: referenceDate,
    );
    final now = period.referenceDate;

    var totalIncome = 0;
    var totalExpense = 0;
    var previousIncome = 0;
    var previousExpense = 0;
    var weeklyExpense = 0;

    final categoryTotals = <String, int>{};
    final dailyExpenses = List<int>.filled(7, 0);
    final periodTransactions = <TransactionEntry>[];

    final today = DateTime(now.year, now.month, now.day);
    final firstDay = DateTime(today.year, today.month, today.day - 6);
    final tomorrow = DateTime(today.year, today.month, today.day + 1);

    for (final transaction in transactions) {
      final isIncome = PulseFinancialMath.isIncomeType(transaction.type);
      final isExpense = PulseFinancialMath.isExpenseType(transaction.type);
      if (!isIncome && !isExpense) continue;

      if (PulseFinancialMath.isWithinRange(
        transaction.transactionDate,
        period.currentStart,
        period.currentEnd,
      )) {
        periodTransactions.add(transaction);
        if (isIncome) {
          totalIncome += transaction.amount;
        } else {
          totalExpense += transaction.amount;
          final category = PulseFinancialMath.normalizeCategory(
            transaction.category,
          );
          categoryTotals.update(
            category,
            (current) => current + transaction.amount,
            ifAbsent: () => transaction.amount,
          );
        }
      } else if (PulseFinancialMath.isWithinRange(
        transaction.transactionDate,
        period.previousStart,
        period.previousEnd,
      )) {
        if (isIncome) {
          previousIncome += transaction.amount;
        } else {
          previousExpense += transaction.amount;
        }
      }

      if (isExpense &&
          PulseFinancialMath.isWithinRange(
            transaction.transactionDate,
            firstDay,
            tomorrow,
          )) {
        final dayIndex = PulseFinancialMath.calendarDayOffset(
          firstDay,
          transaction.transactionDate,
        );
        if (dayIndex >= 0 && dayIndex < 7) {
          weeklyExpense += transaction.amount;
          dailyExpenses[dayIndex] += transaction.amount;
        }
      }
    }

    // Ensure deterministic newest-first ordering even if input isn't pre-sorted.
    periodTransactions.sort((a, b) {
      final dateCmp = PulseFinancialMath.toLocalTimestamp(
        b.transactionDate,
      ).compareTo(PulseFinancialMath.toLocalTimestamp(a.transactionDate));
      if (dateCmp != 0) return dateCmp;
      return b.id.compareTo(a.id);
    });
    final recentTransactions = periodTransactions.take(3).toList();

    final categorySpending = categoryTotals.entries.map((entry) {
      final percentage = totalExpense == 0
          ? 0.0
          : (entry.value / totalExpense) * 100.0;
      return DashboardCategorySpending(
        category: entry.key,
        amount: entry.value,
        percentage: percentage,
      );
    }).toList()..sort((a, b) => b.amount.compareTo(a.amount));

    return DashboardSummary(
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      totalBalance: totalWalletBalance,
      previousMonthIncome: previousIncome,
      previousMonthExpense: previousExpense,
      incomeChangePercentage: PulseFinancialMath.percentageChange(
        current: totalIncome,
        previous: previousIncome,
      ),
      expenseChangePercentage: PulseFinancialMath.percentageChange(
        current: totalExpense,
        previous: previousExpense,
      ),
      categorySpending: List.unmodifiable(categorySpending),
      weeklyExpense: weeklyExpense,
      weeklyExpensesByDay: List.unmodifiable(dailyExpenses),
      recentTransactions: List.unmodifiable(recentTransactions),
      referenceDate: now,
    );
  }
}

/// Computes all dashboard aggregates using [DashboardCalculator] and shared
/// [PulseFinancialMath] period/percentage rules.
final dashboardSummaryProvider = Provider<AsyncValue<DashboardSummary>>((ref) {
  final transactionsAsync = ref.watch(transactionsProvider);
  final walletBalanceAsync = ref.watch(totalWalletBalanceProvider);
  final selectedMonth = ref.watch(dashboardSelectedMonthProvider);

  return transactionsAsync.when(
    data: (transactions) {
      return walletBalanceAsync.when(
        data: (totalWalletBalance) => AsyncData<DashboardSummary>(
          DashboardCalculator.calculate(
            transactions: transactions,
            totalWalletBalance: totalWalletBalance,
            selectedMonth: selectedMonth,
          ),
        ),
        loading: () => const AsyncLoading<DashboardSummary>(),
        error: (error, stackTrace) =>
            AsyncError<DashboardSummary>(error, stackTrace),
      );
    },
    loading: () => const AsyncLoading<DashboardSummary>(),
    error: (error, stackTrace) =>
        AsyncError<DashboardSummary>(error, stackTrace),
  );
});
