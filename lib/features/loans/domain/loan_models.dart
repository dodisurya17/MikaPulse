import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';

enum LoanStatus {
  active('Active'),
  partiallyRepaid('Partially Repaid'),
  overdue('Overdue'),
  settled('Settled');

  const LoanStatus(this.label);

  final String label;
}

enum LoanReminderRecurrence {
  once('once', 'Once'),
  daily('daily', 'Daily'),
  weekly('weekly', 'Weekly'),
  monthly('monthly', 'Monthly');

  const LoanReminderRecurrence(this.storageKey, this.label);

  final String storageKey;
  final String label;

  static LoanReminderRecurrence fromStorageKey(String? raw) {
    if (raw == null || raw.isEmpty) return LoanReminderRecurrence.once;
    for (final value in LoanReminderRecurrence.values) {
      if (value.storageKey == raw.trim().toLowerCase()) return value;
    }
    return LoanReminderRecurrence.once;
  }
}

/// Immutable financial view of a single outgoing personal loan.
@immutable
class LoanDetails {
  const LoanDetails({
    required this.loan,
    required this.repayments,
    required this.allRepayments,
    required this.totalRepaid,
    required this.outstandingAmount,
    required this.status,
    required this.isOverdue,
    required this.isPartiallyRepaid,
  });

  final LoanEntry loan;

  /// Valid (non-voided) repayments ordered newest first.
  final List<LoanRepaymentEntry> repayments;

  /// All repayments (including voided ones) for audit history.
  final List<LoanRepaymentEntry> allRepayments;

  final int totalRepaid;
  final int outstandingAmount;
  final LoanStatus status;
  final bool isOverdue;
  final bool isPartiallyRepaid;

  bool get isSettled => outstandingAmount == 0;
  bool get isActive => !isSettled;
  bool get isVoided => loan.isVoided;

  LoanReminderRecurrence get reminderRecurrence =>
      LoanReminderRecurrence.fromStorageKey(loan.reminderRecurrence);

  double get repaymentProgress {
    if (loan.amount <= 0) return 0.0;
    return (totalRepaid / loan.amount).clamp(0.0, 1.0).toDouble();
  }
}

/// Aggregated summary of all valid (non-voided) outgoing loans.
@immutable
class LoansOverviewSummary {
  const LoansOverviewSummary({
    required this.loans,
    required this.totalOutstanding,
    required this.totalLent,
    required this.totalRepaid,
    required this.activeCount,
    required this.partiallyRepaidCount,
    required this.overdueCount,
    required this.settledCount,
  });

  static const LoansOverviewSummary empty = LoansOverviewSummary(
    loans: <LoanDetails>[],
    totalOutstanding: 0,
    totalLent: 0,
    totalRepaid: 0,
    activeCount: 0,
    partiallyRepaidCount: 0,
    overdueCount: 0,
    settledCount: 0,
  );

  final List<LoanDetails> loans;
  final int totalOutstanding;
  final int totalLent;
  final int totalRepaid;

  /// Number of loans with remaining outstanding balance > 0 (includes Active,
  /// Partially Repaid, and Overdue loans).
  final int activeCount;
  final int partiallyRepaidCount;
  final int overdueCount;
  final int settledCount;
}

