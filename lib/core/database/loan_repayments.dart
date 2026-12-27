import 'package:drift/drift.dart';

import 'loans.dart';
import 'wallets.dart';

@DataClassName('LoanRepaymentEntry')
@TableIndex(name: 'idx_loan_repayments_loan', columns: {#loanId})
@TableIndex(name: 'idx_loan_repayments_wallet', columns: {#destinationWalletId})
@TableIndex(name: 'idx_loan_repayments_date', columns: {#repaymentDate})
class LoanRepayments extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get loanId => integer().references(Loans, #id)();

  @ReferenceName('incomingLoanRepayments')
  IntColumn get destinationWalletId => integer().references(Wallets, #id)();

  /// Repayment amount received in Rupiah (> 0).
  IntColumn get amount => integer()();

  DateTimeColumn get repaymentDate => dateTime()();

  TextColumn get note => text().nullable()();

  /// Soft-void flag so reversed repayments retain audit history without
  /// affecting wallet balances or loan outstanding amounts.
  BoolColumn get isVoided => boolean().withDefault(const Constant(false))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
