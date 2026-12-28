import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../wallets/data/wallet_provider.dart';

/// Visual and lifecycle state of a savings goal.
enum SavingsGoalStatus {
  notStarted('Not Started'),
  inProgress('In Progress'),
  completed('Completed'),
  archived('Archived');

  const SavingsGoalStatus(this.label);

  final String label;
}

/// Filter tabs displayed on the main Savings screen.
enum SavingsFilter {
  active,
  completed,
  archived,
  all;

  bool matches(SavingsGoalDetails details) => switch (this) {
    SavingsFilter.active =>
      details.status == SavingsGoalStatus.notStarted ||
          details.status == SavingsGoalStatus.inProgress,
    SavingsFilter.completed => details.status == SavingsGoalStatus.completed,
    SavingsFilter.archived => details.status == SavingsGoalStatus.archived,
    SavingsFilter.all => true,
  };
}

/// Classification for rows in the unified `transfers` table.
enum PulseTransferKind {
  standard('standard', 'Wallet Transfer'),
  savingsContribution('savings_contribution', 'Savings Contribution'),
  savingsWithdrawal('savings_withdrawal', 'Savings Withdrawal');

  const PulseTransferKind(this.storageKey, this.label);

  final String storageKey;
  final String label;

  bool get isSavings =>
      this == PulseTransferKind.savingsContribution ||
      this == PulseTransferKind.savingsWithdrawal;

  static PulseTransferKind fromStorageKey(String? raw) {
    final normalized = (raw ?? '').trim().toLowerCase();
    return switch (normalized) {
      'savings_contribution' => PulseTransferKind.savingsContribution,
      'savings_withdrawal' => PulseTransferKind.savingsWithdrawal,
      _ => PulseTransferKind.standard,
    };
  }
}

/// Distinct goal ledger movement types tracked in `savings_movements`.
enum SavingsMovementType {
  contribution('contribution', 'Contribution'),
  withdrawal('withdrawal', 'Withdrawal'),
  allocation('allocation', 'Allocation'),
  allocationRelease('allocation_release', 'Released');

  const SavingsMovementType(this.storageKey, this.label);

  final String storageKey;
  final String label;

  bool get reducesGoalAllocation =>
      this == SavingsMovementType.withdrawal ||
      this == SavingsMovementType.allocationRelease;

  static SavingsMovementType fromStorageKey(String raw) {
    final normalized = raw.trim().toLowerCase();
    return switch (normalized) {
      'withdrawal' => SavingsMovementType.withdrawal,
      'allocation' => SavingsMovementType.allocation,
      'allocation_release' => SavingsMovementType.allocationRelease,
      _ => SavingsMovementType.contribution,
    };
  }
}

/// Immutable event emitted ONLY when a brand-new ordinary income transaction
/// has been committed to SQLite. Never emitted for edits, deletes, transfers,
/// loan repayments, savings withdrawals, or backup restores.
@immutable
class RecordedIncomeEvent {
  const RecordedIncomeEvent({
    required this.transactionId,
    required this.walletId,
    required this.amount,
    required this.category,
    required this.transactionDate,
  });

  final int transactionId;
  final int walletId;
  final int amount;
  final String category;
  final DateTime transactionDate;
}

/// Immutable aggregate view of a single savings goal and its allocation history.
@immutable
class SavingsGoalDetails {
  const SavingsGoalDetails({
    required this.goal,
    required this.movements,
    required this.totalContributed,
    required this.totalWithdrawn,
    required this.currentSaved,
    required this.remainingAmount,
    required this.progressPercentage,
    required this.status,
    required this.hasLegacyVirtualHistory,
  });

  final SavingsGoalEntry goal;
  final List<SavingsMovementEntry> movements;
  final int totalContributed;
  final int totalWithdrawn;

  /// Allocated savings balance belonging specifically to this goal.
  final int currentSaved;
  final int remainingAmount;
  final double progressPercentage;
  final SavingsGoalStatus status;
  final bool hasLegacyVirtualHistory;

  bool get isArchived => status == SavingsGoalStatus.archived;
  bool get isCompleted => status == SavingsGoalStatus.completed;
  bool get isActive =>
      status == SavingsGoalStatus.notStarted ||
      status == SavingsGoalStatus.inProgress;

