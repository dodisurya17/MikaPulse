import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../loans/data/loan_provider.dart';
import '../../savings/data/savings_provider.dart';
import '../../transactions/data/transaction_provider.dart';
import '../../wallets/data/wallet_provider.dart';
import '../domain/unified_activity_models.dart';

/// Single reactive source of truth for the unified Activity timeline.
///
/// Combines existing Drift streams (`transactions`, `loans`, `loan_repayments`,
/// and non-transfer legacy `savings_movements`) into a memoized,
/// deterministically sorted list without duplicating storage or opening extra
/// database subscriptions.
final unifiedActivityItemsProvider =
    Provider<AsyncValue<List<UnifiedActivityItem>>>((ref) {
      final transactionsAsync = ref.watch(transactionsProvider);
      final loansAsync = ref.watch(loansStreamProvider);
      final repaymentsAsync = ref.watch(loanRepaymentsStreamProvider);
      final savingsMovementsAsync = ref.watch(savingsMovementsStreamProvider);
      final savingsGoalsAsync = ref.watch(savingsGoalsStreamProvider);
      final walletNames = ref.watch(walletNamesByIdProvider);

      return transactionsAsync.when(
        data: (transactions) {
          final loans = loansAsync.maybeWhen(
            data: (items) => items,
            orElse: () => const <LoanEntry>[],
          );
          final repayments = repaymentsAsync.maybeWhen(
            data: (items) => items,
            orElse: () => const <LoanRepaymentEntry>[],
          );
          final savingsMovements = savingsMovementsAsync.maybeWhen(
            data: (items) => items,
            orElse: () => const <SavingsMovementEntry>[],
          );
          final goalNames = savingsGoalsAsync.maybeWhen(
            data: (goals) => <int, String>{
              for (final goal in goals) goal.id: goal.name,
            },
            orElse: () => const <int, String>{},
          );

          return AsyncData<List<UnifiedActivityItem>>(
            UnifiedActivityProjector.project(
              transactions: transactions,
              loans: loans,
              loanRepayments: repayments,
              savingsMovements: savingsMovements,
              walletNames: walletNames,
              goalNames: goalNames,
            ),
          );
        },
        loading: () => const AsyncLoading<List<UnifiedActivityItem>>(),
        error: (error, stackTrace) =>
            AsyncError<List<UnifiedActivityItem>>(error, stackTrace),
      );
    });

/// Whether any non-transfer legacy virtual savings movements exist so the UI
/// only surfaces the optional `Savings` filter chip when relevant.
final hasLegacySavingsActivityProvider = Provider<bool>((ref) {
  return ref
      .watch(unifiedActivityItemsProvider)
      .maybeWhen(
        data: (items) => items.any((item) => item.isSavingsLegacy),
        orElse: () => false,
      );
});
