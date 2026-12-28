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

/// Modal bottom sheet to create or edit a Savings Goal associated with one
/// dedicated Savings Wallet (`isSavingsWallet == true`).
class SavingsGoalFormSheet extends ConsumerStatefulWidget {
  const SavingsGoalFormSheet({
    super.key,
    this.existingGoal,
    this.initialSavingsWalletId,
  });

  final SavingsGoalEntry? existingGoal;
  final int? initialSavingsWalletId;

  @override
  ConsumerState<SavingsGoalFormSheet> createState() =>
      _SavingsGoalFormSheetState();
}

class _SavingsGoalFormSheetState extends ConsumerState<SavingsGoalFormSheet> {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _targetController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _customPercentController = TextEditingController();

  int? _savingsWalletId;
  DateTime? _targetDate;
  bool _reminderEnabled = true;
  double _selectedPercentage = SavingsCalculator.defaultContributionPercentage;
  bool _isCustomPercentage = false;
  bool _isSaving = false;

  bool get _isEditing => widget.existingGoal != null;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingGoal;
    if (existing != null) {
      _nameController.text = existing.name;
      _targetController.text = existing.targetAmount.toString();
      _descriptionController.text = existing.description ?? '';
      _savingsWalletId = existing.fundingWalletId;
      _targetDate = existing.targetDate;
      _reminderEnabled = existing.reminderEnabled;
      _selectedPercentage = existing.contributionPercentage;
      final matchesPreset = SavingsCalculator.presetPercentages.any(
        (preset) => (preset - existing.contributionPercentage).abs() < 0.001,
      );
      _isCustomPercentage = !matchesPreset;
      if (_isCustomPercentage) {
        _customPercentController.text = _formatEditablePercent(
          existing.contributionPercentage,
        );
      }
    } else {
      _savingsWalletId = widget.initialSavingsWalletId;
    }
  }

  String _formatEditablePercent(double value) {
    final rounded = value.roundToDouble();
    if ((value - rounded).abs() < 0.001) {
      return rounded.toInt().toString();
    }
    return value.toStringAsFixed(1);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _descriptionController.dispose();
    _customPercentController.dispose();
    super.dispose();
  }

  Future<void> _pickTargetDate() async {
    final now = DateTime.now();
    final initial = _targetDate ?? now.add(const Duration(days: 90));
    final first = DateTime(now.year - 1, 1, 1);
    final selected = await showDatePicker(
      context: context,
      initialDate: initial.isBefore(first) ? now : initial,
      firstDate: first,
      lastDate: DateTime(now.year + 30, 12, 31),
      helpText: 'Select target date',
    );
    if (selected != null && mounted) {
      setState(() => _targetDate = selected);
    }
  }

  List<WalletBalance> _availableSavingsWallets(List<WalletBalance> balances) {
    final currentWalletId = widget.existingGoal?.fundingWalletId;
    return balances
        .where(
          (wb) =>
              (wb.wallet.isSavingsWallet && !wb.wallet.isArchived) ||
              wb.wallet.id == currentWalletId,
        )
        .toList(growable: false);
  }

  int? _resolveWalletId(List<WalletBalance> balances) {
    final available = _availableSavingsWallets(balances);
    final preferred = _savingsWalletId ?? widget.existingGoal?.fundingWalletId;
    if (preferred != null && available.any((wb) => wb.wallet.id == preferred)) {
      return preferred;
    }
    for (final wb in available) {
      if (wb.wallet.isSavingsWallet && !wb.wallet.isArchived) {
        return wb.wallet.id;
      }
    }
    return null;
  }

  double? _resolvePercentage() {
    if (!_isCustomPercentage) return _selectedPercentage;
    return double.tryParse(
      _customPercentController.text.trim().replaceAll(',', '.'),
    );
  }

  Future<void> _save() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final balances = ref
        .read(walletBalancesProvider)
        .maybeWhen(data: (items) => items, orElse: () => null);
    if (balances == null) {
      PulseToast.show(
        context,
        'Unable to load wallets. Please try again.',
        isError: true,
        title: 'Wallets unavailable',
      );
      return;
    }

    final walletId = _resolveWalletId(balances);
    if (walletId == null) {
      PulseToast.show(
        context,
        'Designate or create a Savings Wallet first.',
        isError: true,
        title: 'No Savings Wallet',
      );
      return;
    }

    final targetAmount = int.tryParse(_targetController.text.trim());
    if (targetAmount == null || targetAmount <= 0) return;

    final percentage = _resolvePercentage();
    if (percentage == null || percentage <= 0 || percentage > 100) {
      PulseToast.show(
        context,
        'Enter a savings percentage between 1% and 100%.',
        isError: true,
        title: 'Invalid percentage',
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(savingsRepositoryProvider);
      if (_isEditing) {
        await repo.updateGoal(
          goalId: widget.existingGoal!.id,
          name: _nameController.text,
          targetAmount: targetAmount,
          savingsWalletId: walletId,
          targetDate: _targetDate,
          description: _descriptionController.text,
          reminderEnabled: _reminderEnabled,
          contributionPercentage: percentage,
        );
      } else {
        await repo.createGoal(
          name: _nameController.text,
          targetAmount: targetAmount,
          savingsWalletId: walletId,
          targetDate: _targetDate,
          description: _descriptionController.text,
          reminderEnabled: _reminderEnabled,
          contributionPercentage: percentage,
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
        title: _isEditing ? 'Update failed' : 'Could not create goal',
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
                const SizedBox(height: 20),
                Text(
                  _isEditing ? 'Edit Savings Goal' : 'New Savings Goal',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Link this goal to a dedicated Savings Wallet.',
                  style: TextStyle(fontSize: 11.5, color: tokens.muted),
                ),
                const SizedBox(height: 18),

                _fieldLabel(tokens, 'Goal Name'),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('savings-goal-name-field'),
                  controller: _nameController,
                  textInputAction: TextInputAction.next,
                  maxLength: 80,
                  decoration: _inputDecoration(
                    tokens,
                    hintText: 'e.g. Emergency Fund, New Laptop',
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Goal name cannot be empty';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                _fieldLabel(tokens, 'Target Amount'),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('savings-goal-target-field'),
                  controller: _targetController,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                  decoration: _inputDecoration(
                    tokens,
                    hintText: '0',
                    prefixText: 'Rp ',
                  ),
                  validator: (value) {
                    final parsed = int.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid target amount';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                _fieldLabel(tokens, 'Savings Wallet'),
                const SizedBox(height: 8),
                _buildSavingsWalletDropdown(tokens, balancesAsync),
                const SizedBox(height: 16),

                _fieldLabel(tokens, 'Target Date (Optional)'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickTargetDate,
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusControl,
                        ),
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
                                Icons.event_outlined,
                                size: 18,
                                color: tokens.muted,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _targetDate == null
                                      ? 'No target date'
                                      : _dateFormat.format(_targetDate!),
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    color: _targetDate == null
                                        ? tokens.muted
                                        : tokens.ink,
                                    fontWeight: _targetDate == null
                                        ? FontWeight.w400
                                        : FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    if (_targetDate != null) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: 'Clear target date',
                        onPressed: () => setState(() => _targetDate = null),
                        icon: Icon(Icons.close_rounded, color: tokens.muted),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),

                _fieldLabel(tokens, 'Description (Optional)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  maxLength: 160,
                  maxLines: 2,
                  decoration: _inputDecoration(
                    tokens,
                    hintText: 'Short note about this goal',
                  ),
                ),
                const SizedBox(height: 16),

                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: tokens.raisedDecoration(
                    radius: AppTheme.radiusCard,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notifications_active_outlined,
                            size: 19,
                            color: tokens.primaryText,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Income Savings Reminder',
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w600,
                                    color: tokens.ink,
                                  ),
                                ),
                                Text(
                                  'Suggest transferring a share of new income',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: tokens.muted,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch.adaptive(
                            key: const ValueKey('savings-reminder-switch'),
                            value: _reminderEnabled,
                            activeTrackColor: tokens.primary,
                            onChanged: (value) =>
                                setState(() => _reminderEnabled = value),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Suggested Income Percentage',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: tokens.muted,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final preset
                              in SavingsCalculator.presetPercentages)
                            ChoiceChip(
                              key: ValueKey('percent-chip-${preset.toInt()}'),
                              label: Text('${preset.toInt()}%'),
                              selected:
                                  !_isCustomPercentage &&
                                  (_selectedPercentage - preset).abs() < 0.001,
                              selectedColor: tokens.primarySurface,
                              labelStyle: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color:
                                    !_isCustomPercentage &&
                                        (_selectedPercentage - preset).abs() <
                                            0.001
                                    ? tokens.primaryText
                                    : tokens.ink,
                              ),
                              onSelected: (_) {
                                setState(() {
                                  _isCustomPercentage = false;
                                  _selectedPercentage = preset;
                                });
                              },
                            ),
                          ChoiceChip(
                            key: const ValueKey('percent-chip-custom'),
                            label: const Text('Custom'),
                            selected: _isCustomPercentage,
                            selectedColor: tokens.primarySurface,
                            labelStyle: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _isCustomPercentage
                                  ? tokens.primaryText
                                  : tokens.ink,
                            ),
                            onSelected: (_) {
                              setState(() {
                                _isCustomPercentage = true;
                                if (_customPercentController.text
                                    .trim()
                                    .isEmpty) {
                                  _customPercentController.text =
                                      _formatEditablePercent(
                                        _selectedPercentage,
                                      );
                                }
                              });
                            },
                          ),
                        ],
                      ),
                      if (_isCustomPercentage) ...[
                        const SizedBox(height: 10),
                        TextFormField(
                          key: const ValueKey('savings-custom-percent-field'),
                          controller: _customPercentController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'[0-9.,]'),
                            ),
                          ],
                          decoration: _inputDecoration(
                            tokens,
                            hintText: 'e.g. 12.5',
                            suffixText: '%',
                          ),
                          validator: (value) {
                            if (!_isCustomPercentage) return null;
                            final parsed = double.tryParse(
                              (value ?? '').trim().replaceAll(',', '.'),
                            );
                            if (parsed == null || parsed <= 0 || parsed > 100) {
                              return 'Must be between 0.1% and 100%';
                            }
                            return null;
                          },
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    key: const ValueKey('savings-goal-save-button'),
                    onPressed: _isSaving ? null : _save,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tokens.primary,
                      foregroundColor: tokens.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          tokens.dynamicControlRadius,
                        ),
                      ),
                    ),
                    child: _isSaving
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: tokens.onPrimary,
                            ),
                          )
                        : Text(
                            _isEditing ? 'Save Changes' : 'Create Goal',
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

  Widget _buildSavingsWalletDropdown(
    PulseThemeTokens tokens,
    AsyncValue<List<WalletBalance>> balancesAsync,
  ) {
    return balancesAsync.when(
      loading: () => Container(
        height: 52,
        alignment: Alignment.center,
        decoration: tokens.insetDecoration(radius: AppTheme.radiusControl),
        child: const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, _) => Text(
        'Unable to load wallets.',
        style: TextStyle(fontSize: 12, color: tokens.expense),
      ),
      data: (balances) {
        final available = _availableSavingsWallets(balances);
        final selected = _resolveWalletId(balances);
        if (available.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: tokens.insetDecoration(radius: AppTheme.radiusControl),
            child: Text(
              'No Savings Wallet yet. Enable Savings Wallet on any wallet under Profile → Wallets.',
              style: TextStyle(fontSize: 12, color: tokens.muted),
            ),
          );
        }

        return DropdownButtonFormField<int>(
          key: const ValueKey('savings-goal-wallet-dropdown'),
          initialValue: selected,
          isExpanded: true,
          dropdownColor: tokens.surface,
          decoration: _inputDecoration(
            tokens,
            prefixIcon: Icon(
              Icons.savings_outlined,
              size: 19,
              color: tokens.income,
            ),
          ),
          items: available
              .map(
                (wb) => DropdownMenuItem<int>(
                  value: wb.wallet.id,
                  child: Text(
                    '${wb.wallet.name} · ${PulseFormatter.rupiah(wb.balance)}'
                    '${!wb.wallet.isSavingsWallet ? ' (Ordinary)' : ''}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              )
              .toList(growable: false),
          onChanged: _isSaving
              ? null
              : (value) => setState(() => _savingsWalletId = value),
          validator: (value) =>
              value == null ? 'Please select a Savings Wallet' : null,
        );
      },
    );
  }

  Widget _fieldLabel(PulseThemeTokens tokens, String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 12.5,
        fontWeight: FontWeight.w600,
        color: tokens.ink,
      ),
    );
  }

  InputDecoration _inputDecoration(
    PulseThemeTokens tokens, {
    String? hintText,
    String? prefixText,
    String? suffixText,
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixText: prefixText,
      suffixText: suffixText,
      prefixIcon: prefixIcon,
      counterText: '',
      filled: true,
      fillColor: tokens.surfaceInset,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
        borderSide: BorderSide.none,
      ),
    );
  }
}
