import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../loans/data/loan_provider.dart';
import '../../transactions/data/transaction_provider.dart';
import '../../wallets/data/wallet_provider.dart';
import '../../budget/data/budget_provider.dart';
import '../domain/insights_calculator.dart';
import '../domain/financial_health_calculator.dart';

class InsightsPeriodNotifier extends Notifier<int> {
  @override
  int build() => 6;

  void setPeriod(int months) {
    const allowedPeriods = [1, 3, 6, 12];

    if (!allowedPeriods.contains(months)) return;

    state = months;
  }
}

final insightsPeriodProvider = NotifierProvider<InsightsPeriodNotifier, int>(
  InsightsPeriodNotifier.new,
);

final insightsProvider = Provider<AsyncValue<InsightsSummary>>((ref) {
  final transactionsAsync = ref.watch(transactionsProvider);
  final walletsAsync = ref.watch(walletsProvider);
  final transfersAsync = ref.watch(transfersProvider);
  final loansAsync = ref.watch(loansStreamProvider);
  final repaymentsAsync = ref.watch(loanRepaymentsStreamProvider);
  final monthCount = ref.watch(insightsPeriodProvider);

  return transactionsAsync.when(
    data: (transactions) => walletsAsync.when(
      data: (wallets) => transfersAsync.when(
        data: (transfers) => loansAsync.when(
          data: (loans) => repaymentsAsync.when(
            data: (repayments) => AsyncData<InsightsSummary>(
              InsightsCalculator.calculate(
                transactions,
                wallets: wallets,
                transfers: transfers,
                loans: loans,
                loanRepayments: repayments,
                monthCount: monthCount,
              ),
            ),
            loading: () => const AsyncLoading<InsightsSummary>(),
            error: (error, stackTrace) =>
                AsyncError<InsightsSummary>(error, stackTrace),
          ),
          loading: () => const AsyncLoading<InsightsSummary>(),
          error: (error, stackTrace) =>
              AsyncError<InsightsSummary>(error, stackTrace),
        ),
        loading: () => const AsyncLoading<InsightsSummary>(),
        error: (error, stackTrace) =>
            AsyncError<InsightsSummary>(error, stackTrace),
      ),
      loading: () => const AsyncLoading<InsightsSummary>(),
      error: (error, stackTrace) =>
          AsyncError<InsightsSummary>(error, stackTrace),
    ),
    loading: () => const AsyncLoading<InsightsSummary>(),
    error: (error, stackTrace) =>
        AsyncError<InsightsSummary>(error, stackTrace),
  );
});

final financialHealthProvider = Provider<AsyncValue<FinancialHealthSummary>>((
  ref,
) {
  final transactionsAsync = ref.watch(transactionsProvider);

  final now = DateTime.now();
  final currentMonth = DateTime(now.year, now.month);

  final budgetsAsync = ref.watch(monthlyBudgetsProvider(currentMonth));

  return transactionsAsync.when(
    data: (transactions) {
      return budgetsAsync.when(
        data: (budgets) {
          final summary = FinancialHealthCalculator.calculateForMonth(
            transactions: transactions,
            budgets: budgets,
            referenceDate: now,
          );

          return AsyncData<FinancialHealthSummary>(summary);
        },
        loading: () => const AsyncLoading<FinancialHealthSummary>(),
        error: (error, stackTrace) =>
            AsyncError<FinancialHealthSummary>(error, stackTrace),
      );
    },
    loading: () => const AsyncLoading<FinancialHealthSummary>(),
    error: (error, stackTrace) =>
        AsyncError<FinancialHealthSummary>(error, stackTrace),
  );
});
