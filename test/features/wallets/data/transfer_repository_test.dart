import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finance_pulse/core/database/app_database.dart';
import 'package:finance_pulse/features/wallets/data/transfer_repository.dart';

Future<int> calculateWalletBalance(AppDatabase database, int walletId) async {
  final wallet = await (database.select(
    database.wallets,
  )..where((w) => w.id.equals(walletId))).getSingle();

  final transactions = await (database.select(
    database.transactions,
  )..where((t) => t.walletId.equals(walletId))).get();

  final transfers =
      await (database.select(database.transfers)..where(
            (t) =>
                t.sourceWalletId.equals(walletId) |
                t.destinationWalletId.equals(walletId),
          ))
          .get();

  var income = 0;
  var expense = 0;
  var transferIn = 0;
  var transferOut = 0;

  for (final transaction in transactions) {
    if (transaction.type == 'income') {
      income += transaction.amount;
    } else if (transaction.type == 'expense') {
      expense += transaction.amount;
    }
  }

  for (final transfer in transfers) {
    if (transfer.destinationWalletId == walletId) {
      transferIn += transfer.amount;
    }

    if (transfer.sourceWalletId == walletId) {
      transferOut += transfer.amount;
    }
  }

  return wallet.initialBalance + income - expense + transferIn - transferOut;
}

Future<int> calculateTotalBalance(AppDatabase database) async {
  final wallets = await database.select(database.wallets).get();

  var total = 0;

  for (final wallet in wallets) {
    total += await calculateWalletBalance(database, wallet.id);
  }

  return total;
}

