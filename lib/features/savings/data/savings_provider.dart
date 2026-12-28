import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../domain/savings_models.dart';
import 'savings_repository.dart';

final savingsRepositoryProvider = Provider<SavingsRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return SavingsRepository(database);
});

final savingsGoalsStreamProvider = StreamProvider<List<SavingsGoalEntry>>((
  ref,
) {
  return ref.watch(savingsRepositoryProvider).watchGoals();
});

final savingsMovementsStreamProvider =
    StreamProvider<List<SavingsMovementEntry>>((ref) {
      return ref.watch(savingsRepositoryProvider).watchAllMovements();
    });

/// Reactive overview of all savings goals and portfolio-level totals.
final savingsOverviewProvider = Provider<AsyncValue<SavingsOverviewSummary>>((
  ref,
) {
  final goalsAsync = ref.watch(savingsGoalsStreamProvider);
  final movementsAsync = ref.watch(savingsMovementsStreamProvider);

  return goalsAsync.when(
    data: (goals) => movementsAsync.when(
      data: (movements) => AsyncData<SavingsOverviewSummary>(
        SavingsCalculator.buildOverview(goals, movements),
      ),
      loading: () => const AsyncLoading<SavingsOverviewSummary>(),
      error: (error, stackTrace) =>
          AsyncError<SavingsOverviewSummary>(error, stackTrace),
    ),
    loading: () => const AsyncLoading<SavingsOverviewSummary>(),
    error: (error, stackTrace) =>
        AsyncError<SavingsOverviewSummary>(error, stackTrace),
  );
});

/// Reactive lookup for a single savings goal detail screen.
final savingsGoalDetailsProvider =
    Provider.family<AsyncValue<SavingsGoalDetails?>, int>((ref, goalId) {
      return ref.watch(savingsOverviewProvider).whenData((overview) {
        for (final details in overview.goals) {
          if (details.goal.id == goalId) return details;
        }
        return null;
      });
    });