  /// Normalized `[0.0, 1.0]` progress bar fill value.
  double get clampedProgress => (progressPercentage / 100.0).clamp(0.0, 1.0);

  List<SavingsMovementEntry> get validMovements =>
      movements.where((m) => !m.isVoided).toList(growable: false);
}

/// Reconciled view of a single Dedicated Savings Wallet:
/// `actualBalance = totalAllocated + unallocatedBalance`.
@immutable
class SavingsWalletSummary {
  const SavingsWalletSummary({
    required this.walletBalance,
    required this.goals,
    required this.totalAllocated,
    required this.unallocatedBalance,
    required this.activeGoalCount,
    required this.completedGoalCount,
  });

  final WalletBalance walletBalance;
  final List<SavingsGoalDetails> goals;

  /// Sum of allocated balances across non-deleted goals hosted in this Savings Wallet.
  final int totalAllocated;

  /// Portion of this Savings Wallet's actual balance not allocated to any goal
  /// (`actualBalance - totalAllocated`).
  final int unallocatedBalance;
  final int activeGoalCount;
  final int completedGoalCount;

  WalletEntry get wallet => walletBalance.wallet;
  int get actualBalance => walletBalance.balance;
}

/// Immutable portfolio-level summary across all Savings Wallets and goals.
///
/// Canonical invariants:
/// - `totalSavings = Sum of actual balances of all Savings Wallets`
/// - `totalAllocated = Sum of valid non-deleted goal allocations in Savings Wallets`
/// - `totalUnallocated = totalSavings - totalAllocated`
/// - `totalSavings == totalAllocated + totalUnallocated`
///
/// Goal allocations are subsets of Savings Wallet balances and are NEVER added
/// on top of wallet balances.
@immutable
class SavingsOverviewSummary {
  const SavingsOverviewSummary({
    required this.savingsWallets,
    required this.goals,
    required this.totalSavings,
    required this.totalAllocated,
    required this.totalUnallocated,
    required this.totalActiveTarget,
    required this.totalActiveSaved,
    required this.overallProgressPercentage,
    required this.savingsWalletCount,
    required this.activeCount,
    required this.completedCount,
    required this.archivedCount,
  });

  static const empty = SavingsOverviewSummary(
    savingsWallets: <SavingsWalletSummary>[],
    goals: <SavingsGoalDetails>[],
    totalSavings: 0,
    totalAllocated: 0,
    totalUnallocated: 0,
    totalActiveTarget: 0,
    totalActiveSaved: 0,
    overallProgressPercentage: 0,
    savingsWalletCount: 0,
    activeCount: 0,
    completedCount: 0,
    archivedCount: 0,
  );

  final List<SavingsWalletSummary> savingsWallets;
  final List<SavingsGoalDetails> goals;

  /// Combined actual balance of all designated Savings Wallets (never includes
  /// goal allocations added on top).
  final int totalSavings;
  final int totalAllocated;
  final int totalUnallocated;
  final int totalActiveTarget;
  final int totalActiveSaved;
  final double overallProgressPercentage;
  final int savingsWalletCount;
  final int activeCount;
  final int completedCount;
  final int archivedCount;

  double get clampedOverallProgress =>
      (overallProgressPercentage / 100.0).clamp(0.0, 1.0);

  int get nonArchivedCount => activeCount + completedCount;
}

/// Pure, single-source-of-truth domain calculations for Savings Wallets & Goals.
abstract final class SavingsCalculator {
  static const List<double> presetPercentages = <double>[5, 10, 15, 20];
  static const double defaultContributionPercentage = 10.0;

  /// Computes the exact suggested savings amount for [incomeAmount] using
  /// [percentage] without silently capping or distorting the user's setting.
  static int calculateSuggestedAmount({
    required int incomeAmount,
    required double percentage,
  }) {
    if (incomeAmount <= 0 || !percentage.isFinite || percentage <= 0) {
      return 0;
    }
    return (incomeAmount * (percentage / 100.0)).round();
  }

