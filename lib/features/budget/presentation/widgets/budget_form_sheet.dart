import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../shared/widgets/pulse_toast.dart';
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
      final strings = ref.read(appStringsProvider);
      PulseToast.show(
        context,
        strings.isId
            ? 'Gagal menyimpan anggaran. Kategori ini mungkin sudah memiliki anggaran di bulan ini.'
            : 'Unable to save budget. This category may already have a budget for this month.',
        isError: true,
        title: strings.budgetSaveFailedTitle,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return Container(
      decoration: BoxDecoration(
        color: context.pulseTheme.background,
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
                const SizedBox(height: 24),
                Text(
                  _isEditing ? strings.editBudget : strings.createBudget,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w500,
                    color: context.pulseTheme.ink,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  strings.isId
                      ? 'Atur batas pengeluaran untuk ${strings.formatMonthYear(widget.month)}.'
                      : 'Set your spending limit for ${strings.formatMonthYear(widget.month)}.',
                  style: TextStyle(
                    fontSize: 12,
                    color: context.pulseTheme.muted,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  strings.category,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 9),
                DropdownButtonFormField<String>(
                  initialValue: _category,
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: context.pulseTheme.surfaceInset,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  items: _categories.map((category) {
                    return DropdownMenuItem(
                      value: category,
                      child: Text(strings.categoryLabel(category)),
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
                      return strings.isId
                          ? 'Silakan pilih kategori.'
                          : 'Please select a category.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                Text(
                  strings.budgetAmountLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 9),
                TextFormField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    prefixText: 'Rp ',
                    prefixStyle: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w500,
                      color: context.pulseTheme.ink,
                    ),
                    hintText: '0',
                    filled: true,
                    fillColor: context.pulseTheme.surfaceInset,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    final amount = int.tryParse(value?.trim() ?? '');
                    if (amount == null || amount <= 0) {
                      return strings.amountRequiredError;
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isSaving ? null : _saveBudget,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: context.pulseTheme.primarySurface,
                      foregroundColor: context.pulseTheme.primaryText,
                      elevation: 2,
                      shadowColor: context.pulseTheme.shadowDark.withValues(
                        alpha: 0.42,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: _isSaving
                        ? SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: context.pulseTheme.primaryText,
                            ),
                          )
                        : Text(
                            _isEditing
                                ? strings.updateBudget
                                : strings.saveBudget,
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
