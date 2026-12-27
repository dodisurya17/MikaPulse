import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/wallet_provider.dart';

class WalletFormSheet extends ConsumerStatefulWidget {
  final WalletEntry? wallet;
  final int? currentBalance;

  const WalletFormSheet({super.key, this.wallet, this.currentBalance});

  @override
  ConsumerState<WalletFormSheet> createState() => _WalletFormSheetState();
}

class _WalletFormSheetState extends ConsumerState<WalletFormSheet> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late String _selectedType;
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
        );
      } else {
        await repository.addWallet(
          name: name,
          type: _selectedType,
          initialBalance: balance,
        );
      }

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      final strings = ref.read(appStringsProvider);
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: strings.walletActionFailedTitle,
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return _WalletKeyboardInsetPadding(
      child: Container(
        decoration: BoxDecoration(
          color: context.pulseTheme.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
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
                      color: context.pulseTheme.line,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _isEditing ? strings.editWallet : strings.addWallet,
                        style: TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w500,
                          color: context.pulseTheme.ink,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _isSaving
                          ? null
                          : () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                      color: context.pulseTheme.muted,
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  _isEditing
                      ? (strings.isId
                            ? 'Perbarui informasi dan saldo dompet Anda.'
                            : 'Update your wallet information and balance.')
                      : (strings.isId
                            ? 'Tambahkan akun baru untuk mengelola uang Anda.'
                            : 'Add a new account to manage your money.'),
                  style: TextStyle(
                    fontSize: 12,
                    color: context.pulseTheme.muted,
                  ),
                ),
                const SizedBox(height: 24),
                _buildLabel(strings.walletNameLabel),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _nameController,
                  textCapitalization: TextCapitalization.words,
                  maxLength: 50,
                  decoration: _inputDecoration(
                    hint: strings.isId
                        ? 'Contoh: BCA, GoPay, Tunai Harian'
                        : 'Example: BCA, GoPay, Daily Cash',
                    prefixIcon: Icons.account_balance_wallet_outlined,
                  ).copyWith(counterText: ''),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return strings.isId
                          ? 'Nama dompet wajib diisi.'
                          : 'Wallet name is required.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 18),
                _buildLabel(strings.walletType),
                const SizedBox(height: 8),
                DropdownButtonFormField<String>(
                  initialValue: _selectedType,
                  decoration: _inputDecoration(
                    hint: strings.walletType,
                    prefixIcon: Icons.category_outlined,
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'cash',
                      child: Text(strings.walletTypeLabel('cash')),
                    ),
                    DropdownMenuItem(
                      value: 'bank',
                      child: Text(strings.walletTypeLabel('bank')),
                    ),
                    DropdownMenuItem(
                      value: 'e_wallet',
                      child: Text(strings.walletTypeLabel('ewallet')),
                    ),
                    DropdownMenuItem(
                      value: 'other',
                      child: Text(strings.walletTypeLabel('other')),
                    ),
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
                  _isEditing ? strings.currentBalance : strings.initialBalance,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _balanceController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: _inputDecoration(
                    hint: '0',
                    prefixIcon: Icons.payments_outlined,
                  ).copyWith(prefixText: 'Rp '),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return strings.isId
                          ? 'Nominal saldo wajib diisi.'
                          : 'Balance is required.';
                    }
                    final amount = int.tryParse(value.trim());
                    if (amount == null || amount < 0) {
                      return strings.isId
                          ? 'Masukkan nominal yang valid.'
                          : 'Enter a valid amount.';
                    }
                    return null;
                  },
                ),
                if (_isEditing) ...[
                  const SizedBox(height: 8),
                  Text(
                    strings.isId
                        ? 'Mengubah nilai ini menyesuaikan saldo dompet tanpa menghapus riwayat transaksi.'
                        : 'Changing this value adjusts the wallet balance while preserving existing transaction history.',
                    style: TextStyle(
                      fontSize: 10,
                      color: context.pulseTheme.muted,
                    ),
                  ),
                ],
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveWallet,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.pulseTheme.primarySurface,
                      foregroundColor: context.pulseTheme.primaryText,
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
                            _isEditing ? strings.save : strings.addWallet,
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

  Widget _buildLabel(String label) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: context.pulseTheme.ink,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(fontSize: 12, color: context.pulseTheme.muted),
      prefixIcon: Icon(prefixIcon, size: 20, color: context.pulseTheme.muted),
      filled: true,
      fillColor: context.pulseTheme.surfaceInset,
      contentPadding: const EdgeInsets.symmetric(horizontal: 15, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: context.pulseTheme.line),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(
          color: context.pulseTheme.primaryText,
          width: 1.3,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: context.pulseTheme.expense),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: context.pulseTheme.expense, width: 1.3),
      ),
    );
  }
}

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
