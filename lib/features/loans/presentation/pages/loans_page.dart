import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_segmented_control.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/loan_provider.dart';
import '../../domain/loan_models.dart';
import '../widgets/loan_form_sheet.dart';
import 'loan_detail_page.dart';

enum _LoanFilter { active, overdue, settled, all }

/// Dedicated Loans management screen opened from Activity or Home Dashboard.
class LoansPage extends ConsumerStatefulWidget {
  const LoansPage({super.key});

  @override
  ConsumerState<LoansPage> createState() => _LoansPageState();
}

class _LoansPageState extends ConsumerState<LoansPage> {
  _LoanFilter _filter = _LoanFilter.active;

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

  List<LoanDetails> _applyFilter(List<LoanDetails> loans) {
    return switch (_filter) {
      _LoanFilter.active =>
        loans.where((item) => !item.isSettled).toList(growable: false),
      _LoanFilter.overdue =>
        loans.where((item) => item.isOverdue).toList(growable: false),
      _LoanFilter.settled =>
        loans.where((item) => item.isSettled).toList(growable: false),
      _LoanFilter.all => loans,
    };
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
          child: overviewAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Text(
                'Unable to load loans.',
                style: TextStyle(color: tokens.muted),
              ),
            ),
            data: (overview) {
              final filtered = _applyFilter(overview.loans);

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                children: [
                  _LoansSummaryCard(overview: overview),
                  const SizedBox(height: 16),
                  PulseSegmentedControl<_LoanFilter>(
                    height: 36,
                    value: _filter,
                    options: const [
                      PulseSegmentOption(
                        value: _LoanFilter.active,
                        label: 'Active',
                      ),
                      PulseSegmentOption(
                        value: _LoanFilter.overdue,
                        label: 'Overdue',
                      ),
                      PulseSegmentOption(
                        value: _LoanFilter.settled,
                        label: 'Settled',
                      ),
                      PulseSegmentOption(value: _LoanFilter.all, label: 'All'),
                    ],
                    onChanged: (next) => setState(() => _filter = next),
                  ),
                  const SizedBox(height: 16),
                  if (filtered.isEmpty)
                    _LoansEmptyState(filter: _filter)
                  else
                    ...filtered.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _LoanListItem(
                          details: item,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    LoanDetailPage(loanId: item.loan.id),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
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

  final _LoanFilter filter;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final label = switch (filter) {
      _LoanFilter.active => 'No active loans.',
      _LoanFilter.overdue => 'No overdue loans.',
      _LoanFilter.settled => 'No settled loans yet.',
      _LoanFilter.all => 'No loans recorded yet.',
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
