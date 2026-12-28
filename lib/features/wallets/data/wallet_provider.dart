import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/finance/pulse_financial_math.dart';
import '../../loans/data/loan_provider.dart';
import '../../savings/data/savings_provider.dart';
import '../../savings/domain/savings_models.dart';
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
  final int totalLoanOut;
  final int totalLoanRepaymentIn;
  final int totalSavingsOut;
  final int totalSavingsIn;

  const WalletBalance({
    required this.wallet,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalTransferIn,
    required this.totalTransferOut,
    this.totalLoanOut = 0,
    this.totalLoanRepaymentIn = 0,
    this.totalSavingsOut = 0,
    this.totalSavingsIn = 0,
  });

  // Actual available wallet balance: lending and savings contributions reduce
  // available cash; loan repayments and savings withdrawals increase cash.
  int get balance =>
      wallet.initialBalance +
      totalIncome -
      totalExpense +
      totalTransferIn -
      totalTransferOut -
      totalLoanOut +
      totalLoanRepaymentIn -
      totalSavingsOut +
      totalSavingsIn;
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
  final loansAsync = ref.watch(loansStreamProvider);
  final repaymentsAsync = ref.watch(loanRepaymentsStreamProvider);
  final savingsMovementsAsync = ref.watch(savingsMovementsStreamProvider);

  return walletsAsync.when(
    data: (wallets) {
      return transactionsAsync.when(
        data: (transactions) {
          return transfersAsync.when(
            data: (transfers) {
              return loansAsync.when(
                data: (loans) {
                  return repaymentsAsync.when(
                    data: (repayments) {
                      return savingsMovementsAsync.when(
                        data: (savingsMovements) {
                          final incomeByWallet = <int, int>{};
                          final expenseByWallet = <int, int>{};
                          final transferInByWallet = <int, int>{};
                          final transferOutByWallet = <int, int>{};
                          final loanOutByWallet = <int, int>{};
                          final loanRepaymentInByWallet = <int, int>{};
                          final savingsOutByWallet = <int, int>{};
                          final savingsInByWallet = <int, int>{};

                          for (final transaction in transactions) {
                            final walletId = transaction.walletId;
                            if (walletId == null) continue;

                            if (PulseFinancialMath.isIncomeType(
                              transaction.type,
                            )) {
                              incomeByWallet.update(
                                walletId,
                                (total) => total + transaction.amount,
                                ifAbsent: () => transaction.amount,
                              );
                            } else if (PulseFinancialMath.isExpenseType(
                              transaction.type,
                            )) {
                              expenseByWallet.update(
                                walletId,
                                (total) => total + transaction.amount,
                                ifAbsent: () => transaction.amount,
                              );
                            }
                          }

                          for (final transfer in transfers) {
                            if (transfer.isVoided) continue;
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

                          for (final loan in loans) {
                            if (loan.isVoided) continue;
                            loanOutByWallet.update(
                              loan.sourceWalletId,
                              (total) => total + loan.amount,
                              ifAbsent: () => loan.amount,
                            );
                          }

                          for (final repayment in repayments) {
                            if (repayment.isVoided) continue;
                            loanRepaymentInByWallet.update(
                              repayment.destinationWalletId,
                              (total) => total + repayment.amount,
                              ifAbsent: () => repayment.amount,
                            );
                          }

                          for (final movement in savingsMovements) {
                            // Only legacy v10 virtual allocations adjust wallet
                            // balances directly. Real v11+ savings transfers
                            // move balances via `transfers` (zero double-count).
                            if (movement.isVoided ||
                                !movement.isLegacyVirtual) {
                              continue;
                            }
                            if (SavingsMovementType.fromStorageKey(
                                  movement.type,
                                ) ==
                                SavingsMovementType.withdrawal) {
                              savingsInByWallet.update(
                                movement.walletId,
                                (total) => total + movement.amount,
                                ifAbsent: () => movement.amount,
                              );
                            } else {
                              savingsOutByWallet.update(
                                movement.walletId,
                                (total) => total + movement.amount,
                                ifAbsent: () => movement.amount,
                              );
                            }
                          }

                          final balances = wallets
                              .map((wallet) {
                                return WalletBalance(
                                  wallet: wallet,
                                  totalIncome: incomeByWallet[wallet.id] ?? 0,
                                  totalExpense: expenseByWallet[wallet.id] ?? 0,
                                  totalTransferIn:
                                      transferInByWallet[wallet.id] ?? 0,
                                  totalTransferOut:
                                      transferOutByWallet[wallet.id] ?? 0,
                                  totalLoanOut: loanOutByWallet[wallet.id] ?? 0,
                                  totalLoanRepaymentIn:
                                      loanRepaymentInByWallet[wallet.id] ?? 0,
                                  totalSavingsOut:
                                      savingsOutByWallet[wallet.id] ?? 0,
                                  totalSavingsIn:
                                      savingsInByWallet[wallet.id] ?? 0,
                                );
                              })
                              .toList(growable: false);

                          return AsyncData<List<WalletBalance>>(balances);
                        },
                        loading: () =>
                            const AsyncLoading<List<WalletBalance>>(),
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
