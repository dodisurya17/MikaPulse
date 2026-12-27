import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../application/loan_reminder_scheduler.dart';
import '../../data/loan_provider.dart';
import '../../domain/loan_models.dart';
import '../widgets/loan_form_sheet.dart';
import '../widgets/loan_repayment_sheet.dart';

/// Detail view for an individual loan, including balance breakdown, reminder
/// controls, repayment recording, repayment history, and safe void/reversal.
class LoanDetailPage extends ConsumerWidget {
  const LoanDetailPage({super.key, required this.loanId});

  final int loanId;

  Future<void> _openEditLoan(BuildContext context, LoanDetails details) async {
    final updated = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LoanFormSheet(existing: details),
    );
    if (!context.mounted || updated != true) return;
    PulseToast.show(context, 'Loan updated.', title: 'Saved');
  }

  Future<void> _openRecordRepayment(
    BuildContext context,
    LoanDetails details, {
    LoanRepaymentEntry? existingRepayment,
  }) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LoanRepaymentSheet(
        details: details,
        existingRepayment: existingRepayment,
      ),
    );
    if (!context.mounted || saved != true) return;
    PulseToast.show(
      context,
      existingRepayment == null
          ? 'Repayment recorded and wallet updated.'
          : 'Repayment updated.',
      title: 'Repayment saved',
    );
  }

  Future<void> _confirmVoidRepayment(
    BuildContext context,
    WidgetRef ref,
    LoanRepaymentEntry repayment,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Reverse Repayment?'),
        content: Text(
          'Reverse ${PulseFormatter.rupiah(repayment.amount)}? '
          'This will deduct it from the wallet and restore the loan balance.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: dialogContext.pulseTheme.expense,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reverse'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(loanRepositoryProvider).voidRepayment(repayment.id);
    if (!context.mounted) return;
    PulseToast.show(
      context,
      'Repayment reversed and balances updated.',
      title: 'Reversed',
    );
  }

  Future<void> _confirmVoidLoan(
    BuildContext context,
    WidgetRef ref,
    LoanDetails details,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel & Reverse Loan?'),
        content: Text(
          'Voiding ${details.loan.borrowerName}’s loan (${PulseFormatter.rupiah(details.loan.amount)}) '
          'will safely reverse all associated wallet movements and cancel reminders.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: dialogContext.pulseTheme.expense,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Reverse Loan'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await ref.read(loanRepositoryProvider).voidLoan(details.loan.id);
    if (!context.mounted) return;
    Navigator.of(context).pop();
    PulseToast.show(
      context,
      'Loan reversed and wallet balances restored.',
      title: 'Loan cancelled',
    );
  }

  Future<void> _openReminderEditor(
    BuildContext context,
    WidgetRef ref,
    LoanDetails details,
  ) async {
    final loan = details.loan;
    var enabled = loan.reminderEnabled;
    final existingDt = loan.reminderDateTime?.toLocal();
    var date = existingDt == null
        ? DateTime.now().add(const Duration(days: 1))
        : DateTime(existingDt.year, existingDt.month, existingDt.day);
    var time = existingDt == null
        ? const TimeOfDay(hour: 9, minute: 0)
        : TimeOfDay(hour: existingDt.hour, minute: existingDt.minute);
    var recurrence = details.reminderRecurrence;

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.pulseTheme.surface,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) {
          final tokens = sheetContext.pulseTheme;
          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Loan Reminder',
                          style: tokens.sectionTitleStyle,
                        ),
                      ),
                      Switch.adaptive(
                        value: enabled,
                        onChanged: (v) => setSheetState(() => enabled = v),
                      ),
                    ],
                  ),
                  if (enabled) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: sheetContext,
                                initialDate: date,
                                firstDate: DateTime.now().subtract(
                                  const Duration(days: 1),
                                ),
                                lastDate: DateTime(2100),
                              );
                              if (picked != null) {
                                setSheetState(() => date = picked);
                              }
                            },
                            icon: const Icon(Icons.event_outlined, size: 16),
                            label: Text(DateFormat('dd MMM yyyy').format(date)),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () async {
                              final picked = await showTimePicker(
                                context: sheetContext,
                                initialTime: time,
                              );
                              if (picked != null) {
                                setSheetState(() => time = picked);
                              }
                            },
                            icon: const Icon(Icons.schedule_rounded, size: 16),
                            label: Text(
                              '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final option in LoanReminderRecurrence.values)
                          ChoiceChip(
                            label: Text(option.label),
                            selected: recurrence == option,
                            onSelected: (_) =>
                                setSheetState(() => recurrence = option),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.pop(sheetContext, true),
                      child: const Text('Save Reminder'),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );

    if (saved != true || !context.mounted) return;
    if (enabled) {
      await AndroidLoanReminderScheduler.instance.requestPermissionIfNeeded();
    }
    await ref
        .read(loanRepositoryProvider)
        .updateReminder(
          loanId: loan.id,
          enabled: enabled,
          reminderDateTime: enabled
              ? DateTime(
                  date.year,
                  date.month,
                  date.day,
                  time.hour,
                  time.minute,
                )
              : null,
          recurrence: recurrence,
        );
    if (!context.mounted) return;
    PulseToast.show(
      context,
      enabled ? 'Loan reminder scheduled.' : 'Loan reminder disabled.',
      title: 'Reminder updated',
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final detailAsync = ref.watch(loanDetailsByIdProvider(loanId));
    final walletNames = ref.watch(walletNamesByIdProvider);

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.styleId == PulseInterfaceStyleId.glassmorphism
            ? Colors.transparent
            : tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Loan Details',
          style: TextStyle(
            fontSize: 20,
            fontWeight: tokens.style.titleFontWeight,
            color: tokens.ink,
          ),
        ),
        actions: detailAsync.maybeWhen(
          data: (details) => details == null
              ? null
              : [
                  IconButton(
                    tooltip: 'Edit loan',
                    onPressed: () => _openEditLoan(context, details),
                    icon: const Icon(Icons.edit_outlined),
                  ),
                  IconButton(
                    tooltip: 'Reverse loan',
                    onPressed: () => _confirmVoidLoan(context, ref, details),
                    icon: Icon(Icons.undo_rounded, color: tokens.expense),
                  ),
                ],
          orElse: () => null,
        ),
      ),
      body: PulseStyleBackdrop(
        child: SafeArea(
          child: detailAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Text(
                'Unable to load loan details.',
                style: TextStyle(color: tokens.muted),
              ),
            ),
            data: (details) {
              if (details == null) {
                return Center(
                  child: Text(
                    'Loan not found.',
                    style: TextStyle(color: tokens.muted),
                  ),
                );
              }

              final loan = details.loan;
              final sourceWallet =
                  walletNames[loan.sourceWalletId] ?? 'Unknown wallet';
              final (statusColor, statusBg) = switch (details.status) {
                LoanStatus.settled => (tokens.income, tokens.incomeSurface),
                LoanStatus.overdue => (tokens.expense, tokens.expenseSurface),
                LoanStatus.partiallyRepaid => (
                  tokens.warning,
                  tokens.warningSurface,
                ),
                LoanStatus.active => (tokens.info, tokens.infoSurface),
              };

              final reminderSummary = !loan.reminderEnabled
                  ? 'Off'
                  : loan.reminderDateTime == null
                  ? 'On'
                  : '${DateFormat('dd MMM yyyy · HH:mm').format(loan.reminderDateTime!.toLocal())} (${details.reminderRecurrence.label})';

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                children: [
                  Container(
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
                                loan.borrowerName,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  color: tokens.heroText,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: statusBg,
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
                        const SizedBox(height: 14),
                        Text(
                          'Remaining Outstanding',
                          style: TextStyle(
                            fontSize: 11,
                            color: tokens.heroMuted,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          PulseFormatter.rupiah(details.outstandingAmount),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            color: tokens.heroText,
                          ),
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: LinearProgressIndicator(
                            value: details.repaymentProgress,
                            minHeight: 7,
                            backgroundColor: tokens.heroLine,
                            valueColor: AlwaysStoppedAnimation(statusColor),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Original: ${PulseFormatter.rupiah(loan.amount)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: tokens.heroMuted,
                              ),
                            ),
                            Text(
                              'Repaid: ${PulseFormatter.rupiah(details.totalRepaid)}',
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: tokens.income,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (!details.isSettled) ...[
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        key: const ValueKey('loan-record-repayment-btn'),
                        onPressed: () => _openRecordRepayment(context, details),
                        icon: const Icon(Icons.payments_outlined, size: 18),
                        label: const Text('Record Repayment'),
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: tokens.raisedDecoration(
                      radius: AppTheme.radiusCard,
                    ),
                    child: Column(
                      children: [
                        _DetailRow(
                          icon: Icons.account_balance_wallet_outlined,
                          label: 'Source wallet',
                          value: sourceWallet,
                        ),
                        Divider(height: 20, color: tokens.line),
                        _DetailRow(
                          icon: Icons.calendar_today_outlined,
                          label: 'Loan date',
                          value: DateFormat(
                            'dd MMM yyyy',
                          ).format(loan.loanDate.toLocal()),
                        ),
                        if (loan.dueDate != null) ...[
                          Divider(height: 20, color: tokens.line),
                          _DetailRow(
                            icon: Icons.event_outlined,
                            label: 'Due date',
                            value: DateFormat(
                              'dd MMM yyyy',
                            ).format(loan.dueDate!.toLocal()),
                            valueColor: details.isOverdue
                                ? tokens.expense
                                : null,
                          ),
                        ],
                        Divider(height: 20, color: tokens.line),
                        Row(
                          children: [
                            Expanded(
                              child: _DetailRow(
                                icon: Icons.notifications_active_outlined,
                                label: 'Reminder',
                                value: reminderSummary,
                              ),
                            ),
                            if (!details.isSettled)
                              TextButton(
                                onPressed: () =>
                                    _openReminderEditor(context, ref, details),
                                child: const Text('Edit'),
                              ),
                          ],
                        ),
                        if (loan.note != null && loan.note!.isNotEmpty) ...[
                          Divider(height: 20, color: tokens.line),
                          _DetailRow(
                            icon: Icons.notes_rounded,
                            label: 'Notes',
                            value: loan.note!,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Repayment History', style: tokens.sectionTitleStyle),
                  const SizedBox(height: 10),
                  if (details.allRepayments.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: tokens.raisedDecoration(
                        radius: AppTheme.radiusCard,
                      ),
                      child: Center(
                        child: Text(
                          'No repayments recorded yet.',
                          style: TextStyle(fontSize: 12.5, color: tokens.muted),
                        ),
                      ),
                    )
                  else
                    ...details.allRepayments.map((repayment) {
                      final destWallet =
                          walletNames[repayment.destinationWalletId] ??
                          'Wallet';
                      final voided = repayment.isVoided;
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: tokens.raisedDecoration(
                            radius: AppTheme.radiusCard,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: tokens.iconWellDecoration(
                                  fill: voided
                                      ? tokens.neutralSurface
                                      : tokens.incomeSurface,
                                  accentColor: voided
                                      ? tokens.muted
                                      : tokens.income,
                                  radius: 12,
                                ),
                                child: Icon(
                                  voided
                                      ? Icons.undo_rounded
                                      : Icons.arrow_downward_rounded,
                                  size: 18,
                                  color: tokens.iconWellForeground(
                                    voided ? tokens.muted : tokens.income,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      PulseFormatter.rupiah(repayment.amount),
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        decoration: voided
                                            ? TextDecoration.lineThrough
                                            : null,
                                        color: voided
                                            ? tokens.muted
                                            : tokens.income,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${DateFormat('dd MMM yyyy').format(repayment.repaymentDate.toLocal())} · $destWallet${voided ? ' · Reversed' : ''}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: tokens.muted,
                                      ),
                                    ),
                                    if (repayment.note != null &&
                                        repayment.note!.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        repayment.note!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: tokens.secondary,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              if (!voided)
                                PopupMenuButton<String>(
                                  onSelected: (action) {
                                    if (action == 'edit') {
                                      _openRecordRepayment(
                                        context,
                                        details,
                                        existingRepayment: repayment,
                                      );
                                    } else if (action == 'reverse') {
                                      _confirmVoidRepayment(
                                        context,
                                        ref,
                                        repayment,
                                      );
                                    }
                                  },
                                  itemBuilder: (_) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Text('Edit'),
                                    ),
                                    PopupMenuItem(
                                      value: 'reverse',
                                      child: Text(
                                        'Reverse',
                                        style: TextStyle(color: tokens.expense),
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                      );
                    }),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
  });

  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: tokens.muted),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: TextStyle(fontSize: 11, color: tokens.muted)),
              const SizedBox(height: 2),
              Text(
                value,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: valueColor ?? tokens.ink,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
