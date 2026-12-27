import 'package:drift/drift.dart';

import 'wallets.dart';

@DataClassName('LoanEntry')
@TableIndex(name: 'idx_loans_date', columns: {#loanDate})
@TableIndex(name: 'idx_loans_wallet', columns: {#sourceWalletId})
@TableIndex(name: 'idx_loans_due_date', columns: {#dueDate})
class Loans extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get borrowerName => text().withLength(min: 1, max: 100)();

  /// Original principal amount lent in Rupiah (> 0).
  IntColumn get amount => integer()();

  @ReferenceName('outgoingLoans')
  IntColumn get sourceWalletId => integer().references(Wallets, #id)();

  DateTimeColumn get loanDate => dateTime()();

  DateTimeColumn get dueDate => dateTime().nullable()();

  TextColumn get note => text().nullable()();

  /// Soft-void flag so cancelled/reversed loans retain audit history without
  /// contributing to wallet balances or outstanding receivables.
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();

  BoolColumn get reminderEnabled =>
      boolean().withDefault(const Constant(false))();

  DateTimeColumn get reminderDateTime => dateTime().nullable()();

  /// One of: 'once', 'daily', 'weekly', 'monthly'.
  TextColumn get reminderRecurrence =>
      text().withDefault(const Constant('once'))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
