import 'package:drift/drift.dart';

@DataClassName('BudgetEntry')
@TableIndex(name: 'idx_budgets_month', columns: {#budgetMonth})
class Budgets extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get category => text().withLength(min: 1, max: 50)();

  // Nominal anggaran dalam Rupiah.
  IntColumn get amount => integer()();

  // Selalu disimpan sebagai tanggal pertama dalam bulan.
  // Contoh: DateTime(2026, 11, 1).
  DateTimeColumn get budgetMonth => dateTime()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  @override
  List<Set<Column>> get uniqueKeys => [
    {category, budgetMonth},
  ];
}
