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

enum LoanFilter {
  active('Active'),
  overdue('Overdue'),
  settled('Settled'),
  all('All');

  const LoanFilter(this.label);

  final String label;

  bool matches(LoanDetails details) {
    return switch (this) {
      LoanFilter.active => !details.isSettled,
      LoanFilter.overdue => details.isOverdue,
      LoanFilter.settled => details.isSettled,
      LoanFilter.all => true,
    };
  }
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

/// Aggregated financial summary for a single distinct borrower across ALL of
/// their valid (non-voided) loans, paired with the status-filtered subset for
/// list display.
@immutable
class BorrowerLoanAggregate {
  const BorrowerLoanAggregate({
    required this.identityKey,
    required this.displayName,
    required this.allLoans,
    required this.filteredLoans,
    required this.totalOriginal,
    required this.totalRepaid,
    required this.totalOutstanding,
    required this.activeCount,
    required this.partiallyRepaidCount,
    required this.overdueCount,
    required this.settledCount,
    required this.isExactMatch,
  });

  final String identityKey;
  final String displayName;

  /// All valid (non-voided) loans for this borrower, regardless of active UI
  /// status filter. Totals above are ALWAYS computed from [allLoans].
  final List<LoanDetails> allLoans;

  /// Subset of [allLoans] matching the currently selected [LoanFilter].
  final List<LoanDetails> filteredLoans;

  final int totalOriginal;
  final int totalRepaid;
  final int totalOutstanding;

  /// Unsettled loans count (Active + Partially Repaid + Overdue).
  final int activeCount;
  final int partiallyRepaidCount;
  final int overdueCount;
  final int settledCount;
  final bool isExactMatch;

  int get totalLoanCount => allLoans.length;
  bool get isFullySettled => totalOutstanding == 0 && allLoans.isNotEmpty;

  double get repaymentProgress {
    if (totalOriginal <= 0) return 0.0;
    return (totalRepaid / totalOriginal).clamp(0.0, 1.0).toDouble();
  }
}

/// Result of searching loans by borrower name with per-borrower aggregation.
@immutable
class LoanSearchResult {
  const LoanSearchResult({
    required this.rawQuery,
    required this.normalizedQuery,
    required this.filter,
    required this.borrowerGroups,
    required this.matchingTotalOriginal,
    required this.matchingTotalRepaid,
    required this.matchingTotalOutstanding,
    required this.matchingLoanCount,
  });

  final String rawQuery;
  final String normalizedQuery;
  final LoanFilter filter;
  final List<BorrowerLoanAggregate> borrowerGroups;
  final int matchingTotalOriginal;
  final int matchingTotalRepaid;
  final int matchingTotalOutstanding;
  final int matchingLoanCount;

  bool get isSearching => normalizedQuery.isNotEmpty;
  bool get hasMatches => borrowerGroups.isNotEmpty;
  bool get isSingleBorrowerMatch => borrowerGroups.length == 1;
  int get matchingBorrowerCount => borrowerGroups.length;
}

/// Optional resolver to extract a primary borrower identity key (e.g. a future
/// stable borrower ID) before falling back to exact normalized borrower name.
typedef BorrowerIdentityResolver = String Function(LoanDetails details);

/// Pure domain calculator for loan balances, derived statuses, and receivables.
abstract final class LoanCalculator {
  static final RegExp _multiWhitespace = RegExp(r'\s+');

  /// Normalizes a borrower name by trimming leading/trailing whitespace,
  /// collapsing internal runs of whitespace, and lowercasing.
  ///
  /// Deliberately performs exact normalization only (never fuzzy matching) so
  /// similar names such as "Faisal" and "Faisal R" are never merged.
  static String normalizeBorrowerName(String raw) {
    return raw.trim().replaceAll(_multiWhitespace, ' ').toLowerCase();
  }

