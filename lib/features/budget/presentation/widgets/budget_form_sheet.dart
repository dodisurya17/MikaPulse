import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../../core/database/app_database.dart';
import '../../data/budget_provider.dart';

class BudgetFormSheet extends ConsumerStatefulWidget {
  final DateTime month;
  final BudgetEntry? budget;

  const BudgetFormSheet({super.key, required this.month, this.budget});

  @override
  ConsumerState<BudgetFormSheet> createState() => _BudgetFormSheetState();
}

class _BudgetFormSheetState extends ConsumerState<BudgetFormSheet> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();

  static const List<String> _categories = [
    'Food & Drink',
    'Transport',
    'Shopping',
    'Bills',
    'Entertainment',
    'Health',
    'Education',
    'Other',
  ];

  late String _category;
  bool _isSaving = false;

  bool get _isEditing => widget.budget != null;

  @override
  void initState() {
    super.initState();

    _category = widget.budget?.category ?? _categories.first;

    if (widget.budget != null) {
      _amountController.text = widget.budget!.amount.toString();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  String _monthLabel() {
    return '${_monthName(widget.month.month)} ${widget.month.year}';
  }

  String _monthName(int month) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[month - 1];
  }

  Future<void> _saveBudget() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = int.tryParse(_amountController.text.trim());

    if (amount == null || amount <= 0) return;

    setState(() => _isSaving = true);

    try {
      final repository = ref.read(budgetRepositoryProvider);

      if (_isEditing) {
        await repository.updateBudget(
          id: widget.budget!.id,
          category: _category,
          amount: amount,
          month: widget.month,
        );
      } else {
        await repository.addBudget(
          category: _category,
          amount: amount,
          month: widget.month,
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      debugPrint('Budget save error: $error');

      if (!mounted) return;

      setState(() => _isSaving = false);

      PulseToast.show(
        context,
        'Unable to save budget. This category may already have a budget for this month.',
        isError: true,
        title: 'Budget could not be saved',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppTheme.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: _BudgetKeyboardInsetScrollView(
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
                      color: AppTheme.line,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                // TITLE
                Text(
                  _isEditing ? 'Edit Budget' : 'Create Budget',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),

                const SizedBox(height: 7),

                Text(
                  'Set your spending limit for ${_monthLabel()}.',
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),

                const SizedBox(height: 24),

                // CATEGORY
                const Text(
                  'Category',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),

                const SizedBox(height: 9),

                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppTheme.surfaceInset,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    );
                  }).toList(),
                  onChanged: _isSaving
                      ? null
                      : (value) {
                          if (value != null) {
                            setState(() => _category = value);
                          }
                        },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please select a category';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 20),

                // AMOUNT
                const Text(
                  'Monthly Limit',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),

                const SizedBox(height: 9),

                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    prefixStyle: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: AppTheme.ink,
                    ),
                    hintText: '0',
                    filled: true,
                    fillColor: AppTheme.surfaceInset,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    final amount = int.tryParse(value?.trim() ?? '');

                    if (amount == null || amount <= 0) {
                      return 'Enter a valid budget amount';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 24),

                // SAVE BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveBudget,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.primarySurface,
                      foregroundColor: AppTheme.primary,
                      elevation: 2,
                      shadowColor: AppTheme.shadowDark.withValues(alpha: 0.42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSaving
                        ? const SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppTheme.primary,
                            ),
                          )
                        : Text(
                            _isEditing ? 'Save Changes' : 'Create Budget',
                            style: const TextStyle(
                              fontSize: 15,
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
}

/// Limits keyboard-inset rebuilds to the scroll viewport, not the entire form.
class _BudgetKeyboardInsetScrollView extends StatelessWidget {
  const _BudgetKeyboardInsetScrollView({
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
