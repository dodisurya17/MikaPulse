import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/wallet_ledger_helper.dart';
import '../../savings/domain/savings_models.dart';

class TransferRepository {
  final AppDatabase _database;

  TransferRepository(this._database);

  // Watch all non-voided transfers, newest first.
  Stream<List<TransferEntry>> watchTransfers() {
    return (_database.select(_database.transfers)
          ..where((t) => t.isVoided.equals(false))
          ..orderBy([
            (t) => OrderingTerm(
              expression: t.transferDate,
              mode: OrderingMode.desc,
            ),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch();
  }

  // Add standard transfer while protecting Savings Wallet goal allocations.
  Future<int> addTransfer({
    required int sourceWalletId,
    required int destinationWalletId,
    required int amount,
    required DateTime transferDate,
    String? note,
  }) async {
    _validateTransfer(
      sourceWalletId: sourceWalletId,
      destinationWalletId: destinationWalletId,
      amount: amount,
    );

    return _database.transaction(() async {
      await _validateWallets(
        sourceWalletId: sourceWalletId,
        destinationWalletId: destinationWalletId,
      );

      await WalletLedgerHelper.assertSavingsWalletAllocationIntegrity(
        _database,
        sourceWalletId,
        balanceDelta: -amount,
      );

      return _database
          .into(_database.transfers)
          .insert(
            TransfersCompanion.insert(
              sourceWalletId: sourceWalletId,
              destinationWalletId: destinationWalletId,
              amount: amount,
              transferDate: transferDate,
              note: Value(_normalizeNote(note)),
            ),
          );
    });
  }

  // Update existing standard transfer.
  Future<int> updateTransfer({
    required int id,
    required int sourceWalletId,
    required int destinationWalletId,
    required int amount,
    required DateTime transferDate,
    String? note,
  }) async {
    _validateTransfer(
      sourceWalletId: sourceWalletId,
      destinationWalletId: destinationWalletId,
      amount: amount,
    );

    return _database.transaction(() async {
      final existingTransfer = await (_database.select(
        _database.transfers,
      )..where((t) => t.id.equals(id))).getSingleOrNull();

      if (existingTransfer == null || existingTransfer.isVoided) {
        throw StateError('Transfer not found.');
      }

      if (PulseTransferKind.fromStorageKey(existingTransfer.kind).isSavings) {
        throw StateError(
          'Savings transfers must be managed from the Savings screen.',
        );
      }

      await _validateWallets(
        sourceWalletId: sourceWalletId,
        destinationWalletId: destinationWalletId,
      );

      // Compute net balance deltas per affected wallet before applying update.
      final deltas = <int, int>{};
      deltas.update(
        existingTransfer.sourceWalletId,
        (v) => v + existingTransfer.amount,
        ifAbsent: () => existingTransfer.amount,
      );
      deltas.update(
        existingTransfer.destinationWalletId,
        (v) => v - existingTransfer.amount,
        ifAbsent: () => -existingTransfer.amount,
      );
      deltas.update(sourceWalletId, (v) => v - amount, ifAbsent: () => -amount);
      deltas.update(
        destinationWalletId,
        (v) => v + amount,
        ifAbsent: () => amount,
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

      return (_database.update(
        _database.transfers,
      )..where((t) => t.id.equals(id))).write(
        TransfersCompanion(
          sourceWalletId: Value(sourceWalletId),
          destinationWalletId: Value(destinationWalletId),
          amount: Value(amount),
          transferDate: Value(transferDate),
          note: Value(_normalizeNote(note)),
        ),
      );
    });
  }

  // Delete standard transfer while preserving Savings Wallet allocation safety.
  Future<int> deleteTransfer(int id) async {
    return _database.transaction(() async {
      final existing = await (_database.select(
        _database.transfers,
      )..where((t) => t.id.equals(id))).getSingleOrNull();
      if (existing == null) return 0;

      if (PulseTransferKind.fromStorageKey(existing.kind).isSavings) {
        throw StateError(
          'Savings transfers must be reversed from the Savings screen.',
        );
      }

      await WalletLedgerHelper.assertSavingsWalletAllocationIntegrity(
        _database,
        existing.destinationWalletId,
        balanceDelta: -existing.amount,
      );

      return (_database.delete(
        _database.transfers,
      )..where((t) => t.id.equals(id))).go();
    });
  }

  // Validate transfer fields.
  void _validateTransfer({
    required int sourceWalletId,
    required int destinationWalletId,
    required int amount,
  }) {
    if (sourceWalletId == destinationWalletId) {
      throw ArgumentError('Source and destination wallets must be different.');
    }

    if (amount <= 0) {
      throw ArgumentError('Transfer amount must be greater than zero.');
    }
  }

  // Ensure both wallets exist and are active.
  Future<void> _validateWallets({
    required int sourceWalletId,
    required int destinationWalletId,
  }) async {
    final sourceWallet = await (_database.select(
      _database.wallets,
    )..where((w) => w.id.equals(sourceWalletId))).getSingleOrNull();

    final destinationWallet = await (_database.select(
      _database.wallets,
    )..where((w) => w.id.equals(destinationWalletId))).getSingleOrNull();

    if (sourceWallet == null) {
      throw ArgumentError('Source wallet does not exist.');
    }

    if (destinationWallet == null) {
      throw ArgumentError('Destination wallet does not exist.');
    }

    if (sourceWallet.isArchived) {
      throw StateError('Source wallet is archived.');
    }

    if (destinationWallet.isArchived) {
      throw StateError('Destination wallet is archived.');
    }
  }

  // Normalize optional note.
  String? _normalizeNote(String? note) {
    final normalized = note?.trim();

    if (normalized == null || normalized.isEmpty) {
      return null;
    }

    return normalized;
  }
}
