import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/transaction_provider.dart';
import '../../../savings/domain/savings_models.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../domain/utils/transaction_timestamp.dart';

class AddTransactionSheet extends ConsumerStatefulWidget {
  final TransactionEntry? transaction;

  const AddTransactionSheet({super.key, this.transaction});

  @override
  ConsumerState<AddTransactionSheet> createState() =>
      _AddTransactionSheetState();
}

class _AddTransactionSheetState extends ConsumerState<AddTransactionSheet>
    with WidgetsBindingObserver {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  final _scrollController = ScrollController();
  final _amountFocusNode = FocusNode();
  final _noteFocusNode = FocusNode();
  final _amountFieldKey = GlobalKey();
  final _noteFieldKey = GlobalKey();

  Timer? _focusScrollDebounce;

  String _type = 'Expense';
  String _category = 'Food & Drink';
  DateTime _date = DateTime.now();

  int? _walletId;
  bool _isSaving = false;
  bool _dateWasChanged = false;

  static const List<String> _categories = [
    'Food & Drink',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Health',
    'Education',
    'Salary',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _amountFocusNode.addListener(_scheduleFocusedFieldIntoView);
    _noteFocusNode.addListener(_scheduleFocusedFieldIntoView);

    final transaction = widget.transaction;

    if (transaction != null) {
      _type = transaction.type == 'income' ? 'Income' : 'Expense';
      _category = transaction.category;
      _date = transaction.transactionDate;
      _amountController.text = transaction.amount.toString();
      _noteController.text = transaction.note ?? '';
      _walletId = transaction.walletId;
    }
  }

  @override
  void didChangeMetrics() {
    final keyboardVisible = WidgetsBinding.instance.platformDispatcher.views
        .any((view) => view.viewInsets.bottom > 0);

    if (!keyboardVisible) {
      _focusScrollDebounce?.cancel();
      return;
    }

    _scheduleFocusedFieldIntoView();
  }

  /// Waits for the keyboard inset animation to settle, then keeps the active
  /// input visible above the keyboard.
  void _scheduleFocusedFieldIntoView() {
    if (!_amountFocusNode.hasFocus && !_noteFocusNode.hasFocus) return;

    _focusScrollDebounce?.cancel();
    _focusScrollDebounce = Timer(const Duration(milliseconds: 280), () {
      if (!mounted || !_scrollController.hasClients) return;

      // Keep the field being edited visible. Do not scroll to the Save button
      // here: doing so can push the Note field behind the keyboard.
      final BuildContext? targetContext = _noteFocusNode.hasFocus
          ? _noteFieldKey.currentContext
          : _amountFieldKey.currentContext;

      if (targetContext == null) return;

      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOutCubic,
        alignment: _noteFocusNode.hasFocus ? 0.25 : 0.5,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
      );
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _focusScrollDebounce?.cancel();
    _amountFocusNode.removeListener(_scheduleFocusedFieldIntoView);
    _noteFocusNode.removeListener(_scheduleFocusedFieldIntoView);
    _scrollController.dispose();
    _amountFocusNode.dispose();
    _noteFocusNode.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (selected != null && mounted) {
      final originalDate = widget.transaction?.transactionDate;
      final differsFromOriginal =
          originalDate != null &&
          (selected.year != originalDate.year ||
              selected.month != originalDate.month ||
              selected.day != originalDate.day);

      setState(() {
        _date = (originalDate != null && !differsFromOriginal)
            ? originalDate
            : selected;
        _dateWasChanged = differsFromOriginal;
      });
    }
  }

  List<WalletEntry> _availableWallets(List<WalletEntry> wallets) {
    final previousWalletId = widget.transaction?.walletId;

    return wallets.where((wallet) {
      return !wallet.isArchived || wallet.id == previousWalletId;
    }).toList();
  }

  int? _resolveWalletId(List<WalletEntry> wallets) {
    final available = _availableWallets(wallets);

    final selectedId = _walletId ?? widget.transaction?.walletId;

    if (selectedId != null &&
        available.any((wallet) => wallet.id == selectedId)) {
      return selectedId;
    }

    // Prefer an active ordinary wallet as the default for new transactions
    // before falling back to a dedicated Savings Wallet.
    for (final wallet in available) {
      if (!wallet.isArchived && !wallet.isSavingsWallet) {
        return wallet.id;
      }
    }

    for (final wallet in available) {
      if (!wallet.isArchived) {
        return wallet.id;
      }
    }

    return null;
  }

  Future<void> _saveTransaction() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = int.tryParse(_amountController.text.trim());

    if (amount == null || amount <= 0) return;

    final wallets = ref
        .read(walletsProvider)
        .when(
          data: (wallets) => wallets,
          loading: () => null,
          error: (error, stackTrace) => null,
        );

    if (wallets == null) {
      PulseToast.show(
        context,
        'Unable to load wallets. Please try again.',
        isError: true,
        title: 'Wallets unavailable',
      );
      return;
    }

    final selectedWalletId = _resolveWalletId(wallets);

    if (selectedWalletId == null) {
      PulseToast.show(
        context,
        'Please create an active wallet first.',
        isError: true,
        title: 'No active wallet',
      );
      return;
    }

    final note = _noteController.text.trim();

    final transactionDate = widget.transaction == null || _dateWasChanged
        ? combineSelectedDateWithCurrentTime(_date, currentTime: DateTime.now())
        : _date;

    setState(() => _isSaving = true);

    try {
      final repository = ref.read(transactionRepositoryProvider);
      final normalizedType = _type.toLowerCase();

      if (widget.transaction == null) {
        final createdId = await repository.addTransaction(
          title: _category,
          amount: amount,
          type: normalizedType,
          category: _category,
          transactionDate: transactionDate,
          walletId: selectedWalletId,
          note: note.isEmpty ? null : note,
        );

        if (!mounted) return;

        if (normalizedType == 'income') {
          Navigator.pop(
            context,
            RecordedIncomeEvent(
              transactionId: createdId,
              walletId: selectedWalletId,
              amount: amount,
              category: _category,
              transactionDate: transactionDate,
            ),
          );
          return;
        }
      } else {
        await repository.updateTransaction(
          id: widget.transaction!.id,
          title: _category,
          amount: amount,
          type: normalizedType,
          category: _category,
          transactionDate: transactionDate,
          walletId: selectedWalletId,
          note: note.isEmpty ? null : note,
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      debugPrint('Transaction save error: $error');

      if (!mounted) return;

      PulseToast.show(
        context,
        widget.transaction == null
            ? 'Failed to save transaction.'
            : 'Failed to update transaction.',
        isError: true,
        title: 'Transaction failed',
      );
    } finally {
      if (mounted && _isSaving) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final isExpense = _type == 'Expense';
    final isEditing = widget.transaction != null;
    final walletsAsync = ref.watch(walletsProvider);

    return Container(
      decoration: BoxDecoration(
        color: tokens.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: _TransactionKeyboardInsetScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // DRAG HANDLE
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

                const SizedBox(height: 24),

                // TITLE
                Text(
                  isEditing ? 'Edit Transaction' : 'New Transaction',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),

                const SizedBox(height: 20),

                // TRANSACTION TYPE
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(
                      value: 'Expense',
                      label: Text('Expense'),
                      icon: Icon(Icons.arrow_upward_rounded),
                    ),
                    ButtonSegment(
                      value: 'Income',
                      label: Text('Income'),
                      icon: Icon(Icons.arrow_downward_rounded),
                    ),
                  ],
                  selected: {_type},
                  onSelectionChanged: (selection) {
                    setState(() {
                      _type = selection.first;
                      _category = _type == 'Expense'
                          ? 'Food & Drink'
                          : 'Salary';
                    });
                  },
                  style: SegmentedButton.styleFrom(
                    selectedBackgroundColor: isExpense
                        ? tokens.expenseSurface
                        : tokens.incomeSurface,
                    selectedForegroundColor: isExpense
                        ? tokens.expense
                        : tokens.income,
                    foregroundColor: tokens.muted,
                    side: BorderSide(color: tokens.line),
                  ),
                ),

                const SizedBox(height: 24),

                // AMOUNT
                Text(
                  'Amount',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: tokens.ink,
                  ),
                ),

                const SizedBox(height: 9),

                TextFormField(
                  key: _amountFieldKey,
                  controller: _amountController,
                  focusNode: _amountFocusNode,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  onFieldSubmitted: (_) => _noteFocusNode.requestFocus(),
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    prefixStyle: TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.w500,
                      color: tokens.ink,
                    ),
                    hintText: '0',
                    filled: true,
                    fillColor: tokens.surfaceInset,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusControl,
                      ),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    final amount = int.tryParse(value?.trim() ?? '');

                    if (amount == null || amount <= 0) {
                      return 'Enter a valid amount';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // WALLET
                Text(
                  'Wallet',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: tokens.ink,
                  ),
                ),

                const SizedBox(height: 9),

                _buildWalletSelector(tokens, walletsAsync),

                const SizedBox(height: 20),

                // CATEGORY
                Text(
                  'Category',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: tokens.ink,
                  ),
                ),

                const SizedBox(height: 9),

                DropdownButtonFormField<String>(
                  initialValue: _categories.contains(_category)
                      ? _category
                      : 'Other',
                  dropdownColor: tokens.surface,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: tokens.surfaceInset,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusControl,
                      ),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _category = value);
                    }
                  },
                ),

                const SizedBox(height: 20),

                // DATE
                Text(
                  'Date',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: tokens.ink,
                  ),
                ),

                const SizedBox(height: 9),

                InkWell(
                  onTap: _selectDate,
                  borderRadius: BorderRadius.circular(AppTheme.radiusControl),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: tokens.raisedDecoration(
                      radius: AppTheme.radiusControl,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today_rounded,
                          color: tokens.muted,
                          size: 19,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${_date.day.toString().padLeft(2, '0')}/'
                          '${_date.month.toString().padLeft(2, '0')}/'
                          '${_date.year}',
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            color: tokens.ink,
                          ),
                        ),
                        const Spacer(),
                        Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: tokens.muted,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 20),

                // NOTE
                Text(
                  'Note (Optional)',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 13,
                    color: tokens.ink,
                  ),
                ),

                const SizedBox(height: 9),

                TextFormField(
                  key: _noteFieldKey,
                  controller: _noteController,
                  focusNode: _noteFocusNode,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _noteFocusNode.unfocus(),
                  maxLength: 80,
                  decoration: InputDecoration(
                    hintText: 'What was this transaction for?',
                    filled: true,
                    fillColor: tokens.surfaceInset,
                    counterText: '',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(
                        AppTheme.radiusControl,
                      ),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // SAVE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveTransaction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: tokens.primarySurface,
                      foregroundColor: tokens.primaryText,
                      disabledBackgroundColor: tokens.surfaceInset,
                      disabledForegroundColor: tokens.muted,
                      elevation: 2,
                      shadowColor: tokens.shadowDark.withValues(alpha: 0.42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppTheme.radiusControl,
                        ),
                      ),
                    ),
                    child: _isSaving
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: tokens.primaryText,
                            ),
                          )
                        : Text(
                            isEditing ? 'Save Changes' : 'Save Transaction',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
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

  Widget _buildWalletSelector(
    PulseThemeTokens tokens,
    AsyncValue<List<WalletEntry>> walletsAsync,
  ) {
    return walletsAsync.when(
      loading: () {
        return Container(
          height: 55,
          alignment: Alignment.center,
          decoration: tokens.raisedDecoration(radius: AppTheme.radiusControl),
          child: const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
      },
      error: (error, stackTrace) {
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: tokens.raisedDecoration(radius: AppTheme.radiusControl),
          child: Text(
            'Unable to load wallets.',
            style: TextStyle(fontSize: 12, color: tokens.expense),
          ),
        );
      },
      data: (wallets) {
        final availableWallets = _availableWallets(wallets);
        final selectedWalletId = _resolveWalletId(wallets);

        if (availableWallets.isEmpty) {
          return Container(
            padding: const EdgeInsets.all(14),
            decoration: tokens.raisedDecoration(radius: AppTheme.radiusControl),
            child: Text(
              'No active wallets available. Please create a wallet first.',
              style: TextStyle(fontSize: 12, color: tokens.expense),
            ),
          );
        }

        return DropdownButtonFormField<int>(
          initialValue: selectedWalletId,
          isExpanded: true,
          dropdownColor: tokens.surface,
          decoration: InputDecoration(
            filled: true,
            fillColor: tokens.surfaceInset,
            prefixIcon: Icon(
              Icons.account_balance_wallet_outlined,
              color: tokens.muted,
              size: 20,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusControl),
              borderSide: BorderSide.none,
            ),
          ),
          items: availableWallets.map((wallet) {
            return DropdownMenuItem<int>(
              value: wallet.id,
              child: Text(
                '${wallet.name}${wallet.isArchived ? ' (Archived)' : ''}',
                overflow: TextOverflow.ellipsis,
              ),
            );
          }).toList(),
          onChanged: _isSaving
              ? null
              : (value) {
                  if (value != null) {
                    setState(() => _walletId = value);
                  }
                },
          validator: (value) {
            if (value == null) {
              return 'Please select a wallet.';
            }

            return null;
          },
        );
      },
    );
  }
}

/// Keeps keyboard inset changes local to the scroll view.
class _TransactionKeyboardInsetScrollView extends StatelessWidget {
  const _TransactionKeyboardInsetScrollView({
    required this.controller,
    required this.padding,
    required this.child,
  });

  final ScrollController controller;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return SingleChildScrollView(
      controller: controller,
      // Allow dragging the form while the keyboard stays open. Users need
      // to reach Note and Save without the drag itself dismissing the IME.
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.manual,
      padding: padding.copyWith(bottom: padding.bottom + bottomInset),
      child: child,
    );
  }
}
