import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/keyboard_inset_padding.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../transactions/domain/utils/transaction_timestamp.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/loan_provider.dart';
import '../../domain/loan_models.dart';

/// Sheet for recording a new partial/full repayment or editing an existing one.
class LoanRepaymentSheet extends ConsumerStatefulWidget {
  const LoanRepaymentSheet({
    super.key,
    required this.details,
    this.existingRepayment,
  });

  final LoanDetails details;
  final LoanRepaymentEntry? existingRepayment;

  @override
  ConsumerState<LoanRepaymentSheet> createState() => _LoanRepaymentSheetState();
}

class _LoanRepaymentSheetState extends ConsumerState<LoanRepaymentSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late DateTime _repaymentDate;
  int? _destinationWalletId;
  bool _isSaving = false;
  bool _dateChanged = false;

  bool get _isEditing => widget.existingRepayment != null;

  int get _maxAllowedAmount {
    final existing = widget.existingRepayment;
    if (existing == null) return widget.details.outstandingAmount;
    return widget.details.outstandingAmount + existing.amount;
  }

  @override
  void initState() {
    super.initState();
    final existing = widget.existingRepayment;
    if (existing != null) {
      _amountController.text = existing.amount.toString();
      _noteController.text = existing.note ?? '';
      _repaymentDate = existing.repaymentDate;
      _destinationWalletId = existing.destinationWalletId;
    } else {
      _repaymentDate = DateTime.now();
      _destinationWalletId = widget.details.loan.sourceWalletId;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _repaymentDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _repaymentDate = picked;
      _dateChanged = true;
    });
  }

  Future<void> _submit(List<WalletEntry> wallets) async {
    if (!_formKey.currentState!.validate()) return;
    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;
    final walletId = _destinationWalletId;
    if (walletId == null) return;

    final walletName =
        wallets.where((w) => w.id == walletId).firstOrNull?.name ?? 'Wallet';
    final remainingAfter = _maxAllowedAmount - amount;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_isEditing ? 'Confirm Update' : 'Confirm Repayment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryRow('Borrower', widget.details.loan.borrowerName),
            _SummaryRow('Amount', PulseFormatter.rupiah(amount)),
            _SummaryRow('To wallet', walletName),
            _SummaryRow(
              'Remaining after',
              remainingAfter == 0
                  ? 'Rp 0 (Settled)'
                  : PulseFormatter.rupiah(remainingAfter),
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
      final repo = ref.read(loanRepositoryProvider);
      final timestamp = !_isEditing || _dateChanged
          ? combineSelectedDateWithCurrentTime(_repaymentDate)
          : _repaymentDate;

      if (_isEditing) {
        await repo.updateRepayment(
          repaymentId: widget.existingRepayment!.id,
          destinationWalletId: walletId,
          amount: amount,
          repaymentDate: timestamp,
          note: _noteController.text.trim(),
        );
      } else {
        await repo.recordRepayment(
          loanId: widget.details.loan.id,
          destinationWalletId: walletId,
          amount: amount,
          repaymentDate: timestamp,
          note: _noteController.text.trim(),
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
        title: 'Repayment failed',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final walletsAsync = ref.watch(walletsProvider);
    final wallets = walletsAsync.maybeWhen(
      data: (list) => list
          .where(
            (w) =>
                !w.isArchived ||
                w.id == widget.existingRepayment?.destinationWalletId,
          )
          .toList(growable: false),
      orElse: () => const <WalletEntry>[],
    );

    if (_destinationWalletId != null &&
        wallets.isNotEmpty &&
        !wallets.any((w) => w.id == _destinationWalletId)) {
      _destinationWalletId = wallets.first.id;
    }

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
                    _isEditing ? 'Edit Repayment' : 'Record Repayment',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: tokens.style.titleFontWeight,
                      color: tokens.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${widget.details.loan.borrowerName} · Remaining ${PulseFormatter.rupiah(_maxAllowedAmount)}',
                    style: TextStyle(fontSize: 12, color: tokens.muted),
                  ),
                  const SizedBox(height: 18),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Repayment Amount (Rp)',
                      prefixText: 'Rp ',
                      suffixIcon: TextButton(
                        onPressed: () {
                          _amountController.text = _maxAllowedAmount.toString();
                        },
                        child: const Text('Full'),
                      ),
                    ),
                    validator: (value) {
                      final parsed = int.tryParse((value ?? '').trim());
                      if (parsed == null || parsed <= 0) {
                        return 'Enter an amount greater than zero.';
                      }
                      if (parsed > _maxAllowedAmount) {
                        return 'Cannot exceed ${PulseFormatter.rupiah(_maxAllowedAmount)}.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<int>(
                    initialValue: _destinationWalletId,
                    decoration: const InputDecoration(
                      labelText: 'Destination Wallet',
                      prefixIcon: Icon(Icons.account_balance_wallet_outlined),
                    ),
                    items: [
                      for (final wallet in wallets)
                        DropdownMenuItem<int>(
                          value: wallet.id,
                          child: Text(wallet.name),
                        ),
                    ],
                    onChanged: _isSaving
                        ? null
                        : (id) => setState(() => _destinationWalletId = id),
                    validator: (v) =>
                        v == null ? 'Select a destination wallet.' : null,
                  ),
                  const SizedBox(height: 14),
                  InkWell(
                    onTap: _isSaving ? null : _pickDate,
                    borderRadius: BorderRadius.circular(
                      tokens.dynamicControlRadius,
                    ),
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: 'Repayment Date',
                        prefixIcon: Icon(Icons.calendar_today_outlined),
                      ),
                      child: Text(
                        DateFormat('dd MMM yyyy').format(_repaymentDate),
                        style: TextStyle(color: tokens.ink, fontSize: 14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _noteController,
                    maxLength: 160,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _isSaving || wallets.isEmpty
                          ? null
                          : () => _submit(wallets),
                      child: _isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _isEditing
                                  ? 'Save Repayment'
                                  : 'Record Repayment',
                            ),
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

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value);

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
