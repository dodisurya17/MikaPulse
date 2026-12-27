import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../transactions/data/transaction_provider.dart';
import 'wallet_repository.dart';
import 'transfer_repository.dart';

// Wallet balance model.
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

  // Actual wallet balance.
  int get balance =>
      wallet.initialBalance +
      totalIncome -
      totalExpense +
      totalTransferIn -
      totalTransferOut;
}

// Wallet repository provider.
final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return WalletRepository(database);
});

// Transfer repository provider.
final transferRepositoryProvider = Provider<TransferRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return TransferRepository(database);
});

// Watch all wallets.
final walletsProvider = StreamProvider<List<WalletEntry>>((ref) {
  final repository = ref.watch(walletRepositoryProvider);
  return repository.watchWallets();
});

// Memoized lookup map so UI lists do not recreate it on every build.
final walletNamesByIdProvider = Provider<Map<int, String>>((ref) {
  return ref
      .watch(walletsProvider)
      .maybeWhen(
        data: (wallets) => Map<int, String>.unmodifiable({
          for (final wallet in wallets) wallet.id: wallet.name,
        }),
        orElse: () => const <int, String>{},
      );
});

// Watch active wallets only.
final activeWalletsProvider = Provider<AsyncValue<List<WalletEntry>>>((ref) {
  return ref
      .watch(walletsProvider)
      .whenData(
        (wallets) => wallets.where((wallet) => !wallet.isArchived).toList(),
      );
});

// Watch all transfers.
final transfersProvider = StreamProvider<List<TransferEntry>>((ref) {
  final repository = ref.watch(transferRepositoryProvider);
  return repository.watchTransfers();
});

// Calculate balance for each wallet.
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
              // Aggregate each transaction/transfer once. The previous
              // implementation rescanned both complete lists for every wallet
              // (O(wallets * (transactions + transfers))). This keeps the
              // calculation linear in the number of records.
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

// Calculate total balance across all wallets.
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
