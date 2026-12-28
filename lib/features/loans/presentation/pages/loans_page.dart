import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/refresh/pulse_refresh_coordinator.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_refresh_indicator.dart';
import '../../../../shared/widgets/pulse_segmented_control.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/loan_provider.dart';
import '../../domain/loan_models.dart';
import '../widgets/loan_form_sheet.dart';
import 'loan_detail_page.dart';

/// Dedicated Loans management screen opened from Activity or Home Dashboard.
class LoansPage extends ConsumerStatefulWidget {
  const LoansPage({super.key});

  @override
  ConsumerState<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends ConsumerState<LoansPage> {
  final TextEditingController _searchController = TextEditingController();
  LoanFilter _filter = LoanFilter.active;
  String _searchQuery = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchChanged(String value) {
    if (value == _searchQuery) return;
    setState(() => _searchQuery = value);
  }

  void _clearSearch() {
    _searchController.clear();
    if (_searchQuery.isEmpty) return;
    setState(() => _searchQuery = '');
  }

  Future<void> _openCreateLoan() async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const LoanFormSheet(),
    );
    if (!mounted || created != true) return;
    PulseToast.show(
      context,
      'Loan recorded and wallet balance updated.',
      title: 'Loan created',
    );
  }

  void _openLoanDetail(int loanId) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => LoanDetailPage(loanId: loanId)));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final overviewAsync = ref.watch(loansOverviewProvider);

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.styleId == PulseInterfaceStyleId.glassmorphism
            ? Colors.transparent
            : tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Loans',
          style: TextStyle(
            fontSize: 20,
            fontWeight: tokens.style.titleFontWeight,
            color: tokens.ink,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('loans-add-fab'),
        onPressed: _openCreateLoan,
        backgroundColor: tokens.primary,
        foregroundColor: tokens.onPrimary,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Loan'),
      ),
      body: PulseStyleBackdrop(
        child: SafeArea(
          top: false,
          child: overviewAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Text(
                'Unable to load loans.',
                style: TextStyle(color: tokens.muted),
              ),
            ),
            data: (overview) {
              final searchResult = LoanCalculator.searchAndAggregate(
                overview.loans,
                query: _searchQuery,
                filter: _filter,
              );
              final normalFiltered = searchResult.isSearching
                  ? const <LoanDetails>[]
                  : overview.loans
                        .where(_filter.matches)
                        .toList(growable: false);

              return PulseRefreshIndicator(
                onRefresh: () => ref
                    .read(pulseRefreshCoordinatorProvider)
                    .refresh(PulseRefreshScope.loans),
                child: ListView(
                  key: const PageStorageKey<String>('loans-list'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  children: [
                    _LoansSummaryCard(overview: overview),
                    const SizedBox(height: 14),
                    _LoansSearchField(
                      controller: _searchController,
                      onChanged: _handleSearchChanged,
                      onClear: _clearSearch,
                    ),
                    const SizedBox(height: 12),
                    PulseSegmentedControl<LoanFilter>(
                      height: 36,
                      value: _filter,
                      options: const [
                        PulseSegmentOption(
                          value: LoanFilter.active,
                          label: 'Active',
                        ),
                        PulseSegmentOption(
                          value: LoanFilter.overdue,
                          label: 'Overdue',
                        ),
                        PulseSegmentOption(
                          value: LoanFilter.settled,
                          label: 'Settled',
                        ),
                        PulseSegmentOption(value: LoanFilter.all, label: 'All'),
                      ],
                      onChanged: (next) => setState(() => _filter = next),
                    ),
                    const SizedBox(height: 16),
                    if (searchResult.isSearching) ...[
                      if (!searchResult.hasMatches)
                        _LoanSearchEmptyState(
                          query: _searchQuery.trim(),
                          onClear: _clearSearch,
                        )
                      else ...[
                        if (!searchResult.isSingleBorrowerMatch) ...[
                          _MatchingBorrowersOverviewStrip(result: searchResult),
                          const SizedBox(height: 14),
                        ],
                        ...searchResult.borrowerGroups.map(
                          (group) => Padding(
                            padding: const EdgeInsets.only(bottom: 18),
                            child: _BorrowerAggregateSection(
                              aggregate: group,
                              activeFilter: _filter,
                              onSelectLoan: _openLoanDetail,
                              onShowAll: () =>
                                  setState(() => _filter = LoanFilter.all),
                            ),
                          ),
                        ),
                      ],
                    ] else if (normalFiltered.isEmpty)
                      _LoansEmptyState(filter: _filter)
                    else
                      ...normalFiltered.map(
                        (item) => Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: _LoanListItem(
                            details: item,
                            onTap: () => _openLoanDetail(item.loan.id),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LoansSearchField extends StatelessWidget {
  const _LoansSearchField({
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        return TextField(
          key: const ValueKey('loans-search-field'),
          controller: controller,
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          style: TextStyle(fontSize: 13.5, color: tokens.ink),
          decoration: InputDecoration(
            hintText: 'Search borrower name',
            hintStyle: TextStyle(color: tokens.muted, fontSize: 13),
            prefixIcon: Icon(Icons.search_rounded, color: tokens.muted),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    key: const ValueKey('loans-search-clear-btn'),
                    tooltip: 'Clear search',
                    onPressed: onClear,
                    icon: Icon(Icons.close_rounded, color: tokens.muted),
                  ),
            filled: true,
            fillColor: tokens.surfaceInset,
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
              borderSide: BorderSide(color: tokens.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
              borderSide: BorderSide(color: tokens.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
              borderSide: BorderSide(color: tokens.primary, width: 1.4),
            ),
          ),
        );
      },
    );
  }
}

class _MatchingBorrowersOverviewStrip extends StatelessWidget {
  const _MatchingBorrowersOverviewStrip({required this.result});

  final LoanSearchResult result;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return Container(
      key: const ValueKey('loans-multi-borrower-summary'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusControl,
        color: tokens.surfaceInset,
      ),
      child: Row(
        children: [
          Icon(Icons.groups_outlined, size: 18, color: tokens.primaryText),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '${result.matchingBorrowerCount} borrowers · ${result.matchingLoanCount} loans',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: tokens.ink,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            PulseFormatter.rupiah(result.matchingTotalOutstanding),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: tokens.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _BorrowerAggregateSection extends StatelessWidget {
  const _BorrowerAggregateSection({
    required this.aggregate,
    required this.activeFilter,
    required this.onSelectLoan,
    required this.onShowAll,
  });

  final BorrowerLoanAggregate aggregate;
  final LoanFilter activeFilter;
  final ValueChanged<int> onSelectLoan;
  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final hasOverdue = aggregate.overdueCount > 0;
    final accentColor = aggregate.isFullySettled
        ? tokens.income
        : hasOverdue
        ? tokens.expense
        : tokens.primary;
    final accentSurface = aggregate.isFullySettled
        ? tokens.incomeSurface
        : hasOverdue
        ? tokens.expenseSurface
        : tokens.primarySurface;
    final initial = aggregate.displayName.isEmpty
        ? '?'
        : aggregate.displayName.substring(0, 1).toUpperCase();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          key: ValueKey('borrower-summary-${aggregate.identityKey}'),
          padding: const EdgeInsets.all(16),
          decoration: tokens.raisedDecoration(
            radius: AppTheme.radiusCard,
            emphasize: true,
            accentEdgeColor: tokens.styleId == PulseInterfaceStyleId.flatDesign
                ? accentColor
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    alignment: Alignment.center,
                    decoration: tokens.iconWellDecoration(
                      fill: accentSurface,
                      accentColor: accentColor,
                      radius: 11,
                    ),
                    child: Text(
                      initial,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: tokens.iconWellForeground(accentColor),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          aggregate.displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.ink,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          activeFilter == LoanFilter.all
                              ? '${aggregate.totalLoanCount} ${aggregate.totalLoanCount == 1 ? 'loan' : 'loans'}'
                              : 'All ${aggregate.totalLoanCount} ${aggregate.totalLoanCount == 1 ? 'loan' : 'loans'} · showing ${activeFilter.label.toLowerCase()}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 11, color: tokens.muted),
                        ),
                      ],
                    ),
                  ),
                  if (hasOverdue)
                    _CompactStatusPill(
                      label: '${aggregate.overdueCount} overdue',
                      color: tokens.expense,
                      surface: tokens.expenseSurface,
                    )
                  else if (aggregate.isFullySettled)
                    _CompactStatusPill(
                      label: 'Settled',
                      color: tokens.income,
                      surface: tokens.incomeSurface,
                    ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                'Total Outstanding',
                style: TextStyle(fontSize: 11, color: tokens.muted),
              ),
              const SizedBox(height: 2),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  PulseFormatter.rupiah(aggregate.totalOutstanding),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: tokens.ink,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: aggregate.repaymentProgress,
                  minHeight: 5,
                  backgroundColor: tokens.primarySurface,
                  valueColor: AlwaysStoppedAnimation(accentColor),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _BorrowerMetricItem(
                      label: 'Total Original',
                      value: PulseFormatter.rupiah(aggregate.totalOriginal),
                    ),
                  ),
                  Expanded(
                    child: _BorrowerMetricItem(
                      label: 'Total Repaid',
                      value: PulseFormatter.rupiah(aggregate.totalRepaid),
                      valueColor: tokens.income,
                    ),
                  ),
                  Expanded(
                    child: _BorrowerMetricItem(
                      label: 'Loans',
                      value: '${aggregate.totalLoanCount}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  _CompactStatusPill(
                    label: '${aggregate.activeCount} Active',
                    color: tokens.info,
                    surface: tokens.infoSurface,
                  ),
                  if (aggregate.overdueCount > 0)
                    _CompactStatusPill(
                      label: '${aggregate.overdueCount} Overdue',
                      color: tokens.expense,
                      surface: tokens.expenseSurface,
                    ),
                  _CompactStatusPill(
                    label: '${aggregate.settledCount} Settled',
                    color: tokens.income,
                    surface: tokens.incomeSurface,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        if (aggregate.filteredLoans.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'No ${activeFilter.label.toLowerCase()} loans for ${aggregate.displayName}.',
                    style: TextStyle(fontSize: 12, color: tokens.muted),
                  ),
                ),
                TextButton(onPressed: onShowAll, child: const Text('Show all')),
              ],
            ),
          )
        else
          ...aggregate.filteredLoans.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _LoanListItem(
                details: item,
                onTap: () => onSelectLoan(item.loan.id),
              ),
            ),
          ),
      ],
    );
  }
}

class _BorrowerMetricItem extends StatelessWidget {
  const _BorrowerMetricItem({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10.5, color: tokens.muted)),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ?? tokens.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _CompactStatusPill extends StatelessWidget {
  const _CompactStatusPill({
    required this.label,
    required this.color,
    required this.surface,
  });

  final String label;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }
}

class _LoanSearchEmptyState extends StatelessWidget {
  const _LoanSearchEmptyState({required this.query, required this.onClear});

  final String query;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return Container(
      key: const ValueKey('loans-search-empty-state'),
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        children: [
          Icon(Icons.search_off_rounded, size: 36, color: tokens.muted),
          const SizedBox(height: 10),
          Text(
            'No borrower matching "$query".',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 10),
          TextButton(onPressed: onClear, child: const Text('Clear search')),
        ],
      ),
    );
  }
}

