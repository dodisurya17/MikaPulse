import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:async';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/finance/pulse_financial_math.dart';
import '../../../../core/refresh/pulse_refresh_coordinator.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_refresh_indicator.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../../core/database/app_database.dart';
import '../../data/transaction_provider.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/transaction_detail_sheet.dart';
import '../../../loans/presentation/widgets/outstanding_loans_card.dart';
import '../../../savings/data/savings_provider.dart';
import '../../../savings/domain/savings_models.dart';
import '../../../savings/presentation/widgets/savings_goals_summary_card.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../../../shared/widgets/pulse_segmented_control.dart';

class ActivityPage extends ConsumerStatefulWidget {
  const ActivityPage({super.key});

  @override
  ConsumerState<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends ConsumerState<ActivityPage> {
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

  // Single-pass filter + income/expense sum + date grouping over SQLite's
  // pre-sorted transactions list plus real Savings Transfers (which appear as
  // one logical Activity item without inflating ordinary Income or Expense).
  ({
    Map<DateTime, List<_ActivityFeedItem>> groups,
    int totalIncome,
    int totalExpense,
    int filteredCount,
  })
  _computeActivityData(
    List<TransactionEntry> transactions,
    List<TransferEntry> savingsTransfers,
    Map<int, String> walletNames,
    Map<int, String> goalNames,
  ) {
    final query = _searchQuery;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final recentStart = today.subtract(const Duration(days: 1));
    final tomorrow = today.add(const Duration(days: 1));

    final groups = <DateTime, List<_ActivityFeedItem>>{};
    var totalIncome = 0;
    var totalExpense = 0;
    var filteredCount = 0;

    for (final transaction in transactions) {
      final isIncome = PulseFinancialMath.isIncomeType(transaction.type);
      final isExpense = PulseFinancialMath.isExpenseType(transaction.type);

      if (_selectedType == 'income' && !isIncome) {
        continue;
      }
      if (_selectedType == 'expense' && !isExpense) {
        continue;
      }

      if (_selectedCategory != null &&
          PulseFinancialMath.normalizeCategory(transaction.category) !=
              PulseFinancialMath.normalizeCategory(_selectedCategory!)) {
        continue;
      }

      if (_selectedWalletId != -1 &&
          transaction.walletId != _selectedWalletId) {
        continue;
      }

      final transactionDate = PulseFinancialMath.toLocalTimestamp(
        transaction.transactionDate,
      );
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
      if (!matchesPeriod) continue;

      if (query.isNotEmpty) {
        final walletName = transaction.walletId == null
            ? ''
            : walletNames[transaction.walletId] ?? '';
        final matchesSearch =
            transaction.title.toLowerCase().contains(query) ||
            (transaction.note?.toLowerCase().contains(query) ?? false) ||
            transaction.category.toLowerCase().contains(query) ||
            walletName.toLowerCase().contains(query);
        if (!matchesSearch) continue;
      }

      filteredCount++;
      if (isIncome) {
        totalIncome += transaction.amount;
      } else if (isExpense) {
        totalExpense += transaction.amount;
      }

      final dateKey = DateTime(
        transactionDate.year,
        transactionDate.month,
        transactionDate.day,
      );
      groups
          .putIfAbsent(dateKey, () => <_ActivityFeedItem>[])
          .add(_ActivityFeedItem.transaction(transaction, transactionDate));
    }

    // Include real Savings Transfers only when not filtering strictly by
    // ordinary Income/Expense or a specific expense/income category.
    if (_selectedType == 'all' && _selectedCategory == null) {
      for (final transfer in savingsTransfers) {
        if (transfer.isVoided) continue;
        final kind = PulseTransferKind.fromStorageKey(transfer.kind);
        if (!kind.isSavings) continue;

        if (_selectedWalletId != -1 &&
            transfer.sourceWalletId != _selectedWalletId &&
            transfer.destinationWalletId != _selectedWalletId) {
          continue;
        }

        final transferDate = PulseFinancialMath.toLocalTimestamp(
          transfer.transferDate,
        );
        final matchesPeriod = switch (_historyMode) {
          'all' => true,
          'date' =>
            _selectedDate != null &&
                transferDate.year == _selectedDate!.year &&
                transferDate.month == _selectedDate!.month &&
                transferDate.day == _selectedDate!.day,
          _ =>
            !transferDate.isBefore(recentStart) &&
                transferDate.isBefore(tomorrow),
        };
        if (!matchesPeriod) continue;

        final sourceName = walletNames[transfer.sourceWalletId] ?? 'Wallet';
        final destName = walletNames[transfer.destinationWalletId] ?? 'Wallet';
        final goalName = transfer.savingsGoalId == null
            ? ''
            : goalNames[transfer.savingsGoalId] ?? '';

        if (query.isNotEmpty) {
          final matchesSearch =
              kind.label.toLowerCase().contains(query) ||
              sourceName.toLowerCase().contains(query) ||
              destName.toLowerCase().contains(query) ||
              goalName.toLowerCase().contains(query) ||
              (transfer.note?.toLowerCase().contains(query) ?? false);
          if (!matchesSearch) continue;
        }

        filteredCount++;
        final dateKey = DateTime(
          transferDate.year,
          transferDate.month,
          transferDate.day,
        );
        groups
            .putIfAbsent(dateKey, () => <_ActivityFeedItem>[])
            .add(_ActivityFeedItem.savingsTransfer(transfer, transferDate));
      }
    }

    // Sort groups by date descending and items inside each date group newest first.
    final sortedKeys = groups.keys.toList()..sort((a, b) => b.compareTo(a));
    final sortedGroups = <DateTime, List<_ActivityFeedItem>>{};
    for (final key in sortedKeys) {
      final items = groups[key]!
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
      sortedGroups[key] = items;
    }

    return (
      groups: sortedGroups,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      filteredCount: filteredCount,
    );
  }

  Future<void> _showSavingsTransferDetails(
    TransferEntry transfer,
    Map<int, String> walletNames,
    Map<int, String> goalNames,
  ) async {
    final kind = PulseTransferKind.fromStorageKey(transfer.kind);
    final sourceName = walletNames[transfer.sourceWalletId] ?? 'Wallet';
    final destName = walletNames[transfer.destinationWalletId] ?? 'Wallet';
    final goalName = transfer.savingsGoalId == null
        ? 'Unallocated Savings'
        : goalNames[transfer.savingsGoalId] ?? 'Savings Goal';
    final dateText = DateFormat(
      'dd MMM yyyy · HH:mm',
    ).format(PulseFinancialMath.toLocalTimestamp(transfer.transferDate));

    final shouldReverse = await showModalBottomSheet<bool>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final tokens = sheetContext.pulseTheme;
        return Container(
          decoration: BoxDecoration(
            color: tokens.background,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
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
                      Expanded(
                        child: Text(
                          kind.label,
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w600,
                            color: tokens.ink,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.incomeSurface,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          'Completed',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: tokens.income,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    PulseFormatter.rupiah(transfer.amount),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: tokens.ink,
                    ),
                  ),
                  const SizedBox(height: 16),
                  _transferDetailRow(tokens, 'From', sourceName),
                  const SizedBox(height: 6),
                  _transferDetailRow(tokens, 'To', destName),
                  const SizedBox(height: 6),
                  _transferDetailRow(tokens, 'Goal', goalName),
                  const SizedBox(height: 6),
                  _transferDetailRow(tokens, 'Date & Time', dateText),
                  if (transfer.note != null && transfer.note!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    _transferDetailRow(tokens, 'Note', transfer.note!),
                  ],
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () => Navigator.pop(sheetContext, true),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: tokens.expense,
                        side: BorderSide(color: tokens.expense),
                      ),
                      icon: const Icon(Icons.undo_rounded, size: 18),
                      label: const Text('Reverse Savings Transfer'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );

    if (!mounted || shouldReverse != true) return;
    try {
      await ref
          .read(savingsRepositoryProvider)
          .voidSavingsTransfer(transfer.id);
      if (!mounted) return;
      PulseToast.show(
        context,
        'Savings transfer reversed and balances restored.',
        title: 'Transfer reversed',
      );
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Bad state: ', ''),
        isError: true,
        title: 'Cannot reverse transfer',
      );
    }
  }

  Widget _transferDetailRow(
    PulseThemeTokens tokens,
    String label,
    String value,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: tokens.muted)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
        ),
      ],
    );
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
    final tokens = context.pulseTheme;
    final transactionsAsync = ref.watch(transactionsProvider);
    final savingsTransfers = ref
        .watch(savingsTransfersStreamProvider)
        .maybeWhen(
          data: (items) => items,
          orElse: () => const <TransferEntry>[],
        );
    final goalNames = ref
        .watch(savingsGoalsStreamProvider)
        .maybeWhen(
          data: (goals) => <int, String>{for (final g in goals) g.id: g.name},
          orElse: () => const <int, String>{},
        );
    final walletsAsync = ref.watch(walletsProvider);
    final walletNames = ref.watch(walletNamesByIdProvider);
    final categories = ref.watch(transactionCategoriesProvider);

    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: PulseStyleBackdrop(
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
                final computed = _computeActivityData(
                  allTransactions,
                  savingsTransfers,
                  walletNames,
                  goalNames,
                );

                return _buildActivityList(
                  topInset: topInset,
                  transactionCount:
                      allTransactions.length + savingsTransfers.length,
                  tokens: tokens,
                  categories: categories,
                  wallets: wallets,
                  totalIncome: computed.totalIncome,
                  totalExpense: computed.totalExpense,
                  filteredCount: computed.filteredCount,
                  groups: computed.groups,
                  walletNames: walletNames,
                  goalNames: goalNames,
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildActivityList({
    required double topInset,
    required int transactionCount,
    required PulseThemeTokens tokens,
    required List<String> categories,
    required List<WalletEntry> wallets,
    required int totalIncome,
    required int totalExpense,
    required int filteredCount,
    required Map<DateTime, List<_ActivityFeedItem>> groups,
    required Map<int, String> walletNames,
    required Map<int, String> goalNames,
  }) {
    // Keep the page header and filter/summary controls as a short fixed prefix
    // inside the refreshable scroll view so pull-to-refresh drops consistently
    // from the very top edge of the screen.
    final headerItems = <Widget>[
      _buildHeader(tokens, transactionCount),
      const SizedBox(height: 18),
      const Row(
        children: [
          Expanded(child: OutstandingLoansCard(compact: true)),
          SizedBox(width: 10),
          Expanded(child: SavingsGoalsSummaryCard(compact: true)),
        ],
      ),
      const SizedBox(height: 16),
      _buildSearchField(tokens),
      const SizedBox(height: 16),
      _buildTypeFilters(),
      const SizedBox(height: 12),
      _buildHistoryScope(tokens),
      const SizedBox(height: 12),
      _buildAdditionalFilters(tokens, categories, wallets),
      const SizedBox(height: 20),
      _buildSummary(tokens, totalIncome, totalExpense, filteredCount),
      const SizedBox(height: 24),
    ];
    final groupEntries = groups.entries.toList(growable: false);
    final hasGroups = groupEntries.isNotEmpty;

    return PulseRefreshIndicator(
      edgeOffset: topInset,
      onRefresh: () => ref
          .read(pulseRefreshCoordinatorProvider)
          .refresh(PulseRefreshScope.activity),
      child: ListView.builder(
        key: const PageStorageKey<String>('activity-list'),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, topInset + 22, 20, 112),
        itemCount: headerItems.length + (hasGroups ? groupEntries.length : 1),
        itemBuilder: (context, index) {
          if (index < headerItems.length) return headerItems[index];
          if (!hasGroups) return _buildEmptyState(tokens);

          final entry = groupEntries[index - headerItems.length];
          return _buildDateGroup(
            tokens,
            entry.key,
            entry.value,
            walletNames,
            goalNames,
          );
        },
      ),
    );
  }

  // HEADER
  Widget _buildHeader(PulseThemeTokens tokens, int transactionCount) {
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;
    return Row(
      children: [
        if (isFlat) ...[
          Container(
            width: 5,
            height: 36,
            decoration: BoxDecoration(
              color: tokens.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Activity', style: tokens.pageTitleStyle),

              const SizedBox(height: 5),

              Text(
                '$transactionCount transactions recorded',
                style: TextStyle(fontSize: 12, color: tokens.muted),
              ),
            ],
          ),
        ),

        Container(
          width: 44,
          height: 44,
          decoration: tokens.iconWellDecoration(
            fill: tokens.primarySurface,
            accentColor: tokens.primary,
            radius: tokens.dynamicControlRadius,
          ),
          child: Icon(
            Icons.receipt_long_rounded,
            color: tokens.iconWellForeground(tokens.primaryText),
          ),
        ),
      ],
    );
  }

  // SEARCH
  Widget _buildSearchField(PulseThemeTokens tokens) {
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
            hintStyle: TextStyle(color: tokens.muted, fontSize: 13),
            prefixIcon: Icon(Icons.search_rounded, color: tokens.muted),
            suffixIcon: value.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: _clearSearch,
                    icon: const Icon(Icons.close_rounded),
                  ),
            filled: true,
            fillColor: tokens.surfaceInset,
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
              borderSide: BorderSide(color: tokens.primary, width: 1.2),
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
  Widget _buildHistoryScope(PulseThemeTokens tokens) {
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
            style: TextStyle(fontSize: 11, height: 1.35, color: tokens.muted),
          ),
        ),
      ],
    );
  }

  // CATEGORY AND WALLET FILTER
  Widget _buildAdditionalFilters(
    PulseThemeTokens tokens,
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
                decoration: tokens.insetDecoration(
                  radius: AppTheme.radiusControl,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    isExpanded: true,
                    dropdownColor: tokens.surface,
                    value: categoryOptions.contains(selectedValue)
                        ? selectedValue
                        : 'All categories',
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: tokens.muted,
                    ),
                    style: TextStyle(color: tokens.ink, fontSize: 12),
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
                icon: Icon(Icons.filter_alt_off_rounded, color: tokens.muted),
              ),
          ],
        ),

        const SizedBox(height: 10),

        // WALLET FILTER
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: tokens.insetDecoration(radius: AppTheme.radiusControl),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<int>(
              value: _selectedWalletId,
              isExpanded: true,
              dropdownColor: tokens.surface,
              icon: Icon(
                Icons.keyboard_arrow_down_rounded,
                color: tokens.muted,
              ),
              style: TextStyle(color: tokens.ink, fontSize: 12),
              items: [
                DropdownMenuItem<int>(
                  value: -1,
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        size: 17,
                        color: tokens.primaryText,
                      ),
                      const SizedBox(width: 9),
                      const Text('All wallets'),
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
                          color: tokens.muted,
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
  Widget _buildSummary(
    PulseThemeTokens tokens,
    int income,
    int expense,
    int count,
  ) {
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusCard,
        emphasize: tokens.style.usesBentoFraming,
        accentEdgeColor: tokens.styleId == PulseInterfaceStyleId.flatDesign
            ? tokens.primary
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Filtered Summary',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),
              ),

              Text(
                '$count items',
                style: TextStyle(fontSize: 11, color: tokens.muted),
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
                  color: tokens.income,
                  icon: Icons.arrow_downward_rounded,
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: _SummaryValue(
                  label: 'Expense',
                  value: _formatRupiah(expense),
                  color: tokens.expense,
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
    PulseThemeTokens tokens,
    DateTime date,
    List<_ActivityFeedItem> items,
    Map<int, String> walletNames,
    Map<int, String> goalNames,
  ) {
    final dailyIncome = items
        .where((item) => item.transaction?.type == 'income')
        .fold<int>(0, (total, item) => total + item.transaction!.amount);

    final dailyExpense = items
        .where((item) => item.transaction?.type == 'expense')
        .fold<int>(0, (total, item) => total + item.transaction!.amount);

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
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),
              ),

              if (dailyIncome > 0)
                Text(
                  '+${_formatRupiah(dailyIncome)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: tokens.income,
                    fontWeight: FontWeight.w500,
                  ),
                ),

              if (dailyIncome > 0 && dailyExpense > 0) const SizedBox(width: 8),

              if (dailyExpense > 0)
                Text(
                  '-${_formatRupiah(dailyExpense)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: tokens.expense,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
            child: Column(
              children: [
                for (int index = 0; index < items.length; index++) ...[
                  if (items[index].transaction != null)
                    _ActivityTransactionTile(
                      transaction: items[index].transaction!,
                      walletName: items[index].transaction!.walletId == null
                          ? 'Unassigned'
                          : walletNames[items[index].transaction!.walletId] ??
                                'Unknown wallet',
                      onTap: () {
                        _showTransactionDetails(items[index].transaction!);
                      },
                    )
                  else if (items[index].savingsTransfer != null)
                    _ActivitySavingsTransferTile(
                      transfer: items[index].savingsTransfer!,
                      sourceName:
                          walletNames[items[index]
                              .savingsTransfer!
                              .sourceWalletId] ??
                          'Wallet',
                      destinationName:
                          walletNames[items[index]
                              .savingsTransfer!
                              .destinationWalletId] ??
                          'Wallet',
                      goalName:
                          items[index].savingsTransfer!.savingsGoalId == null
                          ? null
                          : goalNames[items[index]
                                .savingsTransfer!
                                .savingsGoalId],
                      selectedWalletId: _selectedWalletId,
                      onTap: () => _showSavingsTransferDetails(
                        items[index].savingsTransfer!,
                        walletNames,
                        goalNames,
                      ),
                    ),

                  if (index != items.length - 1)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Divider(height: 1, color: tokens.chartGrid),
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
  Widget _buildEmptyState(PulseThemeTokens tokens) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 55),
      child: Column(
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: tokens.primarySurface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            ),
            child: Icon(
              Icons.receipt_long_outlined,
              size: 34,
              color: tokens.primaryText,
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'No transactions found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: tokens.ink,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Try changing your search or filters.',
            style: TextStyle(fontSize: 12, color: tokens.muted),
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
  String _formatRupiah(int amount) => PulseFormatter.rupiah(amount);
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
    final tokens = context.pulseTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: color),

            const SizedBox(width: 5),

            Text(label, style: TextStyle(fontSize: 11, color: tokens.muted)),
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
    final tokens = context.pulseTheme;
    final isIncome = transaction.type == 'income';

    final note = transaction.note?.trim();

    final title = note != null && note.isNotEmpty ? note : transaction.title;

    final color = isIncome ? tokens.income : tokens.expense;

    final icon = isIncome
        ? Icons.arrow_downward_rounded
        : _categoryIcon(transaction.category);

    final background = isIncome
        ? tokens.incomeSurface
        : tokens.categoryIconSurface(transaction.category);

    final iconColor = isIncome
        ? tokens.income
        : tokens.categoryIconColor(transaction.category);
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: tokens.iconWellDecoration(
              fill: background,
              accentColor: iconColor,
              radius: 14,
            ),
            child: Icon(
              icon,
              color: tokens.iconWellForeground(iconColor),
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
                    fontWeight: isFlat ? FontWeight.w700 : FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  '${transaction.category} • $walletName • '
                  '${_ActivityTransactionTile._timeFormatter.format(transaction.transactionDate)}',
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Text(
            '${isIncome ? '+' : '-'} ${_formatRupiah(transaction.amount)}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: isFlat ? FontWeight.w800 : FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _formatRupiah(int amount) => PulseFormatter.rupiah(amount);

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

class _ActivityFeedItem {
  const _ActivityFeedItem._({
    required this.timestamp,
    this.transaction,
    this.savingsTransfer,
  });

  factory _ActivityFeedItem.transaction(
    TransactionEntry tx,
    DateTime localDate,
  ) => _ActivityFeedItem._(timestamp: localDate, transaction: tx);

  factory _ActivityFeedItem.savingsTransfer(
    TransferEntry transfer,
    DateTime localDate,
  ) => _ActivityFeedItem._(timestamp: localDate, savingsTransfer: transfer);

  final DateTime timestamp;
  final TransactionEntry? transaction;
  final TransferEntry? savingsTransfer;
}

class _ActivitySavingsTransferTile extends StatelessWidget {
  const _ActivitySavingsTransferTile({
    required this.transfer,
    required this.sourceName,
    required this.destinationName,
    required this.goalName,
    required this.selectedWalletId,
    required this.onTap,
  });

  final TransferEntry transfer;
  final String sourceName;
  final String destinationName;
  final String? goalName;
  final int selectedWalletId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final kind = PulseTransferKind.fromStorageKey(transfer.kind);
    final isWithdrawal = kind == PulseTransferKind.savingsWithdrawal;
    final color = isWithdrawal ? tokens.warning : tokens.income;
    final surface = isWithdrawal ? tokens.warningSurface : tokens.incomeSurface;

    final timeLabel = DateFormat(
      'HH:mm',
    ).format(PulseFinancialMath.toLocalTimestamp(transfer.transferDate));

    final String directionPrefix;
    final String amountText;
    if (selectedWalletId == transfer.sourceWalletId) {
      directionPrefix = 'Outgoing · ';
      amountText = '- ${PulseFormatter.rupiah(transfer.amount)}';
    } else if (selectedWalletId == transfer.destinationWalletId) {
      directionPrefix = 'Incoming · ';
      amountText = '+ ${PulseFormatter.rupiah(transfer.amount)}';
    } else {
      directionPrefix = '';
      amountText = PulseFormatter.rupiah(transfer.amount);
    }

    final routeLine = '$directionPrefix$sourceName → $destinationName';

    return InkWell(
      key: ValueKey('activity-savings-transfer-${transfer.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: tokens.iconWellDecoration(
              fill: surface,
              accentColor: color,
              radius: 14,
            ),
            child: Icon(
              isWithdrawal ? Icons.outbox_rounded : Icons.savings_outlined,
              color: tokens.iconWellForeground(color),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kind.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  routeLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11.5, color: tokens.secondary),
                ),
                const SizedBox(height: 2),
                Text(
                  '${goalName ?? 'Unallocated'} · $timeLabel · Completed',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: tokens.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amountText,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
