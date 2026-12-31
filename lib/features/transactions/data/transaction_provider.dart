import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../demon_court/data/demon_court_provider.dart';
import 'transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return TransactionRepository(
    database,
    onExpOutcome: ref.read(demonCourtFeedbackProvider.notifier).emit,
  );
});

final transactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchTransactions();
});

/// Memoized sorted list of distinct transaction categories for filter menus.
final transactionCategoriesProvider = Provider<List<String>>((ref) {
  return ref
      .watch(transactionsProvider)
      .maybeWhen(
        data: (transactions) {
          final unique = <String>{for (final tx in transactions) tx.category};
          final sorted = unique.toList()..sort();
          return List<String>.unmodifiable(sorted);
        },
        orElse: () => const <String>[],
      );
});
