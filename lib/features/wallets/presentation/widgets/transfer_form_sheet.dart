import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../../core/database/app_database.dart';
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

  String _walletTypeLabel(String type) {
    switch (type) {
      case 'cash':
        return 'Cash';
      case 'bank':
        return 'Bank Account';
      case 'e_wallet':
        return 'E-Wallet';
      default:
        return 'Other';
    }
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
            ).colorScheme.copyWith(primary: AppTheme.primary),
          ),
          child: child!,
        );
      },
    );

    if (selectedDate != null && mounted) {
      setState(() {
        _transferDate = selectedDate;
      });
    }
  }

  Future<void> _saveTransfer() async {
    if (!_formKey.currentState!.validate()) return;

    if (_sourceWalletId == null || _destinationWalletId == null) {
      setState(() {
        _errorMessage = 'Please select both wallets.';
      });
      return;
    }

    if (_sourceWalletId == _destinationWalletId) {
      setState(() {
        _errorMessage = 'Source and destination must be different.';
      });
      return;
    }

    final amount = int.tryParse(_amountController.text.trim());

    if (amount == null || amount <= 0) {
      setState(() {
        _errorMessage = 'Enter a valid transfer amount.';
      });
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
      setState(() {
        _errorMessage = message;
      });
      PulseToast.show(
        context,
        message,
        isError: true,
        title: 'Transfer could not be saved',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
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
      fillColor: AppTheme.background,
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
        borderSide: const BorderSide(color: AppTheme.primary, width: 1.3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.expense),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppTheme.expense, width: 1.3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The inset dependency is isolated in the scroll view wrapper.
    // The form subtree keeps the same widget instance during keyboard animation.
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowDark.withValues(alpha: 0.38),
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
                      color: AppTheme.line,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                Text(
                  _isEditing ? 'Edit Transfer' : 'New Transfer',
                  style: const TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Move money between your wallets.',
                  style: TextStyle(fontSize: 12, color: AppTheme.muted),
                ),

                const SizedBox(height: 25),

                if (widget.wallets.length < 2)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.primarySurface,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      'You need at least two active wallets to make a transfer.',
                      style: TextStyle(fontSize: 12, color: AppTheme.primary),
                    ),
                  )
                else ...[
                  DropdownButtonFormField<int>(
                    initialValue: _sourceWalletId,
                    decoration: _inputDecoration(
                      label: 'From Wallet',
                      prefixIcon: const Icon(
                        Icons.account_balance_wallet_outlined,
                      ),
                    ),
                    items: widget.wallets.map((wallet) {
                      return DropdownMenuItem<int>(
                        value: wallet.id,
                        child: Text(
                          '${wallet.name} · ${_walletTypeLabel(wallet.type)}',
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
                      if (value == null) {
                        return 'Select a source wallet.';
                      }
                      return null;
                    },
                  ),

                  const SizedBox(height: 13),

                  Center(
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: AppTheme.primarySurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.south_rounded,
                        color: AppTheme.primary,
                      ),
                    ),
                  ),

                  const SizedBox(height: 13),

                  DropdownButtonFormField<int>(
                    initialValue: _destinationWalletId,
                    decoration: _inputDecoration(
                      label: 'To Wallet',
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
                              '${wallet.name} · ${_walletTypeLabel(wallet.type)}',
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        })
                        .toList(),
                    onChanged: _isSaving
                        ? null
                        : (value) {
                            setState(() {
                              _destinationWalletId = value;
                            });
                          },
                    validator: (value) {
                      if (value == null) {
                        return 'Select a destination wallet.';
                      }
                      if (value == _sourceWalletId) {
                        return 'Choose a different wallet.';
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
                      label: 'Transfer Amount',
                      hint: 'Enter amount',
                      prefixIcon: const Icon(Icons.payments_outlined),
                    ),
                    validator: (value) {
                      final amount = int.tryParse(value?.trim() ?? '');

                      if (amount == null || amount <= 0) {
                        return 'Enter an amount greater than zero.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  const Text(
                    'Transfer Date',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.ink,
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
                        color: AppTheme.background,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 19,
                            color: AppTheme.muted,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              DateFormat(
                                'dd MMMM yyyy',
                                'en_US',
                              ).format(_transferDate),
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.ink,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.keyboard_arrow_down_rounded,
                            color: AppTheme.muted,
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
                          label: 'Note (Optional)',
                          hint: 'What is this transfer for?',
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
                        color: AppTheme.expenseSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(
                          color: AppTheme.expense,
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
                        backgroundColor: AppTheme.primarySurface,
                        foregroundColor: AppTheme.primary,
                        disabledBackgroundColor: AppTheme.line,
                        elevation: 2,
                        shadowColor: AppTheme.shadowDark.withValues(
                          alpha: 0.42,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: _isSaving
                          ? const SizedBox(
                              width: 21,
                              height: 21,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppTheme.primary,
                              ),
                            )
                          : Text(
                              _isEditing ? 'Save Changes' : 'Confirm Transfer',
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

/// Rebuilds only the scroll view when keyboard insets change.
/// The Form child is kept as the same widget configuration.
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
