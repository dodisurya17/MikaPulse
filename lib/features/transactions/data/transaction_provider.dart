import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/database/app_database.dart';
import 'transaction_repository.dart';

final transactionRepositoryProvider = Provider<TransactionRepository>((ref) {
  final database = ref.watch(appDatabaseProvider);

  return TransactionRepository(database);
});

final transactionsProvider = StreamProvider<List<TransactionEntry>>((ref) {
  final repository = ref.watch(transactionRepositoryProvider);

  return repository.watchTransactions();
});
