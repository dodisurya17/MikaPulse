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
import '../../../wallets/data/wallet_provider.dart';
import '../../data/savings_provider.dart';
import '../../domain/savings_models.dart';
import '../widgets/savings_goal_form_sheet.dart';
import '../widgets/savings_movement_sheet.dart';
import 'savings_goal_detail_page.dart';

/// Main Savings screen focused strictly on Total Savings, savings goals,
/// contributions, and withdrawals.
///
/// Savings Wallet designation management lives exclusively under
/// Profile -> Wallets.
class SavingsPage extends ConsumerStatefulWidget {
  const SavingsPage({super.key});

  @override
  ConsumerState<SavingsPage> createState() => _SavingsPageState();
}

class _SavingsPageState extends ConsumerState<SavingsPage> {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  SavingsFilter _filter = SavingsFilter.active;

  Future<void> _openAddSavings() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          const SavingsMovementSheet(mode: SavingsSheetMode.addSavings),
    );
    if (!mounted || saved != true) return;
    PulseToast.show(
      context,
      'Savings transfer completed and recorded in Activity.',
      title: 'Savings added',
    );
  }

  Future<void> _openWithdrawSavings() async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) =>
          const SavingsMovementSheet(mode: SavingsSheetMode.withdrawSavings),
    );
    if (!mounted || saved != true) return;
    PulseToast.show(
      context,
      'Savings withdrawal completed and recorded in Activity.',
      title: 'Withdrawal saved',
    );
  }

  Future<void> _openCreateGoal() async {
    final created = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const SavingsGoalFormSheet(),
    );
    if (!mounted || created != true) return;
    PulseToast.show(context, 'Savings goal created.', title: 'Goal created');
  }

  void _openGoalDetail(int goalId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => SavingsGoalDetailPage(goalId: goalId)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final overviewAsync = ref.watch(savingsOverviewProvider);
    final walletNames = ref.watch(walletNamesByIdProvider);

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.styleId == PulseInterfaceStyleId.glassmorphism
            ? Colors.transparent
            : tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Savings',
          style: TextStyle(
            fontSize: 20,
            fontWeight: tokens.style.titleFontWeight,
            color: tokens.ink,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const ValueKey('savings-add-fab'),
        onPressed: _openAddSavings,
        backgroundColor: tokens.income,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.savings_outlined),
        label: const Text('Add Savings'),
      ),
      body: PulseStyleBackdrop(
        child: SafeArea(
          top: false,
          child: overviewAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: Text(
                'Unable to load savings.',
                style: TextStyle(color: tokens.muted),
              ),
            ),
            data: (overview) {
              final filtered = overview.goals
                  .where(_filter.matches)
                  .toList(growable: false);

              return PulseRefreshIndicator(
                onRefresh: () => ref
                    .read(pulseRefreshCoordinatorProvider)
                    .refresh(PulseRefreshScope.savings),
                child: ListView(
                  key: const PageStorageKey<String>('savings-list'),
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                  children: [
                    _SavingsSummaryHeader(overview: overview),
                    const SizedBox(height: 12),
                    _SavingsPrimaryActions(
                      canWithdraw:
                          overview.savingsWalletCount > 0 &&
                          overview.totalSavings > 0,
                      onWithdraw: _openWithdrawSavings,
                      onCreateGoal: _openCreateGoal,
                    ),
                    const SizedBox(height: 18),
                    Text('Savings Goals', style: tokens.sectionTitleStyle),
                    const SizedBox(height: 10),
                    PulseSegmentedControl<SavingsFilter>(
                      height: 36,
                      value: _filter,
                      options: const [
                        PulseSegmentOption(
                          value: SavingsFilter.active,
                          label: 'Active',
                        ),
                        PulseSegmentOption(
                          value: SavingsFilter.completed,
                          label: 'Completed',
                        ),
                        PulseSegmentOption(
                          value: SavingsFilter.archived,
                          label: 'Archived',
                        ),
                        PulseSegmentOption(
                          value: SavingsFilter.all,
                          label: 'All',
                        ),
                      ],
                      onChanged: (next) => setState(() => _filter = next),
                    ),
                    const SizedBox(height: 14),
                    if (filtered.isEmpty)
                      _SavingsEmptyState(
                        filter: _filter,
                        hasSavingsWallets: overview.savingsWalletCount > 0,
                      )
                    else
                      for (final item in filtered) ...[
                        _SavingsGoalCard(
                          details: item,
                          walletName:
                              walletNames[item.goal.fundingWalletId] ??
                              'Wallet',
                          dateFormat: _dateFormat,
                          onTap: () => _openGoalDetail(item.goal.id),
                        ),
                        const SizedBox(height: 12),
                      ],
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

class _SavingsSummaryHeader extends StatelessWidget {
  const _SavingsSummaryHeader({required this.overview});

  final SavingsOverviewSummary overview;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final progressPct = SavingsCalculator.formatPercentage(
      overview.overallProgressPercentage,
    );
    final displayUnallocated = overview.totalUnallocated < 0
        ? 0
        : overview.totalUnallocated;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusCard,
        emphasize: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Total Savings',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: tokens.muted,
                ),
              ),
              const Spacer(),
              if (overview.nonArchivedCount > 0)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.incomeSurface,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '$progressPct goals progress',
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w700,
                      color: tokens.income,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              PulseFormatter.rupiah(overview.totalSavings),
              key: const ValueKey('savings-total-amount'),
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: tokens.ink,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Allocated: ${PulseFormatter.rupiah(overview.totalAllocated)} · '
            'Unallocated: ${PulseFormatter.rupiah(displayUnallocated)}',
            key: const ValueKey('savings-allocation-breakdown'),
            style: TextStyle(fontSize: 11.5, color: tokens.muted),
          ),
          if (overview.nonArchivedCount > 0) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: overview.clampedOverallProgress,
                minHeight: 6,
                backgroundColor: tokens.surfaceInset,
                valueColor: AlwaysStoppedAnimation<Color>(tokens.income),
              ),
            ),
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _SummaryMetricPill(
                  label: 'Active Goals',
                  value: '${overview.activeCount}',
                  color: tokens.primaryText,
                  surface: tokens.primarySurface,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _SummaryMetricPill(
                  label: 'Completed',
                  value: '${overview.completedCount}',
                  color: tokens.income,
                  surface: tokens.incomeSurface,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SavingsPrimaryActions extends StatelessWidget {
  const _SavingsPrimaryActions({
    required this.canWithdraw,
    required this.onWithdraw,
    required this.onCreateGoal,
  });

  final bool canWithdraw;
  final VoidCallback onWithdraw;
  final VoidCallback onCreateGoal;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const ValueKey('savings-withdraw-button'),
            onPressed: canWithdraw ? onWithdraw : null,
            style: OutlinedButton.styleFrom(
              foregroundColor: tokens.ink,
              side: BorderSide(color: tokens.line),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  tokens.dynamicControlRadius,
                ),
              ),
            ),
            icon: const Icon(Icons.outbox_rounded, size: 16),
            label: const Text('Withdraw', style: TextStyle(fontSize: 12.5)),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: OutlinedButton.icon(
            key: const ValueKey('savings-create-goal-button'),
            onPressed: onCreateGoal,
            style: OutlinedButton.styleFrom(
              foregroundColor: tokens.primaryText,
              side: BorderSide(color: tokens.line),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  tokens.dynamicControlRadius,
                ),
              ),
            ),
            icon: const Icon(Icons.flag_outlined, size: 16),
            label: const Text('Create Goal', style: TextStyle(fontSize: 12.5)),
          ),
        ),
      ],
    );
  }
}