  /// Formats percentages cleanly (e.g. `10%`, `7.5%`, `12.25%`).
  static String formatPercentage(double percentage) {
    if (!percentage.isFinite) return '0%';
    final roundedInt = percentage.roundToDouble();
    if ((percentage - roundedInt).abs() < 0.005) {
      return '${roundedInt.toInt()}%';
    }
    final oneDecimal = double.parse(percentage.toStringAsFixed(1));
    if ((percentage - oneDecimal).abs() < 0.005) {
      return '${oneDecimal.toStringAsFixed(1)}%';
    }
    return '${percentage.toStringAsFixed(2)}%';
  }

  static SavingsGoalDetails buildDetails(
    SavingsGoalEntry goal,
    List<SavingsMovementEntry> movements,
  ) {
    final sorted = List<SavingsMovementEntry>.of(movements)
      ..sort((a, b) {
        final byDate = b.movementDate.compareTo(a.movementDate);
        if (byDate != 0) return byDate;
        return b.id.compareTo(a.id);
      });

    var contributed = 0;
    var withdrawn = 0;
    var hasLegacyVirtual = false;
    for (final movement in sorted) {
      if (movement.isLegacyVirtual) hasLegacyVirtual = true;
      if (movement.isVoided) continue;
      final type = SavingsMovementType.fromStorageKey(movement.type);
      if (type.reducesGoalAllocation) {
        withdrawn += movement.amount;
      } else {
        contributed += movement.amount;
      }
    }

    final currentSaved = math.max(0, contributed - withdrawn);
    final remainingAmount = math.max(0, goal.targetAmount - currentSaved);
    final progressPercentage = goal.targetAmount > 0
        ? (currentSaved / goal.targetAmount) * 100.0
        : 0.0;

    final SavingsGoalStatus status;
    if (goal.isArchived) {
      status = SavingsGoalStatus.archived;
    } else if (currentSaved >= goal.targetAmount) {
      status = SavingsGoalStatus.completed;
    } else if (currentSaved <= 0) {
      status = SavingsGoalStatus.notStarted;
    } else {
      status = SavingsGoalStatus.inProgress;
    }

    return SavingsGoalDetails(
      goal: goal,
      movements: List<SavingsMovementEntry>.unmodifiable(sorted),
      totalContributed: contributed,
      totalWithdrawn: withdrawn,
      currentSaved: currentSaved,
      remainingAmount: remainingAmount,
      progressPercentage: progressPercentage,
      status: status,
      hasLegacyVirtualHistory: hasLegacyVirtual,
    );
  }

