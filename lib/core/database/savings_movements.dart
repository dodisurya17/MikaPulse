import 'package:drift/drift.dart';

import 'savings_goals.dart';
import 'transactions.dart';
import 'wallets.dart';

@DataClassName('SavingsMovementEntry')
@TableIndex(name: 'idx_savings_movements_goal', columns: {#goalId})
@TableIndex(name: 'idx_savings_movements_wallet', columns: {#walletId})
@TableIndex(name: 'idx_savings_movements_date', columns: {#movementDate})
@TableIndex(
  name: 'idx_savings_movements_income',
  columns: {#linkedIncomeTransactionId},
)
class SavingsMovements extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get goalId => integer().references(SavingsGoals, #id)();

  /// Funding wallet for 'contribution', destination wallet for 'withdrawal'.
  @ReferenceName('savingsWalletMovements')
  IntColumn get walletId => integer().references(Wallets, #id)();

  /// Either 'contribution' or 'withdrawal'.
  TextColumn get type => text()();

  /// Movement amount in Rupiah (> 0).
  IntColumn get amount => integer()();

  DateTimeColumn get movementDate => dateTime()();

  /// Optional link to the ordinary income transaction that triggered this
  /// savings contribution. Set to null if the income transaction is deleted.
  IntColumn get linkedIncomeTransactionId => integer().nullable().references(
    Transactions,
    #id,
    onDelete: KeyAction.setNull,
  )();

  TextColumn get note => text().nullable()();

  /// Soft-void flag so reversed entries retain audit history without affecting
  /// wallet balances or savings totals.
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
