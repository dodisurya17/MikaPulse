import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/wallet_ledger_helper.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../demon_court/data/demon_court_exp_engine.dart';
import '../../demon_court/data/demon_court_progression_engine.dart';
import '../../demon_court/domain/demon_court_models.dart';

class TransactionRepository {
  final AppDatabase _database;
  final void Function(DemonCourtExpOutcome outcome)? onExpOutcome;

  TransactionRepository(this._database, {this.onExpOutcome});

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
    DateTime? createdAtOverride,
  }) async {
    _validateTransaction(
      title: title,
      amount: amount,
      type: type,
      category: category,
    );

    await _validateWallet(walletId);

    late DemonCourtExpOutcome expOutcome;

    final transactionId = await _database.transaction(() async {
      if (type == 'expense') {
        await WalletLedgerHelper.assertSavingsWalletAllocationIntegrity(
          _database,
          walletId,
          balanceDelta: -amount,
        );
      }

      final persistedCreatedAt = createdAtOverride ?? DateTime.now();
      final rewardMonth = type == 'income'
          ? DemonCourtCalculator.formatLocalMonthKey(persistedCreatedAt)
          : null;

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
              createdAt: Value(persistedCreatedAt),
              rewardMonth: Value(rewardMonth),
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
        expOutcome = await DemonCourtExpEngine.awardFixedRecordExp(
          _database,
          eventKey: DemonCourtExpEngine.expenseEventKey(transactionId),
          sourceEventType: 'expense',
          sourceRecordId: transactionId,
          now: persistedCreatedAt,
        );
      } else {
        expOutcome = await DemonCourtExpEngine.reconcileMonthlyIncomeExp(
          _database,
          rewardMonth: rewardMonth!,
          sourceRecordId: transactionId,
          now: persistedCreatedAt,
        );
      }

      // Advance Daily/Weekly Quests, Financial Streak, and Achievements inside
      // the same atomic transaction.
      await DemonCourtProgressionEngine.onEligibleRecordCommitted(
        _database,
        triggerSource: 'transaction',
        now: persistedCreatedAt,
      );

      return transactionId;
    });

    if (expOutcome.hasPositiveReward) {
      onExpOutcome?.call(expOutcome);
    }

    return transactionId;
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

      final updatedCount =
          await (_database.update(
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

      // Reconcile Demon Court EXP without allowing edits or date changes to
      // fabricate new rewards or move an income record across reward months.
      if (existing != null) {
        if (existing.type == 'income' && existing.rewardMonth != null) {
          if (type != 'income' || amount != existing.amount) {
            await DemonCourtExpEngine.reconcileMonthlyIncomeExp(
              _database,
              rewardMonth: existing.rewardMonth!,
              sourceRecordId: id,
              isCorrection: true,
            );
          }
        } else if (existing.type == 'expense' && type != 'expense') {
          await DemonCourtExpEngine.reverseFixedRecordExp(
            _database,
            originalEventKey: DemonCourtExpEngine.expenseEventKey(id),
            reversalEventKey: DemonCourtExpEngine.expenseReversalKey(id),
            sourceEventType: 'expense_reversal',
            sourceRecordId: id,
          );
        }
      }

      return updatedCount;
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

      final deletedCount = await (_database.delete(
        _database.transactions,
      )..where((t) => t.id.equals(id))).go();

      if (existing != null && deletedCount > 0) {
        if (existing.type == 'expense') {
          await DemonCourtExpEngine.reverseFixedRecordExp(
            _database,
            originalEventKey: DemonCourtExpEngine.expenseEventKey(id),
            reversalEventKey: DemonCourtExpEngine.expenseReversalKey(id),
            sourceEventType: 'expense_reversal',
            sourceRecordId: id,
          );
        } else if (existing.type == 'income' && existing.rewardMonth != null) {
          await DemonCourtExpEngine.reconcileMonthlyIncomeExp(
            _database,
            rewardMonth: existing.rewardMonth!,
            sourceRecordId: id,
            isCorrection: true,
          );
        }
      }

      return deletedCount;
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
