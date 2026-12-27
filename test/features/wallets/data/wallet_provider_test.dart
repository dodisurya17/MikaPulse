import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/misc.dart';

import 'package:finance_pulse/core/database/app_database.dart';
import 'package:finance_pulse/core/database/database_provider.dart';
import 'package:finance_pulse/features/wallets/data/wallet_provider.dart';

// Menunggu provider menghasilkan data yang memenuhi kondisi tertentu.
Future<T> waitForProviderData<T>({
  required ProviderContainer container,
  required ProviderListenable<AsyncValue<T>> provider,
  required bool Function(T value) condition,
}) async {
  final completer = Completer<T>();

  final subscription = container.listen<AsyncValue<T>>(provider, (
    previous,
    next,
  ) {
    if (completer.isCompleted) return;

    if (next.hasError) {
      completer.completeError(
        next.error!,
        next.stackTrace ?? StackTrace.current,
      );
    } else if (next.hasValue) {
      final value = next.requireValue;

      if (condition(value)) {
        completer.complete(value);
      }
    }
  }, fireImmediately: true);

  try {
    final current = container.read(provider);

    if (current.hasError) {
      throw current.error!;
    }

    if (current.hasValue) {
      final value = current.requireValue;

      if (condition(value)) {
        return value;
      }
    }

    return await completer.future.timeout(const Duration(seconds: 5));
  } finally {
    subscription.close();
  }
}

// Memastikan saldo wallet mencapai nilai yang diharapkan.
Future<List<WalletBalance>> waitForWalletBalances({
  required ProviderContainer container,
  required Map<int, int> expectedBalances,
}) {
  return waitForProviderData<List<WalletBalance>>(
    container: container,
    provider: walletBalancesProvider,
    condition: (balances) {
      for (final entry in expectedBalances.entries) {
        final wallet = balances.firstWhere(
          (item) => item.wallet.id == entry.key,
          orElse: () => throw StateError('Wallet ${entry.key} was not found.'),
        );

        if (wallet.balance != entry.value) {
          return false;
        }
      }

      return true;
    },
  );
}

// Membaca saldo berdasarkan ID wallet.
int getBalance(List<WalletBalance> balances, int walletId) {
  return balances.firstWhere((item) => item.wallet.id == walletId).balance;
}

// Memeriksa total saldo semua wallet.
void expectTotalBalance(List<WalletBalance> balances, int expected) {
  final total = balances.fold<int>(0, (sum, wallet) => sum + wallet.balance);

  expect(total, expected);
}

