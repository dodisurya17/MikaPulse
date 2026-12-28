import 'package:drift/drift.dart';

import 'savings_goals.dart';
import 'transactions.dart';
import 'transfers.dart';
import 'wallets.dart';

@DataClassName('SavingsMovementEntry')
@TableIndex(name: 'idx_savings_movements_goal', columns: {#goalId})
@TableIndex(name: 'idx_savings_movements_wallet', columns: {#walletId})
@TableIndex(name: 'idx_savings_movements_date', columns: {#movementDate})
@TableIndex(
  name: 'idx_savings_movements_income',
  columns: {#linkedIncomeTransactionId},
)
@TableIndex(name: 'idx_savings_movements_transfer', columns: {#transferId})
class SavingsMovements extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get goalId => integer().references(SavingsGoals, #id)();

  /// Associated wallet: Savings Wallet for contribution/allocation, or
  /// destination wallet for withdrawal.
  @ReferenceName('savingsWalletMovements')
  IntColumn get walletId => integer().references(Wallets, #id)();

  /// One of: 'contribution', 'withdrawal', or 'allocation'.
  TextColumn get type => text()();

  /// Movement amount in Rupiah (> 0).
  IntColumn get amount => integer()();

  DateTimeColumn get movementDate => dateTime()();

  /// Optional link to the logical wallet-to-wallet [Transfers] record backing
  /// this real savings transfer. Null for unallocated internal allocations or
  /// legacy v10 virtual entries.
  IntColumn get transferId => integer().nullable().references(
    Transfers,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// Marks records migrated from the legacy v10 virtual allocation ledger so
  /// they remain preserved and distinguishable from confirmed wallet transfers.
  BoolColumn get isLegacyVirtual =>
      boolean().withDefault(const Constant(false))();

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