class _LoansSummaryCard extends StatelessWidget {
  const _LoansSummaryCard({required this.overview});

  final LoansOverviewSummary overview;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: tokens.heroSurface,
        emphasize: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Total Outstanding',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: tokens.heroMuted,
                  ),
                ),
              ),
              if (overview.overdueCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.expenseSurface,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${overview.overdueCount} overdue',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: tokens.expense,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              PulseFormatter.rupiah(overview.totalOutstanding),
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w700,
                color: tokens.heroText,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _MetricColumn(
                  label: 'Originally Lent',
                  value: PulseFormatter.rupiah(overview.totalLent),
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Repaid',
                  value: PulseFormatter.rupiah(overview.totalRepaid),
                  valueColor: tokens.income,
                ),
              ),
              Expanded(
                child: _MetricColumn(
                  label: 'Active',
                  value: '${overview.activeCount}',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricColumn extends StatelessWidget {
  const _MetricColumn({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10.5, color: tokens.heroMuted)),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: valueColor ?? tokens.heroText,
            ),
          ),
        ),
      ],
    );
  }
}

class _LoanListItem extends StatelessWidget {
  const _LoanListItem({required this.details, required this.onTap});

  final LoanDetails details;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final radius = BorderRadius.circular(tokens.dynamicCardRadius);
    final (statusColor, statusBg) = _statusColors(tokens, details.status);

