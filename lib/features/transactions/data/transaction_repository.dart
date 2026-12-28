import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/wallet_ledger_helper.dart';
import '../../../core/utils/currency_formatter.dart';

class TransactionRepository {
  final AppDatabase _database;

  TransactionRepository(this._database);

  // Watch all transactions, newest first with deterministic ID tiebreaker.
  Stream<List<TransactionEntry>> watchTransactions() {
    return (_database.select(_database.transactions)..orderBy([
          (t) => OrderingTerm(
            expression: t.transactionDate,
            mode: OrderingMode.desc,
          ),
          (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
        ]))
        .watch();
  }

  // Add transaction.
  Future<int> addTransaction({
    required String title,
    required int amount,
    required String type,
    required String category,
    required DateTime transactionDate,
    required int walletId,
    String? note,
  }) async {
    _validateTransaction(
      title: title,
      amount: amount,
      type: type,
      category: category,
    );

    await _validateWallet(walletId);

    return _database.transaction(() async {
      if (type == 'expense') {
        await WalletLedgerHelper.assertSavingsWalletAllocationIntegrity(
          _database,
          walletId,
          balanceDelta: -amount,
        );
      }

      final transactionId = await _database
          .into(_database.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: title.trim(),
              amount: amount,
              type: type,
              category: category,
              transactionDate: transactionDate,
              walletId: Value(walletId),
              note: Value(_normalizeNote(note)),
            ),
          );

      await _createTransactionNotification(
        title: title.trim(),
        amount: amount,
        type: type,
      );

      if (type == 'expense') {
        await _createBudgetThresholdNotifications(
          amount: amount,
          category: category,
          transactionDate: transactionDate,
        );
      }

      return transactionId;
    });
  }

  Future<void> _createTransactionNotification({
    required String title,
    required int amount,
    required String type,
  }) async {
    final isIncome = type == 'income';
    final formattedAmount = PulseFormatter.rupiah(amount);

    await _database
        .into(_database.appNotifications)
        .insert(
          AppNotificationsCompanion.insert(
            title: isIncome ? 'Pemasukan dicatat' : 'Pengeluaran dicatat',
            message: '$title · $formattedAmount',
            type: 'transaction',
          ),
        );
  }

  Future<void> _createBudgetThresholdNotifications({
    required int amount,
    required String category,
    required DateTime transactionDate,
  }) async {
    final monthStart = DateTime(transactionDate.year, transactionDate.month);
    final nextMonth = DateTime(transactionDate.year, transactionDate.month + 1);

    final budget =
        await (_database.select(_database.budgets)..where(
              (item) =>
                  item.category.equals(category) &
                  item.budgetMonth.equals(monthStart),
            ))
            .getSingleOrNull();

    if (budget == null || budget.amount <= 0) return;

    final expenses =
        await (_database.select(_database.transactions)..where(
              (item) =>
                  item.type.equals('expense') &
                  item.category.equals(category) &
                  item.transactionDate.isBiggerOrEqualValue(monthStart) &
                  item.transactionDate.isSmallerThanValue(nextMonth),
            ))
            .get();

    final currentExpense = expenses.fold<int>(
      0,
      (total, item) => total + item.amount,
    );
    final previousExpense = currentExpense - amount;

    for (final threshold in const [80, 100]) {
      final crossedThreshold =
          previousExpense * 100 < budget.amount * threshold &&
          currentExpense * 100 >= budget.amount * threshold;

      if (!crossedThreshold) continue;

      final monthKey =
          '${transactionDate.year}-${transactionDate.month.toString().padLeft(2, '0')}';
      final deduplicationKey = 'budget:$monthKey:$category:$threshold';
      final existing =
          await (_database.select(_database.appNotifications)..where(
                (item) => item.deduplicationKey.equals(deduplicationKey),
              ))
              .getSingleOrNull();

      if (existing != null) continue;

      await _database
          .into(_database.appNotifications)
          .insert(
            AppNotificationsCompanion.insert(
              title: threshold == 100
                  ? 'Anggaran kategori terlampaui'
                  : 'Anggaran kategori hampir habis',
              message: threshold == 100
                  ? 'Pengeluaran $category sudah mencapai atau melewati anggaran periode ${monthStart.month}/${monthStart.year}.'
                  : 'Pengeluaran $category sudah mencapai 80% dari anggaran periode ${monthStart.month}/${monthStart.year}.',
              type: 'budget',
              deduplicationKey: Value(deduplicationKey),
            ),
          );
    }
  }

  // Update existing transaction.
  Future<int> updateTransaction({
    required int id,
    required String title,
    required int amount,
    required String type,
    required String category,
    required DateTime transactionDate,
    required int walletId,
    String? note,
  }) async {
    _validateTransaction(
      title: title,
      amount: amount,
      type: type,
      category: category,
    );

    await _validateWallet(walletId);

    return _database.transaction(() async {
      final existing = await (_database.select(
        _database.transactions,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null) {
        final deltas = <int, int>{};
        if (existing.walletId != null) {
          final oldEffect = existing.type == 'income'
              ? existing.amount
              : -existing.amount;
          deltas.update(
            existing.walletId!,
            (v) => v - oldEffect,
            ifAbsent: () => -oldEffect,
          );
        }
        final newEffect = type == 'income' ? amount : -amount;
        deltas.update(
          walletId,
          (v) => v + newEffect,
          ifAbsent: () => newEffect,
        );
        for (final entry in deltas.entries) {
          if (entry.value < 0) {
            await WalletLedgerHelper.assertSavingsWalletAllocationIntegrity(
              _database,
              entry.key,
              balanceDelta: entry.value,
            );
          }
        }
      }

      return (_database.update(
        _database.transactions,
      )..where((t) => t.id.equals(id))).write(
        TransactionsCompanion(
          title: Value(title.trim()),
          amount: Value(amount),
          type: Value(type),
          category: Value(category),
          transactionDate: Value(transactionDate),
          walletId: Value(walletId),
          note: Value(_normalizeNote(note)),
        ),
      );
    });
  }

  // Delete transaction.
  Future<int> deleteTransaction(int id) {
    return _database.transaction(() async {
      final existing = await (_database.select(
        _database.transactions,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing != null &&
          existing.walletId != null &&
          existing.type == 'income') {
        await WalletLedgerHelper.assertSavingsWalletAllocationIntegrity(
          _database,
          existing.walletId!,
          balanceDelta: -existing.amount,
        );
      }

      return (_database.delete(
        _database.transactions,
      )..where((t) => t.id.equals(id))).go();
    });
  }

  // Ensure selected wallet exists.
  Future<void> _validateWallet(int walletId) async {
    final wallet = await (_database.select(
      _database.wallets,
    )..where((w) => w.id.equals(walletId))).getSingleOrNull();

    if (wallet == null) {
      throw ArgumentError('Selected wallet does not exist.');
    }
  }

  // Validate transaction data.
  void _validateTransaction({
    required String title,
    required int amount,
    required String type,
    required String category,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Title cannot be empty');
    }

    if (amount <= 0) {
      throw ArgumentError('Amount must be greater than zero');
    }

    if (type != 'income' && type != 'expense') {
      throw ArgumentError('Type must be income or expense');
    }

    if (category.trim().isEmpty) {
      throw ArgumentError('Category cannot be empty');
    }
  }

  String? _normalizeNote(String? note) {
    final normalized = note?.trim();

    if (normalized == null || normalized.isEmpty) {
      return null;
    }

    return normalized;
  }
}
