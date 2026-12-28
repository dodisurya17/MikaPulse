import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/savings_provider.dart';
import '../../domain/savings_models.dart';

/// Result returned when [IncomeSavingsReminderSheet] closes.
enum IncomeSavingsReminderOutcome { contributed, skipped }

/// Contextual bottom sheet shown ONLY after a new ordinary income transaction
/// commits and at least one active savings goal linked to that income wallet
/// has income reminders enabled.
///
/// Never deducts funds automatically — requires explicit user confirmation.
class IncomeSavingsReminderSheet extends ConsumerStatefulWidget {
  const IncomeSavingsReminderSheet({
    super.key,
    required this.incomeEvent,
    required this.eligibleGoals,
  });

  final RecordedIncomeEvent incomeEvent;
  final List<SavingsGoalDetails> eligibleGoals;

  @override
  ConsumerState<IncomeSavingsReminderSheet> createState() =>
      _IncomeSavingsReminderSheetState();
}

class _IncomeSavingsReminderSheetState
    extends ConsumerState<IncomeSavingsReminderSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  late int _selectedGoalId;
  bool _isSubmitting = false;

  SavingsGoalDetails get _selectedGoal {
    for (final item in widget.eligibleGoals) {
      if (item.goal.id == _selectedGoalId) return item;
    }
    return widget.eligibleGoals.first;
  }

  int _suggestedFor(SavingsGoalDetails details) {
    return SavingsCalculator.calculateSuggestedAmount(
      incomeAmount: widget.incomeEvent.amount,
      percentage: details.goal.contributionPercentage,
    );
  }

  @override
  void initState() {
    super.initState();
    _selectedGoalId = widget.eligibleGoals.first.goal.id;
    _syncSuggestedAmount();
  }

  void _syncSuggestedAmount() {
    final suggested = _suggestedFor(_selectedGoal);
    _amountController.text = suggested > 0 ? suggested.toString() : '';
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _confirmContribution() async {
    if (_isSubmitting) return;
    if (!_formKey.currentState!.validate()) return;

    final amount = int.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) return;

    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(savingsRepositoryProvider);
      await repo.contribute(
        goalId: _selectedGoal.goal.id,
        amount: amount,
        movementDate: widget.incomeEvent.transactionDate,
        note: 'From ${widget.incomeEvent.category} income',
        linkedIncomeTransactionId: widget.incomeEvent.transactionId,
      );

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
    final selectedGoal = _selectedGoal;
    final pctLabel = SavingsCalculator.formatPercentage(
      selectedGoal.goal.contributionPercentage,
    );
    final suggestedAmount = _suggestedFor(selectedGoal);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final walletBalance = ref
        .watch(walletBalancesProvider)
        .maybeWhen(
          data: (list) {
            for (final wb in list) {
              if (wb.wallet.id == widget.incomeEvent.walletId) return wb;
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
                            'Time to save!',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              color: tokens.ink,
                            ),
                          ),
                          if (walletBalance != null)
                            Text(
                              '${walletBalance.wallet.name} · ${PulseFormatter.rupiah(walletBalance.balance)} available',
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
                  'You received ${PulseFormatter.rupiah(widget.incomeEvent.amount)}. '
                  'Would you like to save $pctLabel (${PulseFormatter.rupiah(suggestedAmount)})?',
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.45,
                    color: tokens.ink,
                  ),
                ),

                if (widget.eligibleGoals.length > 1) ...[
                  const SizedBox(height: 14),
                  Text(
                    'Select Savings Goal',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: tokens.muted,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Column(
                    children: [
                      for (final item in widget.eligibleGoals)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: _GoalChoiceTile(
                            details: item,
                            selected: item.goal.id == selectedGoal.goal.id,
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
                ] else ...[
                  const SizedBox(height: 14),
                  _GoalChoiceTile(
                    details: selectedGoal,
                    selected: true,
                    onTap: null,
                  ),
                ],

                const SizedBox(height: 14),
                Text(
                  'Contribution Amount',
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
                    if (walletBalance != null &&
                        parsed > walletBalance.balance) {
                      return 'Exceeds available wallet balance';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 8),
                Text(
                  'Nothing is moved until you confirm. Tracked as an internal savings allocation.',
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
                        onPressed: _isSubmitting ? null : _confirmContribution,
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
                            : const Text(
                                'Confirm Savings',
                                style: TextStyle(fontWeight: FontWeight.w600),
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
