import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finance_pulse/core/database/app_database.dart';
import 'package:finance_pulse/core/localization/app_locale_provider.dart';
import 'package:finance_pulse/core/localization/app_strings.dart';
import 'package:finance_pulse/features/transactions/data/transaction_repository.dart';

void main() {
  late AppDatabase database;
  late TransactionRepository repository;
  late int cashWalletId;

  setUp(() async {
    database = AppDatabase.forTesting(NativeDatabase.memory());
    repository = TransactionRepository(
      database,
      stringsResolver: () => const AppStrings(AppLanguage.en),
    );
    cashWalletId = (await database.select(database.wallets).get()).single.id;
  });

  tearDown(() async {
    await database.close();
  });

  test(
    'triggers 80% and 100% budget notifications once per threshold',
    () async {
      await database
          .into(database.budgets)
          .insert(
            BudgetsCompanion.insert(
              category: 'Food & Drink',
              amount: 100000,
              budgetMonth: DateTime(2026, 12, 1),
            ),
          );

      await repository.addTransaction(
        title: 'Food & Drink',
        amount: 85000,
        type: 'expense',
        category: 'Food & Drink',
        transactionDate: DateTime(2026, 12, 5, 12, 0),
        walletId: cashWalletId,
      );

      var notifications = await database
          .select(database.appNotifications)
          .get();
      final budgetAlerts80 = notifications.where((n) => n.type == 'budget');
      expect(budgetAlerts80, hasLength(1));
      expect(
        budgetAlerts80.single.deduplicationKey,
        'budget:2026-12:Food & Drink:80',
      );

      await repository.addTransaction(
        title: 'Food & Drink',
        amount: 25000,
        type: 'expense',
        category: 'Food & Drink',
        transactionDate: DateTime(2026, 12, 6, 12, 0),
        walletId: cashWalletId,
      );

      notifications = await database.select(database.appNotifications).get();
      final budgetAlertsAll = notifications.where((n) => n.type == 'budget');
      expect(budgetAlertsAll, hasLength(2));
      expect(
        budgetAlertsAll.map((n) => n.deduplicationKey),
        containsAll([
          'budget:2026-12:Food & Drink:80',
          'budget:2026-12:Food & Drink:100',
        ]),
      );
    },
  );

  test('validates transaction input and rejects invalid wallet', () async {
    expect(
      () => repository.addTransaction(
        title: 'Lunch',
        amount: 0,
        type: 'expense',
        category: 'Food & Drink',
        transactionDate: DateTime(2026, 12, 5),
        walletId: cashWalletId,
      ),
      throwsArgumentError,
    );

    expect(
      () => repository.addTransaction(
        title: 'Lunch',
        amount: 10000,
        type: 'expense',
        category: 'Food & Drink',
        transactionDate: DateTime(2026, 12, 5),
        walletId: 99999,
      ),
      throwsArgumentError,
    );
  });
}
