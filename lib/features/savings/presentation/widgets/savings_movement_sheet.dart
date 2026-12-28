import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/savings_provider.dart';
import '../../domain/savings_models.dart';

/// Modes supported by [SavingsMovementSheet].
enum SavingsSheetMode {
  /// Real wallet-to-wallet transfer: Ordinary Source Wallet -> Savings Wallet.
  addSavings,

  /// Real wallet-to-wallet withdrawal: Savings Wallet -> Ordinary Wallet.
  withdrawSavings,

  /// Allocates existing unallocated funds inside a Savings Wallet to a goal.
  allocateUnallocated,
}

/// Modal sheet for Add Savings (real wallet transfer: Source Wallet first, then
/// Destination Savings Wallet, optional Goal, summary & confirmation),
/// Withdraw Savings, and Unallocated Goal Allocation.
class SavingsMovementSheet extends ConsumerStatefulWidget {
  const SavingsMovementSheet({
    super.key,
    required this.mode,
    this.initialGoal,
    this.initialSavingsWalletId,
  });

  final SavingsSheetMode mode;
  final SavingsGoalDetails? initialGoal;
  final int? initialSavingsWalletId;

  @override
  ConsumerState<SavingsMovementSheet> createState() =>
      _SavingsMovementSheetState();
}

class _SavingsMovementSheetState extends ConsumerState<SavingsMovementSheet> {
  static final DateFormat _dateFormat = DateFormat('dd MMM yyyy');

  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime _date = DateTime.now();
  int? _sourceWalletId;
  int? _savingsWalletId;
  int? _selectedGoalId;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _savingsWalletId =
        widget.initialGoal?.goal.fundingWalletId ??
        widget.initialSavingsWalletId;
    _selectedGoalId = widget.initialGoal?.goal.id;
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

  String _walletTypeLabel(String type) => switch (type) {
    'bank' => 'Bank',
    'e_wallet' => 'E-Wallet',
    'other' => 'Other',
    _ => 'Cash',
  };

  Future<void> _submit({
    required int? resolvedOrdinaryWalletId,
    required int? resolvedSavingsWalletId,
    required int? resolvedGoalId,
  }) async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;

