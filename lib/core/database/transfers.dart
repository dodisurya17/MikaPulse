import 'package:drift/drift.dart';

import 'savings_goals.dart';
import 'transactions.dart';
import 'wallets.dart';

@DataClassName('TransferEntry')
@TableIndex(name: 'idx_transfers_date', columns: {#transferDate})
@TableIndex(name: 'idx_transfers_source', columns: {#sourceWalletId})
@TableIndex(name: 'idx_transfers_destination', columns: {#destinationWalletId})
@TableIndex(name: 'idx_transfers_kind', columns: {#kind})
@TableIndex(name: 'idx_transfers_savings_goal', columns: {#savingsGoalId})
class Transfers extends Table {
  IntColumn get id => integer().autoIncrement()();

  // Back-reference name: outgoing transfers.
  @ReferenceName('outgoingTransfers')
  IntColumn get sourceWalletId => integer().references(Wallets, #id)();

  // Back-reference name: incoming transfers.
  @ReferenceName('incomingTransfers')
  IntColumn get destinationWalletId => integer().references(Wallets, #id)();

  IntColumn get amount => integer()();

  DateTimeColumn get transferDate => dateTime()();

  TextColumn get note => text().nullable()();

  /// Transfer classification: 'standard', 'savings_contribution', or
  /// 'savings_withdrawal'.
  TextColumn get kind => text().withDefault(const Constant('standard'))();

  /// Optional savings goal associated with a savings contribution/withdrawal.
  IntColumn get savingsGoalId => integer().nullable().references(
    SavingsGoals,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Optional ordinary income transaction that triggered this savings transfer.
  IntColumn get linkedIncomeTransactionId => integer().nullable().references(
    Transactions,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Soft-void flag so reversed savings transfers retain full audit history.
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
