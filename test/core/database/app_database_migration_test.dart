import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:finance_pulse/core/database/app_database.dart';

void main() {
  group('AppDatabase schema v1 (Finance Pulse)', () {
    test(
      'creates all financial tables, default wallet/profile, foreign keys, and indexes',
      () async {
        final database = AppDatabase.forTesting(NativeDatabase.memory());

        try {
          final wallets = await database.select(database.wallets).get();
          expect(wallets, hasLength(1));
          expect(wallets.single.name, 'Cash');
          expect(wallets.single.type, 'cash');

          final profiles = await database.select(database.appProfiles).get();
          expect(profiles, hasLength(1));
          expect(profiles.single.id, 1);

          final foreignKeyResult = await database
              .customSelect('PRAGMA foreign_keys')
              .getSingle();
          expect(foreignKeyResult.read<int>('foreign_keys'), 1);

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
          expect(indexNames, contains('idx_transfers_source'));
          expect(indexNames, contains('idx_transfers_destination'));
          expect(indexNames, contains('idx_notifications_created'));
        } finally {
          await database.close();
        }
      },
    );
  });
}
