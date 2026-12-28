import 'dart:math' as math;

import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../utils/currency_formatter.dart';
import '../../features/savings/domain/savings_models.dart';
import 'pulse_financial_math.dart';

/// Single source of truth for SQLite-level wallet balance calculation and
/// Savings Wallet goal-allocation integrity protection across all repositories.
abstract final class WalletLedgerHelper {
  /// Computes the exact current balance of [walletId] inside SQLite:
  ///
  /// `initialBalance + income - expense + transferIn - transferOut
  ///  - loansOut + repaymentsIn - legacyVirtualSavingsOut + legacyVirtualSavingsIn`
  ///
  /// Real savings transfers (`transfers.kind = savings_contribution/withdrawal`)
  /// are accounted for via `transfers` so they are never double-counted.
  static Future<int> computeWalletBalance(AppDatabase db, int walletId) async {
    final wallet = await (db.select(
      db.wallets,
    )..where((w) => w.id.equals(walletId))).getSingle();

    final transactions = await (db.select(
      db.transactions,
    )..where((t) => t.walletId.equals(walletId))).get();
    var income = 0;
    var expense = 0;
    for (final tx in transactions) {
      if (PulseFinancialMath.isIncomeType(tx.type)) {
        income += tx.amount;
      } else if (PulseFinancialMath.isExpenseType(tx.type)) {
        expense += tx.amount;
      }
    }

    final transfers =
        await (db.select(db.transfers)..where(
              (t) =>
                  (t.sourceWalletId.equals(walletId) |
                      t.destinationWalletId.equals(walletId)) &
                  t.isVoided.equals(false),
            ))
            .get();
    var transferIn = 0;
    var transferOut = 0;
    for (final tr in transfers) {
      if (tr.destinationWalletId == walletId) transferIn += tr.amount;
      if (tr.sourceWalletId == walletId) transferOut += tr.amount;
    }

    final outgoingLoans =
        await (db.select(db.loans)..where(
              (l) =>
                  l.sourceWalletId.equals(walletId) & l.isVoided.equals(false),
            ))
            .get();
    final loansOut = outgoingLoans.fold<int>(0, (sum, l) => sum + l.amount);

    final incomingRepayments =
        await (db.select(db.loanRepayments)..where(
              (r) =>
                  r.destinationWalletId.equals(walletId) &
                  r.isVoided.equals(false),
            ))
            .get();
    final repaymentsIn = incomingRepayments.fold<int>(
      0,
      (sum, r) => sum + r.amount,
    );

    // Only legacy v10 virtual allocations affect wallet balance directly;
    // v11+ real savings transfers move funds via `transfers` and internal
    // allocations/releases never alter actual wallet balances.
    final legacySavings =
        await (db.select(db.savingsMovements)..where(
              (m) =>
                  m.walletId.equals(walletId) &
                  m.isVoided.equals(false) &
                  m.isLegacyVirtual.equals(true),
            ))
            .get();
    var legacySavingsOut = 0;
    var legacySavingsIn = 0;
    for (final m in legacySavings) {
      if (SavingsMovementType.fromStorageKey(m.type) ==
          SavingsMovementType.withdrawal) {
        legacySavingsIn += m.amount;
      } else if (SavingsMovementType.fromStorageKey(m.type) ==
          SavingsMovementType.contribution) {
        legacySavingsOut += m.amount;
      }
    }

    return wallet.initialBalance +
        income -
        expense +
        transferIn -
        transferOut -
        loansOut +
        repaymentsIn -
        legacySavingsOut +
        legacySavingsIn;
  }

  /// Computes the sum of valid goal allocations hosted inside [savingsWalletId]
  /// across all non-deleted goals.
  static Future<int> computeTotalGoalAllocationsForWallet(
    AppDatabase db,
    int savingsWalletId,
  ) async {
    final goals =
        await (db.select(db.savingsGoals)..where(
              (g) =>
                  g.fundingWalletId.equals(savingsWalletId) &
                  g.isDeleted.equals(false),
            ))
            .get();
    if (goals.isEmpty) return 0;

    final goalIds = goals.map((g) => g.id).toList(growable: false);
    final movements = await (db.select(
      db.savingsMovements,
    )..where((m) => m.goalId.isIn(goalIds) & m.isVoided.equals(false))).get();

    final balanceByGoal = <int, int>{};
    for (final m in movements) {
      final type = SavingsMovementType.fromStorageKey(m.type);
      final delta = type.reducesGoalAllocation ? -m.amount : m.amount;
      balanceByGoal.update(
        m.goalId,
        (current) => current + delta,
        ifAbsent: () => delta,
      );
    }

    var totalAllocated = 0;
    for (final value in balanceByGoal.values) {
      if (value > 0) totalAllocated += value;
    }
    return totalAllocated;
  }

  /// Computes the current allocated balance of a single savings goal [goalId].
  static Future<int> computeGoalAllocatedBalance(
    AppDatabase db,
    int goalId,
  ) async {
    final movements = await (db.select(
      db.savingsMovements,
    )..where((m) => m.goalId.equals(goalId) & m.isVoided.equals(false))).get();
    var saved = 0;
    for (final m in movements) {
      final type = SavingsMovementType.fromStorageKey(m.type);
      if (type.reducesGoalAllocation) {
        saved -= m.amount;
      } else {
        saved += m.amount;
      }
    }
    return math.max(0, saved);
  }

  /// Ensures that applying [balanceDelta] to [walletId] will not cause
  /// `Total Goal Allocations > Actual Savings Wallet Balance`.
  ///
  /// Does nothing for ordinary (non-savings) wallets.
  static Future<void> assertSavingsWalletAllocationIntegrity(
    AppDatabase db,
    int walletId, {
    int balanceDelta = 0,
  }) async {
    final wallet = await (db.select(
      db.wallets,
    )..where((w) => w.id.equals(walletId))).getSingleOrNull();
    if (wallet == null || !wallet.isSavingsWallet) return;

    final currentBalance = await computeWalletBalance(db, walletId);
    final projectedBalance = currentBalance + balanceDelta;
    final totalAllocated = await computeTotalGoalAllocationsForWallet(
      db,
      walletId,
    );

    if (projectedBalance < totalAllocated) {
      throw StateError(
        'Cannot reduce "${wallet.name}" below its allocated savings goals '
        '(${PulseFormatter.rupiah(totalAllocated)} allocated). '
        'Withdraw from a goal or adjust goal allocations first.',
      );
    }
  }
}
