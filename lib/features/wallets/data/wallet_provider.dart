import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../transactions/data/transaction_provider.dart';
import 'transfer_repository.dart';
import 'wallet_repository.dart';

class WalletBalance {
  final WalletEntry wallet;
  final int totalIncome;
  final int totalExpense;
  final int totalTransferIn;
  final int totalTransferOut;

  const WalletBalance({
    required this.wallet,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalTransferIn,
    required this.totalTransferOut,
  });

  int get balance =>
      wallet.initialBalance +
      totalIncome -
      totalExpense +
      totalTransferIn -
      totalTransferOut;
}

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return WalletRepository(database);
});

final transferRepositoryProvider = Provider<TransferRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return TransferRepository(database);
});

final walletsProvider = StreamProvider<List<WalletEntry>>((ref) {
  final repository = ref.watch(walletRepositoryProvider);
  return repository.watchWallets();
});

/// Memoized lookup map from wallet ID to display name so presentation widgets
/// do not rebuild this map on every frame.
final walletNamesByIdProvider = Provider<Map<int, String>>((ref) {
  final walletsAsync = ref.watch(walletsProvider);
  return walletsAsync.maybeWhen(
    data: (wallets) =>
        Map<int, String>.unmodifiable({for (final w in wallets) w.id: w.name}),
    orElse: () => const <int, String>{},
  );
});

final activeWalletsProvider = Provider<AsyncValue<List<WalletEntry>>>((ref) {
  return ref
      .watch(walletsProvider)
      .whenData(
        (wallets) => wallets.where((wallet) => !wallet.isArchived).toList(),
      );
});

final transfersProvider = StreamProvider<List<TransferEntry>>((ref) {
  final repository = ref.watch(transferRepositoryProvider);
  return repository.watchTransfers();
});

/// Calculates balances across all wallets in O(W + T + X) linear time.
final walletBalancesProvider = Provider<AsyncValue<List<WalletBalance>>>((ref) {
  final walletsAsync = ref.watch(walletsProvider);
  final transactionsAsync = ref.watch(transactionsProvider);
  final transfersAsync = ref.watch(transfersProvider);

  return walletsAsync.when(
    data: (wallets) {
      return transactionsAsync.when(
        data: (transactions) {
          return transfersAsync.when(
            data: (transfers) {
              final incomeByWallet = <int, int>{};
              final expenseByWallet = <int, int>{};
              final transferInByWallet = <int, int>{};
              final transferOutByWallet = <int, int>{};

              for (final transaction in transactions) {
                final walletId = transaction.walletId;
                if (walletId == null) continue;

                if (transaction.type == 'income') {
                  incomeByWallet.update(
                    walletId,
                    (total) => total + transaction.amount,
                    ifAbsent: () => transaction.amount,
                  );
                } else if (transaction.type == 'expense') {
                  expenseByWallet.update(
                    walletId,
                    (total) => total + transaction.amount,
                    ifAbsent: () => transaction.amount,
                  );
                }
              }

              for (final transfer in transfers) {
                transferInByWallet.update(
                  transfer.destinationWalletId,
                  (total) => total + transfer.amount,
                  ifAbsent: () => transfer.amount,
                );
                transferOutByWallet.update(
                  transfer.sourceWalletId,
                  (total) => total + transfer.amount,
                  ifAbsent: () => transfer.amount,
                );
              }

              final balances = wallets
                  .map((wallet) {
                    return WalletBalance(
                      wallet: wallet,
                      totalIncome: incomeByWallet[wallet.id] ?? 0,
                      totalExpense: expenseByWallet[wallet.id] ?? 0,
                      totalTransferIn: transferInByWallet[wallet.id] ?? 0,
                      totalTransferOut: transferOutByWallet[wallet.id] ?? 0,
                    );
                  })
                  .toList(growable: false);

              return AsyncData<List<WalletBalance>>(balances);
            },
            loading: () => const AsyncLoading<List<WalletBalance>>(),
            error: (error, stackTrace) =>
                AsyncError<List<WalletBalance>>(error, stackTrace),
          );
        },
        loading: () => const AsyncLoading<List<WalletBalance>>(),
        error: (error, stackTrace) =>
            AsyncError<List<WalletBalance>>(error, stackTrace),
      );
    },
    loading: () => const AsyncLoading<List<WalletBalance>>(),
    error: (error, stackTrace) =>
        AsyncError<List<WalletBalance>>(error, stackTrace),
  );
});

final totalWalletBalanceProvider = Provider<AsyncValue<int>>((ref) {
  return ref
      .watch(walletBalancesProvider)
      .whenData(
        (walletBalances) => walletBalances.fold<int>(
          0,
          (total, wallet) => total + wallet.balance,
        ),
      );
});
