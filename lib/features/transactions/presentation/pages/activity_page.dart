import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:async';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../../core/database/app_database.dart';
import '../../data/transaction_provider.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/transaction_detail_sheet.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../../../shared/widgets/pulse_segmented_control.dart';

class ActivityPage extends ConsumerStatefulWidget {
  const ActivityPage({super.key});

  @override
  ConsumerState<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends ConsumerState<ActivityPage> {
  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  static final DateFormat _dateGroupFormatter = DateFormat(
    'EEEE, dd MMMM yyyy',
  );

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

  /// Defers the expensive transaction filtering pass until typing pauses.
  /// The TextField itself still updates immediately; only the results list is
  /// rebuilt after a short debounce window.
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

  // DATE FILTER
  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Filter by date',
    );

    if (selected != null && mounted) {
      setState(() {
        _selectedDate = selected;
        _historyMode = 'date';
      });
    }
  }

  // CLEAR FILTERS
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

  // FILTER TRANSACTIONS
  // Default scope shows today and yesterday (two calendar days), not
  // an arbitrary rolling 48-hour window. Older records remain available
  // through All History or a specific date.
  List<TransactionEntry> _filterTransactions(
    List<TransactionEntry> transactions,
    Map<int, String> walletNames,
  ) {
    final query = _searchQuery;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final recentStart = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    final filtered = transactions.where((transaction) {
      final matchesType =
          _selectedType == 'all' || transaction.type == _selectedType;

      final matchesCategory =
          _selectedCategory == null ||
          transaction.category == _selectedCategory;

      final transactionDate = transaction.transactionDate;
      final matchesPeriod = switch (_historyMode) {
        'all' => true,
        'date' =>
          _selectedDate != null &&
              transactionDate.year == _selectedDate!.year &&
              transactionDate.month == _selectedDate!.month &&
              transactionDate.day == _selectedDate!.day,
        _ =>
          !transactionDate.isBefore(recentStart) &&
              transactionDate.isBefore(tomorrow),
      };

      final matchesWallet =
          _selectedWalletId == -1 || transaction.walletId == _selectedWalletId;

      final walletName = transaction.walletId == null
          ? ''
          : walletNames[transaction.walletId] ?? '';

      // Avoid allocating/joining searchable text on the common empty-query path.
      final matchesSearch =
          query.isEmpty ||
          <String>[
            transaction.title,
            transaction.note ?? '',
            transaction.category,
            walletName,
          ].join(' ').toLowerCase().contains(query);

      return matchesType &&
          matchesCategory &&
          matchesPeriod &&
          matchesWallet &&
          matchesSearch;
    }).toList();

    // Keep newest records at the top even if the provider's ordering changes.
    filtered.sort((a, b) {
      final dateOrder = b.transactionDate.compareTo(a.transactionDate);
      if (dateOrder != 0) return dateOrder;
      return b.id.compareTo(a.id);
    });

    return filtered;
  }

  // GROUP TRANSACTIONS BY DATE
  Map<DateTime, List<TransactionEntry>> _groupTransactions(
    List<TransactionEntry> transactions,
  ) {
    final groups = <DateTime, List<TransactionEntry>>{};

    for (final transaction in transactions) {
      final date = transaction.transactionDate;
      final dateKey = DateTime(date.year, date.month, date.day);

      groups.putIfAbsent(dateKey, () => []);
      groups[dateKey]!.add(transaction);
    }

    return groups;
  }

  // OPEN TRANSACTION DETAIL
  Future<void> _showTransactionDetails(TransactionEntry transaction) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return TransactionDetailSheet(transaction: transaction);
      },
    );

    if (!mounted) return;

    // DELETE SUCCESS
    if (result == 'deleted') {
      PulseToast.show(
        context,
        'Transaction deleted successfully.',
        title: 'Transaction deleted',
      );

      return;
    }

    // EDIT TRANSACTION
    if (result == 'edit') {
      final updated = await showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) {
          return AddTransactionSheet(transaction: transaction);
        },
      );

      if (!mounted) return;

      // UPDATE SUCCESS
      if (updated == true) {
        PulseToast.show(
          context,
          'Transaction updated successfully.',
          title: 'Transaction updated',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final transactionsAsync = ref.watch(transactionsProvider);
    final walletsAsync = ref.watch(walletsProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: transactionsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Activity error: $error');

            return const Center(child: Text('Unable to load transactions.'));
          },
          data: (allTransactions) {
            return walletsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) {
                debugPrint('Wallet loading error: $error');

                return const Center(child: Text('Unable to load wallets.'));
              },
              data: (wallets) {
                final walletNames = {
                  for (final wallet in wallets) wallet.id: wallet.name,
                };

                final filteredTransactions = _filterTransactions(
                  allTransactions,
                  walletNames,
                );

                final groups = _groupTransactions(filteredTransactions);

                final categories =
                    allTransactions
                        .map((transaction) => transaction.category)
                        .toSet()
                        .toList()
                      ..sort();

                final totalIncome = filteredTransactions
                    .where((transaction) => transaction.type == 'income')
                    .fold<int>(
                      0,
                      (total, transaction) => total + transaction.amount,
                    );

                final totalExpense = filteredTransactions
                    .where((transaction) => transaction.type == 'expense')
                    .fold<int>(
                      0,
                      (total, transaction) => total + transaction.amount,
                    );

                return Column(
                  children: [
                    _buildHeader(allTransactions.length),

                    Expanded(
                      child: _buildActivityList(
                        categories: categories,
                        wallets: wallets,
                        totalIncome: totalIncome,
                        totalExpense: totalExpense,
                        filteredCount: filteredTransactions.length,
                        groups: groups,
                        walletNames: walletNames,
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
    required int totalIncome,
    required int totalExpense,
    required int filteredCount,
    required Map<DateTime, List<TransactionEntry>> groups,
    required Map<int, String> walletNames,
  }) {
    // Keep the filter/summary controls as a short fixed prefix, then build
    // date groups lazily so long histories do not construct every tile at once.
    final headerItems = <Widget>[
      _buildSearchField(),
      const SizedBox(height: 16),
      _buildTypeFilters(),
      const SizedBox(height: 12),
      _buildHistoryScope(),
      const SizedBox(height: 12),
      _buildAdditionalFilters(categories, wallets),
      const SizedBox(height: 20),
      _buildSummary(totalIncome, totalExpense, filteredCount),
      const SizedBox(height: 24),
    ];
    final groupEntries = groups.entries.toList(growable: false);
    final hasGroups = groupEntries.isNotEmpty;

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      itemCount: headerItems.length + (hasGroups ? groupEntries.length : 1),
      itemBuilder: (context, index) {
        if (index < headerItems.length) return headerItems[index];
        if (!hasGroups) return _buildEmptyState();

        final entry = groupEntries[index - headerItems.length];
        return _buildDateGroup(entry.key, entry.value, walletNames);
      },
    );
  }

  // HEADER
  Widget _buildHeader(int transactionCount) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Activity', style: AppTheme.pageTitleStyle),

                const SizedBox(height: 5),

                Text(
                  '$transactionCount transactions recorded',
                  style: const TextStyle(fontSize: 12, color: AppTheme.muted),
                ),
              ],
            ),
          ),

          Container(
            width: 44,
            height: 44,
            decoration: AppTheme.insetDecoration(
              radius: AppTheme.radiusControl,
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              color: AppTheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  // SEARCH
  Widget _buildSearchField() {
    // Keep per-keystroke updates inside this small subtree. The parent page
    // only receives a debounced query update for the expensive result filter.
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _searchController,
      builder: (context, value, child) {
        return TextField(
          controller: _searchController,
          onChanged: _handleSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search transactions',
            hintStyle: const TextStyle(color: AppTheme.muted, fontSize: 13),
            prefixIcon: const Icon(Icons.search_rounded, color: AppTheme.muted),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close_rounded),
                  ),
            filled: true,
            fillColor: AppTheme.surfaceInset,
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
              borderSide: const BorderSide(color: AppTheme.primary, width: 1.2),
            ),
          ),
        );
      },
    );
  }

  // TYPE FILTERS
  Widget _buildTypeFilters() {
    const options = [
      PulseSegmentOption(value: 'all', label: 'All'),
      PulseSegmentOption(value: 'income', label: 'Income'),
      PulseSegmentOption(value: 'expense', label: 'Expense'),
    ];

    return PulseSegmentedControl<String>(
      options: options,
      value: _selectedType,
      onChanged: (value) => setState(() => _selectedType = value),
    );
  }

  // HISTORY SCOPE
  Widget _buildHistoryScope() {
    final dateLabel = _selectedDate == null
        ? 'Date'
        : DateFormat('dd MMM').format(_selectedDate!);

    final helperText = switch (_historyMode) {
      'all' => 'Showing all recorded transactions.',
      'date' =>
        'Showing transactions on ${DateFormat('dd MMM yyyy').format(_selectedDate!)}.',
      _ => 'Showing transactions from today and yesterday.',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PulseSegmentedControl<String>(
          options: [
            const PulseSegmentOption(value: 'recent', label: 'Last 2 Days'),
            const PulseSegmentOption(value: 'all', label: 'All History'),
            PulseSegmentOption(
              value: 'date',
              label: dateLabel,
              icon: Icons.calendar_month_rounded,
            ),
          ],
          value: _historyMode,
          onChanged: (mode) {
            if (mode == 'date') {
              unawaited(_pickDate());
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
            style: const TextStyle(
              fontSize: 11,
              height: 1.35,
              color: AppTheme.muted,
            ),
          ),
        ),
      ],
    );
  }

  // CATEGORY AND WALLET FILTER
  Widget _buildAdditionalFilters(
    List<String> categories,
    List<WalletEntry> wallets,
  ) {
    final categoryOptions = ['All categories', ...categories];
    final selectedValue = _selectedCategory ?? 'All categories';

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: AppTheme.insetDecoration(
                  radius: AppTheme.radiusControl,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: categoryOptions.contains(selectedValue)
                        ? selectedValue
                        : 'All categories',
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: AppTheme.muted,
                    ),
                    style: const TextStyle(color: AppTheme.ink, fontSize: 12),
                    items: categoryOptions.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category, overflow: TextOverflow.ellipsis),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        _selectedCategory = value == 'All categories'
                            ? null
                            : value;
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
                tooltip: 'Clear filters',
                onPressed: _clearFilters,
                icon: const Icon(
                  Icons.filter_alt_off_rounded,
                  color: AppTheme.muted,
                ),
              ),
          ],
        ),

        const SizedBox(height: 10),

        // WALLET FILTER
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: AppTheme.insetDecoration(radius: AppTheme.radiusControl),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedWalletId,
              isExpanded: true,
              icon: const Icon(
                Icons.keyboard_arrow_down_rounded,
                color: AppTheme.muted,
              ),
              style: const TextStyle(color: AppTheme.ink, fontSize: 12),
              items: [
                const DropdownMenuItem<int>(
                  value: -1,
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 17,
                        color: AppTheme.primary,
                      ),
                      SizedBox(width: 9),
                      Text('All wallets'),
                    ],
                  ),
                ),
                ...wallets.map(
                  (wallet) => DropdownMenuItem<int>(
                    value: wallet.id,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.wallet_outlined,
                          size: 17,
                          color: AppTheme.muted,
                        ),
                        const SizedBox(width: 9),
                        Expanded(
                          child: Text(
                            wallet.isArchived
                                ? '${wallet.name} (Archived)'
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

  // FILTERED SUMMARY
  Widget _buildSummary(int income, int expense, int count) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Filtered Summary',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
              ),

              Text(
                '$count items',
                style: const TextStyle(fontSize: 11, color: AppTheme.muted),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _SummaryValue(
                  label: 'Income',
                  value: _formatRupiah(income),
                  color: AppTheme.income,
                  icon: Icons.arrow_downward_rounded,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _SummaryValue(
                  label: 'Expense',
                  value: _formatRupiah(expense),
                  color: AppTheme.expense,
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // DATE GROUP
  Widget _buildDateGroup(
    DateTime date,
    List<TransactionEntry> transactions,
    Map<int, String> walletNames,
  ) {
    final dailyIncome = transactions
        .where((transaction) => transaction.type == 'income')
        .fold<int>(0, (total, transaction) => total + transaction.amount);

    final dailyExpense = transactions
        .where((transaction) => transaction.type == 'expense')
        .fold<int>(0, (total, transaction) => total + transaction.amount);

    return Padding(
      padding: const EdgeInsets.only(bottom: 23),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _dateGroupLabel(date),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),
              ),

              if (dailyIncome > 0)
                Text(
                  '+${_formatRupiah(dailyIncome)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.income,
                    fontWeight: FontWeight.w500,
                  ),
                ),

              if (dailyIncome > 0 && dailyExpense > 0) const SizedBox(width: 8),

              if (dailyExpense > 0)
                Text(
                  '-${_formatRupiah(dailyExpense)}',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.expense,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
            child: Column(
              children: [
                for (int index = 0; index < transactions.length; index++) ...[
                  _ActivityTransactionTile(
                    transaction: transactions[index],
                    walletName: transactions[index].walletId == null
                        ? 'Unassigned'
                        : walletNames[transactions[index].walletId] ??
                              'Unknown wallet',
                    onTap: () {
                      _showTransactionDetails(transactions[index]);
                    },
                  ),

                  if (index != transactions.length - 1)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: AppTheme.chartGrid),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // EMPTY STATE
  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 55),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppTheme.primarySurface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            ),
            child: const Icon(
              Icons.receipt_long_outlined,
              size: 34,
              color: AppTheme.primary,
            ),
          ),

          const SizedBox(height: 16),

          const Text(
            'No transactions found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: AppTheme.ink,
            ),
          ),

          const SizedBox(height: 7),

          const Text(
            'Try changing your search or filters.',
            style: TextStyle(fontSize: 12, color: AppTheme.muted),
          ),
        ],
      ),
    );
  }

  // DATE LABEL
  String _dateGroupLabel(DateTime date) {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    final yesterday = todayOnly.subtract(const Duration(days: 1));

    if (date == todayOnly) return 'Today';
    if (date == yesterday) return 'Yesterday';

    return _dateGroupFormatter.format(date);
  }

  // RUPIAH FORMATTER
  String _formatRupiah(int amount) {
    return _rupiahFormatter.format(amount);
  }
}

