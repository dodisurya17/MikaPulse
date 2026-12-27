import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/keyboard_inset_padding.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../transactions/domain/utils/transaction_timestamp.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../application/loan_reminder_scheduler.dart';
import '../../data/loan_provider.dart';
import '../../domain/loan_models.dart';

/// Sheet for creating a new outgoing loan or editing an existing one.
class LoanFormSheet extends ConsumerStatefulWidget {
  const LoanFormSheet({super.key, this.existing});

  final LoanDetails? existing;

  @override
  ConsumerState<LoanFormSheet> createState() => _LoanFormSheetState();
}

class _LoanFormSheetState extends ConsumerState<LoanFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _borrowerController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late DateTime _loanDate;
  DateTime? _dueDate;
  int? _sourceWalletId;

  bool _reminderEnabled = false;
  DateTime _reminderDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  LoanReminderRecurrence _recurrence = LoanReminderRecurrence.once;

  bool _isSaving = false;
  bool _loanDateChanged = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    if (existing != null) {
      final loan = existing.loan;
      _borrowerController.text = loan.borrowerName;
      _amountController.text = loan.amount.toString();
      _noteController.text = loan.note ?? '';
      _loanDate = loan.loanDate;
      _dueDate = loan.dueDate;
      _sourceWalletId = loan.sourceWalletId;
      _reminderEnabled = loan.reminderEnabled;
      _recurrence = existing.reminderRecurrence;
      if (loan.reminderDateTime != null) {
        final r = loan.reminderDateTime!.toLocal();
        _reminderDate = DateTime(r.year, r.month, r.day);
        _reminderTime = TimeOfDay(hour: r.hour, minute: r.minute);
      }
    } else {
      _loanDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _borrowerController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  DateTime get _combinedReminderDateTime => DateTime(
    _reminderDate.year,
    _reminderDate.month,
    _reminderDate.day,
    _reminderTime.hour,
    _reminderTime.minute,
  );

  Future<void> _pickLoanDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _loanDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _loanDate = picked;
      _loanDateChanged = true;
      if (_dueDate != null && _dueDate!.isBefore(picked)) {
        _dueDate = picked;
      }
    });
  }

  Future<void> _pickDueDate() async {
    final minDate = DateTime(_loanDate.year, _loanDate.month, _loanDate.day);
    final initial = _dueDate != null && !_dueDate!.isBefore(minDate)
        ? _dueDate!
        : minDate.add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: minDate,
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _dueDate = picked;
      if (!_reminderEnabled) {
        _reminderDate = picked;
      }
    });
  }

  Future<void> _pickReminderDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _reminderDate,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;
    setState(() => _reminderDate = picked);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked == null || !mounted) return;
    setState(() => _reminderTime = picked);
  }

  int _availableBalanceFor(WalletBalance wb) {
    final existing = widget.existing?.loan;
    if (existing != null && existing.sourceWalletId == wb.wallet.id) {
      return wb.balance + existing.amount;
    }
    return wb.balance;
  }

  Future<void> _submit(List<WalletBalance> walletBalances) async {
    if (!_formKey.currentState!.validate()) return;
    final borrower = _borrowerController.text.trim();
    final amount = int.tryParse(_amountController.text.trim());
    final walletId = _sourceWalletId;
    if (amount == null || amount <= 0 || walletId == null) return;

    final selectedWallet = walletBalances
        .where((wb) => wb.wallet.id == walletId)
        .firstOrNull;
    if (selectedWallet == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_isEditing ? 'Confirm Loan Update' : 'Confirm Loan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _FormSummaryRow('Borrower', borrower),
            _FormSummaryRow('Amount', PulseFormatter.rupiah(amount)),
            _FormSummaryRow('Source wallet', selectedWallet.wallet.name),
            if (_dueDate != null)
              _FormSummaryRow(
                'Due date',
                DateFormat('dd MMM yyyy').format(_dueDate!),
              ),
            if (_reminderEnabled)
              _FormSummaryRow(
                'Reminder',
                '${DateFormat('dd MMM, HH:mm').format(_combinedReminderDateTime)} · ${_recurrence.label}',
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      if (_reminderEnabled) {
        await AndroidLoanReminderScheduler.instance.requestPermissionIfNeeded();
      }

      final repo = ref.read(loanRepositoryProvider);
      final timestamp = !_isEditing || _loanDateChanged
          ? combineSelectedDateWithCurrentTime(_loanDate)
          : _loanDate;

      if (_isEditing) {
        await repo.updateLoan(
          loanId: widget.existing!.loan.id,
          borrowerName: borrower,
          amount: amount,
          sourceWalletId: walletId,
          loanDate: timestamp,
          dueDate: _dueDate,
          note: _noteController.text.trim(),
          reminderEnabled: _reminderEnabled,
          reminderDateTime: _reminderEnabled ? _combinedReminderDateTime : null,
          reminderRecurrence: _recurrence,
        );
      } else {
        await repo.createLoan(
          borrowerName: borrower,
          amount: amount,
          sourceWalletId: walletId,
          loanDate: timestamp,
          dueDate: _dueDate,
          note: _noteController.text.trim(),
          reminderEnabled: _reminderEnabled,
          reminderDateTime: _reminderEnabled ? _combinedReminderDateTime : null,
          reminderRecurrence: _recurrence,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        error
            .toString()
            .replaceFirst('Invalid argument(s): ', '')
            .replaceFirst('Bad state: ', ''),
        isError: true,
        title: 'Loan could not be saved',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final walletBalancesAsync = ref.watch(walletBalancesProvider);
    final walletBalances = walletBalancesAsync.maybeWhen(
      data: (items) => items
          .where(
            (wb) =>
                !wb.wallet.isArchived ||
                wb.wallet.id == widget.existing?.loan.sourceWalletId,
          )
          .toList(growable: false),
      orElse: () => const <WalletBalance>[],
    );

    if (_sourceWalletId == null && walletBalances.isNotEmpty) {
      _sourceWalletId = walletBalances.first.wallet.id;
    } else if (_sourceWalletId != null &&
        walletBalances.isNotEmpty &&
        !walletBalances.any((wb) => wb.wallet.id == _sourceWalletId)) {
      _sourceWalletId = walletBalances.first.wallet.id;
    }

    final selectedWalletBalance = walletBalances
        .where((wb) => wb.wallet.id == _sourceWalletId)
        .firstOrNull;
    final availableForSelected = selectedWalletBalance == null
        ? 0
        : _availableBalanceFor(selectedWalletBalance);
    final minAmount = widget.existing?.totalRepaid ?? 0;

    return KeyboardInsetPadding(
      child: Container(
        decoration: BoxDecoration(
          color: tokens.background,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(tokens.style.sheetRadius),
          ),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: tokens.line,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _isEditing ? 'Edit Loan' : 'New Loan',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: tokens.style.titleFontWeight,
                      color: tokens.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _borrowerController,
                    textCapitalization: TextCapitalization.words,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Borrower Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                      counterText: '',
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter borrower name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    initialValue: _sourceWalletId,
                    decoration: const InputDecoration(
                      labelText: 'Source Wallet',
                      prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                    ),
                    items: [
                      for (final wb in walletBalances)
                        DropdownMenuItem<int>(
                          value: wb.wallet.id,
                          child: Text(
                            '${wb.wallet.name} (${PulseFormatter.rupiah(_availableBalanceFor(wb))})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _isSaving
                        ? null
                        : (id) => setState(() => _sourceWalletId = id),
                    validator: (v) => v == null ? 'Select a wallet.' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Loan Amount (Rp)',
                      prefixText: 'Rp ',
                      helperText: selectedWalletBalance == null
                          ? null
                          : 'Available: ${PulseFormatter.rupiah(availableForSelected)}',
                    ),
                    validator: (value) {
                      final parsed = int.tryParse((value ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter an amount greater than zero.';
                      }
                      if (parsed < minAmount) {
                        return 'Cannot be less than repaid (${PulseFormatter.rupiah(minAmount)}).';
                      }
                      if (selectedWalletBalance != null &&
                          parsed > availableForSelected) {
                        return 'Exceeds wallet balance (${PulseFormatter.rupiah(availableForSelected)}).';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: _isSaving ? null : _pickLoanDate,
                          borderRadius: BorderRadius.circular(
                            tokens.dynamicControlRadius,
                          ),
                          child: InputDecorator(
                            decoration: const InputDecoration(
                              labelText: 'Loan Date',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                            ),
                            child: Text(
                              DateFormat('dd MMM yyyy').format(_loanDate),
                              style: TextStyle(color: tokens.ink, fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: _isSaving ? null : _pickDueDate,
                          borderRadius: BorderRadius.circular(
                            tokens.dynamicControlRadius,
                          ),
                          child: InputDecorator(
                            decoration: InputDecoration(
                              labelText: 'Due Date (opt.)',
                              suffixIcon: _dueDate == null
                                  ? null
                                  : IconButton(
                                      icon: const Icon(
                                        Icons.close_rounded,
                                        size: 16,
                                      ),
                                      onPressed: () =>
                                          setState(() => _dueDate = null),
                                    ),
                            ),
                            child: Text(
                              _dueDate == null
                                  ? 'None'
                                  : DateFormat('dd MMM yyyy').format(_dueDate!),
                              style: TextStyle(
                                color: _dueDate == null
                                    ? tokens.muted
                                    : tokens.ink,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (!(widget.existing?.isSettled ?? false))
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: tokens.insetDecoration(radius: 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.notifications_active_outlined,
                                size: 18,
                                color: tokens.primaryText,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Reminder',
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: tokens.ink,
                                  ),
                                ),
                              ),
                              Switch.adaptive(
                                value: _reminderEnabled,
                                onChanged: _isSaving
                                    ? null
                                    : (v) =>
                                          setState(() => _reminderEnabled = v),
                              ),
                            ],
                          ),
                          if (_reminderEnabled) ...[
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _pickReminderDate,
                                    icon: const Icon(
                                      Icons.event_outlined,
                                      size: 15,
                                    ),
                                    label: Text(
                                      DateFormat(
                                        'dd MMM yyyy',
                                      ).format(_reminderDate),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: _pickReminderTime,
                                    icon: const Icon(
                                      Icons.schedule_rounded,
                                      size: 15,
                                    ),
                                    label: Text(
                                      '${_reminderTime.hour.toString().padLeft(2, '0')}:${_reminderTime.minute.toString().padLeft(2, '0')}',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: [
                                for (final option
                                    in LoanReminderRecurrence.values)
                                  ChoiceChip(
                                    label: Text(option.label),
                                    selected: _recurrence == option,
                                    onSelected: (_) =>
                                        setState(() => _recurrence = option),
                                  ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _noteController,
                    maxLength: 200,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      prefixIcon: Icon(Icons.notes_rounded),
                      counterText: '',
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isSaving || walletBalances.isEmpty
                          ? null
                          : () => _submit(walletBalances),
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_isEditing ? 'Save Changes' : 'Create Loan'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FormSummaryRow extends StatelessWidget {
  const _FormSummaryRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: tokens.muted)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: tokens.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