class _SummaryMetricPill extends StatelessWidget {
  const _SummaryMetricPill({
    required this.label,
    required this.value,
    required this.color,
    required this.surface,
  });

  final String label;
  final String value;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: tokens.muted,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _SavingsGoalCard extends StatelessWidget {
  const _SavingsGoalCard({
    required this.details,
    required this.walletName,
    required this.dateFormat,
    required this.onTap,
  });

  final SavingsGoalDetails details;
  final String walletName;
  final DateFormat dateFormat;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final statusColor = switch (details.status) {
      SavingsGoalStatus.completed => tokens.income,
      SavingsGoalStatus.inProgress => tokens.primaryText,
      SavingsGoalStatus.notStarted => tokens.info,
      SavingsGoalStatus.archived => tokens.muted,
    };
    final statusSurface = switch (details.status) {
      SavingsGoalStatus.completed => tokens.incomeSurface,
      SavingsGoalStatus.inProgress => tokens.primarySurface,
      SavingsGoalStatus.notStarted => tokens.infoSurface,
      SavingsGoalStatus.archived => tokens.surfaceInset,
    };

    final radius = BorderRadius.circular(tokens.dynamicCardRadius);
    final pctLabel = SavingsCalculator.formatPercentage(
      details.progressPercentage,
    );
    final reminderPct = SavingsCalculator.formatPercentage(
      details.goal.contributionPercentage,
    );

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
          key: ValueKey('savings-goal-card-${details.goal.id}'),
          onTap: onTap,
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        details.goal.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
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
                        color: statusSurface,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        details.status.label,
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      PulseFormatter.rupiah(details.currentSaved),
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'of ${PulseFormatter.rupiah(details.goal.targetAmount)}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 12, color: tokens.muted),
                      ),
                    ),
                    Text(
                      pctLabel,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(99),
                  child: LinearProgressIndicator(
                    value: details.clampedProgress,
                    minHeight: 6,
                    backgroundColor: tokens.surfaceInset,
                    valueColor: AlwaysStoppedAnimation<Color>(statusColor),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  children: [
                    _MetaChip(icon: Icons.savings_outlined, label: walletName),
                    if (details.goal.targetDate != null)
                      _MetaChip(
                        icon: Icons.event_outlined,
                        label: dateFormat.format(details.goal.targetDate!),
                      ),
                    if (details.goal.reminderEnabled && !details.isArchived)
                      _MetaChip(
                        icon: Icons.notifications_active_outlined,
                        label: '$reminderPct of income',
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 13.5, color: tokens.muted),
        const SizedBox(width: 4),
        Text(label, style: TextStyle(fontSize: 11.5, color: tokens.muted)),
      ],
    );
  }
}

class _SavingsEmptyState extends StatelessWidget {
  const _SavingsEmptyState({
    required this.filter,
    required this.hasSavingsWallets,
  });

  final SavingsFilter filter;
  final bool hasSavingsWallets;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final message = switch (filter) {
      SavingsFilter.active => 'No active savings goals yet.',
      SavingsFilter.completed => 'No completed goals yet.',
      SavingsFilter.archived => 'No archived goals.',
      SavingsFilter.all => 'No savings goals yet.',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        children: [
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            hasSavingsWallets
                ? 'Tap Create Goal above to start tracking a savings target.'
                : 'Enable Savings Wallet on a wallet under Profile → Wallets first.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: tokens.muted),
          ),
        ],
      ),
    );
  }
}
