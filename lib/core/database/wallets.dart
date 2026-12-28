import 'package:drift/drift.dart';

@DataClassName('WalletEntry')
class Wallets extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get name => text().withLength(min: 1, max: 50)();

  // cash, bank, e_wallet, other
  TextColumn get type => text().withLength(min: 1, max: 20)();

  // Opening balance in Rupiah.
  IntColumn get initialBalance => integer().withDefault(const Constant(0))();

  BoolColumn get isArchived => boolean().withDefault(const Constant(false))();

  /// Designates this wallet as a dedicated Savings Wallet whose actual balance
  /// counts toward Total Savings and can receive Add Savings transfers.
  BoolColumn get isSavingsWallet =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