void main() {
  late AppDatabase database;
  late ProviderContainer container;

  late int cashId;
  late int danaId;
  late int neoBankId;

  const initialTotalBalance = 1500000;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());

    container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWith((ref) => database)],
    );

    // Inisialisasi database dan ambil wallet Cash bawaan.
    final existingWallets = await database.select(database.wallets).get();

    cashId = existingWallets.single.id;

    // Atur saldo awal Cash menjadi Rp1.000.000.
    await (database.update(database.wallets)
          ..where((wallet) => wallet.id.equals(cashId)))
        .write(const WalletsCompanion(initialBalance: Value(1000000)));

    // Buat wallet Dana.
    danaId = await database
        .into(database.wallets)
        .insert(
          WalletsCompanion.insert(
            name: 'Dana',
            type: 'ewallet',
            initialBalance: const Value(200000),
          ),
        );

    // Buat wallet Neo Bank.
    neoBankId = await database
        .into(database.wallets)
        .insert(
          WalletsCompanion.insert(
            name: 'Neo Bank',
            type: 'bank',
            initialBalance: const Value(300000),
          ),
        );
  });

  tearDown(() async {
    container.dispose();
    await database.close();
  });

  test(
    'wallet balances aggregate transaction totals in a single provider pass',
    () async {
      await database
          .into(database.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Salary',
              amount: 100000,
              type: 'income',
              category: 'Salary',
              transactionDate: DateTime(2026, 12, 1),
              walletId: Value(cashId),
            ),
          );
      await database
          .into(database.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Groceries',
              amount: 25000,
              type: 'expense',
              category: 'Food & Drink',
              transactionDate: DateTime(2026, 12, 2),
              walletId: Value(cashId),
            ),
          );
      await database
          .into(database.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Transport',
              amount: 50000,
              type: 'expense',
              category: 'Transport',
              transactionDate: DateTime(2026, 12, 2),
              walletId: Value(danaId),
            ),
          );
      // Unassigned transactions must not affect any wallet balance.
      await database
          .into(database.transactions)
          .insert(
            TransactionsCompanion.insert(
              title: 'Unassigned income',
              amount: 500000,
              type: 'income',
              category: 'Salary',
              transactionDate: DateTime(2026, 12, 3),
            ),
          );

      final balances = await waitForProviderData<List<WalletBalance>>(
        container: container,
        provider: walletBalancesProvider,
        condition: (items) => items.any(
          (item) => item.wallet.id == cashId && item.totalIncome == 100000,
        ),
      );

      final cash = balances.firstWhere((item) => item.wallet.id == cashId);
      final dana = balances.firstWhere((item) => item.wallet.id == danaId);
      final neo = balances.firstWhere((item) => item.wallet.id == neoBankId);

      expect(cash.totalIncome, 100000);
      expect(cash.totalExpense, 25000);
      expect(cash.balance, 1075000);
      expect(dana.totalIncome, 0);
      expect(dana.totalExpense, 50000);
      expect(dana.balance, 150000);
      expect(neo.balance, 300000);
      expectTotalBalance(balances, 1525000);
    },
  );

  test(
    'wallet balances update reactively after adding, editing, and deleting transfers',
    () async {
      // STEP 1: Pastikan saldo awal benar.
      final initialBalances = await waitForWalletBalances(
        container: container,
        expectedBalances: {cashId: 1000000, danaId: 200000, neoBankId: 300000},
      );

      expect(getBalance(initialBalances, cashId), 1000000);
      expect(getBalance(initialBalances, danaId), 200000);
      expect(getBalance(initialBalances, neoBankId), 300000);

      expectTotalBalance(initialBalances, initialTotalBalance);

      // Pastikan totalWalletBalanceProvider konsisten.
      final initialTotal = await waitForProviderData<int>(
        container: container,
        provider: totalWalletBalanceProvider,
        condition: (value) => value == initialTotalBalance,
      );

      expect(initialTotal, initialTotalBalance);

      // STEP 2: Tambahkan transfer Cash -> Dana Rp250.000.
      final transferRepository = container.read(transferRepositoryProvider);

      final transferId = await transferRepository.addTransfer(
        sourceWalletId: cashId,
        destinationWalletId: danaId,
        amount: 250000,
        transferDate: DateTime(2026, 11, 27),
        note: 'Integration test transfer',
      );

      final afterAdd = await waitForWalletBalances(
        container: container,
        expectedBalances: {cashId: 750000, danaId: 450000, neoBankId: 300000},
      );

      expect(getBalance(afterAdd, cashId), 750000);
      expect(getBalance(afterAdd, danaId), 450000);

      expectTotalBalance(afterAdd, initialTotalBalance);

      // STEP 3: Edit transfer menjadi Rp350.000.
      await transferRepository.updateTransfer(
        id: transferId,
        sourceWalletId: cashId,
        destinationWalletId: danaId,
        amount: 350000,
        transferDate: DateTime(2026, 11, 27),
        note: 'Updated integration test transfer',
      );

      final afterUpdate = await waitForWalletBalances(
        container: container,
        expectedBalances: {cashId: 650000, danaId: 550000, neoBankId: 300000},
      );

      expect(getBalance(afterUpdate, cashId), 650000);
      expect(getBalance(afterUpdate, danaId), 550000);

      expectTotalBalance(afterUpdate, initialTotalBalance);

      // STEP 4: Hapus transfer.
      await transferRepository.deleteTransfer(transferId);

      final afterDelete = await waitForWalletBalances(
        container: container,
        expectedBalances: {cashId: 1000000, danaId: 200000, neoBankId: 300000},
      );

      expect(getBalance(afterDelete, cashId), 1000000);
      expect(getBalance(afterDelete, danaId), 200000);
      expect(getBalance(afterDelete, neoBankId), 300000);

      expectTotalBalance(afterDelete, initialTotalBalance);

      // STEP 5: Periksa totalWalletBalanceProvider setelah semua perubahan.
      final finalTotal = await waitForProviderData<int>(
        container: container,
        provider: totalWalletBalanceProvider,
        condition: (value) => value == initialTotalBalance,
      );

      expect(finalTotal, initialTotalBalance);
    },
  );
}
