import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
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
          ),
        );
  }

  // Update wallet using its desired current balance.
  Future<int> updateWallet({
    required int id,
    required String name,
    required String type,
    required int currentBalance,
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

      // Get all transactions associated with this wallet.
      final transactions = await (_database.select(
        _database.transactions,
      )..where((t) => t.walletId.equals(id))).get();

      var totalIncome = 0;
      var totalExpense = 0;

      for (final transaction in transactions) {
        final type = transaction.type.toLowerCase();

        if (type == 'income') {
          totalIncome += transaction.amount;
        } else if (type == 'expense') {
          totalExpense += transaction.amount;
        }
      }

      // Include transfers so future balance corrections
      // remain accurate after the transfer feature is enabled.
      final transfers =
          await (_database.select(_database.transfers)..where(
                (t) =>
                    t.sourceWalletId.equals(id) |
                    t.destinationWalletId.equals(id),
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

      final savingsMovements = await (_database.select(
        _database.savingsMovements,
      )..where((m) => m.walletId.equals(id) & m.isVoided.equals(false))).get();
      var savingsOut = 0;
      var savingsIn = 0;
      for (final movement in savingsMovements) {
        if (SavingsMovementType.fromStorageKey(movement.type) ==
            SavingsMovementType.withdrawal) {
          savingsIn += movement.amount;
        } else {
          savingsOut += movement.amount;
        }
      }

      // Current Balance =
      // Initial Balance + Income - Expense + Transfer In - Transfer Out
      // - Loan Out + Loan Repayment In - Savings Out + Savings In.
      //
      // Solve the equation for Initial Balance.
      final adjustedInitialBalance =
          currentBalance -
          totalIncome +
          totalExpense -
          transferIn +
          transferOut +
          loansOut -
          repaymentsIn +
          savingsOut -
          savingsIn;

      return (_database.update(
        _database.wallets,
      )..where((w) => w.id.equals(id))).write(
        WalletsCompanion(
          name: Value(normalizedName),
          type: Value(type),
          initialBalance: Value(adjustedInitialBalance),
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
                    g.fundingWalletId.equals(id) & g.isArchived.equals(false),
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
