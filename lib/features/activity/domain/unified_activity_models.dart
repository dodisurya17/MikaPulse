import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/finance/pulse_financial_math.dart';
import '../../../core/utils/currency_formatter.dart';

/// Canonical activity item classification for the unified Activity timeline.
///
/// Deliberately excludes internal wallet-to-wallet transfers and wallet
/// configuration edits so Activity represents only real financial events.
enum UnifiedActivityType {
  income('Income', 'Income'),
  expense('Expense', 'Expense'),
  loanDisbursement('Loan Disbursement', 'Loan'),
  loanRepayment('Loan Repayment', 'Repayment'),
  savingsLegacy('Savings', 'Savings');

  const UnifiedActivityType(this.label, this.shortLabel);

  final String label;
  final String shortLabel;

  bool get isOrdinaryTransaction =>
      this == UnifiedActivityType.income || this == UnifiedActivityType.expense;

  bool get isLoanRelated =>
      this == UnifiedActivityType.loanDisbursement ||
      this == UnifiedActivityType.loanRepayment;
}

/// Filter chips available on the Activity screen.
enum UnifiedActivityFilter {
  all('All'),
  income('Income'),
  expense('Expense'),
  loans('Loans'),
  repayments('Repayments'),
  savings('Savings');

  const UnifiedActivityFilter(this.label);

  final String label;

  bool matches(UnifiedActivityType type) {
    return switch (this) {
      UnifiedActivityFilter.all => true,
      UnifiedActivityFilter.income => type == UnifiedActivityType.income,
      UnifiedActivityFilter.expense => type == UnifiedActivityType.expense,
      UnifiedActivityFilter.loans =>
        type == UnifiedActivityType.loanDisbursement,
      UnifiedActivityFilter.repayments =>
        type == UnifiedActivityType.loanRepayment,
      UnifiedActivityFilter.savings =>
        type == UnifiedActivityType.savingsLegacy,
    };
  }
}

/// Time-range selector for the Activity timeline.
enum UnifiedActivityHistoryMode { recent, all, date }

/// Immutable projected Activity record derived from an authoritative database
/// table without duplicating underlying financial storage.
@immutable
class UnifiedActivityItem {
  const UnifiedActivityItem({
    required this.id,
    required this.type,
    required this.title,
    required this.amount,
    required this.timestamp,
    required this.sourceId,
    required this.walletName,
    this.subtitle,
    this.walletId,
    this.category,
    this.borrowerName,
    this.loanId,
    this.isSettledRepayment = false,
    this.isSavingsWithdrawal = false,
    this.note,
    this.originalTitle,
    this.sourceTransaction,
    this.sourceLoan,
    this.sourceRepayment,
    this.sourceSavingsMovement,
  });

  /// Globally unique deterministic identifier across all source tables.
  final String id;
  final UnifiedActivityType type;
  final String title;
  final String? subtitle;
  final int amount;

  /// Normalized local timestamp used for sorting and calendar day grouping.
  final DateTime timestamp;

  /// Original row primary key from the authoritative source table.
  final int sourceId;

  final int? walletId;
  final String walletName;
  final String? category;
  final String? borrowerName;
  final int? loanId;
  final bool isSettledRepayment;
  final bool isSavingsWithdrawal;
  final String? note;
  final String? originalTitle;

  final TransactionEntry? sourceTransaction;
  final LoanEntry? sourceLoan;
  final LoanRepaymentEntry? sourceRepayment;
  final SavingsMovementEntry? sourceSavingsMovement;

  bool get isIncome => type == UnifiedActivityType.income;
  bool get isExpense => type == UnifiedActivityType.expense;
  bool get isLoanDisbursement => type == UnifiedActivityType.loanDisbursement;
  bool get isLoanRepayment => type == UnifiedActivityType.loanRepayment;
  bool get isSavingsLegacy => type == UnifiedActivityType.savingsLegacy;
}

/// Query parameters for filtering, searching, and paginating Activity items.
@immutable
class UnifiedActivityQuery {
  const UnifiedActivityQuery({
    this.filter = UnifiedActivityFilter.all,
    this.historyMode = UnifiedActivityHistoryMode.recent,
    this.selectedDate,
    this.selectedCategory,
    this.selectedWalletId = -1,
    this.searchQuery = '',
    this.limit = 40,
    this.now,
  });