  static SavingsOverviewSummary buildOverview(
    List<SavingsGoalEntry> goals,
    List<SavingsMovementEntry> movements, {
    List<WalletBalance> walletBalances = const <WalletBalance>[],
  }) {
    final movementsByGoal = <int, List<SavingsMovementEntry>>{};
    for (final movement in movements) {
      movementsByGoal
          .putIfAbsent(movement.goalId, () => <SavingsMovementEntry>[])
          .add(movement);
    }

    // Soft-deleted goals are excluded from all active/completed/archived lists
    // and allocated totals while preserving their rows for historical audit.
    final visibleGoals = goals.where((g) => !g.isDeleted);
    final detailsList = visibleGoals
        .map(
          (goal) => buildDetails(
            goal,
            movementsByGoal[goal.id] ?? const <SavingsMovementEntry>[],
          ),
        )
        .toList();

    detailsList.sort((a, b) {
      final groupOrder = _statusSortRank(
        a.status,
      ).compareTo(_statusSortRank(b.status));
      if (groupOrder != 0) return groupOrder;
      return b.goal.createdAt.compareTo(a.goal.createdAt);
    });

    final goalsByWallet = <int, List<SavingsGoalDetails>>{};
    for (final details in detailsList) {
      goalsByWallet
          .putIfAbsent(
            details.goal.fundingWalletId,
            () => <SavingsGoalDetails>[],
          )
          .add(details);
    }

    final savingsWalletSummaries = <SavingsWalletSummary>[];
    var totalSavings = 0;
    var totalAllocated = 0;
    var totalUnallocated = 0;

    for (final wb in walletBalances) {
      if (!wb.wallet.isSavingsWallet) continue;
      final walletGoals =
          goalsByWallet[wb.wallet.id] ?? const <SavingsGoalDetails>[];
      var walletAllocated = 0;
      var activeInWallet = 0;
      var completedInWallet = 0;
      for (final g in walletGoals) {
        walletAllocated += g.currentSaved;
        if (g.isActive) activeInWallet++;
        if (g.isCompleted) completedInWallet++;
      }

      // Enforce reconciliation: Actual Wallet Balance = Allocated + Unallocated.
      // Never sum wallet balances and goal allocations together!
      final unallocated = wb.balance - walletAllocated;
      totalSavings += wb.balance;
      totalAllocated += walletAllocated;
      totalUnallocated += unallocated;

      savingsWalletSummaries.add(
        SavingsWalletSummary(
          walletBalance: wb,
          goals: List<SavingsGoalDetails>.unmodifiable(walletGoals),
          totalAllocated: walletAllocated,
          unallocatedBalance: unallocated,
          activeGoalCount: activeInWallet,
          completedGoalCount: completedInWallet,
        ),
      );
    }

    var totalNonArchivedTarget = 0;
    var totalNonArchivedSaved = 0;
    var activeCount = 0;
    var completedCount = 0;
    var archivedCount = 0;

    for (final item in detailsList) {
      switch (item.status) {
        case SavingsGoalStatus.notStarted:
        case SavingsGoalStatus.inProgress:
          activeCount++;
          totalNonArchivedTarget += item.goal.targetAmount;
          totalNonArchivedSaved += math.min(
            item.currentSaved,
            item.goal.targetAmount,
          );
        case SavingsGoalStatus.completed:
          completedCount++;
          totalNonArchivedTarget += item.goal.targetAmount;
          totalNonArchivedSaved += item.goal.targetAmount;
        case SavingsGoalStatus.archived:
          archivedCount++;
      }
    }

    final overallProgressPercentage = totalNonArchivedTarget > 0
        ? (totalNonArchivedSaved / totalNonArchivedTarget) * 100.0
        : 0.0;

    return SavingsOverviewSummary(
      savingsWallets: List<SavingsWalletSummary>.unmodifiable(
        savingsWalletSummaries,
      ),
      goals: List<SavingsGoalDetails>.unmodifiable(detailsList),
      totalSavings: totalSavings,
      totalAllocated: totalAllocated,
      totalUnallocated: totalUnallocated,
      totalActiveTarget: totalNonArchivedTarget,
      totalActiveSaved: totalNonArchivedSaved,
      overallProgressPercentage: overallProgressPercentage,
      savingsWalletCount: savingsWalletSummaries
          .where((w) => !w.wallet.isArchived)
          .length,
      activeCount: activeCount,
      completedCount: completedCount,
      archivedCount: archivedCount,
    );
  }

  /// Active goals belonging to [savingsWalletId] with income reminders enabled.
  static List<SavingsGoalDetails> eligibleReminderGoalsForSavingsWallet({
    required Iterable<SavingsGoalDetails> goals,
    required int savingsWalletId,
  }) {
    return goals
        .where(
          (details) =>
              !details.goal.isDeleted &&
              details.isActive &&
              details.goal.reminderEnabled &&
              details.goal.contributionPercentage > 0 &&
              details.goal.fundingWalletId == savingsWalletId,
        )
        .toList(growable: false);
  }

  /// All non-deleted, non-archived goals hosted in [savingsWalletId].
  static List<SavingsGoalDetails> activeGoalsForSavingsWallet({
    required Iterable<SavingsGoalDetails> goals,
    required int savingsWalletId,
  }) {
    return goals
        .where(
          (details) =>
              !details.goal.isDeleted &&
              !details.isArchived &&
              details.goal.fundingWalletId == savingsWalletId,
        )
        .toList(growable: false);
  }

  static int _statusSortRank(SavingsGoalStatus status) => switch (status) {
    SavingsGoalStatus.inProgress => 0,
    SavingsGoalStatus.notStarted => 1,
    SavingsGoalStatus.completed => 2,
    SavingsGoalStatus.archived => 3,
  };
}
