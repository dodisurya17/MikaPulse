import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/savings_provider.dart';
import '../../domain/savings_models.dart';

/// Modal sheet for recording a manual savings contribution, recording a
/// savings withdrawal, or editing an existing non-voided savings entry.
class SavingsMovementSheet extends ConsumerStatefulWidget {
  const SavingsMovementSheet({
    super.key,
    required this.details,
    required this.movementType,
    this.existingMovement,
  });

  final SavingsGoalDetails details;
  final SavingsMovementType movementType;
  final SavingsMovementEntry? existingMovement;

  @override
  ConsumerState<SavingsMovementSheet> createState() =>
      _SavingsMovementSheetState();
}

class _SavingsMovementSheetState extends ConsumerState<SavingsMovementSheet> {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  late DateTime _date;
  int? _selectedWalletId;
  bool _isSaving = false;

  bool get _isEditing => widget.existingMovement != null;
  bool get _isWithdrawal =>
      widget.movementType == SavingsMovementType.withdrawal;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingMovement;
    if (existing != null) {
      _amountController.text = existing.amount.toString();
      _noteController.text = existing.note ?? '';
      _date = existing.movementDate;
      _selectedWalletId = existing.walletId;
    } else {
      _date = DateTime.now();
      _selectedWalletId = widget.details.goal.fundingWalletId;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final selected = await showDatePicker(
      context: context,
      initialDate: _date.isAfter(now) ? now : _date,
      firstDate: DateTime(2020),
      lastDate: now,
    );
    if (selected != null && mounted) {
      setState(() => _date = selected);
    }
  }

  Future<void> _submit() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;

    final walletId = _selectedWalletId ?? widget.details.goal.fundingWalletId;
    setState(() => _isSaving = true);

    try {
      final repo = ref.read(savingsRepositoryProvider);
      if (_isEditing) {
        await repo.updateMovement(
          movementId: widget.existingMovement!.id,
          amount: amount,
          walletId: walletId,
          movementDate: _date,
          note: _noteController.text,
        );
      } else if (_isWithdrawal) {
        await repo.withdraw(
          goalId: widget.details.goal.id,
          destinationWalletId: walletId,
          amount: amount,
          movementDate: _date,
          note: _noteController.text,
        );
      } else {
        await repo.contribute(
          goalId: widget.details.goal.id,
          amount: amount,
          movementDate: _date,
          note: _noteController.text,
        );
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      final message = error
          .toString()
          .replaceFirst('Invalid argument(s): ', '')
          .replaceFirst('Bad state: ', '');
      PulseToast.show(
        context,
        message,
        isError: true,
        title: _isWithdrawal ? 'Withdrawal failed' : 'Contribution failed',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final balancesAsync = ref.watch(walletBalancesProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final wallets = balancesAsync.maybeWhen(
      data: (list) => list,
      orElse: () => const <WalletBalance>[],
    );

    final fundingWallet = wallets.where(
      (wb) => wb.wallet.id == widget.details.goal.fundingWalletId,
    );
    final fundingWalletBalance = fundingWallet.isNotEmpty
        ? fundingWallet.first
        : null;

    final selectableWallets = wallets
        .where(
          (wb) =>
              !wb.wallet.isArchived ||
              wb.wallet.id == _selectedWalletId ||
              wb.wallet.id == widget.details.goal.fundingWalletId,
        )
        .toList(growable: false);

    final maxWithdrawable = _isEditing && _isWithdrawal
        ? widget.details.currentSaved + widget.existingMovement!.amount
        : widget.details.currentSaved;

    final title = _isEditing
        ? (_isWithdrawal ? 'Edit Withdrawal' : 'Edit Contribution')
        : (_isWithdrawal ? 'Withdraw Savings' : 'Add Savings');

    return Container(
      decoration: BoxDecoration(
        color: tokens.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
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
                  title,
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _isWithdrawal
                      ? 'Available in "${widget.details.goal.name}": '
                            '${PulseFormatter.rupiah(maxWithdrawable)}'
                      : fundingWalletBalance != null
                      ? 'Funding wallet: ${fundingWalletBalance.wallet.name} · '
                            '${PulseFormatter.rupiah(fundingWalletBalance.balance)} available'
                      : 'Tracked internal allocation (not a bank transfer)',
                  style: TextStyle(fontSize: 12, color: tokens.muted),
                ),
                const SizedBox(height: 18),

                Text(
                  'Amount',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('savings-movement-amount-field'),
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    hintText: '0',
                    filled: true,
                    fillColor: tokens.surfaceInset,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        tokens.dynamicControlRadius,
                      ),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    final parsed = int.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid amount';
                    }
                    if (_isWithdrawal && parsed > maxWithdrawable) {
                      return 'Exceeds saved balance (${PulseFormatter.rupiah(maxWithdrawable)})';
                    }
                    return null;
                  },
                ),

                if (_isWithdrawal && !_isEditing && maxWithdrawable > 0) ...[
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        _amountController.text = maxWithdrawable.toString();
                      },
                      child: Text(
                        'Withdraw all (${PulseFormatter.rupiah(maxWithdrawable)})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tokens.primaryText,
                        ),
                      ),
                    ),
                  ),
                ],

                if (_isWithdrawal && selectableWallets.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Destination Wallet',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: tokens.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    key: const ValueKey('savings-withdrawal-wallet-dropdown'),
                    initialValue:
                        selectableWallets.any(
                          (w) => w.wallet.id == _selectedWalletId,
                        )
                        ? _selectedWalletId
                        : selectableWallets.first.wallet.id,
                    isExpanded: true,
                    dropdownColor: tokens.surface,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: tokens.surfaceInset,
                      prefixIcon: Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 19,
                        color: tokens.muted,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          tokens.dynamicControlRadius,
                        ),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: selectableWallets
                        .map(
                          (wb) => DropdownMenuItem<int>(
                            value: wb.wallet.id,
                            child: Text(
                              '${wb.wallet.name} · ${PulseFormatter.rupiah(wb.balance)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: _isSaving
                        ? null
                        : (value) => setState(() => _selectedWalletId = value),
                  ),
                ],

                const SizedBox(height: 14),
                Text(
                  'Date',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: tokens.insetDecoration(
                      radius: AppTheme.radiusControl,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 18,
                          color: tokens.muted,
                        ),
                        const SizedBox(width: 10),
                        Text(
                          _dateFormat.format(_date),
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: tokens.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 14),
                Text(
                  'Note (Optional)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _noteController,
                  maxLength: 120,
                  decoration: InputDecoration(
                    hintText: _isWithdrawal
                        ? 'Reason for withdrawal'
                        : 'Optional note',
                    counterText: '',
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

                const SizedBox(height: 12),
                Text(
                  _isWithdrawal
                      ? 'Returns allocated savings back to your wallet without counting as ordinary income.'
                      : 'Allocates funds from your wallet to this goal without counting as ordinary expenses.',
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
                const SizedBox(height: 18),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    key: const ValueKey('savings-movement-confirm-button'),
                    onPressed: _isSaving ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _isWithdrawal
                          ? tokens.warning
                          : tokens.income,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          tokens.dynamicControlRadius,
                        ),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(
                            _isEditing
                                ? 'Save Changes'
                                : (_isWithdrawal
                                      ? 'Confirm Withdrawal'
                                      : 'Confirm Contribution'),
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