  final UnifiedActivityFilter filter;
  final UnifiedActivityHistoryMode historyMode;
  final DateTime? selectedDate;
  final String? selectedCategory;
  final int selectedWalletId;
  final String searchQuery;
  final int limit;
  final DateTime? now;
}

/// Output of filtering, summarizing, paginating, and grouping Activity items.
@immutable
class UnifiedActivityPageResult {
  const UnifiedActivityPageResult({
    required this.groups,
    required this.visibleItems,
    required this.totalMatchingCount,
    required this.totalIncome,
    required this.totalExpense,
    required this.hasMore,
  });

  static const UnifiedActivityPageResult empty = UnifiedActivityPageResult(
    groups: <DateTime, List<UnifiedActivityItem>>{},
    visibleItems: <UnifiedActivityItem>[],
    totalMatchingCount: 0,
    totalIncome: 0,
    totalExpense: 0,
    hasMore: false,
  );

  final Map<DateTime, List<UnifiedActivityItem>> groups;
  final List<UnifiedActivityItem> visibleItems;
  final int totalMatchingCount;

  /// Sum of ordinary Income transactions matching the query.
  /// Never inflated by loan repayments or savings movements.
  final int totalIncome;

  /// Sum of ordinary Expense transactions matching the query.
  /// Never inflated by loan disbursements or savings movements.
  final int totalExpense;

  final bool hasMore;

  int get visibleCount => visibleItems.length;
  int get remainingCount =>
      (totalMatchingCount - visibleItems.length).clamp(0, totalMatchingCount);
}