/// Pure domain calculator for loan balances, derived statuses, and receivables.
abstract final class LoanCalculator {
  static LoanDetails buildDetails(
    LoanEntry loan,
    List<LoanRepaymentEntry> repaymentsForLoan, {
    DateTime? referenceDate,
  }) {
    final nowDay = PulseFinancialMath.toLocalDay(
      referenceDate ?? DateTime.now(),
    );

    final sortedAll = List<LoanRepaymentEntry>.of(repaymentsForLoan)
      ..sort((a, b) {
        final dateCmp = PulseFinancialMath.toLocalTimestamp(
          b.repaymentDate,
        ).compareTo(PulseFinancialMath.toLocalTimestamp(a.repaymentDate));
        if (dateCmp != 0) return dateCmp;
        return b.id.compareTo(a.id);
      });

    final validRepayments = sortedAll
        .where((item) => !item.isVoided)
        .toList(growable: false);

    final totalRepaid = validRepayments.fold<int>(
      0,
      (sum, item) => sum + item.amount,
    );
    final rawOutstanding = loan.amount - totalRepaid;
    final outstandingAmount = rawOutstanding < 0 ? 0 : rawOutstanding;

    final isSettled = outstandingAmount == 0;
    final isPartiallyRepaid = !isSettled && totalRepaid > 0;

    final dueDate = loan.dueDate;
    final isOverdue =
        !isSettled &&
        dueDate != null &&
        nowDay.isAfter(PulseFinancialMath.toLocalDay(dueDate));

    final LoanStatus status;
    if (isSettled) {
      status = LoanStatus.settled;
    } else if (isOverdue) {
      status = LoanStatus.overdue;
    } else if (isPartiallyRepaid) {
      status = LoanStatus.partiallyRepaid;
    } else {
      status = LoanStatus.active;
    }

    return LoanDetails(
      loan: loan,
      repayments: List.unmodifiable(validRepayments),
      allRepayments: List.unmodifiable(sortedAll),
      totalRepaid: totalRepaid,
      outstandingAmount: outstandingAmount,
      status: status,
      isOverdue: isOverdue,
      isPartiallyRepaid: isPartiallyRepaid,
    );
  }

  static LoansOverviewSummary buildOverview(
    List<LoanEntry> loans,
    List<LoanRepaymentEntry> repayments, {
    DateTime? referenceDate,
  }) {
    final repaymentsByLoan = <int, List<LoanRepaymentEntry>>{};
    for (final repayment in repayments) {
      repaymentsByLoan
          .putIfAbsent(repayment.loanId, () => <LoanRepaymentEntry>[])
          .add(repayment);
    }

    final validLoans = loans.where((loan) => !loan.isVoided).toList();
    final details = validLoans
        .map(
          (loan) => buildDetails(
            loan,
            repaymentsByLoan[loan.id] ?? const <LoanRepaymentEntry>[],
            referenceDate: referenceDate,
          ),
        )
        .toList(growable: false);

    // Order: Overdue first, then Active/Partially Repaid by due date/loan date,
    // then Settled newest first.
    final sorted = List<LoanDetails>.of(details)
      ..sort((a, b) {
        final rankCmp = _statusSortRank(
          a.status,
        ).compareTo(_statusSortRank(b.status));
        if (rankCmp != 0) return rankCmp;
        final dateCmp = PulseFinancialMath.toLocalTimestamp(
          b.loan.loanDate,
        ).compareTo(PulseFinancialMath.toLocalTimestamp(a.loan.loanDate));
        if (dateCmp != 0) return dateCmp;
        return b.loan.id.compareTo(a.loan.id);
      });

    var totalOutstanding = 0;
    var totalLent = 0;
    var totalRepaid = 0;
    var activeCount = 0;
    var partiallyRepaidCount = 0;
    var overdueCount = 0;
    var settledCount = 0;

    for (final item in sorted) {
      totalLent += item.loan.amount;
      totalRepaid += item.totalRepaid;
      totalOutstanding += item.outstandingAmount;

      if (item.isSettled) {
        settledCount++;
      } else {
        activeCount++;
        if (item.isOverdue) overdueCount++;
        if (item.isPartiallyRepaid) partiallyRepaidCount++;
      }
    }

    return LoansOverviewSummary(
      loans: List.unmodifiable(sorted),
      totalOutstanding: totalOutstanding,
      totalLent: totalLent,
      totalRepaid: totalRepaid,
      activeCount: activeCount,
      partiallyRepaidCount: partiallyRepaidCount,
      overdueCount: overdueCount,
      settledCount: settledCount,
    );
  }

  static int _statusSortRank(LoanStatus status) {
    return switch (status) {
      LoanStatus.overdue => 0,
      LoanStatus.partiallyRepaid => 1,
      LoanStatus.active => 2,
      LoanStatus.settled => 3,
    };
  }
}
