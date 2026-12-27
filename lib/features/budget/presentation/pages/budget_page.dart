import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../../core/database/app_database.dart';
import '../../data/budget_provider.dart';
import '../widgets/budget_form_sheet.dart';

class BudgetPage extends ConsumerStatefulWidget {
  const BudgetPage({super.key});

  @override
  ConsumerState<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends ConsumerState<BudgetPage> {
  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

  String _formatMonth(DateTime date) {
    return DateFormat('MMMM yyyy', 'en_US').format(date);
  }

  void _changeMonth(int offset) {
    setState(() {
      _selectedMonth = DateTime(
        _selectedMonth.year,
        _selectedMonth.month + offset,
      );
    });
  }

  Future<void> _openBudgetForm({BudgetEntry? budget}) async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return BudgetFormSheet(month: _selectedMonth, budget: budget);
      },
    );

    if (!mounted) return;

    if (result == true) {
      PulseToast.show(
        context,
        budget == null
            ? 'Budget created successfully.'
            : 'Budget updated successfully.',
        title: budget == null ? 'Budget created' : 'Budget updated',
      );
    }
  }

  Future<void> _deleteBudget(BudgetEntry budget) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Budget?'),
          content: Text(
            'Delete the ${budget.category} budget for ${_formatMonth(_selectedMonth)}?',
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: TextButton.styleFrom(foregroundColor: AppTheme.expense),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      await ref.read(budgetRepositoryProvider).deleteBudget(budget.id);

      if (!mounted) return;

      PulseToast.show(
        context,
        'Budget deleted successfully.',
        title: 'Budget deleted',
      );
    } catch (error) {
      debugPrint('Delete budget error: $error');

      if (!mounted) return;

      PulseToast.show(
        context,
        'Failed to delete budget.',
        isError: true,
        title: 'Budget could not be deleted',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final budgetsAsync = ref.watch(monthlyBudgetsProvider(_selectedMonth));

    final expensesAsync = ref.watch(
      monthlyExpenseTotalsProvider(_selectedMonth),
    );

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),

            Expanded(
              child: budgetsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) {
                  debugPrint('Budget loading error: $error');

                  return const Center(child: Text('Unable to load budgets.'));
                },
                data: (budgets) {
                  return expensesAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) {
                      debugPrint('Expense totals error: $error');

                      return const Center(
                        child: Text('Unable to calculate expenses.'),
                      );
                    },
                    data: (expenseTotals) {
                      return _buildContent(budgets, expenseTotals);
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openBudgetForm(),
        backgroundColor: AppTheme.primary,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }

  // HEADER
  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Monthly Budget', style: AppTheme.pageTitleStyle),
                const SizedBox(height: 5),
                Text(
                  'Manage your monthly spending limits.',
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: AppTheme.raisedDecoration(radius: 15),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  // MAIN CONTENT
  Widget _buildContent(
    List<BudgetEntry> budgets,
    Map<String, int> expenseTotals,
  ) {
    final totalBudget = budgets.fold<int>(
      0,
      (total, budget) => total + budget.amount,
    );

    final totalSpent = budgets.fold<int>(
      0,
      (total, budget) => total + (expenseTotals[budget.category] ?? 0),
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
      children: [
        _buildMonthSelector(),

        const SizedBox(height: 20),

        _buildOverviewCard(totalBudget, totalSpent, budgets.length),

        const SizedBox(height: 26),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Category Budgets',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.ink,
                ),
              ),
            ),
            Text(
              '${budgets.length} categories',
              style: const TextStyle(fontSize: 11, color: AppTheme.muted),
            ),
          ],
        ),

        const SizedBox(height: 14),

        if (budgets.isEmpty)
          _buildEmptyState()
        else
          ...budgets.map((budget) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildBudgetCard(
                budget,
                expenseTotals[budget.category] ?? 0,
              ),
            );
          }),
      ],
    );
  }

  // MONTH SELECTOR
  Widget _buildMonthSelector() {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    final isCurrentMonth =
        _selectedMonth.year == currentMonth.year &&
        _selectedMonth.month == currentMonth.month;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: AppTheme.raisedDecoration(radius: 16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: const Icon(Icons.chevron_left_rounded, color: AppTheme.ink),
          ),

          Expanded(
            child: Column(
              children: [
                Text(
                  _formatMonth(_selectedMonth),
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
                if (isCurrentMonth)
                  const Text(
                    'Current month',
                    style: TextStyle(fontSize: 10, color: AppTheme.primary),
                  ),
              ],
            ),
          ),

          IconButton(
            onPressed: isCurrentMonth ? null : () => _changeMonth(1),
            icon: Icon(
              Icons.chevron_right_rounded,
              color: isCurrentMonth ? AppTheme.line : AppTheme.ink,
            ),
          ),
        ],
      ),
    );
  }

  // OVERVIEW CARD
  Widget _buildOverviewCard(
    int totalBudget,
    int totalSpent,
    int categoryCount,
  ) {
    final remaining = totalBudget - totalSpent;

    final progress = totalBudget <= 0
        ? 0.0
        : (totalSpent / totalBudget).clamp(0.0, 1.0).toDouble();

    final overBudget = totalSpent > totalBudget && totalBudget > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: AppTheme.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: AppTheme.heroSurface,
        depth: 1.08,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total budget',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTheme.heroMuted,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            _formatRupiah(totalBudget),
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w500,
              color: AppTheme.heroText,
            ),
          ),

          const SizedBox(height: 22),

          Row(
            children: [
              Expanded(
                child: _OverviewValue(
                  label: 'Total Spent',
                  value: _formatRupiah(totalSpent),
                ),
              ),
              Expanded(
                child: _OverviewValue(
                  label: 'Remaining',
                  value: _formatRupiah(remaining),
                ),
              ),
            ],
          ),

          const SizedBox(height: 19),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppTheme.heroLine,
              valueColor: AlwaysStoppedAnimation(
                overBudget ? AppTheme.expense : AppTheme.income,
              ),
            ),
          ),

          const SizedBox(height: 11),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                overBudget
                    ? 'Budget exceeded'
                    : '${(progress * 100).round()}% used',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.heroMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$categoryCount categories',
                style: const TextStyle(fontSize: 11, color: AppTheme.heroMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // BUDGET CARD
  Widget _buildBudgetCard(BudgetEntry budget, int spent) {
    final progress = budget.amount <= 0 ? 0.0 : spent / budget.amount;

    final safeProgress = progress.clamp(0.0, 1.0).toDouble();

    final isExceeded = spent > budget.amount;
    final isWarning = progress >= 0.8 && !isExceeded;

    final statusColor = isExceeded
        ? AppTheme.expense
        : isWarning
        ? const Color(0xFFE69A42)
        : AppTheme.income;

    final remaining = budget.amount - spent;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: AppTheme.raisedDecoration(radius: 20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: AppTheme.raisedDecoration(
                  radius: 14,
                  color: _categoryBackground(budget.category),
                  depth: 0.42,
                ),
                child: Icon(
                  _categoryIcon(budget.category),
                  color: _categoryColor(budget.category),
                  size: 21,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      budget.category,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isExceeded
                          ? 'Budget exceeded'
                          : isWarning
                          ? 'Almost at limit'
                          : 'Within budget',
                      style: TextStyle(
                        fontSize: 10,
                        color: statusColor,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),

              Text(
                '${(progress * 100).round()}%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: statusColor,
                ),
              ),

              PopupMenuButton<String>(
                icon: const Icon(
                  Icons.more_vert_rounded,
                  color: AppTheme.muted,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    _openBudgetForm(budget: budget);
                  } else if (value == 'delete') {
                    _deleteBudget(budget);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Edit'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: Colors.red,
                        ),
                        SizedBox(width: 10),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),

          const SizedBox(height: 18),

          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: safeProgress,
              minHeight: 8,
              backgroundColor: AppTheme.primarySurface,
              valueColor: AlwaysStoppedAnimation(statusColor),
            ),
          ),

          const SizedBox(height: 13),

          Row(
            children: [
              Expanded(
                child: _BudgetAmount(
                  label: 'Spent',
                  value: _formatRupiah(spent),
                  color: AppTheme.ink,
                ),
              ),
              Expanded(
                child: _BudgetAmount(
                  label: isExceeded ? 'Over budget' : 'Remaining',
                  value: _formatRupiah(
                    remaining < 0 ? remaining.abs() : remaining,
                  ),
                  color: isExceeded ? AppTheme.expense : AppTheme.income,
                  alignEnd: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: 6),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Limit: ${_formatRupiah(budget.amount)}',
              style: const TextStyle(fontSize: 10, color: AppTheme.muted),
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE
  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: AppTheme.raisedDecoration(radius: 20),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: AppTheme.primarySurface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: AppTheme.primary,
              size: 32,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'No budgets yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppTheme.ink,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Create a category budget to start tracking your spending.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppTheme.muted),
          ),

          const SizedBox(height: 18),

          OutlinedButton.icon(
            onPressed: () => _openBudgetForm(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Create Budget'),
          ),
        ],
      ),
    );
  }

  // CATEGORY ICON
  IconData _categoryIcon(String category) {
    switch (category) {
      case 'Food & Drink':
        return Icons.restaurant_rounded;
      case 'Transport':
        return Icons.directions_car_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Bills':
        return Icons.receipt_long_rounded;
      case 'Entertainment':
        return Icons.movie_rounded;
      case 'Health':
        return Icons.health_and_safety_rounded;
      case 'Education':
        return Icons.school_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  // CATEGORY COLOR
  Color _categoryColor(String category) => AppTheme.categoryIconColor(category);

  Color _categoryBackground(String category) =>
      AppTheme.categoryIconSurface(category);

  // CURRENCY FORMATTER
  String _formatRupiah(int amount) {
    return _rupiahFormatter.format(amount);
  }
}

class _OverviewValue extends StatelessWidget {
  final String label;
  final String value;

  const _OverviewValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 11, color: AppTheme.heroMuted),
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: AppTheme.heroText,
            ),
          ),
        ),
      ],
    );
  }
}

class _BudgetAmount extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final bool alignEnd;

  const _BudgetAmount({
    required this.label,
    required this.value,
    required this.color,
    this.alignEnd = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: AppTheme.muted),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
