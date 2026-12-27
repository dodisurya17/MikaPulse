import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'transactions.dart';
import 'budgets.dart';
import 'wallets.dart';
import 'transfers.dart';
// Legacy Mika memory/conversation tables remain in the schema so existing
// installs and backups keep their historical data after AI chat is removed.
import 'mika_memories.dart';
import 'mika_conversations.dart';
import 'mika_conversation_messages.dart';
import 'app_notifications.dart';
import 'app_profiles.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Transactions,
    Budgets,
    Wallets,
    Transfers,
    MikaMemories,
    MikaConversations,
    MikaConversationMessages,
    AppNotifications,
    AppProfiles,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'pulse_database'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();

      // Create default wallet for new users.
      await into(
        wallets,
      ).insert(WalletsCompanion.insert(name: 'Cash', type: 'cash'));
      await into(appProfiles).insert(const AppProfilesCompanion(id: Value(1)));
    },

    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(budgets);
      }

      if (from < 3) {
        await m.createTable(wallets);
        await m.addColumn(transactions, transactions.walletId);

        final cashWalletId = await into(
          wallets,
        ).insert(WalletsCompanion.insert(name: 'Cash', type: 'cash'));

        await (update(transactions)..where((t) => t.walletId.isNull())).write(
          TransactionsCompanion(walletId: Value(cashWalletId)),
        );
      }

      if (from < 4) {
        await m.createTable(transfers);
      }

      if (from < 5) {
        await m.createTable(mikaMemories);
      }

      if (from < 6) {
        await m.createTable(mikaConversations);
        await m.createTable(mikaConversationMessages);
      }

      if (from < 7) {
        await m.createTable(appNotifications);
        await m.createTable(appProfiles);
        await into(
          appProfiles,
        ).insert(const AppProfilesCompanion(id: Value(1)));
      }
    },

    // Enable SQLite foreign key enforcement.
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
