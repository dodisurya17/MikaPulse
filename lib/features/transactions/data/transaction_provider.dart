import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/localization/app_locale_provider.dart';
import 'transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);
  return TransactionRepository(
    database,
    stringsResolver: () => ref.read(appStringsProvider),
  );
});

final transactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);
  return repository.watchTransactions();
});

/// Memoized sorted list of distinct transaction categories so filter widgets
/// avoid re-scanning all transactions on every UI rebuild.
final transactionCategoriesProvider = Provider<List<String>>((ref) {
  final transactionsAsync = ref.watch(transactionsProvider);
  return transactionsAsync.maybeWhen(
    data: (transactions) {
      final unique = <String>{for (final tx in transactions) tx.category};
      final sorted = unique.toList()..sort();
      return List<String>.unmodifiable(sorted);
    },
    orElse: () => const <String>[],
  );
});
