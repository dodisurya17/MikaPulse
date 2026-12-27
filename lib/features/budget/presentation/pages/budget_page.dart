import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/budget_provider.dart';
import '../widgets/budget_form_sheet.dart';

class BudgetPage extends ConsumerStatefulWidget {
  const BudgetPage({super.key});

  @override
  ConsumerState<BudgetPage> createState() => _BudgetPageState();
}

class _BudgetPageState extends ConsumerState<BudgetPage> {
  DateTime _selectedMonth = DateTime(DateTime.now().year, DateTime.now().month);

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
      builder: (_) => BudgetFormSheet(month: _selectedMonth, budget: budget),
    );

    if (!mounted || result != true) return;
    final strings = ref.read(appStringsProvider);

    PulseToast.show(
      context,
      budget == null ? strings.budgetCreatedMsg : strings.budgetUpdatedMsg,
      title: budget == null
          ? strings.budgetCreatedTitle
          : strings.budgetUpdatedTitle,
    );
  }

  Future<void> _deleteBudget(BudgetEntry budget) async {
    final strings = ref.read(appStringsProvider);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(strings.deleteBudgetQuestion),
          content: Text(
            strings.deleteBudgetConfirm(
              strings.categoryLabel(budget.category),
              strings.formatMonthYear(_selectedMonth),
            ),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(strings.cancel),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: TextButton.styleFrom(
                foregroundColor: context.pulseTheme.expense,
              ),
              child: Text(strings.delete),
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
        strings.budgetDeletedMsg,
        title: strings.budgetDeletedTitle,
      );
    } catch (error) {
      debugPrint('Delete budget error: $error');
      if (!mounted) return;
      PulseToast.show(
        context,
        strings.budgetDeleteFailedMsg,
        isError: true,
        title: strings.budgetDeleteFailedTitle,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final budgetsAsync = ref.watch(monthlyBudgetsProvider(_selectedMonth));
    final expensesAsync = ref.watch(
      monthlyExpenseTotalsProvider(_selectedMonth),
    );

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: context.pulseTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(strings),
            Expanded(
              child: budgetsAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) {
                  debugPrint('Budget loading error: $error');
                  return Center(child: Text(strings.unableToLoadBudgets));
                },
                data: (budgets) {
                  return expensesAsync.when(
                    loading: () =>
                        const Center(child: CircularProgressIndicator()),
                    error: (error, stackTrace) {
                      debugPrint('Expense totals error: $error');
                      return Center(
                        child: Text(strings.unableToCalculateExpenses),
                      );
                    },
                    data: (expenseTotals) =>
                        _buildContent(budgets, expenseTotals, strings),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openBudgetForm(),
        backgroundColor: context.pulseTheme.primaryText,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }

  Widget _buildHeader(AppStrings strings) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Row(
        children: [
          if (Navigator.of(context).canPop()) ...[
            IconButton(
              onPressed: () => Navigator.of(context).pop(),
              icon: Icon(
                Icons.arrow_back_rounded,
                color: context.pulseTheme.ink,
              ),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.monthlyBudget,
                  style: context.pulseTheme.pageTitleStyle,
                ),
                const SizedBox(height: 5),
                Text(
                  strings.manageBudgetSubtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: context.pulseTheme.muted,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: context.pulseTheme.raisedDecoration(radius: 15),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: context.pulseTheme.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(
    List<BudgetEntry> budgets,
    Map<String, int> expenseTotals,
    AppStrings strings,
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
        _buildMonthSelector(strings),
        const SizedBox(height: 20),
        _buildOverviewCard(totalBudget, totalSpent, budgets.length, strings),
        const SizedBox(height: 26),
        Row(
          children: [
            Expanded(
              child: Text(
                strings.categoryBudgets,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w500,
                  color: context.pulseTheme.ink,
                ),
              ),
            ),
            Text(
              strings.categoriesCount(budgets.length),
              style: TextStyle(fontSize: 11, color: context.pulseTheme.muted),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (budgets.isEmpty)
          _buildEmptyState(strings)
        else
          ...budgets.map(
            (budget) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildBudgetCard(
                budget,
                expenseTotals[budget.category] ?? 0,
                strings,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildMonthSelector(AppStrings strings) {
    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final isCurrentMonth =
        _selectedMonth.year == currentMonth.year &&
        _selectedMonth.month == currentMonth.month;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: context.pulseTheme.raisedDecoration(radius: 16),
      child: Row(
        children: [
          IconButton(
            onPressed: () => _changeMonth(-1),
            icon: Icon(
              Icons.chevron_left_rounded,
              color: context.pulseTheme.ink,
            ),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  strings.formatMonthYear(_selectedMonth),
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                    color: context.pulseTheme.ink,
                  ),
                ),
                if (isCurrentMonth)
                  Text(
                    strings.currentMonth,
                    style: TextStyle(
                      fontSize: 10,
                      color: context.pulseTheme.primaryText,
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            onPressed: isCurrentMonth ? null : () => _changeMonth(1),
            icon: Icon(
              Icons.chevron_right_rounded,
              color: isCurrentMonth
                  ? context.pulseTheme.line
                  : context.pulseTheme.ink,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverviewCard(
    int totalBudget,
    int totalSpent,
    int categoryCount,
    AppStrings strings,
  ) {
    final remaining = totalBudget - totalSpent;
    final progress = totalBudget <= 0
        ? 0.0
        : (totalSpent / totalBudget).clamp(0.0, 1.0).toDouble();
    final overBudget = totalSpent > totalBudget && totalBudget > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: context.pulseTheme.raisedDecoration(
        radius: AppTheme.radiusPanel,
        color: AppTheme.heroSurface,
        depth: 1.08,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.totalMonthlyBudget,
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: AppTheme.heroMuted,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            FinanceFormatter.rupiah(totalBudget),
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
                  label: strings.isId ? 'Total Terpakai' : 'Total Spent',
                  value: FinanceFormatter.rupiah(totalSpent),
                ),
              ),
              Expanded(
                child: _OverviewValue(
                  label: strings.remaining,
                  value: FinanceFormatter.rupiah(remaining),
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
                overBudget
                    ? context.pulseTheme.expense
                    : context.pulseTheme.income,
              ),
            ),
          ),
          const SizedBox(height: 11),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                overBudget
                    ? strings.budgetExceeded
                    : strings.percentUsed((progress * 100).round()),
                style: const TextStyle(
                  fontSize: 11,
                  color: AppTheme.heroMuted,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                strings.categoriesCount(categoryCount),
                style: const TextStyle(fontSize: 11, color: AppTheme.heroMuted),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetCard(BudgetEntry budget, int spent, AppStrings strings) {
    final progress = budget.amount <= 0 ? 0.0 : spent / budget.amount;
    final safeProgress = progress.clamp(0.0, 1.0).toDouble();
    final isExceeded = spent > budget.amount;
    final isWarning = progress >= 0.8 && !isExceeded;
    final statusColor = isExceeded
        ? context.pulseTheme.expense
        : isWarning
        ? const Color(0xFFE69A42)
        : context.pulseTheme.income;
    final remaining = budget.amount - spent;

    return Container(
      padding: const EdgeInsets.all(17),
      decoration: context.pulseTheme.raisedDecoration(radius: 20),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 43,
                height: 43,
                decoration: context.pulseTheme.raisedDecoration(
                  radius: 14,
                  color: AppTheme.categoryIconSurface(budget.category),
                  depth: 0.42,
                ),
                child: Icon(
                  _categoryIcon(budget.category),
                  color: AppTheme.categoryIconColor(budget.category),
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.categoryLabel(budget.category),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: context.pulseTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      isExceeded
                          ? strings.budgetExceeded
                          : isWarning
                          ? (strings.isId
                                ? 'Hampir mencapai batas'
                                : 'Almost at limit')
                          : (strings.isId ? 'Dalam anggaran' : 'Within budget'),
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
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: context.pulseTheme.muted,
                ),
                onSelected: (value) {
                  if (value == 'edit') {
                    _openBudgetForm(budget: budget);
                  } else if (value == 'delete') {
                    _deleteBudget(budget);
                  }
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'edit',
                    child: Row(
                      children: [
                        const Icon(Icons.edit_outlined, size: 18),
                        const SizedBox(width: 10),
                        Text(strings.edit),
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
                          color: context.pulseTheme.expense,
                        ),
                        const SizedBox(width: 10),
                        Text(strings.delete),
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
              backgroundColor: context.pulseTheme.primarySurface,
              valueColor: AlwaysStoppedAnimation(statusColor),
            ),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              Expanded(
                child: _BudgetAmount(
                  label: strings.isId ? 'Terpakai' : 'Spent',
                  value: FinanceFormatter.rupiah(spent),
                  color: context.pulseTheme.ink,
                ),
              ),
              Expanded(
                child: _BudgetAmount(
                  label: isExceeded ? strings.overBudget : strings.remaining,
                  value: FinanceFormatter.rupiah(
                    remaining < 0 ? remaining.abs() : remaining,
                  ),
                  color: isExceeded
                      ? context.pulseTheme.expense
                      : context.pulseTheme.income,
                  alignEnd: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              '${strings.isId ? 'Batas' : 'Limit'}: ${FinanceFormatter.rupiah(budget.amount)}',
              style: TextStyle(fontSize: 10, color: context.pulseTheme.muted),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppStrings strings) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 38),
      decoration: context.pulseTheme.raisedDecoration(radius: 20),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: context.pulseTheme.primarySurface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            ),
            child: Icon(
              Icons.account_balance_wallet_outlined,
              color: context.pulseTheme.primaryText,
              size: 32,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            strings.noBudgetsYet,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: context.pulseTheme.ink,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            strings.noBudgetsEmptySubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: context.pulseTheme.muted),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => _openBudgetForm(),
            icon: const Icon(Icons.add_rounded),
            label: Text(strings.createBudget),
          ),
        ],
      ),
    );
  }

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
          style: TextStyle(fontSize: 10, color: context.pulseTheme.muted),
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