    setState(() => _isSaving = true);
    try {
      final repo = ref.read(savingsRepositoryProvider);

      switch (widget.mode) {
        case SavingsSheetMode.addSavings:
          if (resolvedOrdinaryWalletId == null ||
              resolvedSavingsWalletId == null) {
            throw ArgumentError(
              'Select both a source wallet and a destination Savings Wallet.',
            );
          }
          await repo.contributeTransfer(
            sourceWalletId: resolvedOrdinaryWalletId,
            destinationSavingsWalletId: resolvedSavingsWalletId,
            amount: amount,
            goalId: resolvedGoalId,
            movementDate: _date,
            note: _noteController.text,
          );

        case SavingsSheetMode.withdrawSavings:
          if (resolvedSavingsWalletId == null ||
              resolvedOrdinaryWalletId == null) {
            throw ArgumentError(
              'Select both a Savings Wallet and a destination wallet.',
            );
          }
          await repo.withdrawTransfer(
            sourceSavingsWalletId: resolvedSavingsWalletId,
            destinationWalletId: resolvedOrdinaryWalletId,
            amount: amount,
            goalId: resolvedGoalId,
            movementDate: _date,
            note: _noteController.text,
          );

        case SavingsSheetMode.allocateUnallocated:
          if (resolvedGoalId == null) {
            throw ArgumentError('Select a savings goal to allocate funds to.');
          }
          await repo.allocateUnallocatedToGoal(
            goalId: resolvedGoalId,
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
        title: widget.mode == SavingsSheetMode.withdrawSavings
            ? 'Withdrawal failed'
            : 'Savings failed',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final ordinaryWallets = ref
        .watch(activeOrdinaryWalletsProvider)
        .maybeWhen(data: (list) => list, orElse: () => const <WalletBalance>[]);
    final savingsWallets = ref
        .watch(activeSavingsWalletsProvider)
        .maybeWhen(data: (list) => list, orElse: () => const <WalletBalance>[]);
    final overview = ref
        .watch(savingsOverviewProvider)
        .maybeWhen(
          data: (data) => data,
          orElse: () => SavingsOverviewSummary.empty,
        );
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    // Resolve selections safely without mutating state during build.
    final resolvedOrdinaryId =
        (_sourceWalletId != null &&
            ordinaryWallets.any((w) => w.wallet.id == _sourceWalletId))
        ? _sourceWalletId
        : (ordinaryWallets.isNotEmpty ? ordinaryWallets.first.wallet.id : null);

    final resolvedSavingsId =
        (_savingsWalletId != null &&
            savingsWallets.any((w) => w.wallet.id == _savingsWalletId))
        ? _savingsWalletId
        : (savingsWallets.isNotEmpty ? savingsWallets.first.wallet.id : null);

    final goalsInSavingsWallet = resolvedSavingsId == null
        ? const <SavingsGoalDetails>[]
        : SavingsCalculator.activeGoalsForSavingsWallet(
            goals: overview.goals,
            savingsWalletId: resolvedSavingsId,
          );

    final int? resolvedGoalId =
        (_selectedGoalId != null &&
            goalsInSavingsWallet.any((g) => g.goal.id == _selectedGoalId))
        ? _selectedGoalId
        : (widget.mode == SavingsSheetMode.allocateUnallocated &&
                  goalsInSavingsWallet.isNotEmpty
              ? goalsInSavingsWallet.first.goal.id
              : null);

    WalletBalance? selectedOrdinaryWallet;
    for (final wb in ordinaryWallets) {
      if (wb.wallet.id == resolvedOrdinaryId) {
        selectedOrdinaryWallet = wb;
        break;
      }
    }

    SavingsWalletSummary? selectedSavingsSummary;
    for (final sw in overview.savingsWallets) {
      if (sw.wallet.id == resolvedSavingsId) {
        selectedSavingsSummary = sw;
        break;
      }
    }

    SavingsGoalDetails? selectedGoalDetails;
    if (resolvedGoalId != null) {
      for (final g in goalsInSavingsWallet) {
        if (g.goal.id == resolvedGoalId) {
          selectedGoalDetails = g;
          break;
        }
      }
    }

    final int maxAllowedAmount = switch (widget.mode) {
      SavingsSheetMode.addSavings => selectedOrdinaryWallet?.balance ?? 0,
      SavingsSheetMode.withdrawSavings =>
        selectedGoalDetails != null
            ? selectedGoalDetails.currentSaved
            : (selectedSavingsSummary?.unallocatedBalance ?? 0).clamp(
                0,
                1 << 60,
              ),
      SavingsSheetMode.allocateUnallocated =>
        (selectedSavingsSummary?.unallocatedBalance ?? 0).clamp(0, 1 << 60),
    };

    final enteredAmount = int.tryParse(_amountController.text.trim()) ?? 0;

    final title = switch (widget.mode) {
      SavingsSheetMode.addSavings => 'Add Savings',
      SavingsSheetMode.withdrawSavings => 'Withdraw Savings',
      SavingsSheetMode.allocateUnallocated => 'Allocate to Goal',
    };

    return Container(
      key: const ValueKey('savings-movement-sheet'),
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
                Text(switch (widget.mode) {
                  SavingsSheetMode.addSavings =>
                    'Transfer funds from an ordinary wallet into a Savings Wallet.',
                  SavingsSheetMode.withdrawSavings =>
                    'Transfer funds from a Savings Wallet back to an ordinary wallet.',
                  SavingsSheetMode.allocateUnallocated =>
                    'Assign existing unallocated savings inside this Savings Wallet to a goal.',
                }, style: TextStyle(fontSize: 12, color: tokens.muted)),
                const SizedBox(height: 18),

                // 1. REQUIRED ORDER FOR ADD SAVINGS: SOURCE WALLET FIRST.
                if (widget.mode == SavingsSheetMode.addSavings) ...[
                  _fieldLabel(tokens, '1. Source Wallet'),
                  const SizedBox(height: 8),
                  _buildOrdinaryWalletDropdown(
                    tokens: tokens,
                    wallets: ordinaryWallets,
                    selectedId: resolvedOrdinaryId,
                    key: const ValueKey('savings-source-wallet-dropdown'),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel(tokens, '2. Destination Savings Wallet'),
                  const SizedBox(height: 8),
                  _buildSavingsWalletDropdown(
                    tokens: tokens,
                    wallets: savingsWallets,
                    selectedId: resolvedSavingsId,
                    key: const ValueKey('savings-dest-wallet-dropdown'),
                  ),
                ] else if (widget.mode == SavingsSheetMode.withdrawSavings) ...[
                  _fieldLabel(tokens, 'From Savings Wallet'),
                  const SizedBox(height: 8),
                  _buildSavingsWalletDropdown(
                    tokens: tokens,
                    wallets: savingsWallets,
                    selectedId: resolvedSavingsId,
                    key: const ValueKey('savings-source-savings-dropdown'),
                  ),
                  const SizedBox(height: 14),
                  _fieldLabel(tokens, 'Destination Wallet'),
                  const SizedBox(height: 8),
                  _buildOrdinaryWalletDropdown(
                    tokens: tokens,
                    wallets: ordinaryWallets,
                    selectedId: resolvedOrdinaryId,
                    key: const ValueKey('savings-withdrawal-wallet-dropdown'),
                  ),
                ],

                // 3. OPTIONAL SAVINGS GOAL SELECTION (scoped to selected Savings Wallet).
                const SizedBox(height: 14),
                _fieldLabel(
                  tokens,
                  widget.mode == SavingsSheetMode.allocateUnallocated
                      ? 'Savings Goal'
                      : 'Savings Goal (Optional)',
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<int?>(
                  key: const ValueKey('savings-transfer-goal-dropdown'),
                  initialValue: resolvedGoalId,
                  isExpanded: true,
                  dropdownColor: tokens.surface,
                  decoration: _inputDecoration(
                    tokens,
                    prefixIcon: Icon(
                      Icons.flag_outlined,
                      size: 19,
                      color: tokens.muted,
                    ),
                  ),
                  items: [
                    if (widget.mode != SavingsSheetMode.allocateUnallocated)
                      DropdownMenuItem<int?>(
                        value: null,
                        child: Text(
                          widget.mode == SavingsSheetMode.withdrawSavings
                              ? 'Unallocated Savings (${PulseFormatter.rupiah((selectedSavingsSummary?.unallocatedBalance ?? 0).clamp(0, 1 << 60))})'
                              : 'Unallocated Savings (No specific goal)',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    for (final g in goalsInSavingsWallet)
                      DropdownMenuItem<int?>(
                        value: g.goal.id,
                        child: Text(
                          '${g.goal.name} · ${PulseFormatter.rupiah(g.currentSaved)} / '
                          '${PulseFormatter.rupiah(g.goal.targetAmount)}',
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                  ],
                  onChanged: _isSaving
                      ? null
                      : (value) => setState(() => _selectedGoalId = value),
                ),

                // 4. AMOUNT
                const SizedBox(height: 14),
                Row(
                  children: [
                    _fieldLabel(tokens, 'Transfer Amount'),
                    const Spacer(),
                    Text(
                      'Max: ${PulseFormatter.rupiah(maxAllowedAmount)}',
                      style: TextStyle(fontSize: 11, color: tokens.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('savings-movement-amount-field'),
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  onChanged: (_) => setState(() {}),
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                  decoration: _inputDecoration(
                    tokens,
                    prefixText: 'Rp ',
                    hintText: '0',
                  ),
                  validator: (value) {
                    final parsed = int.tryParse(value?.trim() ?? '');
                    if (parsed == null || parsed <= 0) {
                      return 'Enter a valid amount';
                    }
                    if (parsed > maxAllowedAmount) {
                      return 'Exceeds available balance (${PulseFormatter.rupiah(maxAllowedAmount)})';
                    }
                    return null;
                  },
                ),

                if (widget.mode != SavingsSheetMode.addSavings &&
                    maxAllowedAmount > 0) ...[
                  const SizedBox(height: 6),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        setState(() {
                          _amountController.text = maxAllowedAmount.toString();
                        });
                      },
                      child: Text(
                        'Use max (${PulseFormatter.rupiah(maxAllowedAmount)})',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: tokens.primaryText,
                        ),
                      ),
                    ),
                  ),
                ],

                // 5. DATE & NOTE
                const SizedBox(height: 12),
                _fieldLabel(tokens, 'Date'),
                const SizedBox(height: 8),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 13,
                    ),
                    decoration: tokens.insetDecoration(
                      radius: AppTheme.radiusControl,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          size: 17,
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

                const SizedBox(height: 12),
                _fieldLabel(tokens, 'Note (Optional)'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _noteController,
                  maxLength: 120,
                  decoration: _inputDecoration(
                    tokens,
                    hintText: 'Optional transfer note',
                  ),
                ),

                // 6. TRANSFER REVIEW SUMMARY
                if (selectedOrdinaryWallet != null &&
                    selectedSavingsSummary != null &&
                    widget.mode != SavingsSheetMode.allocateUnallocated) ...[
                  const SizedBox(height: 16),
                  Container(
                    key: const ValueKey('savings-transfer-summary-box'),
                    padding: const EdgeInsets.all(14),
                    decoration: tokens.raisedDecoration(
                      radius: AppTheme.radiusControl,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Transfer Summary',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: tokens.ink,
                          ),
                        ),
                        const SizedBox(height: 8),
                        _summaryRow(
                          tokens,
                          'From',
                          widget.mode == SavingsSheetMode.addSavings
                              ? selectedOrdinaryWallet.wallet.name
                              : selectedSavingsSummary.wallet.name,
                        ),
                        const SizedBox(height: 4),
                        _summaryRow(
                          tokens,
                          'To',
                          widget.mode == SavingsSheetMode.addSavings
                              ? selectedSavingsSummary.wallet.name
                              : selectedOrdinaryWallet.wallet.name,
                        ),
                        const SizedBox(height: 4),
                        _summaryRow(
                          tokens,
                          'Amount',
                          PulseFormatter.rupiah(enteredAmount),
                        ),
                        const SizedBox(height: 4),
                        _summaryRow(
                          tokens,
                          'Goal',
                          selectedGoalDetails?.goal.name ??
                              'Unallocated Savings',
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    key: const ValueKey('savings-movement-confirm-button'),
                    onPressed: _isSaving
                        ? null
                        : () => _submit(
                            resolvedOrdinaryWalletId: resolvedOrdinaryId,
                            resolvedSavingsWalletId: resolvedSavingsId,
                            resolvedGoalId: resolvedGoalId,
                          ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                          widget.mode == SavingsSheetMode.withdrawSavings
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
                            switch (widget.mode) {
                              SavingsSheetMode.addSavings =>
                                'Confirm Savings Transfer',
                              SavingsSheetMode.withdrawSavings =>
                                'Confirm Withdrawal',
                              SavingsSheetMode.allocateUnallocated =>
                                'Confirm Allocation',
                            },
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

  Widget _buildOrdinaryWalletDropdown({
    required PulseThemeTokens tokens,
    required List<WalletBalance> wallets,
    required int? selectedId,
    required Key key,
  }) {
    if (wallets.isEmpty) {
      return Text(
        'No active ordinary wallet available.',
        style: TextStyle(fontSize: 12, color: tokens.expense),
      );
    }
    return DropdownButtonFormField<int>(
      key: key,
      initialValue: selectedId,
      isExpanded: true,
      dropdownColor: tokens.surface,
      decoration: _inputDecoration(
        tokens,
        prefixIcon: Icon(
          Icons.account_balance_wallet_outlined,
          size: 19,
          color: tokens.muted,
        ),
      ),
      items: wallets
          .map(
            (wb) => DropdownMenuItem<int>(
              value: wb.wallet.id,
              child: Text(
                '${wb.wallet.name} (${_walletTypeLabel(wb.wallet.type)}) · '
                '${PulseFormatter.rupiah(wb.balance)}',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          )
          .toList(growable: false),
      onChanged: _isSaving
          ? null
          : (value) => setState(() => _sourceWalletId = value),
    );
  }

  Widget _buildSavingsWalletDropdown({
    required PulseThemeTokens tokens,
    required List<WalletBalance> wallets,
    required int? selectedId,
    required Key key,
  }) {
    if (wallets.isEmpty) {
      return Text(
        'No dedicated Savings Wallet found. Enable Savings Wallet under Profile → Wallets first.',
        style: TextStyle(fontSize: 12, color: tokens.expense),
      );
    }
    return DropdownButtonFormField<int>(
      key: key,
      initialValue: selectedId,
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
      items: wallets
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
          : (value) => setState(() {
              _savingsWalletId = value;
              _selectedGoalId = null;
            }),
    );
  }

  Widget _summaryRow(PulseThemeTokens tokens, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: tokens.muted)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.right,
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
    Widget? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      prefixText: prefixText,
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
