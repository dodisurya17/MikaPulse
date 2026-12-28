import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';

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

/// Distinct internal movement types tracked by the Savings subledger.
enum SavingsMovementType {
  contribution('contribution', 'Contribution'),
  withdrawal('withdrawal', 'Withdrawal');

  const SavingsMovementType(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static SavingsMovementType fromStorageKey(String raw) {
    final normalized = raw.trim().toLowerCase();
    return normalized == 'withdrawal'
        ? SavingsMovementType.withdrawal
        : SavingsMovementType.contribution;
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

/// Immutable aggregate view of a single savings goal and its movement history.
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
  });

  final SavingsGoalEntry goal;
  final List<SavingsMovementEntry> movements;
  final int totalContributed;
  final int totalWithdrawn;
  final int currentSaved;
  final int remainingAmount;
  final double progressPercentage;
  final SavingsGoalStatus status;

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

/// Immutable portfolio-level summary across all savings goals.
@immutable
class SavingsOverviewSummary {
  const SavingsOverviewSummary({
    required this.goals,
    required this.totalSavings,
    required this.totalActiveTarget,
    required this.totalActiveSaved,
    required this.overallProgressPercentage,
    required this.activeCount,
    required this.completedCount,
    required this.archivedCount,
  });

  static const empty = SavingsOverviewSummary(
    goals: <SavingsGoalDetails>[],
    totalSavings: 0,
    totalActiveTarget: 0,
    totalActiveSaved: 0,
    overallProgressPercentage: 0,
    activeCount: 0,
    completedCount: 0,
    archivedCount: 0,
  );

  final List<SavingsGoalDetails> goals;

  /// Combined tracked savings allocations across all goals (separate from
  /// available wallet balances — never double-counted).
  final int totalSavings;
  final int totalActiveTarget;
  final int totalActiveSaved;
  final double overallProgressPercentage;
  final int activeCount;
  final int completedCount;
  final int archivedCount;

  double get clampedOverallProgress =>
      (overallProgressPercentage / 100.0).clamp(0.0, 1.0);

  int get nonArchivedCount => activeCount + completedCount;
}

/// Pure, single-source-of-truth domain calculations for Savings Goals.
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
    for (final movement in sorted) {
      if (movement.isVoided) continue;
      if (SavingsMovementType.fromStorageKey(movement.type) ==
          SavingsMovementType.withdrawal) {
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
    );
  }

  static SavingsOverviewSummary buildOverview(
    List<SavingsGoalEntry> goals,
    List<SavingsMovementEntry> movements,
  ) {
    if (goals.isEmpty) return SavingsOverviewSummary.empty;

    final movementsByGoal = <int, List<SavingsMovementEntry>>{};
    for (final movement in movements) {
      movementsByGoal
          .putIfAbsent(movement.goalId, () => <SavingsMovementEntry>[])
          .add(movement);
    }

    final detailsList = goals
        .map(
          (goal) => buildDetails(
            goal,
            movementsByGoal[goal.id] ?? const <SavingsMovementEntry>[],
          ),
        )
        .toList();

    // Sort active goals first, then completed, then archived; newest first inside each group.
    detailsList.sort((a, b) {
      final groupOrder = _statusSortRank(
        a.status,
      ).compareTo(_statusSortRank(b.status));
      if (groupOrder != 0) return groupOrder;
      return b.goal.createdAt.compareTo(a.goal.createdAt);
    });

    var totalSavings = 0;
    var totalNonArchivedTarget = 0;
    var totalNonArchivedSaved = 0;
    var activeCount = 0;
    var completedCount = 0;
    var archivedCount = 0;

    for (final item in detailsList) {
      totalSavings += item.currentSaved;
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
      goals: List<SavingsGoalDetails>.unmodifiable(detailsList),
      totalSavings: totalSavings,
      totalActiveTarget: totalNonArchivedTarget,
      totalActiveSaved: totalNonArchivedSaved,
      overallProgressPercentage: overallProgressPercentage,
      activeCount: activeCount,
      completedCount: completedCount,
      archivedCount: archivedCount,
    );
  }

  /// Returns active (non-archived, non-completed) goals whose funding wallet
  /// matches [walletId] and that have income-based reminders enabled.
  static List<SavingsGoalDetails> eligibleGoalsForIncome({
    required Iterable<SavingsGoalDetails> goals,
    required int walletId,
  }) {
    return goals
        .where(
          (details) =>
              details.isActive &&
              details.goal.reminderEnabled &&
              details.goal.contributionPercentage > 0 &&
              details.goal.fundingWalletId == walletId,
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
