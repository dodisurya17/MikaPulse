import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../../core/database/app_database.dart';
import '../../data/wallet_provider.dart';

class WalletFormSheet extends ConsumerStatefulWidget {
  final WalletEntry? wallet;
  final int? currentBalance;
  final bool initialIsSavingsWallet;

  const WalletFormSheet({
    super.key,
    this.wallet,
    this.currentBalance,
    this.initialIsSavingsWallet = false,
  });

  @override
  ConsumerState<WalletFormSheet> createState() => _WalletFormSheetState();
}

class _WalletFormSheetState extends ConsumerState<WalletFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;

  late String _selectedType;
  late bool _isSavingsWallet;

  bool _isSaving = false;

  bool get _isEditing => widget.wallet != null;

  @override
  void initState() {
    super.initState();

    final wallet = widget.wallet;

    _nameController = TextEditingController(text: wallet?.name ?? '');

    _balanceController = TextEditingController(
      text: _isEditing
          ? widget.currentBalance?.toString() ??
                wallet!.initialBalance.toString()
          : '0',
    );

    _selectedType = wallet?.type ?? 'cash';
    _isSavingsWallet = wallet?.isSavingsWallet ?? widget.initialIsSavingsWallet;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  Future<void> _saveWallet() async {
    if (!_formKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final balance = int.tryParse(_balanceController.text.trim());

    if (balance == null) return;

    setState(() => _isSaving = true);

    try {
      final repository = ref.read(walletRepositoryProvider);

      if (_isEditing) {
        await repository.updateWallet(
          id: widget.wallet!.id,
          name: name,
          type: _selectedType,
          currentBalance: balance,
          isSavingsWallet: _isSavingsWallet,
        );
      } else {
        await repository.addWallet(
          name: name,
          type: _selectedType,
          initialBalance: balance,
          isSavingsWallet: _isSavingsWallet,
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
            .replaceFirst('Exception: ', '')
            .replaceFirst('Bad state: ', '')
            .replaceFirst('Invalid argument(s): ', ''),
        isError: true,
        title: 'Wallet could not be saved',
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return _WalletKeyboardInsetPadding(
      child: Container(
        decoration: BoxDecoration(
          color: tokens.background,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        ),
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(20, 13, 20, 24),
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

                const SizedBox(height: 22),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing ? 'Edit Wallet' : 'Add Wallet',
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w500,
                          color: tokens.ink,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: tokens.muted,
                    ),
                  ],
                ),

                const SizedBox(height: 5),

                Text(
                  _isEditing
                      ? 'Update your wallet information and balance.'
                      : 'Add a new account to manage your money.',
                  style: TextStyle(fontSize: 12, color: tokens.muted),
                ),

                const SizedBox(height: 24),

                _buildLabel('Wallet Name', tokens),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 50,
                  decoration: _inputDecoration(
                    tokens: tokens,
                    hint: 'Example: BCA, GoPay, Daily Cash',
                    prefixIcon: Icons.account_balance_wallet_outlined,
                  ).copyWith(counterText: ''),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Wallet name is required.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 18),

                _buildLabel('Wallet Type', tokens),

                const SizedBox(height: 8),

                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  dropdownColor: tokens.surface,
                  decoration: _inputDecoration(
                    tokens: tokens,
                    hint: 'Select wallet type',
                    prefixIcon: Icons.category_outlined,
                  ),
                  items: const [
                    DropdownMenuItem(value: 'cash', child: Text('Cash')),
                    DropdownMenuItem(
                      value: 'bank',
                      child: Text('Bank Account'),
                    ),
                    DropdownMenuItem(
                      value: 'e_wallet',
                      child: Text('E-Wallet'),
                    ),
                    DropdownMenuItem(value: 'other', child: Text('Other')),
                  ],
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _selectedType = value);
                          }
                        },
                ),

                const SizedBox(height: 18),

                _buildLabel(
                  _isEditing ? 'Current Balance' : 'Opening Balance',
                  tokens,
                ),

                const SizedBox(height: 8),

                TextFormField(
                  controller: _balanceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _inputDecoration(
                    tokens: tokens,
                    hint: '0',
                    prefixIcon: Icons.payments_outlined,
                  ).copyWith(prefixText: 'Rp '),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return _isEditing
                          ? 'Current balance is required.'
                          : 'Opening balance is required.';
                    }

                    final amount = int.tryParse(value.trim());

                    if (amount == null || amount < 0) {
                      return 'Enter a valid amount.';
                    }

                    return null;
                  },
                ),

                if (_isEditing) ...[
                  const SizedBox(height: 8),
                  Text(
                    'Changing this value adjusts the wallet balance while preserving existing transaction history.',
                    style: TextStyle(fontSize: 10, color: tokens.muted),
                  ),
                ],

                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: tokens.raisedDecoration(
                    radius: AppTheme.radiusControl,
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: tokens.iconWellDecoration(
                          fill: tokens.incomeSurface,
                          accentColor: tokens.income,
                          radius: 10,
                        ),
                        child: Icon(
                          Icons.savings_outlined,
                          size: 18,
                          color: tokens.iconWellForeground(tokens.income),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Savings Wallet',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: tokens.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Use this wallet for savings goals and contributions.',
                              style: TextStyle(
                                fontSize: 11,
                                color: tokens.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch.adaptive(
                        key: const ValueKey('wallet-savings-toggle'),
                        value: _isSavingsWallet,
                        activeTrackColor: tokens.income,
                        onChanged: _isSaving
                            ? null
                            : (value) =>
                                  setState(() => _isSavingsWallet = value),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveWallet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tokens.primarySurface,
                      foregroundColor: tokens.primaryText,
                      elevation: tokens.isDark ? 0 : 2,
                      shadowColor: tokens.shadowDark.withValues(alpha: 0.42),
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
                              color: tokens.primaryText,
                            ),
                          )
                        : Text(
                            _isEditing ? 'Save Changes' : 'Create Wallet',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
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

  Widget _buildLabel(String label, PulseThemeTokens tokens) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: tokens.ink,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required PulseThemeTokens tokens,
    required String hint,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: tokens.muted),
      prefixIcon: Icon(prefixIcon, size: 20, color: tokens.muted),
      filled: true,
      fillColor: tokens.surfaceInset,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: tokens.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: tokens.primaryText, width: 1.3),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: tokens.expense),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: tokens.expense, width: 1.3),
      ),
    );
  }
}

/// Keeps keyboard inset updates local to this widget.
class _WalletKeyboardInsetPadding extends StatelessWidget {
  const _WalletKeyboardInsetPadding({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: keyboardInset),
      child: child,
    );
  }
}
