import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class BudgetRepository {
  final AppDatabase _database;

  BudgetRepository(this._database);

  // Watch budgets for a specific month.
  Stream<List<BudgetEntry>> watchBudgetsForMonth(DateTime month) {
    final budgetMonth = DateTime(month.year, month.month);

    return (_database.select(_database.budgets)
          ..where((t) => t.budgetMonth.equals(budgetMonth))
          ..orderBy([
            (t) => OrderingTerm(expression: t.category, mode: OrderingMode.asc),
          ]))
        .watch();
  }

  // Add a new monthly budget.
  Future<int> addBudget({
    required String category,
    required int amount,
    required DateTime month,
  }) {
    _validateBudget(category: category, amount: amount);

    return _database
        .into(_database.budgets)
        .insert(
          BudgetsCompanion.insert(
            category: category.trim(),
            amount: amount,
            budgetMonth: DateTime(month.year, month.month),
          ),
        );
  }

  // Update an existing budget.
  Future<int> updateBudget({
    required int id,
    required String category,
    required int amount,
    required DateTime month,
  }) {
    _validateBudget(category: category, amount: amount);

    return (_database.update(
      _database.budgets,
    )..where((t) => t.id.equals(id))).write(
      BudgetsCompanion(
        category: Value(category.trim()),
        amount: Value(amount),
        budgetMonth: Value(DateTime(month.year, month.month)),
      ),
    );
  }

  // Delete a budget.
  Future<int> deleteBudget(int id) {
    return (_database.delete(
      _database.budgets,
    )..where((t) => t.id.equals(id))).go();
  }

  // Validate budget data.
  void _validateBudget({required String category, required int amount}) {
    if (category.trim().isEmpty) {
      throw ArgumentError('Category cannot be empty');
    }

    if (category.trim().length > 50) {
      throw ArgumentError('Category cannot exceed 50 characters');
    }

    if (amount <= 0) {
      throw ArgumentError('Budget must be greater than zero');
    }
  }
}