    return Container(
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusCard,
        accentEdgeColor: tokens.styleId == PulseInterfaceStyleId.flatDesign
            ? statusColor
            : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: radius,
        child: InkWell(
          key: ValueKey('loan-item-${details.loan.id}'),
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        details.loan.borrowerName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w600,
                          color: tokens.ink,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: statusBg,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        details.status.label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Outstanding',
                          style: TextStyle(fontSize: 10.5, color: tokens.muted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          PulseFormatter.rupiah(details.outstandingAmount),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: tokens.ink,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          'Original ${PulseFormatter.rupiah(details.loan.amount)}',
                          style: TextStyle(fontSize: 11, color: tokens.muted),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          details.loan.dueDate == null
                              ? 'Lent ${DateFormat('dd MMM yyyy').format(details.loan.loanDate.toLocal())}'
                              : 'Due ${DateFormat('dd MMM yyyy').format(details.loan.dueDate!.toLocal())}',
                          style: TextStyle(
                            fontSize: 11,
                            color: details.isOverdue
                                ? tokens.expense
                                : tokens.muted,
                            fontWeight: details.isOverdue
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                if (details.totalRepaid > 0) ...[
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: details.repaymentProgress,
                      minHeight: 5,
                      backgroundColor: tokens.primarySurface,
                      valueColor: AlwaysStoppedAnimation(statusColor),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  (Color, Color) _statusColors(PulseThemeTokens tokens, LoanStatus status) {
    return switch (status) {
      LoanStatus.settled => (tokens.income, tokens.incomeSurface),
      LoanStatus.overdue => (tokens.expense, tokens.expenseSurface),
      LoanStatus.partiallyRepaid => (tokens.warning, tokens.warningSurface),
      LoanStatus.active => (tokens.info, tokens.infoSurface),
    };
  }
}

class _LoansEmptyState extends StatelessWidget {
  const _LoansEmptyState({required this.filter});

  final LoanFilter filter;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final label = switch (filter) {
      LoanFilter.active => 'No active loans.',
      LoanFilter.overdue => 'No overdue loans.',
      LoanFilter.settled => 'No settled loans yet.',
      LoanFilter.all => 'No loans recorded yet.',
    };

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        children: [
          Icon(Icons.handshake_outlined, size: 36, color: tokens.muted),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),
        ],
      ),
    );
  }
}