void main() {
  late AppDatabase database;
  late TransferRepository repository;

  late int cashId;
  late int danaId;
  late int bankId;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = TransferRepository(database);

    // Use the default Cash wallet created by the database.
    final existingWallets = await database.select(database.wallets).get();

    cashId = existingWallets.single.id;

    // Set consistent opening balance for every test.
    await (database.update(database.wallets)..where((w) => w.id.equals(cashId)))
        .write(const WalletsCompanion(initialBalance: Value(1000000)));

    danaId = await database
        .into(database.wallets)
        .insert(
          WalletsCompanion.insert(
            name: 'Dana',
            type: 'e_wallet',
            initialBalance: const Value(200000),
          ),
        );

    bankId = await database
        .into(database.wallets)
        .insert(
          WalletsCompanion.insert(
            name: 'Neo Bank',
            type: 'bank',
            initialBalance: const Value(100000),
          ),
        );
  });

  tearDown(() async {
    await database.close();
  });

  group('TransferRepository', () {
    test(
      'transfer moves money between wallets without changing total balance',
      () async {
        // Initial Cash: Rp1.000.000.
        await (database.update(database.wallets)
              ..where((w) => w.id.equals(cashId)))
            .write(const WalletsCompanion(initialBalance: Value(1000000)));

        // Add normal transactions.
        await database
            .into(database.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Shopping',
                amount: 100000,
                type: 'expense',
                category: 'Shopping',
                transactionDate: DateTime(2026, 11, 10),
                walletId: Value(cashId),
              ),
            );

        await database
            .into(database.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Income',
                amount: 50000,
                type: 'income',
                category: 'Salary',
                transactionDate: DateTime(2026, 11, 10),
                walletId: Value(danaId),
              ),
            );

        final totalBefore = await calculateTotalBalance(database);

        final transactionCountBefore = await database
            .select(database.transactions)
            .get();

        await repository.addTransfer(
          sourceWalletId: cashId,
          destinationWalletId: danaId,
          amount: 500000,
          transferDate: DateTime(2026, 11, 27),
          note: 'Cash to Dana',
        );

        final cashBalance = await calculateWalletBalance(database, cashId);

        final danaBalance = await calculateWalletBalance(database, danaId);

        final totalAfter = await calculateTotalBalance(database);

        expect(cashBalance, 400000);
        expect(danaBalance, 750000);

        // Total balance must remain unchanged.
        expect(totalAfter, totalBefore);

        // Transfer must not create income or expense transactions.
        final transactionsAfter = await database
            .select(database.transactions)
            .get();

        expect(transactionsAfter.length, transactionCountBefore.length);

        expect(
          transactionsAfter
              .where((t) => t.type == 'income')
              .fold<int>(0, (sum, t) => sum + t.amount),
          50000,
        );

        expect(
          transactionsAfter
              .where((t) => t.type == 'expense')
              .fold<int>(0, (sum, t) => sum + t.amount),
          100000,
        );
      },
    );

    test('update transfer recalculates both wallet balances', () async {
      await repository.addTransfer(
        sourceWalletId: cashId,
        destinationWalletId: danaId,
        amount: 100000,
        transferDate: DateTime(2026, 11, 20),
      );

      final transfer = await database.select(database.transfers).getSingle();

      await repository.updateTransfer(
        id: transfer.id,
        sourceWalletId: cashId,
        destinationWalletId: bankId,
        amount: 250000,
        transferDate: DateTime(2026, 11, 27),
        note: 'Updated transfer',
      );

      expect(await calculateWalletBalance(database, cashId), 750000);

      expect(await calculateWalletBalance(database, danaId), 200000);

      expect(await calculateWalletBalance(database, bankId), 350000);

      final updatedTransfer = await (database.select(
        database.transfers,
      )..where((t) => t.id.equals(transfer.id))).getSingle();

      expect(updatedTransfer.destinationWalletId, bankId);
      expect(updatedTransfer.amount, 250000);
      expect(updatedTransfer.note, 'Updated transfer');
    });

    test('delete transfer restores original wallet balances', () async {
      final totalBefore = await calculateTotalBalance(database);

      final transferId = await repository.addTransfer(
        sourceWalletId: cashId,
        destinationWalletId: danaId,
        amount: 150000,
        transferDate: DateTime(2026, 11, 27),
      );

      expect(await calculateWalletBalance(database, cashId), 850000);

      expect(await calculateWalletBalance(database, danaId), 350000);

      await repository.deleteTransfer(transferId);

      expect(await calculateWalletBalance(database, cashId), 1000000);

      expect(await calculateWalletBalance(database, danaId), 200000);

      expect(await calculateTotalBalance(database), totalBefore);
    });

    test('rejects transfer to the same wallet', () async {
      await expectLater(
        repository.addTransfer(
          sourceWalletId: cashId,
          destinationWalletId: cashId,
          amount: 100000,
          transferDate: DateTime(2026, 11, 27),
        ),
        throwsArgumentError,
      );
    });

    test('rejects zero or negative transfer amounts', () async {
      await expectLater(
        repository.addTransfer(
          sourceWalletId: cashId,
          destinationWalletId: danaId,
          amount: 0,
          transferDate: DateTime(2026, 11, 27),
        ),
        throwsArgumentError,
      );

      await expectLater(
        repository.addTransfer(
          sourceWalletId: cashId,
          destinationWalletId: danaId,
          amount: -100000,
          transferDate: DateTime(2026, 11, 27),
        ),
        throwsArgumentError,
      );
    });

    test('rejects transfer involving archived wallets', () async {
      await (database.update(database.wallets)
            ..where((w) => w.id.equals(danaId)))
          .write(const WalletsCompanion(isArchived: Value(true)));

      await expectLater(
        repository.addTransfer(
          sourceWalletId: cashId,
          destinationWalletId: danaId,
          amount: 100000,
          transferDate: DateTime(2026, 11, 27),
        ),
        throwsStateError,
      );

      await (database.update(database.wallets)
            ..where((w) => w.id.equals(cashId)))
          .write(const WalletsCompanion(isArchived: Value(true)));

      await expectLater(
        repository.addTransfer(
          sourceWalletId: cashId,
          destinationWalletId: bankId,
          amount: 100000,
          transferDate: DateTime(2026, 11, 27),
        ),
        throwsStateError,
      );
    });

    test('rejects nonexistent wallet', () async {
      await expectLater(
        repository.addTransfer(
          sourceWalletId: cashId,
          destinationWalletId: 999999,
          amount: 100000,
          transferDate: DateTime(2026, 11, 27),
        ),
        throwsArgumentError,
      );
    });
  });
}
