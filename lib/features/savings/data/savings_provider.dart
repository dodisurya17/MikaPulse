import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../wallets/data/wallet_provider.dart';
import '../domain/savings_models.dart';
import 'savings_repository.dart';

final savingsRepositoryProvider = Provider<SavingsRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return SavingsRepository(database);
});

final savingsGoalsStreamProvider = StreamProvider<List<SavingsGoalEntry>>((
  ref,
) {
  return ref.watch(savingsRepositoryProvider).watchGoals();
});

final savingsMovementsStreamProvider =
    StreamProvider<List<SavingsMovementEntry>>((ref) {
      return ref.watch(savingsRepositoryProvider).watchAllMovements();
    });

final savingsTransfersStreamProvider = StreamProvider<List<TransferEntry>>((
  ref,
) {
  return ref.watch(savingsRepositoryProvider).watchSavingsTransfers();
});

/// Reactive overview combining real Savings Wallet balances, goal allocations,
/// and unallocated balances with zero double-counting.
final savingsOverviewProvider = Provider<AsyncValue<SavingsOverviewSummary>>((
  ref,
) {
  final goalsAsync = ref.watch(savingsGoalsStreamProvider);
  final movementsAsync = ref.watch(savingsMovementsStreamProvider);
  final walletBalancesAsync = ref.watch(walletBalancesProvider);

  return goalsAsync.when(
    data: (goals) => movementsAsync.when(
      data: (movements) => walletBalancesAsync.when(
        data: (walletBalances) => AsyncData<SavingsOverviewSummary>(
          SavingsCalculator.buildOverview(
            goals,
            movements,
            walletBalances: walletBalances,
          ),
        ),
        loading: () => const AsyncLoading<SavingsOverviewSummary>(),
        error: (error, stackTrace) =>
            AsyncError<SavingsOverviewSummary>(error, stackTrace),
      ),
      loading: () => const AsyncLoading<SavingsOverviewSummary>(),
      error: (error, stackTrace) =>
          AsyncError<SavingsOverviewSummary>(error, stackTrace),
    ),
    loading: () => const AsyncLoading<SavingsOverviewSummary>(),
    error: (error, stackTrace) =>
        AsyncError<SavingsOverviewSummary>(error, stackTrace),
  );
});

/// Reactive lookup for a single savings goal detail screen.
final savingsGoalDetailsProvider =
    Provider.family<AsyncValue<SavingsGoalDetails?>, int>((ref, goalId) {
      return ref.watch(savingsOverviewProvider).whenData((overview) {
        for (final details in overview.goals) {
          if (details.goal.id == goalId) return details;
        }
        return null;
      });
    });

/// Active dedicated Savings Wallets (for Add Savings destinations & Goals).
final activeSavingsWalletsProvider = Provider<AsyncValue<List<WalletBalance>>>((
  ref,
) {
  return ref
      .watch(walletBalancesProvider)
      .whenData(
        (balances) => balances
            .where((wb) => !wb.wallet.isArchived && wb.wallet.isSavingsWallet)
            .toList(growable: false),
      );
});

/// Active ordinary (non-savings) wallets (for Add Savings sources & Withdrawal destinations).
final activeOrdinaryWalletsProvider = Provider<AsyncValue<List<WalletBalance>>>(
  (ref) {
    return ref
        .watch(walletBalancesProvider)
        .whenData(
          (balances) => balances
              .where(
                (wb) => !wb.wallet.isArchived && !wb.wallet.isSavingsWallet,
              )
              .toList(growable: false),
        );
  },
);
