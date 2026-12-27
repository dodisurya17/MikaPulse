import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../transactions/data/transaction_provider.dart';
import '../../wallets/data/wallet_provider.dart';

// ============================================================
// DASHBOARD MONTH SELECTION
// ============================================================

class DashboardSelectedMonthNotifier extends Notifier<DateTime> {
  DateTime _normalizeMonth(DateTime date) {
    final selected = DateTime(date.year, date.month);
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    // Dashboard tidak boleh memilih bulan di masa depan.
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

// ============================================================
// CATEGORY SPENDING MODEL
// ============================================================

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

// ============================================================
// DASHBOARD SUMMARY MODEL
// ============================================================

class DashboardSummary {
  // Income dan Expense berdasarkan periode yang dipilih.
  final int totalIncome;
  final int totalExpense;

  // Saldo aktual seluruh wallet.
  final int totalBalance;

  // Perbandingan dengan periode sebelumnya.
  final int previousMonthIncome;
  final int previousMonthExpense;
  final double? incomeChangePercentage;
  final double? expenseChangePercentage;

  // Pengeluaran berdasarkan kategori pada periode terpilih.
  final List<DashboardCategorySpending> categorySpending;

  // Rolling 7 days.
  final int weeklyExpense;
  final List<int> weeklyExpensesByDay;

  // Tiga transaksi terbaru pada periode terpilih.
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

// ============================================================
// DASHBOARD SUMMARY PROVIDER
// ============================================================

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

          // Bulan berjalan: sampai akhir hari ini.
          // Bulan lampau: seluruh bulan.
          final currentPeriodEnd = isCurrentMonth
              ? DateTime(now.year, now.month, now.day + 1)
              : selectedEnd;

          // Periode pembanding adalah bulan sebelumnya.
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

          final categoryTotals = <String, int>{};

          // ====================================================
          // ROLLING 7-DAY PERIOD
          // ====================================================

          var weeklyExpense = 0;

          final dailyExpenses = List<int>.filled(7, 0);

          final today = DateTime(now.year, now.month, now.day);
          final firstDay = today.subtract(const Duration(days: 6));
          final tomorrow = today.add(const Duration(days: 1));

          // ====================================================
          // TRANSACTION AGGREGATION
          // ====================================================

          for (final transaction in transactions) {
            final transactionDate = transaction.transactionDate;

            final isCurrentPeriod =
                !transactionDate.isBefore(selectedStart) &&
                transactionDate.isBefore(currentPeriodEnd);

            final isPreviousPeriod =
                !transactionDate.isBefore(previousStart) &&
                transactionDate.isBefore(previousEnd);

            // Current selected period.
            if (isCurrentPeriod) {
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
            }

            // Previous comparison period.
            if (isPreviousPeriod) {
              if (transaction.type == 'income') {
                previousIncome += transaction.amount;
              } else if (transaction.type == 'expense') {
                previousExpense += transaction.amount;
              }
            }

            // Rolling seven-day expense, independent of selected month.
            if (transaction.type == 'expense') {
              final dateOnly = DateTime(
                transactionDate.year,
                transactionDate.month,
                transactionDate.day,
              );

              final isWithinLastSevenDays =
                  !dateOnly.isBefore(firstDay) && dateOnly.isBefore(tomorrow);

              if (isWithinLastSevenDays) {
                weeklyExpense += transaction.amount;

                final dayIndex = dateOnly.difference(firstDay).inDays;

                dailyExpenses[dayIndex] += transaction.amount;
              }
            }
          }

          // ====================================================
          // CATEGORY SUMMARY
          // ====================================================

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

          // ====================================================
          // RECENT TRANSACTIONS
          // ====================================================

          final periodTransactions =
              transactions
                  .where(
                    (transaction) =>
                        !transaction.transactionDate.isBefore(selectedStart) &&
                        transaction.transactionDate.isBefore(currentPeriodEnd),
                  )
                  .toList()
                ..sort(
                  (a, b) => b.transactionDate.compareTo(a.transactionDate),
                );

          // ====================================================
          // COMPARISON PERCENTAGE
          // ====================================================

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

              // Saldo tidak mengikuti filter bulan.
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

              recentTransactions: periodTransactions.take(3).toList(),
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
