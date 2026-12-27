import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'transactions.dart';
import 'budgets.dart';
import 'wallets.dart';
import 'transfers.dart';
import 'app_notifications.dart';
import 'app_profiles.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: [
    Transactions,
    Budgets,
    Wallets,
    Transfers,
    AppNotifications,
    AppProfiles,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'finance_pulse_database'));

  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();

      // Create default wallet and profile record for new users.
      await into(
        wallets,
      ).insert(WalletsCompanion.insert(name: 'Cash', type: 'cash'));
      await into(appProfiles).insert(const AppProfilesCompanion(id: Value(1)));
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