  /// Searches valid (non-voided) loans by partial case-insensitive borrower
  /// name match and aggregates totals per distinct borrower.
  ///
  /// Borrower financial totals ([BorrowerLoanAggregate.totalOriginal],
  /// [BorrowerLoanAggregate.totalRepaid],
  /// [BorrowerLoanAggregate.totalOutstanding], and status counts) are ALWAYS
  /// computed across ALL valid loans belonging to that borrower, while
  /// [BorrowerLoanAggregate.filteredLoans] applies [filter] for list display.
  static LoanSearchResult searchAndAggregate(
    List<LoanDetails> loans, {
    required String query,
    LoanFilter filter = LoanFilter.all,
    BorrowerIdentityResolver? identityResolver,
  }) {
    final normalizedQuery = normalizeBorrowerName(query);
    final resolveIdentity =
        identityResolver ??
        (LoanDetails item) => normalizeBorrowerName(item.loan.borrowerName);

    final validLoans = loans.where((item) => !item.isVoided);

    // Group ALL valid loans by distinct borrower identity first so per-borrower
    // financial totals are never truncated by the active status filter.
    final grouped = <String, List<LoanDetails>>{};
    for (final item in validLoans) {
      final key = resolveIdentity(item);
      grouped.putIfAbsent(key, () => <LoanDetails>[]).add(item);
    }

    final matchingGroups = <BorrowerLoanAggregate>[];
    var matchingTotalOriginal = 0;
    var matchingTotalRepaid = 0;
    var matchingTotalOutstanding = 0;
    var matchingLoanCount = 0;

    for (final entry in grouped.entries) {
      final groupLoans = entry.value;
      final displayName = _selectDisplayName(groupLoans);
      final normalizedDisplay = normalizeBorrowerName(displayName);

      if (normalizedQuery.isNotEmpty &&
          !normalizedDisplay.contains(normalizedQuery)) {
        continue;
      }

      final sortedAll = List<LoanDetails>.of(groupLoans)
        ..sort(_compareLoanDetails);
      final filtered = sortedAll.where(filter.matches).toList(growable: false);

      var totalOriginal = 0;
      var totalRepaid = 0;
      var totalOutstanding = 0;
      var activeCount = 0;
      var partiallyRepaidCount = 0;
      var overdueCount = 0;
      var settledCount = 0;

      for (final item in sortedAll) {
        totalOriginal += item.loan.amount;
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

      matchingTotalOriginal += totalOriginal;
      matchingTotalRepaid += totalRepaid;
      matchingTotalOutstanding += totalOutstanding;
      matchingLoanCount += sortedAll.length;

      matchingGroups.add(
        BorrowerLoanAggregate(
          identityKey: entry.key,
          displayName: displayName,
          allLoans: List.unmodifiable(sortedAll),
          filteredLoans: List.unmodifiable(filtered),
          totalOriginal: totalOriginal,
          totalRepaid: totalRepaid,
          totalOutstanding: totalOutstanding,
          activeCount: activeCount,
          partiallyRepaidCount: partiallyRepaidCount,
          overdueCount: overdueCount,
          settledCount: settledCount,
          isExactMatch:
              normalizedQuery.isNotEmpty &&
              normalizedDisplay == normalizedQuery,
        ),
      );
    }

    matchingGroups.sort((a, b) {
      if (a.isExactMatch != b.isExactMatch) {
        return a.isExactMatch ? -1 : 1;
      }
      final outstandingCmp = b.totalOutstanding.compareTo(a.totalOutstanding);
      if (outstandingCmp != 0) return outstandingCmp;
      final nameCmp = normalizeBorrowerName(
        a.displayName,
      ).compareTo(normalizeBorrowerName(b.displayName));
      if (nameCmp != 0) return nameCmp;
      return a.identityKey.compareTo(b.identityKey);
    });

    return LoanSearchResult(
      rawQuery: query,
      normalizedQuery: normalizedQuery,
      filter: filter,
      borrowerGroups: List.unmodifiable(matchingGroups),
      matchingTotalOriginal: matchingTotalOriginal,
      matchingTotalRepaid: matchingTotalRepaid,
      matchingTotalOutstanding: matchingTotalOutstanding,
      matchingLoanCount: matchingLoanCount,
    );
  }

  static String _selectDisplayName(List<LoanDetails> loans) {
    // Prefer the most recently updated/created loan's trimmed borrower name.
    LoanDetails latest = loans.first;
    for (final item in loans.skip(1)) {
      final dateCmp = PulseFinancialMath.toLocalTimestamp(
        item.loan.updatedAt,
      ).compareTo(PulseFinancialMath.toLocalTimestamp(latest.loan.updatedAt));
      if (dateCmp > 0 || (dateCmp == 0 && item.loan.id > latest.loan.id)) {
        latest = item;
      }
    }
    return latest.loan.borrowerName.trim().replaceAll(_multiWhitespace, ' ');
  }

  static int _compareLoanDetails(LoanDetails a, LoanDetails b) {
    final rankCmp = _statusSortRank(
      a.status,
    ).compareTo(_statusSortRank(b.status));
    if (rankCmp != 0) return rankCmp;
    final dateCmp = PulseFinancialMath.toLocalTimestamp(
      b.loan.loanDate,
    ).compareTo(PulseFinancialMath.toLocalTimestamp(a.loan.loanDate));
    if (dateCmp != 0) return dateCmp;
    return b.loan.id.compareTo(a.loan.id);
  }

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
    final sorted = List<LoanDetails>.of(details)..sort(_compareLoanDetails);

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
