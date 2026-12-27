import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../transactions/data/transaction_provider.dart';
import '../../wallets/data/wallet_provider.dart';

class DashboardSelectedMonthNotifier extends Notifier<DateTime> {
  DateTime _normalizeMonth(DateTime date) {
    final selected = DateTime(date.year, date.month);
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
  });
}

/// Computes the complete Dashboard summary in a single O(N) pass over
/// pre-sorted transactions without secondary filtering or sorting allocations.
final dashboardSummaryProvider = Provider<AsyncValue<DashboardSummary>>((ref) {
  final transactionsAsync = ref.watch(transactionsProvider);
  final walletBalanceAsync = ref.watch(totalWalletBalanceProvider);
  final selectedMonth = ref.watch(dashboardSelectedMonthProvider);

  return transactionsAsync.when(
    data: (transactions) {
      return walletBalanceAsync.when(
        data: (totalWalletBalance) {
          final now = DateTime.now();
          final selectedStart = DateTime(
            selectedMonth.year,
            selectedMonth.month,
          );
          final selectedEnd = DateTime(
            selectedMonth.year,
            selectedMonth.month + 1,
          );
          final currentMonth = DateTime(now.year, now.month);
          final isCurrentMonth =
              selectedStart.year == currentMonth.year &&
              selectedStart.month == currentMonth.month;

          final currentPeriodEnd = isCurrentMonth
              ? DateTime(now.year, now.month, now.day + 1)
              : selectedEnd;

          final previousStart = DateTime(
            selectedMonth.year,
            selectedMonth.month - 1,
          );
          final previousEnd = isCurrentMonth
              ? DateTime(
                  previousStart.year,
                  previousStart.month,
                  math.min(
                        now.day,
                        DateTime(
                          previousStart.year,
                          previousStart.month + 1,
                          0,
                        ).day,
                      ) +
                      1,
                )
              : selectedStart;

          var totalIncome = 0;
          var totalExpense = 0;
          var previousIncome = 0;
          var previousExpense = 0;
          var weeklyExpense = 0;

          final categoryTotals = <String, int>{};
          final dailyExpenses = List<int>.filled(7, 0);
          final recentTransactions = <TransactionEntry>[];

          final today = DateTime(now.year, now.month, now.day);
          final firstDay = today.subtract(const Duration(days: 6));
          final tomorrow = today.add(const Duration(days: 1));

          for (final transaction in transactions) {
            final txDate = transaction.transactionDate;

            final isCurrentPeriod =
                !txDate.isBefore(selectedStart) &&
                txDate.isBefore(currentPeriodEnd);

            if (isCurrentPeriod) {
              if (recentTransactions.length < 3) {
                recentTransactions.add(transaction);
              }

              if (transaction.type == 'income') {
                totalIncome += transaction.amount;
              } else if (transaction.type == 'expense') {
                totalExpense += transaction.amount;
                categoryTotals.update(
                  transaction.category,
                  (current) => current + transaction.amount,
                  ifAbsent: () => transaction.amount,
                );
              }
            } else if (!txDate.isBefore(previousStart) &&
                txDate.isBefore(previousEnd)) {
              if (transaction.type == 'income') {
                previousIncome += transaction.amount;
              } else if (transaction.type == 'expense') {
                previousExpense += transaction.amount;
              }
            }

            if (transaction.type == 'expense' &&
                !txDate.isBefore(firstDay) &&
                txDate.isBefore(tomorrow)) {
              final dayIndex = DateTime(
                txDate.year,
                txDate.month,
                txDate.day,
              ).difference(firstDay).inDays;
              if (dayIndex >= 0 && dayIndex < 7) {
                weeklyExpense += transaction.amount;
                dailyExpenses[dayIndex] += transaction.amount;
              }
            }
          }

          final categorySpending = categoryTotals.entries.map((entry) {
            final percentage = totalExpense == 0
                ? 0.0
                : (entry.value / totalExpense) * 100;
            return DashboardCategorySpending(
              category: entry.key,
              amount: entry.value,
              percentage: percentage,
            );
          }).toList()..sort((a, b) => b.amount.compareTo(a.amount));

          double? calculateChange(int current, int previous) {
            if (previous == 0) {
              return current == 0 ? 0.0 : null;
            }
            return ((current - previous) / previous) * 100;
          }

          return AsyncData<DashboardSummary>(
            DashboardSummary(
              totalIncome: totalIncome,
              totalExpense: totalExpense,
              totalBalance: totalWalletBalance,
              previousMonthIncome: previousIncome,
              previousMonthExpense: previousExpense,
              incomeChangePercentage: calculateChange(
                totalIncome,
                previousIncome,
              ),
              expenseChangePercentage: calculateChange(
                totalExpense,
                previousExpense,
              ),
              categorySpending: List.unmodifiable(categorySpending),
              weeklyExpense: weeklyExpense,
              weeklyExpensesByDay: List.unmodifiable(dailyExpenses),
              recentTransactions: List.unmodifiable(recentTransactions),
            ),
          );
        },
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
