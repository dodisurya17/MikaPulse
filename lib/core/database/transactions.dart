import 'package:drift/drift.dart';

import 'wallets.dart';

@DataClassName('TransactionEntry')
@TableIndex(name: 'idx_transactions_date', columns: {#transactionDate})
@TableIndex(name: 'idx_transactions_wallet', columns: {#walletId})
@TableIndex(
  name: 'idx_transactions_type_category_date',
  columns: {#type, #category, #transactionDate},
)
@TableIndex(
  name: 'idx_transactions_reward_month',
  columns: {#type, #rewardMonth},
)
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text().withLength(min: 1, max: 100)();

  IntColumn get amount => integer()();

  // income atau expense
  TextColumn get type => text().withLength(min: 1, max: 10)();

  TextColumn get category => text().withLength(min: 1, max: 50)();

  DateTimeColumn get transactionDate => dateTime()();

  TextColumn get note => text().nullable()();

  // Wallet associated with this transaction.
  // Nullable to support existing records during migration.
  IntColumn get walletId => integer().nullable().references(Wallets, #id)();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  /// Immutable local calendar month (`YYYY-MM`) assigned at creation time for
  /// eligible ordinary income transactions. Null for non-income transactions,
  /// pre-v13 legacy records, and imported records so backdating or restoring
  /// never manipulates EXP buckets.
  TextColumn get rewardMonth => text().nullable()();
}
