import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/savings_provider.dart';
import '../../domain/savings_models.dart';
import '../widgets/savings_goal_form_sheet.dart';
import '../widgets/savings_movement_sheet.dart';

/// Detail view for a single Savings Goal showing progress, configuration,
/// actions (Add Savings, Withdraw, Edit Goal, Manage Reminder, Archive/Reopen),
/// and complete contribution/withdrawal audit history.
class SavingsGoalDetailPage extends ConsumerWidget {
  const SavingsGoalDetailPage({super.key, required this.goalId});

  final int goalId;

  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _dateTimeFormat = DateFormat('dd MMM yyyy · HH:mm');

  Future<void> _openMovementSheet(
    BuildContext context,
    SavingsGoalDetails details,
    SavingsSheetMode mode,
  ) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SavingsMovementSheet(mode: mode, initialGoal: details),
    );
    if (!context.mounted || saved != true) return;
    PulseToast.show(
      context,
      switch (mode) {
        SavingsSheetMode.withdrawSavings =>
          'Withdrawal transferred and recorded in Activity.',
        SavingsSheetMode.allocateUnallocated =>
          'Unallocated savings assigned to this goal.',
        SavingsSheetMode.addSavings =>
          'Savings transferred and recorded in Activity.',
      },
      title: switch (mode) {
        SavingsSheetMode.withdrawSavings => 'Withdrawal saved',
        SavingsSheetMode.allocateUnallocated => 'Allocated',
        SavingsSheetMode.addSavings => 'Savings added',
      },
    );
  }

  Future<void> _openEditGoal(
    BuildContext context,
    SavingsGoalDetails details,
  ) async {
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SavingsGoalFormSheet(existingGoal: details.goal),
    );
    if (!context.mounted || updated != true) return;
    PulseToast.show(context, 'Savings goal updated.', title: 'Goal updated');
  }

  Future<void> _openReminderSheet(
    BuildContext context,
    WidgetRef ref,
    SavingsGoalDetails details,
  ) async {
    var enabled = details.goal.reminderEnabled;
    var selectedPercent = details.goal.contributionPercentage;
    var isCustom = !SavingsCalculator.presetPercentages.any(
      (p) => (p - selectedPercent).abs() < 0.001,
    );
    final customController = TextEditingController(
      text: isCustom ? selectedPercent.toString() : '',
    );

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final tokens = sheetContext.pulseTheme;
        return StatefulBuilder(
          builder: (sheetContext, setSheetState) {
            final bottomInset = MediaQuery.viewInsetsOf(sheetContext).bottom;
            return Container(
              decoration: BoxDecoration(
                color: tokens.background,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(28),
                ),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 5,
                          decoration: BoxDecoration(
                            color: tokens.line,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'Income Reminder',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                          color: tokens.ink,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Remind on new income to funding wallet',
                              style: TextStyle(fontSize: 13, color: tokens.ink),
                            ),
                          ),
                          Switch.adaptive(
                            value: enabled,
                            activeTrackColor: tokens.primary,
                            onChanged: (v) => setSheetState(() => enabled = v),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final preset
                              in SavingsCalculator.presetPercentages)
                            ChoiceChip(
                              label: Text('${preset.toInt()}%'),
                              selected:
                                  !isCustom &&
                                  (selectedPercent - preset).abs() < 0.001,
                              onSelected: (_) => setSheetState(() {
                                isCustom = false;
                                selectedPercent = preset;
                              }),
                            ),
                          ChoiceChip(
                            label: const Text('Custom'),
                            selected: isCustom,
                            onSelected: (_) => setSheetState(() {
                              isCustom = true;
                              if (customController.text.isEmpty) {
                                customController.text = selectedPercent
                                    .toString();
                              }
                            }),
                          ),
                        ],
                      ),
                      if (isCustom) ...[
                        const SizedBox(height: 10),
                        TextField(
                          controller: customController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: InputDecoration(
                            suffixText: '%',
                            hintText: '1 - 100',
                            filled: true,
                            fillColor: tokens.surfaceInset,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                tokens.dynamicControlRadius,
                              ),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: 18),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () async {
                            final resolved = isCustom
                                ? double.tryParse(
                                    customController.text.trim().replaceAll(
                                      ',',
                                      '.',
                                    ),
                                  )
                                : selectedPercent;
                            if (resolved == null ||
                                resolved <= 0 ||
                                resolved > 100) {
                              PulseToast.show(
                                sheetContext,
                                'Enter a percentage between 0.1% and 100%.',
                                isError: true,
                                title: 'Invalid percentage',
                              );
                              return;
                            }
                            await ref
                                .read(savingsRepositoryProvider)
                                .updateReminderSettings(
                                  goalId: details.goal.id,
                                  reminderEnabled: enabled,
                                  contributionPercentage: resolved,
                                );
                            if (sheetContext.mounted) {
                              Navigator.pop(sheetContext, true);
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: tokens.primary,
                            foregroundColor: tokens.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                tokens.dynamicControlRadius,
                              ),
                            ),
                          ),
                          child: const Text('Save Reminder Settings'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
    customController.dispose();

    if (!context.mounted || saved != true) return;
    PulseToast.show(
      context,
      'Income reminder settings updated.',
      title: 'Reminder updated',
    );
  }

  Future<void> _toggleArchive(
    BuildContext context,
    WidgetRef ref,
    SavingsGoalDetails details,
  ) async {
    final nextArchived = !details.isArchived;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(nextArchived ? 'Archive Goal?' : 'Reopen Goal?'),
        content: Text(
          nextArchived
              ? 'Archive "${details.goal.name}"? Its history and savings balance will be preserved.'
              : 'Reopen "${details.goal.name}" as an active savings goal?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(nextArchived ? 'Archive' : 'Reopen'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;

    try {
      await ref
          .read(savingsRepositoryProvider)
          .setArchived(goalId: details.goal.id, archived: nextArchived);
      if (!context.mounted) return;
      PulseToast.show(
        context,
        nextArchived ? 'Savings goal archived.' : 'Savings goal reopened.',
        title: nextArchived ? 'Goal archived' : 'Goal reopened',
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Bad state: ', ''),
        isError: true,
        title: 'Action failed',
      );
    }
  }

  Future<void> _confirmDeleteGoal(
    BuildContext context,
    WidgetRef ref,
    SavingsGoalDetails details,
    String walletName,
  ) async {
    final allocated = details.currentSaved;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final tokens = dialogContext.pulseTheme;
        return AlertDialog(
          key: const ValueKey('delete-savings-goal-dialog'),
          backgroundColor: tokens.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(tokens.dynamicCardRadius),
          ),
          title: Text(
            'Delete "${details.goal.name}"?',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
          content: Text(
            allocated > 0
                ? 'This goal currently has ${PulseFormatter.rupiah(allocated)} allocated.\n\n'
                      'Deleting it will release ${PulseFormatter.rupiah(allocated)} back into '
                      'unallocated savings inside $walletName. Your actual wallet balance and '
                      'past transfer history will remain unchanged.'
                : 'Delete this savings goal? Your wallet balance and past financial history '
                      'will remain preserved.',
            style: TextStyle(fontSize: 13, height: 1.45, color: tokens.muted),
          ),
          actions: [
            TextButton(
              key: const ValueKey('delete-goal-cancel-button'),
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text('Cancel', style: TextStyle(color: tokens.muted)),
            ),
            TextButton(
              key: const ValueKey('delete-goal-confirm-button'),
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(foregroundColor: tokens.expense),
              child: const Text(
                'Delete Goal',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
    if (!context.mounted || confirmed != true) return;

    try {
      final released = await ref
          .read(savingsRepositoryProvider)
          .deleteGoal(details.goal.id);
      if (!context.mounted) return;
      Navigator.of(context).pop();
      PulseToast.show(
        context,
        released > 0
            ? 'Goal deleted. ${PulseFormatter.rupiah(released)} moved to unallocated savings.'
            : 'Savings goal deleted.',
        title: 'Goal deleted',
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Bad state: ', ''),
        isError: true,
        title: 'Could not delete goal',
      );
    }
  }

  Future<void> _confirmReverseMovement(
    BuildContext context,
    WidgetRef ref,
    SavingsMovementEntry movement,
  ) async {
    final isWithdrawal =
        SavingsMovementType.fromStorageKey(movement.type) ==
        SavingsMovementType.withdrawal;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(isWithdrawal ? 'Reverse Withdrawal?' : 'Reverse Savings?'),
        content: Text(
          'Reverse ${PulseFormatter.rupiah(movement.amount)}? '
          'The wallet and goal balances will be restored while preserving this entry in audit history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: TextButton.styleFrom(
              foregroundColor: dialogContext.pulseTheme.expense,
            ),
            child: const Text('Reverse'),
          ),
        ],
      ),
    );
    if (!context.mounted || confirmed != true) return;

    try {
      await ref.read(savingsRepositoryProvider).voidMovement(movement.id);
      if (!context.mounted) return;
      PulseToast.show(
        context,
        'Entry reversed and balances restored.',
        title: 'Entry reversed',
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Bad state: ', ''),
        isError: true,
        title: 'Cannot reverse entry',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final detailsAsync = ref.watch(savingsGoalDetailsProvider(goalId));
    final walletNames = ref.watch(walletNamesByIdProvider);

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.styleId == PulseInterfaceStyleId.glassmorphism
            ? Colors.transparent
            : tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          detailsAsync.maybeWhen(
            data: (d) => d?.goal.name ?? 'Goal Details',
            orElse: () => 'Goal Details',
          ),
          style: TextStyle(
            fontSize: 19,
            fontWeight: tokens.style.titleFontWeight,
            color: tokens.ink,
          ),
        ),
        actions: [
          detailsAsync.maybeWhen(
            data: (details) {
              if (details == null) return const SizedBox.shrink();
              final walletName =
                  walletNames[details.goal.fundingWalletId] ?? 'Savings Wallet';
              return PopupMenuButton<String>(
                key: const ValueKey('goal-detail-overflow-menu'),
                onSelected: (action) {
                  if (action == 'archive') {
                    _toggleArchive(context, ref, details);
                  } else if (action == 'delete') {
                    _confirmDeleteGoal(context, ref, details, walletName);
                  }
                },
                itemBuilder: (_) => [
                  PopupMenuItem(
                    value: 'archive',
                    child: Text(
                      details.isArchived ? 'Reopen Goal' : 'Archive Goal',
                    ),
                  ),
                  PopupMenuItem(
                    key: const ValueKey('goal-detail-delete-menu-item'),
                    value: 'delete',
                    child: Text(
                      'Delete Goal',
                      style: TextStyle(color: tokens.expense),
                    ),
                  ),
                ],
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),
        ],
      ),
      body: PulseStyleBackdrop(
        child: SafeArea(
          top: false,
          child: detailsAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: Text(
                'Unable to load savings goal.',
                style: TextStyle(color: tokens.muted),
              ),
            ),
            data: (details) {
              if (details == null) {
                return Center(
                  child: Text(
                    'Savings goal not found.',
                    style: TextStyle(color: tokens.muted),
                  ),
                );
              }

              final fundingWalletName =
                  walletNames[details.goal.fundingWalletId] ?? 'Wallet';
              final statusColor = switch (details.status) {
                SavingsGoalStatus.completed => tokens.income,
                SavingsGoalStatus.inProgress => tokens.primaryText,
                SavingsGoalStatus.notStarted => tokens.info,
                SavingsGoalStatus.archived => tokens.muted,
              };
              final pctLabel = SavingsCalculator.formatPercentage(
                details.progressPercentage,
              );
              final reminderPct = SavingsCalculator.formatPercentage(
                details.goal.contributionPercentage,
              );

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  Container(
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
                              'Current Savings',
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.muted,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: statusColor.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(99),
                              ),
                              child: Text(
                                details.status.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: statusColor,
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
                            PulseFormatter.rupiah(details.currentSaved),
                            key: const ValueKey('goal-detail-saved-amount'),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              color: tokens.ink,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: details.clampedProgress,
                            minHeight: 8,
                            backgroundColor: tokens.surfaceInset,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              statusColor,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Target: ${PulseFormatter.rupiah(details.goal.targetAmount)}',
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.muted,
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
                        const SizedBox(height: 4),
                        Text(
                          details.remainingAmount == 0
                              ? 'Target reached!'
                              : 'Remaining: ${PulseFormatter.rupiah(details.remainingAmount)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: details.remainingAmount == 0
                                ? tokens.income
                                : tokens.ink,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Divider(height: 1, color: tokens.line),
                        const SizedBox(height: 12),
                        _DetailInfoRow(
                          label: 'Savings Wallet',
                          value: fundingWalletName,
                        ),
                        const SizedBox(height: 6),
                        _DetailInfoRow(
                          label: 'Income Reminder',
                          value: details.goal.reminderEnabled
                              ? 'On · $reminderPct of income'
                              : 'Off · $reminderPct configured',
                        ),
                        if (details.goal.targetDate != null) ...[
                          const SizedBox(height: 6),
                          _DetailInfoRow(
                            label: 'Target Date',
                            value: _dateFormat.format(details.goal.targetDate!),
                          ),
                        ],
                        if (details.goal.description != null &&
                            details.goal.description!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Text(
                            details.goal.description!,
                            style: TextStyle(fontSize: 12, color: tokens.muted),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          key: const ValueKey('goal-add-savings-button'),
                          onPressed: details.isArchived
                              ? null
                              : () => _openMovementSheet(
                                  context,
                                  details,
                                  SavingsSheetMode.addSavings,
                                ),
                          style: ElevatedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                            backgroundColor: tokens.income,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                tokens.dynamicControlRadius,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.add_rounded, size: 19),
                          label: const Text('Add Savings'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('goal-withdraw-button'),
                          onPressed: details.currentSaved <= 0
                              ? null
                              : () => _openMovementSheet(
                                  context,
                                  details,
                                  SavingsSheetMode.withdrawSavings,
                                ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                            foregroundColor: tokens.ink,
                            side: BorderSide(color: tokens.line),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                tokens.dynamicControlRadius,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.outbox_rounded, size: 18),
                          label: const Text('Withdraw'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('goal-edit-button'),
                          onPressed: () => _openEditGoal(context, details),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: tokens.ink,
                            side: BorderSide(color: tokens.line),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                tokens.dynamicControlRadius,
                              ),
                            ),
                          ),
                          icon: const Icon(Icons.edit_outlined, size: 16),
                          label: const Text('Edit Goal'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          key: const ValueKey('goal-reminder-button'),
                          onPressed: () =>
                              _openReminderSheet(context, ref, details),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: tokens.primaryText,
                            side: BorderSide(color: tokens.line),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(
                                tokens.dynamicControlRadius,
                              ),
                            ),
                          ),
                          icon: const Icon(
                            Icons.notifications_active_outlined,
                            size: 16,
                          ),
                          label: const Text('Reminder'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 22),
                  Text('History', style: tokens.sectionTitleStyle),
                  const SizedBox(height: 10),
                  if (details.movements.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(22),
                      decoration: tokens.raisedDecoration(
                        radius: AppTheme.radiusCard,
                      ),
                      child: Text(
                        'No contributions or withdrawals yet.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 12.5, color: tokens.muted),
                      ),
                    )
                  else
                    for (final movement in details.movements) ...[
                      _MovementHistoryTile(
                        movement: movement,
                        walletName: walletNames[movement.walletId] ?? 'Wallet',
                        dateText: _dateTimeFormat.format(movement.movementDate),
                        onReverse: movement.isVoided
                            ? null
                            : () => _confirmReverseMovement(
                                context,
                                ref,
                                movement,
                              ),
                      ),
                      const SizedBox(height: 10),
                    ],
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: tokens.muted)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _MovementHistoryTile extends StatelessWidget {
  const _MovementHistoryTile({
    required this.movement,
    required this.walletName,
    required this.dateText,
    required this.onReverse,
  });

  final SavingsMovementEntry movement;
  final String walletName;
  final String dateText;
  final VoidCallback? onReverse;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final movementType = SavingsMovementType.fromStorageKey(movement.type);
    final isWithdrawal = movementType == SavingsMovementType.withdrawal;
    final isAllocation = movementType == SavingsMovementType.allocation;
    final color = movement.isVoided
        ? tokens.muted
        : (isWithdrawal
              ? tokens.warning
              : isAllocation
              ? tokens.info
              : tokens.income);
    final surface = movement.isVoided
        ? tokens.surfaceInset
        : (isWithdrawal
              ? tokens.warningSurface
              : isAllocation
              ? tokens.infoSurface
              : tokens.incomeSurface);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: tokens.iconWellDecoration(
              fill: surface,
              accentColor: color,
              radius: 11,
            ),
            child: Icon(
              isWithdrawal
                  ? Icons.arrow_upward_rounded
                  : isAllocation
                  ? Icons.tune_rounded
                  : Icons.arrow_downward_rounded,
              size: 18,
              color: tokens.iconWellForeground(color),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      movementType.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        decoration: movement.isVoided
                            ? TextDecoration.lineThrough
                            : null,
                        color: movement.isVoided ? tokens.muted : tokens.ink,
                      ),
                    ),
                    if (movement.isLegacyVirtual) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.surfaceInset,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'Legacy',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: tokens.muted,
                          ),
                        ),
                      ),
                    ],
                    if (movement.linkedIncomeTransactionId != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.infoSurface,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'Income',
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.info,
                          ),
                        ),
                      ),
                    ],
                    if (movement.isVoided) ...[
                      const SizedBox(width: 6),
                      Text(
                        'Reversed',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: tokens.muted,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '$walletName · $dateText',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
                if (movement.note != null && movement.note!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    movement.note!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: tokens.secondary),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isWithdrawal ? '-' : '+'}${PulseFormatter.rupiah(movement.amount)}',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  decoration: movement.isVoided
                      ? TextDecoration.lineThrough
                      : null,
                  color: color,
                ),
              ),
              if (!movement.isVoided)
                PopupMenuButton<String>(
                  padding: EdgeInsets.zero,
                  iconSize: 18,
                  onSelected: (value) {
                    if (value == 'reverse') onReverse?.call();
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(value: 'reverse', child: Text('Reverse')),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }
}
