import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/finance/pulse_financial_math.dart';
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

// Calculate actual expenses for each category in a month using the exact same
// period boundaries and normalization as Dashboard and Financial Health.
final monthlyExpenseTotalsProvider =
    Provider.family<AsyncValue<Map<String, int>>, DateTime>((ref, month) {
      final transactionsAsync = ref.watch(transactionsProvider);

      return transactionsAsync.whenData((transactions) {
        final period = PulsePeriodRange.forMonth(month);
        return PulseFinancialMath.aggregateCategoryExpenses(
          transactions,
          startInclusive: period.currentStart,
          endExclusive: period.currentEnd,
        );
      });
    });