/// Pure, deterministic projection and query engine for the Unified Activity
/// timeline.
///
/// Architectural guarantees:
/// 1. Single read-only projection over existing Drift tables (`transactions`,
///    `loans`, `loan_repayments`, and non-transfer legacy `savings_movements`)
///    with zero duplicate financial storage.
/// 2. Structurally excludes ALL internal wallet-to-wallet transfers (standard,
///    Main -> Savings, Savings -> Main, Savings -> Savings) and wallet
///    configuration edits.
/// 3. Strictly preserves financial accounting: only ordinary Income and Expense
///    contribute to `totalIncome` and `totalExpense`.
abstract final class UnifiedActivityProjector {
  /// Builds a deduplicated, deterministically sorted unified Activity list
  /// from authoritative source records.
  static List<UnifiedActivityItem> project({
    required List<TransactionEntry> transactions,
    required List<LoanEntry> loans,
    required List<LoanRepaymentEntry> loanRepayments,
    required List<SavingsMovementEntry> savingsMovements,
    required Map<int, String> walletNames,
    required Map<int, String> goalNames,
  }) {
    final items = <UnifiedActivityItem>[];
    final seenIds = <String>{};

    void addUnique(UnifiedActivityItem item) {
      if (seenIds.add(item.id)) {
        items.add(item);
      }
    }

    // 1. Ordinary Income & Expense transactions.
    for (final tx in transactions) {
      final isIncome = PulseFinancialMath.isIncomeType(tx.type);
      final isExpense = PulseFinancialMath.isExpenseType(tx.type);
      if (!isIncome && !isExpense) continue;

      final localDate = PulseFinancialMath.toLocalTimestamp(tx.transactionDate);
      final trimmedNote = tx.note?.trim();
      final displayTitle = (trimmedNote != null && trimmedNote.isNotEmpty)
          ? trimmedNote
          : tx.title;
      final walletName = tx.walletId == null
          ? 'Unassigned'
          : walletNames[tx.walletId] ?? 'Unknown wallet';

      addUnique(
        UnifiedActivityItem(
          id: 'tx:${tx.id}',
          type: isIncome
              ? UnifiedActivityType.income
              : UnifiedActivityType.expense,
          title: displayTitle,
          amount: tx.amount,
          timestamp: localDate,
          sourceId: tx.id,
          walletId: tx.walletId,
          walletName: walletName,
          category: tx.category,
          note: trimmedNote,
          originalTitle: tx.title,
          sourceTransaction: tx,
        ),
      );
    }

    // 2. Non-voided Loan disbursements.
    final activeLoansById = <int, LoanEntry>{};
    for (final loan in loans) {
      if (loan.isVoided) continue;
      activeLoansById[loan.id] = loan;

      final localDate = PulseFinancialMath.toLocalTimestamp(loan.loanDate);
      final borrower = loan.borrowerName.trim();
      final walletName = walletNames[loan.sourceWalletId] ?? 'Unknown wallet';
      final trimmedNote = loan.note?.trim();

      addUnique(
        UnifiedActivityItem(
          id: 'loan:${loan.id}',
          type: UnifiedActivityType.loanDisbursement,
          title: 'Loan Disbursement',
          subtitle: 'Lent to $borrower',
          amount: loan.amount,
          timestamp: localDate,
          sourceId: loan.id,
          walletId: loan.sourceWalletId,
          walletName: walletName,
          borrowerName: borrower,
          loanId: loan.id,
          note: trimmedNote,
          sourceLoan: loan,
        ),
      );
    }

    // 3. Non-voided Loan repayments (partial and full/settling), linked to
    // their active loan so borrower name and settlement status are accurate.
    final repaymentsByLoanId = <int, List<LoanRepaymentEntry>>{};
    for (final repayment in loanRepayments) {
      if (repayment.isVoided) continue;
      if (!activeLoansById.containsKey(repayment.loanId)) continue;
      repaymentsByLoanId
          .putIfAbsent(repayment.loanId, () => <LoanRepaymentEntry>[])
          .add(repayment);
    }

    for (final entry in repaymentsByLoanId.entries) {
      final loan = activeLoansById[entry.key]!;
      final borrower = loan.borrowerName.trim();
      final chronological = List<LoanRepaymentEntry>.of(entry.value)
        ..sort((a, b) {
          final byDate = PulseFinancialMath.toLocalTimestamp(
            a.repaymentDate,
          ).compareTo(PulseFinancialMath.toLocalTimestamp(b.repaymentDate));
          if (byDate != 0) return byDate;
          return a.id.compareTo(b.id);
        });

      var runningRepaid = 0;
      for (final repayment in chronological) {
        final wasUnsettled = runningRepaid < loan.amount;
        runningRepaid += repayment.amount;
        final settledByThisRepayment =
            wasUnsettled && runningRepaid >= loan.amount;

        final localDate = PulseFinancialMath.toLocalTimestamp(
          repayment.repaymentDate,
        );
        final walletName =
            walletNames[repayment.destinationWalletId] ?? 'Unknown wallet';
        final trimmedNote = repayment.note?.trim();

        addUnique(
          UnifiedActivityItem(
            id: 'repayment:${repayment.id}',
            type: UnifiedActivityType.loanRepayment,
            title: 'Loan Repayment',
            subtitle:
                '$borrower repaid ${PulseFormatter.rupiah(repayment.amount)}',
            amount: repayment.amount,
            timestamp: localDate,
            sourceId: repayment.id,
            walletId: repayment.destinationWalletId,
            walletName: walletName,
            borrowerName: borrower,
            loanId: loan.id,
            isSettledRepayment: settledByThisRepayment,
            note: trimmedNote,
            sourceLoan: loan,
            sourceRepayment: repayment,
          ),
        );
      }
    }

    // 4. Non-transfer legacy virtual savings movements (pre-v11 records with
    // transferId == null). All internal wallet transfers (transferId != null)
    // and bookkeeping goal allocations ('allocation', 'allocation_release')
    // are strictly excluded.
    for (final movement in savingsMovements) {
      if (movement.isVoided) continue;
      if (!movement.isLegacyVirtual) continue;
      if (movement.transferId != null) continue;

      final normalizedType = movement.type.trim().toLowerCase();
      if (normalizedType != 'contribution' && normalizedType != 'withdrawal') {
        continue;
      }

      final isWithdrawal = normalizedType == 'withdrawal';
      final localDate = PulseFinancialMath.toLocalTimestamp(
        movement.movementDate,
      );
      final walletName = walletNames[movement.walletId] ?? 'Unknown wallet';
      final goalName = goalNames[movement.goalId] ?? 'Savings Goal';
      final trimmedNote = movement.note?.trim();

      addUnique(
        UnifiedActivityItem(
          id: 'savings_legacy:${movement.id}',
          type: UnifiedActivityType.savingsLegacy,
          title: isWithdrawal ? 'Savings Withdrawal' : 'Savings Contribution',
          subtitle: goalName,
          amount: movement.amount,
          timestamp: localDate,
          sourceId: movement.id,
          walletId: movement.walletId,
          walletName: walletName,
          isSavingsWithdrawal: isWithdrawal,
          note: trimmedNote,
          sourceSavingsMovement: movement,
        ),
      );
    }

    items.sort(compareItemsDesc);
    return List<UnifiedActivityItem>.unmodifiable(items);
  }

