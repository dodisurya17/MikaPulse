import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/refresh/pulse_refresh_coordinator.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_refresh_indicator.dart';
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
  String _formatRupiah(int amount) => PulseFormatter.rupiah(amount);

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
              style: TextButton.styleFrom(
                foregroundColor: dialogContext.pulseTheme.expense,
              ),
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
    final tokens = context.pulseTheme;
    final budgetsAsync = ref.watch(monthlyBudgetsProvider(_selectedMonth));

    final expensesAsync = ref.watch(
      monthlyExpenseTotalsProvider(_selectedMonth),
    );

    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: budgetsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) {
          debugPrint('Budget loading error: $error');

          return const Center(child: Text('Unable to load budgets.'));
        },
        data: (budgets) {
          return expensesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, stackTrace) {
              debugPrint('Expense totals error: $error');

              return const Center(child: Text('Unable to calculate expenses.'));
            },
            data: (expenseTotals) {
              return _buildContent(budgets, expenseTotals, tokens, topInset);
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openBudgetForm(),
        backgroundColor: tokens.primary,
        foregroundColor: tokens.onPrimary,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }

  // HEADER
  Widget _buildHeader(PulseThemeTokens tokens) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Monthly Budget', style: tokens.pageTitleStyle),
              const SizedBox(height: 5),
              Text(
                'Manage your monthly spending limits.',
                style: TextStyle(fontSize: 12, color: tokens.muted),
              ),
            ],
          ),
        ),
        Container(
          width: 44,
          height: 44,
          decoration: tokens.raisedDecoration(radius: 15),
          child: Icon(
            Icons.account_balance_wallet_outlined,
            color: tokens.primaryText,
          ),
        ),
      ],
    );
  }

  // MAIN CONTENT
  Widget _buildContent(
    List<BudgetEntry> budgets,
    Map<String, int> expenseTotals,
    PulseThemeTokens tokens,
    double topInset,
  ) {
    final totalBudget = budgets.fold<int>(
      0,
      (total, budget) => total + budget.amount,
    );

    final totalSpent = budgets.fold<int>(
      0,
      (total, budget) => total + (expenseTotals[budget.category] ?? 0),
    );

    return PulseRefreshIndicator(
      edgeOffset: topInset,
      onRefresh: () => ref
          .read(pulseRefreshCoordinatorProvider)
          .refresh(PulseRefreshScope.budgets),
      child: ListView(
        key: const PageStorageKey<String>('budget-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, topInset + 22, 20, 100),
        children: [
          _buildHeader(tokens),
          const SizedBox(height: 18),
          _buildMonthSelector(tokens),

          const SizedBox(height: 20),

          _buildOverviewCard(totalBudget, totalSpent, budgets.length, tokens),

          const SizedBox(height: 26),

          Row(
            children: [
              Expanded(
                child: Text(
                  'Category Budgets',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),
              ),
              Text(
                '${budgets.length} categories',
                style: TextStyle(fontSize: 11, color: tokens.muted),
              ),
            ],
          ),

          const SizedBox(height: 14),

          if (budgets.isEmpty)
            _buildEmptyState(tokens)
          else
            ...budgets.map((budget) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _buildBudgetCard(
                  budget,
                  expenseTotals[budget.category] ?? 0,
                  tokens,
                ),
              );
            }),
        ],
      ),
    );
  }

  // MONTH SELECTOR
  Widget _buildMonthSelector(PulseThemeTokens tokens) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);

    final isCurrentMonth =
        _selectedMonth.year == currentMonth.year &&
        _selectedMonth.month == currentMonth.month;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: tokens.raisedDecoration(radius: 16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: Icon(Icons.chevron_left_rounded, color: tokens.ink),
          ),

          Expanded(
            child: Column(
              children: [
                Text(
                  _formatMonth(_selectedMonth),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),
                if (isCurrentMonth)
                  Text(
                    'Current month',
                    style: TextStyle(fontSize: 10, color: tokens.primaryText),
                  ),
              ],
            ),
          ),

          IconButton(
            onPressed: isCurrentMonth ? null : () => _changeMonth(1),
            icon: Icon(
              Icons.chevron_right_rounded,
              color: isCurrentMonth ? tokens.line : tokens.ink,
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
    PulseThemeTokens tokens,
  ) {
    final remaining = totalBudget - totalSpent;

    final progress = totalBudget <= 0
        ? 0.0
        : (totalSpent / totalBudget).clamp(0.0, 1.0).toDouble();

    final overBudget = totalSpent > totalBudget && totalBudget > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: tokens.heroSurface,
        depth: 1.08,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total budget',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: tokens.heroMuted,
            ),
          ),

          const SizedBox(height: 9),

          Text(
            _formatRupiah(totalBudget),
            style: TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w500,
              color: tokens.heroText,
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
                  label: overBudget ? 'Over budget' : 'Remaining',
                  value: _formatRupiah(remaining.abs()),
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
              backgroundColor: tokens.heroLine,
              valueColor: AlwaysStoppedAnimation(
                overBudget ? tokens.expense : tokens.income,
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
                style: TextStyle(
                  fontSize: 11,
                  color: tokens.heroMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                '$categoryCount categories',
                style: TextStyle(fontSize: 11, color: tokens.heroMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // BUDGET CARD
  Widget _buildBudgetCard(
    BudgetEntry budget,
    int spent,
    PulseThemeTokens tokens,
  ) {
    final progress = budget.amount <= 0 ? 0.0 : spent / budget.amount;
    final safeProgress = progress.clamp(0.0, 1.0).toDouble();
    final isExceeded = spent > budget.amount;
    final isWarning = progress >= 0.8 && !isExceeded;

    final statusColor = isExceeded
        ? tokens.expense
        : isWarning
        ? tokens.warning
        : tokens.income;

    final remaining = budget.amount - spent;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: tokens.raisedDecoration(radius: 20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: tokens.raisedDecoration(
                  radius: 14,
                  color: tokens.categoryIconSurface(budget.category),
                  depth: 0.42,
                ),
                child: Icon(
                  _categoryIcon(budget.category),
                  color: tokens.categoryIconColor(budget.category),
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
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: tokens.ink,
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
                icon: Icon(Icons.more_vert_rounded, color: tokens.muted),
                onSelected: (value) {
                  if (value == 'edit') {
                    _openBudgetForm(budget: budget);
                  } else if (value == 'delete') {
                    _deleteBudget(budget);
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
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
                          color: tokens.expense,
                        ),
                        const SizedBox(width: 10),
                        const Text('Delete'),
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
              backgroundColor: tokens.primarySurface,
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
                  color: tokens.ink,
                ),
              ),
              Expanded(
                child: _BudgetAmount(
                  label: isExceeded ? 'Over budget' : 'Remaining',
                  value: _formatRupiah(
                    remaining < 0 ? remaining.abs() : remaining,
                  ),
                  color: isExceeded ? tokens.expense : tokens.income,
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
              style: TextStyle(fontSize: 10, color: tokens.muted),
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE
  Widget _buildEmptyState(PulseThemeTokens tokens) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: tokens.raisedDecoration(radius: 20),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: tokens.primarySurface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: tokens.primaryText,
              size: 32,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'No budgets yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Create a category budget to start tracking your spending.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: tokens.muted),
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
}

class _OverviewValue extends StatelessWidget {
  final String label;
  final String value;

  const _OverviewValue({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: tokens.heroMuted)),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: tokens.heroText,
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
    final tokens = context.pulseTheme;
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 10, color: tokens.muted)),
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
