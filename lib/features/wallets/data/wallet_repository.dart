import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/wallet_ledger_helper.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../savings/domain/savings_models.dart';

class WalletRepository {
  final AppDatabase _database;

  WalletRepository(this._database);

  // Watch all wallets.
  Stream<List<WalletEntry>> watchWallets() {
    return (_database.select(_database.wallets)..orderBy([
          (w) => OrderingTerm(expression: w.isArchived, mode: OrderingMode.asc),
          (w) => OrderingTerm(expression: w.name, mode: OrderingMode.asc),
        ]))
        .watch();
  }

  // Add wallet.
  Future<int> addWallet({
    required String name,
    required String type,
    int initialBalance = 0,
    bool isSavingsWallet = false,
  }) async {
    final normalizedName = name.trim();

    _validateWallet(
      name: normalizedName,
      type: type,
      initialBalance: initialBalance,
    );

    await _ensureUniqueName(normalizedName);

    return _database
        .into(_database.wallets)
        .insert(
          WalletsCompanion.insert(
            name: normalizedName,
            type: type,
            initialBalance: Value(initialBalance),
            isSavingsWallet: Value(isSavingsWallet),
          ),
        );
  }

  // Update wallet using its desired current balance and optional Savings Wallet
  // designation.
  Future<int> updateWallet({
    required int id,
    required String name,
    required String type,
    required int currentBalance,
    bool? isSavingsWallet,
  }) async {
    final normalizedName = name.trim();

    _validateWalletDetails(name: normalizedName, type: type);

    if (currentBalance < 0) {
      throw ArgumentError('Current balance cannot be negative.');
    }

    await _ensureUniqueName(normalizedName, excludingId: id);

    return _database.transaction(() async {
      final existingWallet = await (_database.select(
        _database.wallets,
      )..where((w) => w.id.equals(id))).getSingleOrNull();

      if (existingWallet == null) {
        throw StateError('Wallet not found.');
      }

      final nextIsSavingsWallet =
          isSavingsWallet ?? existingWallet.isSavingsWallet;

      // Guard disabling Savings Wallet designation when goals, allocations, or
      // unreconciled savings balances still depend on this wallet.
      if (existingWallet.isSavingsWallet && !nextIsSavingsWallet) {
        final activeGoals =
            await (_database.select(_database.savingsGoals)..where(
                  (g) =>
                      g.fundingWalletId.equals(id) &
                      g.isArchived.equals(false) &
                      g.isDeleted.equals(false),
                ))
                .get();
        if (activeGoals.isNotEmpty) {
          throw StateError(
            'Cannot disable Savings Wallet while ${activeGoals.length} active '
            'savings ${activeGoals.length == 1 ? 'goal depends' : 'goals depend'} '
            'on it. Archive or move those goals first.',
          );
        }

        final totalAllocated =
            await WalletLedgerHelper.computeTotalGoalAllocationsForWallet(
              _database,
              id,
            );
        if (totalAllocated > 0) {
          throw StateError(
            'Cannot disable Savings Wallet while ${PulseFormatter.rupiah(totalAllocated)} '
            'remains allocated to savings goals. Withdraw goal allocations first.',
          );
        }

        final actualBalance = await WalletLedgerHelper.computeWalletBalance(
          _database,
          id,
        );
        if (actualBalance > 0 || currentBalance > 0) {
          throw StateError(
            'Transfer out or reconcile the remaining ${PulseFormatter.rupiah(actualBalance)} '
            'savings balance before disabling Savings Wallet.',
          );
        }
      }

      // Guard manual balance adjustments on a Savings Wallet so balance never
      // drops below allocated goals.
      if (nextIsSavingsWallet) {
        final totalAllocated =
            await WalletLedgerHelper.computeTotalGoalAllocationsForWallet(
              _database,
              id,
            );
        if (currentBalance < totalAllocated) {
          throw StateError(
            'Balance cannot be lower than allocated savings goals '
            '(${PulseFormatter.rupiah(totalAllocated)} allocated).',
          );
        }
      }

      // Get all transactions associated with this wallet.
      final transactions = await (_database.select(
        _database.transactions,
      )..where((t) => t.walletId.equals(id))).get();

      var totalIncome = 0;
      var totalExpense = 0;

      for (final transaction in transactions) {
        final txType = transaction.type.toLowerCase();

        if (txType == 'income') {
          totalIncome += transaction.amount;
        } else if (txType == 'expense') {
          totalExpense += transaction.amount;
        }
      }

      // Include non-voided transfers (standard + real savings transfers).
      final transfers =
          await (_database.select(_database.transfers)..where(
                (t) =>
                    (t.sourceWalletId.equals(id) |
                        t.destinationWalletId.equals(id)) &
                    t.isVoided.equals(false),
              ))
              .get();

      var transferIn = 0;
      var transferOut = 0;

      for (final transfer in transfers) {
        if (transfer.destinationWalletId == id) {
          transferIn += transfer.amount;
        }

        if (transfer.sourceWalletId == id) {
          transferOut += transfer.amount;
        }
      }

      final outgoingLoans =
          await (_database.select(_database.loans)..where(
                (l) => l.sourceWalletId.equals(id) & l.isVoided.equals(false),
              ))
              .get();
      final loansOut = outgoingLoans.fold<int>(0, (sum, l) => sum + l.amount);

      final incomingRepayments =
          await (_database.select(_database.loanRepayments)..where(
                (r) =>
                    r.destinationWalletId.equals(id) & r.isVoided.equals(false),
              ))
              .get();
      final repaymentsIn = incomingRepayments.fold<int>(
        0,
        (sum, r) => sum + r.amount,
      );

      final legacySavingsMovements =
          await (_database.select(_database.savingsMovements)..where(
                (m) =>
                    m.walletId.equals(id) &
                    m.isVoided.equals(false) &
                    m.isLegacyVirtual.equals(true),
              ))
              .get();
      var legacySavingsOut = 0;
      var legacySavingsIn = 0;
      for (final movement in legacySavingsMovements) {
        if (SavingsMovementType.fromStorageKey(movement.type) ==
            SavingsMovementType.withdrawal) {
          legacySavingsIn += movement.amount;
        } else {
          legacySavingsOut += movement.amount;
        }
      }

      // Current Balance =
      // Initial Balance + Income - Expense + Transfer In - Transfer Out
      // - Loan Out + Loan Repayment In - Legacy Savings Out + Legacy Savings In.
      final adjustedInitialBalance =
          currentBalance -
          totalIncome +
          totalExpense -
          transferIn +
          transferOut +
          loansOut -
          repaymentsIn +
          legacySavingsOut -
          legacySavingsIn;

      return (_database.update(
        _database.wallets,
      )..where((w) => w.id.equals(id))).write(
        WalletsCompanion(
          name: Value(normalizedName),
          type: Value(type),
          initialBalance: Value(adjustedInitialBalance),
          isSavingsWallet: Value(nextIsSavingsWallet),
        ),
      );
    });
  }