  /// Deterministic descending comparator: newest timestamp first, then stable
  /// type order, then highest source primary key.
  static int compareItemsDesc(UnifiedActivityItem a, UnifiedActivityItem b) {
    final byTime = b.timestamp.compareTo(a.timestamp);
    if (byTime != 0) return byTime;
    final byType = a.type.index.compareTo(b.type.index);
    if (byType != 0) return byType;
    return b.sourceId.compareTo(a.sourceId);
  }

  /// Filters, summarizes, paginates, and date-groups projected Activity items
  /// in a single deterministic pass without mutating the source list.
  static UnifiedActivityPageResult queryAndPaginate(
    List<UnifiedActivityItem> items,
    UnifiedActivityQuery query,
  ) {
    final normalizedSearch = query.searchQuery.trim().toLowerCase();
    final normalizedCategory = query.selectedCategory == null
        ? null
        : PulseFinancialMath.normalizeCategory(query.selectedCategory!);

    final referenceNow = query.now ?? DateTime.now();
    final today = DateTime(
      referenceNow.year,
      referenceNow.month,
      referenceNow.day,
    );
    final recentStart = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    final effectiveLimit = query.limit <= 0 ? 40 : query.limit;
    final visibleItems = <UnifiedActivityItem>[];
    final groups = <DateTime, List<UnifiedActivityItem>>{};
    var totalIncome = 0;
    var totalExpense = 0;
    var totalMatchingCount = 0;

    for (final item in items) {
      if (!query.filter.matches(item.type)) continue;

      if (normalizedCategory != null) {
        if (item.category == null ||
            PulseFinancialMath.normalizeCategory(item.category!) !=
                normalizedCategory) {
          continue;
        }
      }

      if (query.selectedWalletId != -1 &&
          item.walletId != query.selectedWalletId) {
        continue;
      }

      final matchesPeriod = switch (query.historyMode) {
        UnifiedActivityHistoryMode.all => true,
        UnifiedActivityHistoryMode.date =>
          query.selectedDate != null &&
              item.timestamp.year == query.selectedDate!.year &&
              item.timestamp.month == query.selectedDate!.month &&
              item.timestamp.day == query.selectedDate!.day,
        UnifiedActivityHistoryMode.recent =>
          !item.timestamp.isBefore(recentStart) &&
              item.timestamp.isBefore(tomorrow),
      };
      if (!matchesPeriod) continue;

      if (normalizedSearch.isNotEmpty &&
          !_matchesSearch(item, normalizedSearch)) {
        continue;
      }

      totalMatchingCount++;
      if (item.isIncome) {
        totalIncome += item.amount;
      } else if (item.isExpense) {
        totalExpense += item.amount;
      }

      if (visibleItems.length < effectiveLimit) {
        visibleItems.add(item);
        final dateKey = DateTime(
          item.timestamp.year,
          item.timestamp.month,
          item.timestamp.day,
        );
        groups.putIfAbsent(dateKey, () => <UnifiedActivityItem>[]).add(item);
      }
    }

    return UnifiedActivityPageResult(
      groups: groups,
      visibleItems: List<UnifiedActivityItem>.unmodifiable(visibleItems),
      totalMatchingCount: totalMatchingCount,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      hasMore: totalMatchingCount > visibleItems.length,
    );
  }

  static bool _matchesSearch(UnifiedActivityItem item, String query) {
    if (item.title.toLowerCase().contains(query)) return true;
    if (item.originalTitle != null &&
        item.originalTitle!.toLowerCase().contains(query)) {
      return true;
    }
    if (item.subtitle != null && item.subtitle!.toLowerCase().contains(query)) {
      return true;
    }
    if (item.note != null && item.note!.toLowerCase().contains(query)) {
      return true;
    }
    if (item.borrowerName != null &&
        item.borrowerName!.toLowerCase().contains(query)) {
      return true;
    }
    if (item.category != null && item.category!.toLowerCase().contains(query)) {
      return true;
    }
    if (item.walletName.toLowerCase().contains(query)) return true;
    if (item.type.label.toLowerCase().contains(query)) return true;
    return false;
  }
}