// SUMMARY VALUE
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
              style: const TextStyle(fontSize: 11, color: AppTheme.muted),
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

// ACTIVITY TRANSACTION TILE
class _ActivityTransactionTile extends StatelessWidget {
  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );
  static final DateFormat _timeFormatter = DateFormat('HH:mm');

  final TransactionEntry transaction;
  final String walletName;
  final VoidCallback onTap;

  const _ActivityTransactionTile({
    required this.transaction,
    required this.walletName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.type == 'income';

    final note = transaction.note?.trim();

    final title = note != null && note.isNotEmpty ? note : transaction.title;

    final color = isIncome ? AppTheme.income : AppTheme.expense;

    final icon = isIncome
        ? Icons.arrow_downward_rounded
        : _categoryIcon(transaction.category);

    final background = isIncome
        ? AppTheme.incomeSurface
        : _categoryBackground(transaction.category);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: AppTheme.raisedDecoration(
              radius: 14,
              color: background,
              depth: 0.42,
            ),
            child: Icon(
              icon,
              color: isIncome
                  ? AppTheme.income
                  : _categoryColor(transaction.category),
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
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppTheme.ink,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '${transaction.category} • $walletName • '
                  '${_ActivityTransactionTile._timeFormatter.format(transaction.transactionDate)}',
                  style: const TextStyle(fontSize: 11, color: AppTheme.muted),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Text(
            '${isIncome ? '+' : '-'} ${_formatRupiah(transaction.amount)}',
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

  String _formatRupiah(int amount) {
    return _rupiahFormatter.format(amount);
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

  Color _categoryColor(String category) => AppTheme.categoryIconColor(category);

  Color _categoryBackground(String category) =>
      AppTheme.categoryIconSurface(category);
}
