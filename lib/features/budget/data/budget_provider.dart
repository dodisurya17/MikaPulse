import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../transactions/data/transaction_provider.dart';
import 'budget_repository.dart';

// Budget repository provider.
final budgetRepositoryProvider = Provider<BudgetRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);

  return BudgetRepository(database);
});

// Watch monthly budgets.
final monthlyBudgetsProvider =
    StreamProvider.family<List<BudgetEntry>, DateTime>((ref, month) {
      final repository = ref.watch(budgetRepositoryProvider);

      return repository.watchBudgetsForMonth(DateTime(month.year, month.month));
    });

// Calculate actual expenses for each category in a month.
final monthlyExpenseTotalsProvider =
    Provider.family<AsyncValue<Map<String, int>>, DateTime>((ref, month) {
      final transactionsAsync = ref.watch(transactionsProvider);

      return transactionsAsync.whenData((transactions) {
        final startDate = DateTime(month.year, month.month);
        final endDate = DateTime(month.year, month.month + 1);

        final totals = <String, int>{};

        for (final transaction in transactions) {
          if (transaction.type != 'expense') continue;

          final transactionDate = transaction.transactionDate;

          final isWithinMonth =
              !transactionDate.isBefore(startDate) &&
              transactionDate.isBefore(endDate);

          if (!isWithinMonth) continue;

          totals.update(
            transaction.category,
            (currentTotal) => currentTotal + transaction.amount,
            ifAbsent: () => transaction.amount,
          );
        }

        return totals;
      });
    });
