import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/savings_provider.dart';
import '../../data/savings_repository.dart';
import '../../domain/savings_models.dart';

/// Result returned when [IncomeSavingsReminderSheet] closes.
enum IncomeSavingsReminderOutcome { contributed, skipped }

/// Contextual bottom sheet shown ONLY after a new ordinary income transaction
/// commits.
///
/// - When income lands in an ordinary wallet: suggests a real wallet-to-wallet
///   transfer from that wallet to a selected dedicated Savings Wallet (and
///   optional goal inside that wallet).
/// - When income lands directly in a Savings Wallet: suggests allocating part
///   of the new unallocated balance to a goal WITHOUT creating a redundant
///   wallet transfer.
///
/// Never moves funds automatically — requires explicit user confirmation.
class IncomeSavingsReminderSheet extends ConsumerStatefulWidget {
  const IncomeSavingsReminderSheet({
    super.key,
    required this.incomeEvent,
    required this.plan,
  });

  final RecordedIncomeEvent incomeEvent;
  final IncomeSavingsReminderPlan plan;

  @override
  ConsumerState<IncomeSavingsReminderSheet> createState() =>
      _IncomeSavingsReminderSheetState();
}

class _IncomeSavingsReminderSheetState
    extends ConsumerState<IncomeSavingsReminderSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  late int _selectedSavingsWalletId;
  int? _selectedGoalId;
  bool _isSubmitting = false;

  bool get _isDirectAllocate =>
      widget.plan.mode == IncomeSavingsReminderMode.allocateInSavingsWallet;

  List<SavingsGoalDetails> get _goalsForSelectedWallet =>
      widget.plan.eligibleGoalsByWallet[_selectedSavingsWalletId] ??
      const <SavingsGoalDetails>[];

  SavingsGoalDetails? get _selectedGoal {
    final targetId = _selectedGoalId;
    if (targetId == null) return null;
    for (final item in _goalsForSelectedWallet) {
      if (item.goal.id == targetId) return item;
    }
    return null;
  }

  double get _activePercentage =>
      _selectedGoal?.goal.contributionPercentage ??
      SavingsCalculator.defaultContributionPercentage;

  int get _suggestedAmount => SavingsCalculator.calculateSuggestedAmount(
    incomeAmount: widget.incomeEvent.amount,
    percentage: _activePercentage,
  );

  @override
  void initState() {
    super.initState();
    _selectedSavingsWalletId = widget.plan.defaultSavingsWalletId;
    _selectedGoalId = widget.plan.defaultGoalId;
    _syncSuggestedAmount();
  }

  void _syncSuggestedAmount() {
    final suggested = _suggestedAmount;
    _amountController.text = suggested > 0 ? suggested.toString() : '';
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;

    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(savingsRepositoryProvider);
      if (_isDirectAllocate) {
        final goalId = _selectedGoalId;
        if (goalId == null) {
          throw ArgumentError('Please select a savings goal.');
        }
        await repo.allocateUnallocatedToGoal(
          goalId: goalId,
          amount: amount,
          movementDate: widget.incomeEvent.transactionDate,
          note: 'Allocated from ${widget.incomeEvent.category} income',
          linkedIncomeTransactionId: widget.incomeEvent.transactionId,
        );
      } else {
        await repo.contributeTransfer(
          sourceWalletId: widget.plan.sourceWallet.id,
          destinationSavingsWalletId: _selectedSavingsWalletId,
          amount: amount,
          goalId: _selectedGoalId,
          movementDate: widget.incomeEvent.transactionDate,
          note: 'From ${widget.incomeEvent.category} income',
          linkedIncomeTransactionId: widget.incomeEvent.transactionId,
        );
      }

      if (!mounted) return;
      Navigator.pop(context, IncomeSavingsReminderOutcome.contributed);
    } catch (error) {
      if (!mounted) return;
      final message = error
          .toString()
          .replaceFirst('Invalid argument(s): ', '')
          .replaceFirst('Bad state: ', '');
      PulseToast.show(context, message, isError: true, title: 'Could not save');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  Future<void> _skip() async {
    if (_isSubmitting) return;
    setState(() => _isSubmitting = true);
    try {
      await ref
          .read(savingsRepositoryProvider)
          .markIncomeReminderSkipped(widget.incomeEvent.transactionId);
      if (!mounted) return;
      Navigator.pop(context, IncomeSavingsReminderOutcome.skipped);
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final pctLabel = SavingsCalculator.formatPercentage(_activePercentage);
    final suggestedAmount = _suggestedAmount;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final goalsInWallet = _goalsForSelectedWallet;

    final sourceWalletBalance = ref
        .watch(walletBalancesProvider)
        .maybeWhen(
          data: (list) {
            for (final wb in list) {
              if (wb.wallet.id == widget.plan.sourceWallet.id) return wb;
            }
            return null;
          },
          orElse: () => null,
        );

    return Container(
      key: const ValueKey('income-savings-reminder-sheet'),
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

                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: tokens.iconWellDecoration(
                        fill: tokens.incomeSurface,
                        accentColor: tokens.income,
                        radius: 13,
                      ),
                      child: Icon(
                        Icons.savings_rounded,
                        color: tokens.iconWellForeground(tokens.income),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _isDirectAllocate
                                ? 'Allocate to a goal?'
                                : 'Time to save!',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: tokens.ink,
                            ),
                          ),
                          if (sourceWalletBalance != null)
                            Text(
                              '${_isDirectAllocate ? 'Wallet' : 'From'}: '
                              '${sourceWalletBalance.wallet.name} · '
                              '${PulseFormatter.rupiah(sourceWalletBalance.balance)}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: tokens.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 14),
                Text(
                  _isDirectAllocate
                      ? 'You received ${PulseFormatter.rupiah(widget.incomeEvent.amount)} directly in ${widget.plan.sourceWallet.name}. '
                            'Would you like to allocate $pctLabel (${PulseFormatter.rupiah(suggestedAmount)}) to a goal?'
                      : 'You received ${PulseFormatter.rupiah(widget.incomeEvent.amount)}. '
                            'Would you like to save $pctLabel (${PulseFormatter.rupiah(suggestedAmount)})?',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: tokens.ink,
                  ),
                ),

                if (!_isDirectAllocate) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Destination Savings Wallet',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    key: const ValueKey('reminder-savings-wallet-dropdown'),
                    initialValue: _selectedSavingsWalletId,
                    isExpanded: true,
                    dropdownColor: tokens.surface,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: tokens.surfaceInset,
                      prefixIcon: Icon(
                        Icons.savings_outlined,
                        size: 19,
                        color: tokens.income,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(
                          tokens.dynamicControlRadius,
                        ),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: widget.plan.savingsWallets
                        .map(
                          (wallet) => DropdownMenuItem<int>(
                            value: wallet.id,
                            child: Text(
                              wallet.name,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        )
                        .toList(growable: false),
                    onChanged: _isSubmitting
                        ? null
                        : (value) {
                            if (value == null ||
                                value == _selectedSavingsWalletId) {
                              return;
                            }
                            setState(() {
                              _selectedSavingsWalletId = value;
                              final nextGoals = _goalsForSelectedWallet;
                              _selectedGoalId = nextGoals.isNotEmpty
                                  ? nextGoals.first.goal.id
                                  : null;
                              _syncSuggestedAmount();
                            });
                          },
                  ),
                ],

                if (goalsInWallet.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Text(
                    _isDirectAllocate
                        ? 'Select Savings Goal'
                        : 'Savings Goal (Optional)',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: [
                      for (final item in goalsInWallet)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _GoalChoiceTile(
                            details: item,
                            selected: item.goal.id == _selectedGoalId,
                            onTap: () {
                              if (_selectedGoalId == item.goal.id) return;
                              setState(() {
                                _selectedGoalId = item.goal.id;
                                _syncSuggestedAmount();
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ],

                const SizedBox(height: 12),
                Text(
                  _isDirectAllocate ? 'Allocation Amount' : 'Transfer Amount',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 8),
                TextFormField(
                  key: const ValueKey('reminder-contribution-amount-field'),
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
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
                    if (!_isDirectAllocate &&
                        sourceWalletBalance != null &&
                        parsed > sourceWalletBalance.balance) {
                      return 'Exceeds available wallet balance';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  _isDirectAllocate
                      ? 'Allocates existing balance inside ${widget.plan.sourceWallet.name} without creating another transfer.'
                      : 'Transfers funds from ${widget.plan.sourceWallet.name} only after you confirm.',
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey('reminder-skip-button'),
                        onPressed: _isSubmitting ? null : _skip,
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          foregroundColor: tokens.muted,
                          side: BorderSide(color: tokens.line),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              tokens.dynamicControlRadius,
                            ),
                          ),
                        ),
                        child: const Text('Skip for now'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: ElevatedButton(
                        key: const ValueKey('reminder-confirm-button'),
                        onPressed: _isSubmitting ? null : _confirm,
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size.fromHeight(48),
                          backgroundColor: tokens.income,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              tokens.dynamicControlRadius,
                            ),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                _isDirectAllocate
                                    ? 'Confirm Allocation'
                                    : 'Confirm Savings',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GoalChoiceTile extends StatelessWidget {
  const _GoalChoiceTile({
    required this.details,
    required this.selected,
    required this.onTap,
  });

  final SavingsGoalDetails details;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final pct = SavingsCalculator.formatPercentage(
      details.goal.contributionPercentage,
    );
    final progressPct = SavingsCalculator.formatPercentage(
      details.progressPercentage,
    );

    return Material(
      type: MaterialType.transparency,
      borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
      child: InkWell(
        key: ValueKey('reminder-goal-option-${details.goal.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: selected ? tokens.incomeSurface : tokens.surface,
            borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
            border: Border.all(
              color: selected ? tokens.income : tokens.line,
              width: selected ? 1.5 : 1.0,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                size: 18,
                color: selected ? tokens.income : tokens.muted,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      details.goal.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${PulseFormatter.rupiah(details.currentSaved)} / '
                      '${PulseFormatter.rupiah(details.goal.targetAmount)} ($progressPct)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: tokens.muted),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: tokens.surface,
                  borderRadius: BorderRadius.circular(99),
                  border: Border.all(color: tokens.line),
                ),
                child: Text(
                  pct,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tokens.income,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
