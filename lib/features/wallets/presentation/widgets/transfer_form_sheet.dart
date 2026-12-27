import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/wallet_provider.dart';

class TransferFormSheet extends ConsumerStatefulWidget {
  final List<WalletEntry> wallets;
  final TransferEntry? transfer;

  const TransferFormSheet({super.key, required this.wallets, this.transfer});

  @override
  ConsumerState<TransferFormSheet> createState() => _TransferFormSheetState();
}

class _TransferFormSheetState extends ConsumerState<TransferFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  int? _sourceWalletId;
  int? _destinationWalletId;
  late DateTime _transferDate;
  bool _isSaving = false;
  String? _errorMessage;

  bool get _isEditing => widget.transfer != null;

  @override
  void initState() {
    super.initState();
    final transfer = widget.transfer;
    _sourceWalletId =
        transfer?.sourceWalletId ??
        (widget.wallets.isNotEmpty ? widget.wallets.first.id : null);
    _destinationWalletId =
        transfer?.destinationWalletId ??
        (widget.wallets.length > 1 ? widget.wallets[1].id : null);

    if (transfer != null) {
      _amountController.text = transfer.amount.toString();
      _noteController.text = transfer.note ?? '';
      _transferDate = transfer.transferDate;
    } else {
      _transferDate = DateTime.now();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _transferDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(
              context,
            ).colorScheme.copyWith(primary: context.pulseTheme.primaryText),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && mounted) {
      setState(() => _transferDate = selectedDate);
    }
  }

  Future<void> _saveTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    final strings = ref.read(appStringsProvider);

    if (_sourceWalletId == null || _destinationWalletId == null) {
      setState(() {
        _errorMessage = strings.isId
            ? 'Silakan pilih kedua dompet.'
            : 'Please select both wallets.';
      });
      return;
    }

    if (_sourceWalletId == _destinationWalletId) {
      setState(() {
        _errorMessage = strings.isId
            ? 'Dompet asal dan tujuan harus berbeda.'
            : 'Source and destination must be different.';
      });
      return;
    }

    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _errorMessage = strings.amountRequiredError);
      return;
    }

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final repository = ref.read(transferRepositoryProvider);
      final note = _noteController.text.trim();

      if (_isEditing) {
        await repository.updateTransfer(
          id: widget.transfer!.id,
          sourceWalletId: _sourceWalletId!,
          destinationWalletId: _destinationWalletId!,
          amount: amount,
          transferDate: _transferDate,
          note: note.isEmpty ? null : note,
        );
      } else {
        await repository.addTransfer(
          sourceWalletId: _sourceWalletId!,
          destinationWalletId: _destinationWalletId!,
          amount: amount,
          transferDate: _transferDate,
          note: note.isEmpty ? null : note,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      final message = error.toString().replaceFirst('Exception: ', '');
      setState(() => _errorMessage = message);
      PulseToast.show(
        context,
        message,
        isError: true,
        title: strings.actionFailedTitle,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  InputDecoration _inputDecoration({
    required String label,
    String? hint,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: prefixIcon,
      filled: true,
      fillColor: context.pulseTheme.background,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: context.pulseTheme.primaryText,
          width: 1.3,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: context.pulseTheme.expense),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: context.pulseTheme.expense, width: 1.3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      decoration: BoxDecoration(
        color: context.pulseTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: context.pulseTheme.shadowDark.withValues(alpha: 0.38),
            offset: const Offset(0, -5),
            blurRadius: 18,
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: _TransferKeyboardInsetScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: context.pulseTheme.line,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Text(
                  _isEditing
                      ? (strings.isId ? 'Ubah Transfer' : 'Edit Transfer')
                      : strings.transferMoney,
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w500,
                    color: context.pulseTheme.ink,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  strings.isId
                      ? 'Pindahkan saldo antar dompet Anda.'
                      : 'Move money between your wallets.',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.pulseTheme.muted,
                  ),
                ),
                const SizedBox(height: 25),
                if (widget.wallets.length < 2)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: context.pulseTheme.primarySurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      strings.isId
                          ? 'Anda membutuhkan minimal dua dompet aktif untuk melakukan transfer.'
                          : 'You need at least two active wallets to make a transfer.',
                      style: TextStyle(
                        fontSize: 12,
                        color: context.pulseTheme.primaryText,
                      ),
                    ),
                  )
                else ...[
                  DropdownButtonFormField<int>(
                    initialValue: _sourceWalletId,
                    decoration: _inputDecoration(
                      label: strings.sourceWallet,
                      prefixIcon: const Icon(
                        Icons.account_balance_wallet_outlined,
                      ),
                    ),
                    items: widget.wallets.map((wallet) {
                      return DropdownMenuItem<int>(
                        value: wallet.id,
                        child: Text(
                          '${wallet.name} · ${strings.walletTypeLabel(wallet.type)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() {
                              _sourceWalletId = value;
                              if (_destinationWalletId == value) {
                                _destinationWalletId = widget.wallets
                                    .where((wallet) => wallet.id != value)
                                    .first
                                    .id;
                              }
                            });
                          },
                    validator: (value) {
                      if (value == null) return strings.walletRequiredError;
                      return null;
                    },
                  ),
                  const SizedBox(height: 13),
                  Center(
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: context.pulseTheme.primarySurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.south_rounded,
                        color: context.pulseTheme.primaryText,
                      ),
                    ),
                  ),
                  const SizedBox(height: 13),
                  DropdownButtonFormField<int>(
                    initialValue: _destinationWalletId,
                    decoration: _inputDecoration(
                      label: strings.destinationWallet,
                      prefixIcon: const Icon(
                        Icons.account_balance_wallet_outlined,
                      ),
                    ),
                    items: widget.wallets
                        .where((wallet) => wallet.id != _sourceWalletId)
                        .map((wallet) {
                          return DropdownMenuItem<int>(
                            value: wallet.id,
                            child: Text(
                              '${wallet.name} · ${strings.walletTypeLabel(wallet.type)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        })
                        .toList(),
                    onChanged: _isSaving
                        ? null
                        : (value) =>
                              setState(() => _destinationWalletId = value),
                    validator: (value) {
                      if (value == null) return strings.walletRequiredError;
                      if (value == _sourceWalletId) {
                        return strings.isId
                            ? 'Pilih dompet tujuan yang berbeda.'
                            : 'Choose a different wallet.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _amountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: _inputDecoration(
                      label: strings.amountLabel,
                      hint: strings.amountHint,
                      prefixIcon: const Icon(Icons.payments_outlined),
                    ),
                    validator: (value) {
                      final amount = int.tryParse(value?.trim() ?? '');
                      if (amount == null || amount <= 0) {
                        return strings.amountRequiredError;
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    strings.isId ? 'Tanggal Transfer' : 'Transfer Date',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: context.pulseTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  InkWell(
                    onTap: _isSaving ? null : _selectDate,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: context.pulseTheme.background,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 19,
                            color: context.pulseTheme.muted,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              strings.formatShortDate(_transferDate),
                              style: TextStyle(
                                fontSize: 13,
                                color: context.pulseTheme.ink,
                              ),
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: context.pulseTheme.muted,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _noteController,
                    maxLines: 3,
                    maxLength: 200,
                    decoration:
                        _inputDecoration(
                          label: strings.noteOptionalLabel,
                          hint: strings.noteHint,
                          prefixIcon: const Icon(Icons.notes_rounded),
                        ).copyWith(
                          prefixIcon: const Padding(
                            padding: EdgeInsets.only(bottom: 42),
                            child: Icon(Icons.notes_rounded),
                          ),
                          alignLabelWithHint: true,
                        ),
                  ),
                  if (_errorMessage != null) ...[
                    const SizedBox(height: 8),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: context.pulseTheme.expenseSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: TextStyle(
                          color: context.pulseTheme.expense,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _isSaving || widget.wallets.length < 2
                          ? null
                          : _saveTransfer,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: context.pulseTheme.primarySurface,
                        foregroundColor: context.pulseTheme.primaryText,
                        disabledBackgroundColor: context.pulseTheme.line,
                        elevation: 2,
                        shadowColor: context.pulseTheme.shadowDark.withValues(
                          alpha: 0.42,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: _isSaving
                          ? SizedBox(
                              width: 21,
                              height: 21,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: context.pulseTheme.primaryText,
                              ),
                            )
                          : Text(
                              _isEditing ? strings.save : strings.confirm,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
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
}

class _TransferKeyboardInsetScrollView extends StatelessWidget {
  const _TransferKeyboardInsetScrollView({
    required this.padding,
    required this.child,
  });

  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SingleChildScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: padding.copyWith(bottom: padding.bottom + bottomInset),
      child: child,
    );
  }
}
