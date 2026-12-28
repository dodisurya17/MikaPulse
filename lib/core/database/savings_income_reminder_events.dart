import 'package:drift/drift.dart';

import 'savings_movements.dart';
import 'transactions.dart';

/// Persists handled income-based savings reminders so a single income
/// transaction never triggers duplicate interactive suggestions across rebuilds
/// or app restarts.
@DataClassName('SavingsIncomeReminderEventEntry')
@TableIndex(
  name: 'idx_savings_income_reminders_tx',
  columns: {#incomeTransactionId},
)
class SavingsIncomeReminderEvents extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get incomeTransactionId => integer().unique().references(
    Transactions,
    #id,
    onDelete: KeyAction.cascade,
  )();

  /// Either 'contributed' or 'skipped'.
  TextColumn get outcome => text()();

  IntColumn get savingsMovementId => integer().nullable().references(
    SavingsMovements,
    #id,
    onDelete: KeyAction.setNull,
  )();

  DateTimeColumn get handledAt => dateTime().withDefault(currentDateAndTime)();
}