  // Archive or restore wallet.
  Future<int> setArchived({required int id, required bool archived}) async {
    if (archived) {
      final activeWallets = await (_database.select(
        _database.wallets,
      )..where((w) => w.isArchived.equals(false))).get();

      final isActiveWallet = activeWallets.any((wallet) => wallet.id == id);

      if (isActiveWallet && activeWallets.length <= 1) {
        throw StateError('At least one active wallet is required.');
      }

      final linkedGoals =
          await (_database.select(_database.savingsGoals)..where(
                (g) =>
                    g.fundingWalletId.equals(id) &
                    g.isArchived.equals(false) &
                    g.isDeleted.equals(false),
              ))
              .get();
      if (linkedGoals.isNotEmpty) {
        throw StateError(
          'Reassign active savings goals using this wallet before archiving it.',
        );
      }
    }

    return (_database.update(_database.wallets)..where((w) => w.id.equals(id)))
        .write(WalletsCompanion(isArchived: Value(archived)));
  }

  // Check duplicate wallet names.
  Future<void> _ensureUniqueName(String name, {int? excludingId}) async {
    final wallets = await _database.select(_database.wallets).get();

    final duplicate = wallets.any((wallet) {
      return wallet.id != excludingId &&
          wallet.name.trim().toLowerCase() == name.toLowerCase();
    });

    if (duplicate) {
      throw ArgumentError('A wallet with this name already exists.');
    }
  }

  // Validate wallet details.
  void _validateWalletDetails({required String name, required String type}) {
    const allowedTypes = ['cash', 'bank', 'e_wallet', 'other'];

    if (name.isEmpty) {
      throw ArgumentError('Wallet name cannot be empty.');
    }

    if (name.length > 50) {
      throw ArgumentError('Wallet name cannot exceed 50 characters.');
    }

    if (!allowedTypes.contains(type)) {
      throw ArgumentError('Invalid wallet type.');
    }
  }

  // Validate new wallet.
  void _validateWallet({
    required String name,
    required String type,
    required int initialBalance,
  }) {
    _validateWalletDetails(name: name, type: type);

    if (initialBalance < 0) {
      throw ArgumentError('Initial balance cannot be negative.');
    }
  }
}
