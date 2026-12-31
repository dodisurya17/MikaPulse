import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myfinance/core/database/app_database.dart';

void main() {
  group('AppDatabase migration', () {
    test(
      'upgrades schema v5 to v7 and preserves all existing user data',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pulse_migration_test_',
        );
        final databaseFile = File(
          '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
        );

        AppDatabase? legacyDatabase;
        AppDatabase? migratedDatabase;

        try {
          // Create a physical database using the current schema, then remove
          // only the two v6 tables below to simulate the v5 table layout.
          legacyDatabase = AppDatabase.forTesting(NativeDatabase(databaseFile));

          // Trigger onCreate and its default Cash wallet insertion.
          final defaultWallets = await legacyDatabase
              .select(legacyDatabase.wallets)
              .get();
          final cashWallet = defaultWallets.singleWhere(
            (wallet) => wallet.name == 'Cash',
          );

          // Seed data in every table that already existed in schema v5.
          final legacyWalletId = await legacyDatabase
              .into(legacyDatabase.wallets)
              .insert(
                WalletsCompanion.insert(name: 'Legacy Wallet', type: 'cash'),
              );

          final transactionDate = DateTime(2026, 11, 12, 9);
          final transactionId = await legacyDatabase
              .into(legacyDatabase.transactions)
              .insert(
                TransactionsCompanion.insert(
                  title: 'Makan siang',
                  amount: 45000,
                  type: 'expense',
                  category: 'Food',
                  transactionDate: transactionDate,
                  walletId: Value(legacyWalletId),
                  note: const Value('Data sebelum migrasi'),
                ),
              );

          final budgetMonth = DateTime(2026, 11, 1);
          final budgetId = await legacyDatabase
              .into(legacyDatabase.budgets)
              .insert(
                BudgetsCompanion.insert(
                  category: 'Food',
                  amount: 600000,
                  budgetMonth: budgetMonth,
                ),
              );

          final transferDate = DateTime(2026, 11, 13, 10);
          final transferId = await legacyDatabase
              .into(legacyDatabase.transfers)
              .insert(
                TransfersCompanion.insert(
                  sourceWalletId: legacyWalletId,
                  destinationWalletId: cashWallet.id,
                  amount: 100000,
                  transferDate: transferDate,
                  note: const Value('Transfer sebelum migrasi'),
                ),
              );

          final memoryId = await legacyDatabase
              .into(legacyDatabase.mikaMemories)
              .insert(
                MikaMemoriesCompanion.insert(
                  memoryKey: 'preferred_name',
                  content: 'Odi',
                  category: 'profile',
                ),
              );

          // Capture counts before simulating the old schema version.
          final walletCountBefore =
              (await legacyDatabase.select(legacyDatabase.wallets).get())
                  .length;
          final transactionCountBefore =
              (await legacyDatabase.select(legacyDatabase.transactions).get())
                  .length;
          final budgetCountBefore =
              (await legacyDatabase.select(legacyDatabase.budgets).get())
                  .length;
          final transferCountBefore =
              (await legacyDatabase.select(legacyDatabase.transfers).get())
                  .length;
          final memoryCountBefore =
              (await legacyDatabase.select(legacyDatabase.mikaMemories).get())
                  .length;

          // Simulate the actual v5 schema. This test opens the database using
          // the current Dart schema first, so remove every table introduced
          // after v5 before lowering user_version.
          await legacyDatabase.customStatement(
            'DROP TABLE savings_income_reminder_events',
          );
          await legacyDatabase.customStatement('DROP TABLE savings_movements');
          await legacyDatabase.customStatement('DROP TABLE savings_goals');
          await legacyDatabase.customStatement('DROP TABLE loan_repayments');
          await legacyDatabase.customStatement('DROP TABLE loans');
          await legacyDatabase.customStatement(
            'DROP TABLE mika_conversation_messages',
          );
          await legacyDatabase.customStatement('DROP TABLE mika_conversations');
          await legacyDatabase.customStatement('DROP TABLE app_notifications');
          await legacyDatabase.customStatement('DROP TABLE app_profiles');
          await legacyDatabase.customStatement('PRAGMA user_version = 5');

          await legacyDatabase.close();
          legacyDatabase = null;

          // Reopen the same SQLite file using schema version 7.
          // Drift must execute onUpgrade(from: 5, to: 7).
          migratedDatabase = AppDatabase.forTesting(
            NativeDatabase(databaseFile),
          );

          final walletsAfter = await migratedDatabase
              .select(migratedDatabase.wallets)
              .get();
          final transactionsAfter = await migratedDatabase
              .select(migratedDatabase.transactions)
              .get();
          final budgetsAfter = await migratedDatabase
              .select(migratedDatabase.budgets)
              .get();
          final transfersAfter = await migratedDatabase
              .select(migratedDatabase.transfers)
              .get();
          final memoriesAfter = await migratedDatabase
              .select(migratedDatabase.mikaMemories)
              .get();

          // No existing records should disappear during the upgrade.
          expect(walletsAfter, hasLength(walletCountBefore));
          expect(transactionsAfter, hasLength(transactionCountBefore));
          expect(budgetsAfter, hasLength(budgetCountBefore));
          expect(transfersAfter, hasLength(transferCountBefore));
          expect(memoriesAfter, hasLength(memoryCountBefore));

          // Verify the important values, not only the row counts.
          final migratedWallet = walletsAfter.singleWhere(
            (wallet) => wallet.id == legacyWalletId,
          );
          expect(migratedWallet.name, 'Legacy Wallet');
          expect(migratedWallet.type, 'cash');

          final migratedTransaction = transactionsAfter.singleWhere(
            (transaction) => transaction.id == transactionId,
          );
          expect(migratedTransaction.title, 'Makan siang');
          expect(migratedTransaction.amount, 45000);
          expect(migratedTransaction.type, 'expense');
          expect(migratedTransaction.category, 'Food');
          expect(migratedTransaction.transactionDate, transactionDate);
          expect(migratedTransaction.walletId, legacyWalletId);
          expect(migratedTransaction.note, 'Data sebelum migrasi');

          final migratedBudget = budgetsAfter.singleWhere(
            (budget) => budget.id == budgetId,
          );
          expect(migratedBudget.category, 'Food');
          expect(migratedBudget.amount, 600000);
          expect(migratedBudget.budgetMonth, budgetMonth);

          final migratedTransfer = transfersAfter.singleWhere(
            (transfer) => transfer.id == transferId,
          );
          expect(migratedTransfer.sourceWalletId, legacyWalletId);
          expect(migratedTransfer.destinationWalletId, cashWallet.id);
          expect(migratedTransfer.amount, 100000);
          expect(migratedTransfer.transferDate, transferDate);
          expect(migratedTransfer.note, 'Transfer sebelum migrasi');

          final migratedMemory = memoriesAfter.singleWhere(
            (memory) => memory.id == memoryId,
          );
          expect(migratedMemory.memoryKey, 'preferred_name');
          expect(migratedMemory.content, 'Odi');
          expect(migratedMemory.category, 'profile');
          expect(migratedMemory.sensitivity, 'nonSensitive');

          // Both v6 conversation tables must exist and initially contain no records.
          final conversationsAfter = await migratedDatabase
              .select(migratedDatabase.mikaConversations)
              .get();
          final messagesAfter = await migratedDatabase
              .select(migratedDatabase.mikaConversationMessages)
              .get();
          expect(conversationsAfter, isEmpty);
          expect(messagesAfter, isEmpty);

          // Both v7 tables must also exist after upgrading directly from v5.
          final notificationsAfter = await migratedDatabase
              .select(migratedDatabase.appNotifications)
              .get();
          final profilesAfter = await migratedDatabase
              .select(migratedDatabase.appProfiles)
              .get();
          expect(notificationsAfter, isEmpty);
          expect(profilesAfter, hasLength(1));
          expect(profilesAfter.single.id, 1);

          // beforeOpen must enable SQLite foreign-key enforcement.
          final foreignKeyResult = await migratedDatabase
              .customSelect('PRAGMA foreign_keys')
              .getSingle();
          expect(foreignKeyResult.read<int>('foreign_keys'), 1);
        } finally {
          await legacyDatabase?.close();
          await migratedDatabase?.close();

          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      },
    );

    test('upgrades schema v6 to v7 and preserves wallet data', () async {
      final directory = await Directory.systemTemp.createTemp(
        'pulse_migration_v6_test_',
      );
      final databaseFile = File(
        '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
      );

      AppDatabase? database;

      try {
        database = AppDatabase.forTesting(NativeDatabase(databaseFile));

        final wallet = (await database.select(database.wallets).get()).single;
        await (database.update(database.wallets)
              ..where((item) => item.id.equals(wallet.id)))
            .write(const WalletsCompanion(initialBalance: Value(765432)));

        // A real v6 database does not contain v7, v9, or v10 tables.
        await database.customStatement(
          'DROP TABLE savings_income_reminder_events',
        );
        await database.customStatement('DROP TABLE savings_movements');
        await database.customStatement('DROP TABLE savings_goals');
        await database.customStatement('DROP TABLE loan_repayments');
        await database.customStatement('DROP TABLE loans');
        await database.customStatement('DROP TABLE app_notifications');
        await database.customStatement('DROP TABLE app_profiles');
        await database.customStatement('PRAGMA user_version = 6');
        await database.close();
        database = null;

        database = AppDatabase.forTesting(NativeDatabase(databaseFile));

        final migratedWallets = await database.select(database.wallets).get();
        final profiles = await database.select(database.appProfiles).get();
        final notifications = await database
            .select(database.appNotifications)
            .get();

        expect(migratedWallets, hasLength(1));
        expect(migratedWallets.single.initialBalance, 765432);
        expect(profiles, hasLength(1));
        expect(profiles.single.id, 1);
        expect(notifications, isEmpty);
      } finally {
        await database?.close();
        if (await directory.exists()) {
          await directory.delete(recursive: true);
        }
      }
    });

    test(
      'upgrades schema v7 to v8, adds all SQLite indexes, and preserves all 9 tables',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pulse_migration_v7_test_',
        );
        final databaseFile = File(
          '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
        );

        AppDatabase? database;

        try {
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));
          final wallet = (await database.select(database.wallets).get()).single;

          await database
              .into(database.transactions)
              .insert(
                TransactionsCompanion.insert(
                  title: 'Kopi',
                  amount: 28000,
                  type: 'expense',
                  category: 'Food & Drink',
                  transactionDate: DateTime(2026, 12, 20, 8, 30),
                  walletId: Value(wallet.id),
                ),
              );

          // Drop v10/v9 tables and v8 indexes and revert user_version to 7 to
          // simulate an existing Mika Pulse v1.0.1 device database.
          await database.customStatement(
            'DROP TABLE savings_income_reminder_events',
          );
          await database.customStatement('DROP TABLE savings_movements');
          await database.customStatement('DROP TABLE savings_goals');
          await database.customStatement('DROP TABLE loan_repayments');
          await database.customStatement('DROP TABLE loans');
          for (final indexName in const [
            'idx_transactions_date',
            'idx_transactions_wallet',
            'idx_transactions_type_category_date',
            'idx_budgets_month',
            'idx_transfers_date',
            'idx_transfers_source',
            'idx_transfers_destination',
            'idx_notifications_created',
            'idx_notifications_dedup',
          ]) {
            await database.customStatement('DROP INDEX IF EXISTS $indexName');
          }
          await database.customStatement('PRAGMA user_version = 7');
          await database.close();
          database = null;

          // Reopen at schema v8; must run non-destructive onUpgrade(7 -> 8).
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));

          final transactionsAfter = await database
              .select(database.transactions)
              .get();
          expect(transactionsAfter, hasLength(1));
          expect(transactionsAfter.single.title, 'Kopi');
          expect(transactionsAfter.single.amount, 28000);

          final indexRows = await database
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'index'",
              )
              .get();
          final indexNames = indexRows
              .map((row) => row.read<String>('name'))
              .toSet();

          expect(indexNames, contains('idx_transactions_date'));
          expect(indexNames, contains('idx_transactions_wallet'));
          expect(indexNames, contains('idx_transactions_type_category_date'));
          expect(indexNames, contains('idx_budgets_month'));
          expect(indexNames, contains('idx_transfers_date'));
          expect(indexNames, contains('idx_transfers_source'));
          expect(indexNames, contains('idx_transfers_destination'));
          expect(indexNames, contains('idx_notifications_created'));
          expect(indexNames, contains('idx_notifications_dedup'));
        } finally {
          await database?.close();
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      },
    );

    test(
      'upgrades schema v8 to v9, creates loans tables & indexes, and preserves existing data',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pulse_migration_v8_to_v9_test_',
        );
        final databaseFile = File(
          '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
        );

        AppDatabase? database;

        try {
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));
          final wallet = (await database.select(database.wallets).get()).single;

          await (database.update(database.wallets)
                ..where((w) => w.id.equals(wallet.id)))
              .write(const WalletsCompanion(initialBalance: Value(1500000)));

          await database
              .into(database.transactions)
              .insert(
                TransactionsCompanion.insert(
                  title: 'Gaji',
                  amount: 5000000,
                  type: 'income',
                  category: 'Salary',
                  transactionDate: DateTime(2026, 12, 1, 9, 0),
                  walletId: Value(wallet.id),
                ),
              );

          // Simulate a v8 device database before loans & savings existed.
          await database.customStatement(
            'DROP TABLE savings_income_reminder_events',
          );
          await database.customStatement('DROP TABLE savings_movements');
          await database.customStatement('DROP TABLE savings_goals');
          await database.customStatement('DROP TABLE loan_repayments');
          await database.customStatement('DROP TABLE loans');
          await database.customStatement('PRAGMA user_version = 8');
          await database.close();
          database = null;

          // Reopen at schema v9; must execute additive onUpgrade(8 -> 9).
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));

          final walletsAfter = await database.select(database.wallets).get();
          final txAfter = await database.select(database.transactions).get();
          final loansAfter = await database.select(database.loans).get();
          final repaymentsAfter = await database
              .select(database.loanRepayments)
              .get();

          expect(walletsAfter, hasLength(1));
          expect(walletsAfter.single.initialBalance, 1500000);
          expect(txAfter, hasLength(1));
          expect(txAfter.single.title, 'Gaji');
          expect(txAfter.single.amount, 5000000);
          expect(loansAfter, isEmpty);
          expect(repaymentsAfter, isEmpty);

          final indexRows = await database
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'index'",
              )
              .get();
          final indexNames = indexRows
              .map((row) => row.read<String>('name'))
              .toSet();

          expect(indexNames, contains('idx_loans_date'));
          expect(indexNames, contains('idx_loans_wallet'));
          expect(indexNames, contains('idx_loans_due_date'));
          expect(indexNames, contains('idx_loan_repayments_loan'));
          expect(indexNames, contains('idx_loan_repayments_wallet'));
          expect(indexNames, contains('idx_loan_repayments_date'));
        } finally {
          await database?.close();
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      },
    );

    test(
      'upgrades schema v9 to v10, creates savings tables & indexes, and preserves existing data',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pulse_migration_v9_to_v10_test_',
        );
        final databaseFile = File(
          '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
        );

        AppDatabase? database;

        try {
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));
          final wallet = (await database.select(database.wallets).get()).single;

          await (database.update(database.wallets)
                ..where((w) => w.id.equals(wallet.id)))
              .write(const WalletsCompanion(initialBalance: Value(2500000)));

          await database
              .into(database.loans)
              .insert(
                LoansCompanion.insert(
                  borrowerName: 'Budi',
                  amount: 300000,
                  sourceWalletId: wallet.id,
                  loanDate: DateTime(2026, 12, 10),
                ),
              );

          // Simulate a v9 device database before savings existed.
          await database.customStatement(
            'DROP TABLE savings_income_reminder_events',
          );
          await database.customStatement('DROP TABLE savings_movements');
          await database.customStatement('DROP TABLE savings_goals');
          await database.customStatement('PRAGMA user_version = 9');
          await database.close();
          database = null;

          // Reopen at schema v10; must execute additive onUpgrade(9 -> 10).
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));

          final walletsAfter = await database.select(database.wallets).get();
          final loansAfter = await database.select(database.loans).get();
          final goalsAfter = await database.select(database.savingsGoals).get();
          final movementsAfter = await database
              .select(database.savingsMovements)
              .get();
          final eventsAfter = await database
              .select(database.savingsIncomeReminderEvents)
              .get();

          expect(walletsAfter, hasLength(1));
          expect(walletsAfter.single.initialBalance, 2500000);
          expect(loansAfter, hasLength(1));
          expect(loansAfter.single.borrowerName, 'Budi');
          expect(goalsAfter, isEmpty);
          expect(movementsAfter, isEmpty);
          expect(eventsAfter, isEmpty);

          final indexRows = await database
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'index'",
              )
              .get();
          final indexNames = indexRows
              .map((row) => row.read<String>('name'))
              .toSet();

          expect(indexNames, contains('idx_savings_goals_wallet'));
          expect(indexNames, contains('idx_savings_goals_archived'));
          expect(indexNames, contains('idx_savings_movements_goal'));
          expect(indexNames, contains('idx_savings_movements_wallet'));
          expect(indexNames, contains('idx_savings_movements_date'));
          expect(indexNames, contains('idx_savings_movements_income'));
          expect(indexNames, contains('idx_savings_income_reminders_tx'));
        } finally {
          await database?.close();
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      },
    );

    test(
      'upgrades schema v10 to v11, adds Savings Wallet & transfer columns, marks legacy virtual records, and preserves all data',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pulse_migration_v10_to_v11_test_',
        );
        final databaseFile = File(
          '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
        );

        AppDatabase? database;

        try {
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));
          final wallet = (await database.select(database.wallets).get()).single;

          await (database.update(database.wallets)
                ..where((w) => w.id.equals(wallet.id)))
              .write(const WalletsCompanion(initialBalance: Value(3000000)));

          final goalId = await database
              .into(database.savingsGoals)
              .insert(
                SavingsGoalsCompanion.insert(
                  name: 'Legacy Goal',
                  targetAmount: 1000000,
                  fundingWalletId: wallet.id,
                ),
              );
          await database
              .into(database.savingsMovements)
              .insert(
                SavingsMovementsCompanion.insert(
                  goalId: goalId,
                  walletId: wallet.id,
                  type: 'contribution',
                  amount: 250000,
                  movementDate: DateTime(2026, 12, 20),
                ),
              );

          // Simulate a real v10 database (user_version = 10, transfer_id = NULL,
          // is_legacy_virtual = 0 before upgrade).
          await database.customStatement(
            'UPDATE savings_movements SET is_legacy_virtual = 0, transfer_id = NULL',
          );
          await database.customStatement('PRAGMA user_version = 10');
          await database.close();
          database = null;

          // Reopen at schema v11; must execute non-destructive onUpgrade(10 -> 11).
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));

          final walletsAfter = await database.select(database.wallets).get();
          final goalsAfter = await database.select(database.savingsGoals).get();
          final movementsAfter = await database
              .select(database.savingsMovements)
              .get();

          expect(walletsAfter, hasLength(1));
          expect(walletsAfter.single.initialBalance, 3000000);
          expect(walletsAfter.single.isSavingsWallet, isFalse);
          expect(goalsAfter, hasLength(1));
          expect(goalsAfter.single.name, 'Legacy Goal');
          expect(movementsAfter, hasLength(1));
          expect(movementsAfter.single.amount, 250000);
          expect(movementsAfter.single.isLegacyVirtual, isTrue);
          expect(movementsAfter.single.transferId, equals(null));

          final indexRows = await database
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'index'",
              )
              .get();
          final indexNames = indexRows
              .map((row) => row.read<String>('name'))
              .toSet();
          expect(indexNames, contains('idx_transfers_kind'));
          expect(indexNames, contains('idx_transfers_savings_goal'));
          expect(indexNames, contains('idx_savings_movements_transfer'));
        } finally {
          await database?.close();
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      },
    );

    test(
      'upgrades schema v11 to v12, adds soft-delete columns & index to savings_goals, and preserves all data',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pulse_migration_v11_to_v12_test_',
        );
        final databaseFile = File(
          '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
        );

        AppDatabase? database;

        try {
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));
          final wallet = (await database.select(database.wallets).get()).single;
          await (database.update(
            database.wallets,
          )..where((w) => w.id.equals(wallet.id))).write(
            const WalletsCompanion(
              initialBalance: Value(1586000),
              isSavingsWallet: Value(true),
            ),
          );

          await database
              .into(database.savingsGoals)
              .insert(
                SavingsGoalsCompanion.insert(
                  name: 'Neo Bank Goal',
                  targetAmount: 5000000,
                  fundingWalletId: wallet.id,
                ),
              );

          await database.customStatement('PRAGMA user_version = 11');
          await database.close();
          database = null;

          database = AppDatabase.forTesting(NativeDatabase(databaseFile));

          final goalsAfter = await database.select(database.savingsGoals).get();
          expect(goalsAfter, hasLength(1));
          expect(goalsAfter.single.name, 'Neo Bank Goal');
          expect(goalsAfter.single.isDeleted, isFalse);
          expect(goalsAfter.single.deletedAt, equals(null));

          final indexRows = await database
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'index'",
              )
              .get();
          final indexNames = indexRows
              .map((row) => row.read<String>('name'))
              .toSet();
          expect(indexNames, contains('idx_savings_goals_deleted'));
        } finally {
          await database?.close();
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      },
    );

    test(
      'upgrades schema v12 to v13, creates Demon Court tables & indexes, seeds Imp silently, and preserves existing transactions without retroactive EXP',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pulse_migration_v12_to_v13_test_',
        );
        final databaseFile = File(
          '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
        );

        AppDatabase? database;

        try {
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));
          final wallet = (await database.select(database.wallets).get()).single;

          await database
              .into(database.transactions)
              .insert(
                TransactionsCompanion.insert(
                  title: 'Existing Historical Salary',
                  amount: 7500000,
                  type: 'income',
                  category: 'Salary',
                  transactionDate: DateTime(2026, 12, 5, 9, 0),
                  walletId: Value(wallet.id),
                ),
              );

          // Simulate a v12 device database before Demon Court tables existed.
          await database.customStatement('DROP TABLE exp_ledger');
          await database.customStatement(
            'DROP TABLE monthly_income_exp_buckets',
          );
          await database.customStatement(
            'DROP TABLE demon_court_badge_unlocks',
          );
          await database.customStatement('PRAGMA user_version = 12');
          await database.close();
          database = null;

          // Reopen at schema v13; must execute non-destructive onUpgrade(12 -> 13).
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));

          final txAfter = await database.select(database.transactions).get();
          expect(txAfter, hasLength(1));
          expect(txAfter.single.title, 'Existing Historical Salary');
          expect(txAfter.single.amount, 7500000);
          expect(txAfter.single.rewardMonth, equals(null));

          final ledgerAfter = await database.select(database.expLedger).get();
          expect(ledgerAfter, isEmpty);

          final unlocksAfter = await database
              .select(database.demonCourtBadgeUnlocks)
              .get();
          expect(unlocksAfter, hasLength(1));
          expect(unlocksAfter.single.rankLevel, 1);
          expect(unlocksAfter.single.rankSlug, 'imp');
          expect(unlocksAfter.single.popupShownAt != null, isTrue);

          final indexRows = await database
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'index'",
              )
              .get();
          final indexNames = indexRows
              .map((row) => row.read<String>('name'))
              .toSet();
          expect(indexNames, contains('idx_transactions_reward_month'));
          expect(indexNames, contains('idx_exp_ledger_created'));
          expect(indexNames, contains('idx_exp_ledger_month'));
          expect(indexNames, contains('idx_exp_ledger_source'));
        } finally {
          await database?.close();
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      },
    );

    test(
      'upgrades schema v13 to v14, adds demon_court_backfill_runs table, and preserves existing Demon Court & financial data',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pulse_migration_v13_to_v14_test_',
        );
        final databaseFile = File(
          '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
        );

        AppDatabase? database;

        try {
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));
          await database
              .into(database.expLedger)
              .insert(
                ExpLedgerCompanion.insert(
                  eventKey: 'expense:999',
                  sourceEventType: 'expense',
                  expAmount: 10,
                  rewardCategory: 'non_income_fixed',
                ),
              );

          await database.customStatement(
            'DROP TABLE demon_court_backfill_runs',
          );
          await database.customStatement('PRAGMA user_version = 13');
          await database.close();
          database = null;

          database = AppDatabase.forTesting(NativeDatabase(databaseFile));

          final ledgerAfter = await database.select(database.expLedger).get();
          final runsAfter = await database
              .select(database.demonCourtBackfillRuns)
              .get();
          expect(ledgerAfter, hasLength(1));
          expect(ledgerAfter.single.expAmount, 10);
          expect(runsAfter, isEmpty);
        } finally {
          await database?.close();
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      },
    );

    test(
      'upgrades schema v14 to v15, creates all 5 Demon Court expansion tables & indexes, and preserves existing financial & EXP data',
      () async {
        final directory = await Directory.systemTemp.createTemp(
          'pulse_migration_v14_to_v15_test_',
        );
        final databaseFile = File(
          '${directory.path}${Platform.pathSeparator}pulse_database.sqlite',
        );

        AppDatabase? database;

        try {
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));
          await database
              .into(database.expLedger)
              .insert(
                ExpLedgerCompanion.insert(
                  eventKey: 'expense:555',
                  sourceEventType: 'expense',
                  expAmount: 10,
                  rewardCategory: 'non_income_fixed',
                ),
              );

          // Drop v15 tables and lower user_version to 14.
          await database.customStatement(
            'DROP TABLE demon_court_profile_cosmetics',
          );
          await database.customStatement('DROP TABLE demon_court_streak_state');
          await database.customStatement('DROP TABLE demon_court_streak_days');
          await database.customStatement('DROP TABLE demon_court_achievements');
          await database.customStatement(
            'DROP TABLE demon_court_quest_records',
          );
          await database.customStatement('PRAGMA user_version = 14');
          await database.close();
          database = null;

          // Reopen at schema v15; must execute non-destructive onUpgrade(14 -> 15).
          database = AppDatabase.forTesting(NativeDatabase(databaseFile));

          final ledgerAfter = await database.select(database.expLedger).get();
          expect(ledgerAfter, hasLength(1));
          expect(ledgerAfter.single.expAmount, 10);

          expect(
            await database.select(database.demonCourtQuestRecords).get(),
            isEmpty,
          );
          expect(
            await database.select(database.demonCourtAchievements).get(),
            isEmpty,
          );
          expect(
            await database.select(database.demonCourtStreakDays).get(),
            isEmpty,
          );
          expect(
            await database.select(database.demonCourtStreakState).get(),
            isEmpty,
          );
          expect(
            await database.select(database.demonCourtProfileCosmetics).get(),
            isEmpty,
          );

          final indexRows = await database
              .customSelect(
                "SELECT name FROM sqlite_master WHERE type = 'index'",
              )
              .get();
          final indexNames = indexRows
              .map((row) => row.read<String>('name'))
              .toSet();
          expect(indexNames, contains('idx_dc_quests_period'));
          expect(indexNames, contains('idx_dc_quests_completed'));
          expect(indexNames, contains('idx_dc_achievements_category'));
        } finally {
          await database?.close();
          if (await directory.exists()) {
            await directory.delete(recursive: true);
          }
        }
      },
    );
  });
}
