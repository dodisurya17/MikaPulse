import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_segmented_control.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/transaction_provider.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/transaction_detail_sheet.dart';

class _ActivityComputedView {
  const _ActivityComputedView({
    required this.groups,
    required this.totalIncome,
    required this.totalExpense,
    required this.filteredCount,
  });

  final List<MapEntry<DateTime, List<TransactionEntry>>> groups;
  final int totalIncome;
  final int totalExpense;
  final int filteredCount;
}

class ActivityPage extends ConsumerStatefulWidget {
  const ActivityPage({super.key});

  @override
  ConsumerState<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends ConsumerState<ActivityPage> {
  final TextEditingController _searchController = TextEditingController();
  Timer? _searchDebounce;
  String _searchQuery = '';
  String _selectedType = 'all';
  String? _selectedCategory;
  DateTime? _selectedDate;
  String _historyMode = 'recent'; // recent, all, or date
  int _selectedWalletId = -1;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _handleSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;
      final nextQuery = value.trim().toLowerCase();
      if (nextQuery == _searchQuery) return;
      setState(() => _searchQuery = nextQuery);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    if (_searchQuery.isEmpty) return;
    setState(() => _searchQuery = '');
  }

  Future<void> _pickDate(AppStrings strings) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: strings.filterByDate,
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedDate = selected;
        _historyMode = 'date';
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedType = 'all';
      _selectedCategory = null;
      _selectedDate = null;
      _historyMode = 'recent';
      _searchDebounce?.cancel();
      _searchController.clear();
      _searchQuery = '';
      _selectedWalletId = -1;
    });
  }

  /// Single-pass filter + income/expense sum + date grouping over SQLite's
  /// pre-sorted transactions list (O(N), no redundant sorting).
  _ActivityComputedView _computeView(
    List<TransactionEntry> transactions,
    Map<int, String> walletNames,
    AppStrings strings,
  ) {
    final query = _searchQuery;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final recentStart = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    final groups = <DateTime, List<TransactionEntry>>{};
    var totalIncome = 0;
    var totalExpense = 0;
    var filteredCount = 0;

    for (final transaction in transactions) {
      if (_selectedType != 'all' && transaction.type != _selectedType) {
        continue;
      }

      if (_selectedCategory != null &&
          transaction.category != _selectedCategory) {
        continue;
      }

      if (_selectedWalletId != -1 &&
          transaction.walletId != _selectedWalletId) {
        continue;
      }

      final txDate = transaction.transactionDate;
      final matchesPeriod = switch (_historyMode) {
        'all' => true,
        'date' =>
          _selectedDate != null &&
              txDate.year == _selectedDate!.year &&
              txDate.month == _selectedDate!.month &&
              txDate.day == _selectedDate!.day,
        _ => !txDate.isBefore(recentStart) && txDate.isBefore(tomorrow),
      };
      if (!matchesPeriod) continue;

      if (query.isNotEmpty) {
        final walletName = transaction.walletId == null
            ? ''
            : walletNames[transaction.walletId] ?? '';
        final localizedCategory = strings.categoryLabel(transaction.category);
        final matchesSearch =
            transaction.title.toLowerCase().contains(query) ||
            (transaction.note?.toLowerCase().contains(query) ?? false) ||
            transaction.category.toLowerCase().contains(query) ||
            localizedCategory.toLowerCase().contains(query) ||
            walletName.toLowerCase().contains(query);
        if (!matchesSearch) continue;
      }

      filteredCount++;
      if (transaction.type == 'income') {
        totalIncome += transaction.amount;
      } else if (transaction.type == 'expense') {
        totalExpense += transaction.amount;
      }

      final dateKey = DateTime(txDate.year, txDate.month, txDate.day);
      groups.putIfAbsent(dateKey, () => <TransactionEntry>[]).add(transaction);
    }

    return _ActivityComputedView(
      groups: groups.entries.toList(growable: false),
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      filteredCount: filteredCount,
    );
  }

  Future<void> _showTransactionDetails(TransactionEntry transaction) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionDetailSheet(transaction: transaction),
    );

    if (!mounted) return;
    final strings = ref.read(appStringsProvider);

    if (result == 'deleted') {
      PulseToast.show(
        context,
        strings.transactionDeletedMsg,
        title: strings.transactionDeletedTitle,
      );
      return;
    }

    if (result == 'edit') {
      final updated = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => AddTransactionSheet(transaction: transaction),
      );

      if (!mounted) return;
      if (updated == true) {
        PulseToast.show(
          context,
          strings.transactionUpdatedMsg,
          title: strings.transactionUpdatedTitle,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final transactionsAsync = ref.watch(transactionsProvider);
    final walletsAsync = ref.watch(walletsProvider);
    final walletNames = ref.watch(walletNamesByIdProvider);
    final categories = ref.watch(transactionCategoriesProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: context.pulseTheme.background,
      body: SafeArea(
        child: transactionsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Activity error: $error');
            return Center(child: Text(strings.unableToLoadTransactions));
          },
          data: (allTransactions) {
            return walletsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) {
                debugPrint('Wallet loading error: $error');
                return Center(child: Text(strings.unableToLoadWallets));
              },
              data: (wallets) {
                final view = _computeView(
                  allTransactions,
                  walletNames,
                  strings,
                );

                return Column(
                  children: [
                    _buildHeader(allTransactions.length, strings),
                    Expanded(
                      child: _buildActivityList(
                        categories: categories,
                        wallets: wallets,
                        view: view,
                        walletNames: walletNames,
                        strings: strings,
                      ),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildActivityList({
    required List<String> categories,
    required List<WalletEntry> wallets,
    required _ActivityComputedView view,
    required Map<int, String> walletNames,
    required AppStrings strings,
  }) {
    final headerItems = <Widget>[
      _buildSearchField(strings),
      const SizedBox(height: 16),
      _buildTypeFilters(strings),
      const SizedBox(height: 12),
      _buildHistoryScope(strings),
      const SizedBox(height: 12),
      _buildAdditionalFilters(categories, wallets, strings),
      const SizedBox(height: 20),
      _buildSummary(
        view.totalIncome,
        view.totalExpense,
        view.filteredCount,
        strings,
      ),
      const SizedBox(height: 24),
    ];
    final hasGroups = view.groups.isNotEmpty;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      itemCount: headerItems.length + (hasGroups ? view.groups.length : 1),
      itemBuilder: (context, index) {
        if (index < headerItems.length) return headerItems[index];
        if (!hasGroups) return _buildEmptyState(strings);

        final entry = view.groups[index - headerItems.length];
        return _buildDateGroup(entry.key, entry.value, walletNames, strings);
      },
    );
  }

  Widget _buildHeader(int transactionCount, AppStrings strings) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.activityTitle,
                  style: context.pulseTheme.pageTitleStyle,
                ),
                const SizedBox(height: 5),
                Text(
                  strings.activitySubtitle(transactionCount),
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
            decoration: context.pulseTheme.insetDecoration(
              radius: AppTheme.radiusControl,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              color: context.pulseTheme.primaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(AppStrings strings) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _searchController,
      builder: (context, value, child) {
        return TextField(
          controller: _searchController,
          onChanged: _handleSearchChanged,
          decoration: InputDecoration(
            hintText: strings.searchTransactionsHint,
            hintStyle: TextStyle(color: context.pulseTheme.muted, fontSize: 13),
            prefixIcon: Icon(
              Icons.search_rounded,
              color: context.pulseTheme.muted,
            ),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: strings.clear,
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close_rounded),
                  ),
            filled: true,
            fillColor: context.pulseTheme.surfaceInset,
            contentPadding: const EdgeInsets.symmetric(vertical: 15),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusControl),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusControl),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppTheme.radiusControl),
              borderSide: BorderSide(
                color: context.pulseTheme.primaryText,
                width: 1.2,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTypeFilters(AppStrings strings) {
    final options = [
      PulseSegmentOption(value: 'all', label: strings.all),
      PulseSegmentOption(value: 'income', label: strings.income),
      PulseSegmentOption(value: 'expense', label: strings.expense),
    ];

    return PulseSegmentedControl<String>(
      options: options,
      value: _selectedType,
      onChanged: (value) => setState(() => _selectedType = value),
    );
  }

  Widget _buildHistoryScope(AppStrings strings) {
    final dateLabel = _selectedDate == null
        ? strings.date
        : strings.formatShortDayMonth(_selectedDate!);

    final helperText = switch (_historyMode) {
      'all' =>
        strings.isId
            ? 'Menampilkan semua transaksi tercatat.'
            : 'Showing all recorded transactions.',
      'date' =>
        strings.isId
            ? 'Menampilkan transaksi pada ${strings.formatShortDate(_selectedDate!)}.'
            : 'Showing transactions on ${strings.formatShortDate(_selectedDate!)}.',
      _ =>
        strings.isId
            ? 'Menampilkan transaksi hari ini dan kemarin.'
            : 'Showing transactions from today and yesterday.',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PulseSegmentedControl<String>(
          options: [
            PulseSegmentOption(
              value: 'recent',
              label: strings.isId ? '2 Hari Terakhir' : 'Last 2 Days',
            ),
            PulseSegmentOption(value: 'all', label: strings.allHistory),
            PulseSegmentOption(
              value: 'date',
              label: dateLabel,
              icon: Icons.calendar_month_rounded,
            ),
          ],
          value: _historyMode,
          onChanged: (mode) {
            if (mode == 'date') {
              unawaited(_pickDate(strings));
              return;
            }
            setState(() {
              _historyMode = mode;
              _selectedDate = null;
            });
          },
        ),
        const SizedBox(height: 7),
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            helperText,
            style: TextStyle(
              fontSize: 11,
              height: 1.35,
              color: context.pulseTheme.muted,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAdditionalFilters(
    List<String> categories,
    List<WalletEntry> wallets,
    AppStrings strings,
  ) {
    const allKey = '__all__';
    final categoryOptions = [allKey, ...categories];
    final selectedValue = _selectedCategory ?? allKey;

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: context.pulseTheme.insetDecoration(
                  radius: AppTheme.radiusControl,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: categoryOptions.contains(selectedValue)
                        ? selectedValue
                        : allKey,
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: context.pulseTheme.muted,
                    ),
                    style: TextStyle(
                      color: context.pulseTheme.ink,
                      fontSize: 12,
                    ),
                    items: categoryOptions.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(
                          category == allKey
                              ? strings.allCategories
                              : strings.categoryLabel(category),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value == allKey ? null : value;
                      });
                    },
                  ),
                ),
              ),
            ),
            if (_selectedDate != null ||
                _historyMode != 'recent' ||
                _selectedCategory != null ||
                _selectedType != 'all' ||
                _selectedWalletId != -1 ||
                _searchQuery.isNotEmpty ||
                _searchController.text.isNotEmpty)
              IconButton(
                tooltip: strings.clearFilters,
                onPressed: _clearFilters,
                icon: Icon(
                  Icons.filter_alt_off_rounded,
                  color: context.pulseTheme.muted,
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: context.pulseTheme.insetDecoration(
            radius: AppTheme.radiusControl,
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedWalletId,
              isExpanded: true,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: context.pulseTheme.muted,
              ),
              style: TextStyle(color: context.pulseTheme.ink, fontSize: 12),
              items: [
                DropdownMenuItem<int>(
                  value: -1,
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 17,
                        color: context.pulseTheme.primaryText,
                      ),
                      const SizedBox(width: 9),
                      Text(strings.allWallets),
                    ],
                  ),
                ),
                ...wallets.map(
                  (wallet) => DropdownMenuItem<int>(
                    value: wallet.id,
                    child: Row(
                      children: [
                        Icon(
                          Icons.wallet_outlined,
                          size: 17,
                          color: context.pulseTheme.muted,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            wallet.isArchived
                                ? '${wallet.name}${strings.isId ? ' (Arsip)' : ' (Archived)'}'
                                : wallet.name,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedWalletId = value);
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(int income, int expense, int count, AppStrings strings) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: context.pulseTheme.raisedDecoration(
        radius: AppTheme.radiusCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  strings.isId ? 'Ringkasan Filter' : 'Filtered Summary',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: context.pulseTheme.ink,
                  ),
                ),
              ),
              Text(
                strings.filteredResults(count),
                style: TextStyle(fontSize: 11, color: context.pulseTheme.muted),
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              Expanded(
                child: _SummaryValue(
                  label: strings.income,
                  value: FinanceFormatter.rupiah(income),
                  color: context.pulseTheme.income,
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryValue(
                  label: strings.expense,
                  value: FinanceFormatter.rupiah(expense),
                  color: context.pulseTheme.expense,
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDateGroup(
    DateTime date,
    List<TransactionEntry> transactions,
    Map<int, String> walletNames,
    AppStrings strings,
  ) {
    var dailyIncome = 0;
    var dailyExpense = 0;
    for (final tx in transactions) {
      if (tx.type == 'income') {
        dailyIncome += tx.amount;
      } else if (tx.type == 'expense') {
        dailyExpense += tx.amount;
      }
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _dateGroupLabel(date, strings),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.pulseTheme.ink,
                  ),
                ),
              ),
              if (dailyIncome > 0)
                Text(
                  '+${FinanceFormatter.rupiah(dailyIncome)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: context.pulseTheme.income,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (dailyIncome > 0 && dailyExpense > 0) const SizedBox(width: 8),
              if (dailyExpense > 0)
                Text(
                  '-${FinanceFormatter.rupiah(dailyExpense)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: context.pulseTheme.expense,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: context.pulseTheme.raisedDecoration(
              radius: AppTheme.radiusCard,
            ),
            child: Column(
              children: [
                for (int index = 0; index < transactions.length; index++) ...[
                  _ActivityTransactionTile(
                    transaction: transactions[index],
                    walletName: transactions[index].walletId == null
                        ? strings.unassigned
                        : walletNames[transactions[index].walletId] ??
                              strings.unknownWallet,
                    strings: strings,
                    onTap: () => _showTransactionDetails(transactions[index]),
                  ),
                  if (index != transactions.length - 1)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(
                        height: 1,
                        color: context.pulseTheme.chartGrid,
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState(AppStrings strings) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 55),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: context.pulseTheme.primarySurface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 34,
              color: context.pulseTheme.primaryText,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            strings.noMatchingTransactions,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: context.pulseTheme.ink,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            _historyMode == 'recent'
                ? strings.noRecentTransactionsHint
                : strings.adjustFiltersHint,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: context.pulseTheme.muted),
          ),
        ],
      ),
    );
  }

  String _dateGroupLabel(DateTime date, AppStrings strings) {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final yesterday = todayOnly.subtract(const Duration(days: 1));

    if (date == todayOnly) return strings.isId ? 'Hari ini' : 'Today';
    if (date == yesterday) return strings.isId ? 'Kemarin' : 'Yesterday';
    return strings.formatFullDate(date);
  }
}

class _SummaryValue extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _SummaryValue({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(fontSize: 11, color: context.pulseTheme.muted),
            ),
          ],
        ),
        const SizedBox(height: 6),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ),
      ],
    );
  }
}

