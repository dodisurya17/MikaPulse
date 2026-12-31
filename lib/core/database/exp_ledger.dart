import 'package:drift/drift.dart';

/// Authoritative append-only EXP reward and compensating adjustment ledger.
///
/// Every reward or reversal is protected by a unique [eventKey] so duplicate
/// retries, edits, or restored backups can never grant duplicate EXP.
@DataClassName('ExpLedgerEntry')
@TableIndex(name: 'idx_exp_ledger_created', columns: {#createdAt})
@TableIndex(name: 'idx_exp_ledger_month', columns: {#rewardMonth})
@TableIndex(
  name: 'idx_exp_ledger_source',
  columns: {#sourceEventType, #sourceRecordId},
)
class ExpLedger extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// Globally unique idempotency key (e.g. `expense:42`, `loan:7`,
  /// `repayment:12`, `income_month:2026-12:seq:1`).
  TextColumn get eventKey => text().withLength(min: 1, max: 120).unique()();

  /// Source event type (`expense`, `income`, `income_adjustment`,
  /// `loan_disbursement`, `loan_repayment`, `expense_reversal`,
  /// `loan_reversal`, `repayment_reversal`).
  TextColumn get sourceEventType => text().withLength(min: 1, max: 40)();

  /// Primary key of the originating financial record when applicable.
  IntColumn get sourceRecordId => integer().nullable()();

  /// EXP delta (positive for awards, negative for compensating adjustments).
  IntColumn get expAmount => integer()();

  /// Category (`non_income_fixed`, `monthly_income_progressive`,
  /// `compensating_adjustment`).
  TextColumn get rewardCategory => text().withLength(min: 1, max: 40)();

  /// Local calendar month (`YYYY-MM`) for monthly progressive income entries.
  TextColumn get rewardMonth => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
