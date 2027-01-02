import 'dart:async';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../database/app_database.dart';
import '../database/database_provider.dart';
import '../../features/loans/data/loan_provider.dart';

/// Identifies which screen-level data scope is being refreshed so unrelated
/// screens and providers are never invalidated unnecessarily.
enum PulseRefreshScope {
  home,
  activity,
  loans,
  savings,
  insights,
  wallets,
  budgets,
  notifications,
  myBike,
}

/// Optional refresh tick consumed by [MikaCornerCard] when the user pulls to
/// refresh Home, without forcing unrelated widgets to rebuild.
class MikaCornerRefreshTickNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void bump() => state++;
}

final mikaCornerRefreshTickProvider =
    NotifierProvider<MikaCornerRefreshTickNotifier, int>(
      MikaCornerRefreshTickNotifier.new,
    );

/// Coordinates targeted, concurrency-safe pull-to-refresh operations across
/// Mika PULSE's data-driven screens.
///
/// Design guarantees:
/// - Deduplicates concurrent refresh calls per [PulseRefreshScope] by reusing
///   the active in-flight [Future].
/// - Executes real Drift reads and targeted `markTablesUpdated` notifications
///   so reactive streams emit fresh data WITHOUT resetting UI state to loading
///   or wiping last-known good data on error.
/// - Introduces zero artificial delay.
class PulseRefreshCoordinator {
  PulseRefreshCoordinator({
    required this.database,
    this.onLoanReminderResync,
    this.onMikaCornerRefresh,
    this.customRefresher,
  });

  final AppDatabase database;
  final Future<void> Function()? onLoanReminderResync;
  final VoidCallback? onMikaCornerRefresh;
  final Future<void> Function(PulseRefreshScope scope)? customRefresher;

  final Map<PulseRefreshScope, Future<void>> _inFlight =
      <PulseRefreshScope, Future<void>>{};

  @visibleForTesting
  bool isRefreshing(PulseRefreshScope scope) => _inFlight.containsKey(scope);

  /// Refreshes the data sources backing [scope]. Concurrent calls for the same
  /// scope share the existing in-flight future instead of firing duplicates.
  Future<void> refresh(PulseRefreshScope scope) {
    final existing = _inFlight[scope];
    if (existing != null) return existing;

    final future = _executeRefresh(scope).whenComplete(() {
      _inFlight.remove(scope);
    });
    _inFlight[scope] = future;
    return future;
  }

  Future<void> _executeRefresh(PulseRefreshScope scope) async {
    if (customRefresher != null) {
      await customRefresher!(scope);
      return;
    }

    switch (scope) {
      case PulseRefreshScope.home:
        await _verifyTables(<TableInfo<Table, dynamic>>[
          database.wallets,
          database.transactions,
          database.transfers,
          database.budgets,
          database.loans,
          database.loanRepayments,
          database.savingsGoals,
          database.savingsMovements,
          database.appNotifications,
        ]);
        onMikaCornerRefresh?.call();

      case PulseRefreshScope.activity:
        await _verifyTables(<TableInfo<Table, dynamic>>[
          database.transactions,
          database.wallets,
          database.loans,
          database.loanRepayments,
          database.savingsGoals,
          database.savingsMovements,
        ]);

      case PulseRefreshScope.loans:
        await _verifyTables(<TableInfo<Table, dynamic>>[
          database.loans,
          database.loanRepayments,
          database.savingsMovements,
          database.wallets,
        ]);
        if (onLoanReminderResync != null) {
          try {
            await onLoanReminderResync!();
          } catch (error) {
            debugPrint('Loan reminder resync during refresh skipped: $error');
          }
        }

      case PulseRefreshScope.savings:
        await _verifyTables(<TableInfo<Table, dynamic>>[
          database.savingsGoals,
          database.savingsMovements,
          database.savingsIncomeReminderEvents,
          database.wallets,
        ]);

      case PulseRefreshScope.insights:
        await _verifyTables(<TableInfo<Table, dynamic>>[
          database.transactions,
          database.wallets,
          database.transfers,
          database.budgets,
          database.loans,
          database.loanRepayments,
          database.savingsGoals,
          database.savingsMovements,
        ]);

      case PulseRefreshScope.wallets:
        await _verifyTables(<TableInfo<Table, dynamic>>[
          database.wallets,
          database.transactions,
          database.transfers,
          database.loans,
          database.loanRepayments,
          database.savingsGoals,
          database.savingsMovements,
        ]);

      case PulseRefreshScope.budgets:
        await _verifyTables(<TableInfo<Table, dynamic>>[
          database.budgets,
          database.transactions,
        ]);

      case PulseRefreshScope.notifications:
        await _verifyTables(<TableInfo<Table, dynamic>>[
          database.appNotifications,
        ]);

      case PulseRefreshScope.myBike:
        await _verifyTables(<TableInfo<Table, dynamic>>[
          database.bikeProfiles,
          database.bikeOdometerCheckpoints,
          database.bikeGpsRides,
          database.bikeMaintenanceSchedules,
          database.bikeMaintenanceLogs,
        ]);
    }
  }

  /// Performs a real lightweight SQLite read to confirm storage availability
  /// and then notifies Drift's stream query tracker for ONLY [tables] so
  /// active stream providers re-query cleanly without clearing UI state.
  Future<void> _verifyTables(List<TableInfo<Table, dynamic>> tables) async {
    await database.customSelect('SELECT 1').getSingle();
    database.markTablesUpdated(tables);
  }
}

final pulseRefreshCoordinatorProvider = Provider<PulseRefreshCoordinator>((
  ref,
) {
  final database = ref.watch(appDatabaseProvider);
  final loanRepository = ref.watch(loanRepositoryProvider);
  return PulseRefreshCoordinator(
    database: database,
    onLoanReminderResync: loanRepository.resyncAllReminders,
    onMikaCornerRefresh: () =>
        ref.read(mikaCornerRefreshTickProvider.notifier).bump(),
  );
});