class _ActivityTransactionTile extends StatelessWidget {
  static final DateFormat _timeFormatter = DateFormat('HH:mm');

  final TransactionEntry transaction;
  final String walletName;
  final AppStrings strings;
  final VoidCallback onTap;

  const _ActivityTransactionTile({
    required this.transaction,
    required this.walletName,
    required this.strings,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';
    final note = transaction.note?.trim();
    final title = note != null && note.isNotEmpty
        ? note
        : strings.categoryLabel(transaction.title);
    final color = isIncome
        ? context.pulseTheme.income
        : context.pulseTheme.expense;
    final icon = isIncome
        ? Icons.arrow_downward_rounded
        : _categoryIcon(transaction.category);
    final background = isIncome
        ? context.pulseTheme.incomeSurface
        : AppTheme.categoryIconSurface(transaction.category);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: context.pulseTheme.raisedDecoration(
              radius: 14,
              color: background,
              depth: 0.42,
            ),
            child: Icon(
              icon,
              color: isIncome
                  ? context.pulseTheme.income
                  : AppTheme.categoryIconColor(transaction.category),
              size: 21,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: context.pulseTheme.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${strings.categoryLabel(transaction.category)} • $walletName • '
                  '${_timeFormatter.format(transaction.transactionDate)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11,
                    color: context.pulseTheme.muted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            FinanceFormatter.signedRupiah(
              transaction.amount,
              isIncome: isIncome,
            ),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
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
