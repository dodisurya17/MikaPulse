import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../demon_court/data/demon_court_provider.dart';
import '../application/loan_reminder_scheduler.dart';
import '../domain/loan_models.dart';
import 'loan_repository.dart';

final loanReminderSchedulerProvider = Provider<LoanReminderScheduler>(
  (ref) => AndroidLoanReminderScheduler.instance,
);

final loanRepositoryProvider = Provider<LoanRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  final scheduler = ref.watch(loanReminderSchedulerProvider);
  return LoanRepository(
    database,
    reminderScheduler: scheduler,
    onExpOutcome: ref.read(demonCourtFeedbackProvider.notifier).emit,
  );
});

final loansStreamProvider = StreamProvider<List<LoanEntry>>((ref) {
  return ref.watch(loanRepositoryProvider).watchLoans();
});

final loanRepaymentsStreamProvider = StreamProvider<List<LoanRepaymentEntry>>((
  ref,
) {
  return ref.watch(loanRepositoryProvider).watchAllRepayments();
});

final loansOverviewProvider = Provider<AsyncValue<LoansOverviewSummary>>((ref) {
  final loansAsync = ref.watch(loansStreamProvider);
  final repaymentsAsync = ref.watch(loanRepaymentsStreamProvider);

  return loansAsync.when(
    data: (loans) => repaymentsAsync.when(
      data: (repayments) => AsyncData<LoansOverviewSummary>(
        LoanCalculator.buildOverview(loans, repayments),
      ),
      loading: () => const AsyncLoading<LoansOverviewSummary>(),
      error: (error, stackTrace) =>
          AsyncError<LoansOverviewSummary>(error, stackTrace),
    ),
    loading: () => const AsyncLoading<LoansOverviewSummary>(),
    error: (error, stackTrace) =>
        AsyncError<LoansOverviewSummary>(error, stackTrace),
  );
});

final loanDetailsByIdProvider = Provider.family<AsyncValue<LoanDetails?>, int>((
  ref,
  loanId,
) {
  return ref.watch(loansOverviewProvider).whenData((overview) {
    for (final item in overview.loans) {
      if (item.loan.id == loanId) return item;
    }
    return null;
  });
});
