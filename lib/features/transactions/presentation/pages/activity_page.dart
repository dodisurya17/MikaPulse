import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/refresh/pulse_refresh_coordinator.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_refresh_indicator.dart';
import '../../../../shared/widgets/pulse_segmented_control.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../activity/data/unified_activity_provider.dart';
import '../../../activity/domain/unified_activity_models.dart';
import '../../../demon_court/presentation/widgets/demon_court_review_action_bar.dart';
import '../../../loans/presentation/pages/loan_detail_page.dart';
import '../../../loans/presentation/widgets/outstanding_loans_card.dart';
import '../../../savings/presentation/pages/savings_goal_detail_page.dart';
import '../../../savings/presentation/widgets/savings_goals_summary_card.dart';
import '../../../wallets/data/wallet_provider.dart';
import '../../data/transaction_provider.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/transaction_detail_sheet.dart';

class ActivityPage extends ConsumerStatefulWidget {
  const ActivityPage({super.key});

  @override
  ConsumerState<ActivityPage> createState() => _ActivityPageState();
}

class _ActivityPageState extends ConsumerState<ActivityPage> {
  static const int _pageSize = 40;
  static final DateFormat _dateGroupFormatter = DateFormat(
    'EEEE, dd MMMM yyyy',
  );
  static final DateFormat _shortDateFormatter = DateFormat('dd MMM');
  static final DateFormat _fullDateFormatter = DateFormat('dd MMM yyyy');
  static final DateFormat _timeFormatter = DateFormat('HH:mm');

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  Timer? _searchDebounce;
  String _searchQuery = '';
  UnifiedActivityFilter _selectedFilter = UnifiedActivityFilter.all;
  String? _selectedCategory;
  DateTime? _selectedDate;
  UnifiedActivityHistoryMode _historyMode = UnifiedActivityHistoryMode.recent;
  int _selectedWalletId = -1;
  int _visibleLimit = _pageSize;
  bool _hasMoreItems = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.removeListener(_handleScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _handleScroll() {
    if (!_hasMoreItems || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.extentAfter < 320) {
      setState(() => _visibleLimit += _pageSize);
    }
  }

  void _loadMore() {
    if (!_hasMoreItems) return;
    setState(() => _visibleLimit += _pageSize);
  }

  /// Defers activity filtering until typing pauses so the input field stays
  /// completely responsive on large histories.
  void _handleSearchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 220), () {
      if (!mounted) return;

      final nextQuery = value.trim().toLowerCase();
      if (nextQuery == _searchQuery) return;

      setState(() {
        _searchQuery = nextQuery;
        _visibleLimit = _pageSize;
      });
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    _searchController.clear();
    if (_searchQuery.isEmpty) return;
    setState(() {
      _searchQuery = '';
      _visibleLimit = _pageSize;
    });
  }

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
        _historyMode = UnifiedActivityHistoryMode.date;
        _visibleLimit = _pageSize;
      });
    }
  }

  void _clearFilters() {
    setState(() {
      _selectedFilter = UnifiedActivityFilter.all;
      _selectedCategory = null;
      _selectedDate = null;
      _historyMode = UnifiedActivityHistoryMode.recent;
      _searchDebounce?.cancel();
      _searchController.clear();
      _searchQuery = '';
      _selectedWalletId = -1;
      _visibleLimit = _pageSize;
    });
  }

  bool get _hasActiveFilters =>
      _selectedDate != null ||
      _historyMode != UnifiedActivityHistoryMode.recent ||
      _selectedCategory != null ||
      _selectedFilter != UnifiedActivityFilter.all ||
      _selectedWalletId != -1 ||
      _searchQuery.isNotEmpty ||
      _searchController.text.isNotEmpty;

  Future<void> _openActivityItem(UnifiedActivityItem item) async {
    switch (item.type) {
      case UnifiedActivityType.income:
      case UnifiedActivityType.expense:
        final tx = item.sourceTransaction;
        if (tx != null) {
          await _showTransactionDetails(tx);
        }
        return;
      case UnifiedActivityType.loanDisbursement:
      case UnifiedActivityType.loanRepayment:
        final loanId = item.loanId;
        if (loanId != null && mounted) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => LoanDetailPage(loanId: loanId),
            ),
          );
        }
        return;
      case UnifiedActivityType.savingsLegacy:
        final goalId = item.sourceSavingsMovement?.goalId;
        if (goalId != null && mounted) {
          await Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => SavingsGoalDetailPage(goalId: goalId),
            ),
          );
        }
        return;
    }
  }

  Future<void> _showTransactionDetails(TransactionEntry transaction) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => TransactionDetailSheet(transaction: transaction),
    );

    if (!mounted) return;

    if (result == 'deleted') {
      PulseToast.show(
        context,
        'Transaction deleted successfully.',
        title: 'Transaction deleted',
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
          'Transaction updated successfully.',
          title: 'Transaction updated',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final activityAsync = ref.watch(unifiedActivityItemsProvider);
    final hasLegacySavings = ref.watch(hasLegacySavingsActivityProvider);
    final walletsAsync = ref.watch(walletsProvider);
    final categories = ref.watch(transactionCategoriesProvider);

    final topInset = MediaQuery.paddingOf(context).top;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: tokens.background,
      body: PulseStyleBackdrop(
        child: activityAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, stackTrace) {
            debugPrint('Activity error: $error');
            return const Center(child: Text('Unable to load activity.'));
          },
          data: (allItems) {
            return walletsAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stackTrace) {
                debugPrint('Wallet loading error: $error');
                return const Center(child: Text('Unable to load wallets.'));
              },
              data: (wallets) {
                final effectiveFilter =
                    (!hasLegacySavings &&
                        _selectedFilter == UnifiedActivityFilter.savings)
                    ? UnifiedActivityFilter.all
                    : _selectedFilter;

                final pageResult = UnifiedActivityProjector.queryAndPaginate(
                  allItems,
                  UnifiedActivityQuery(
                    filter: effectiveFilter,
                    historyMode: _historyMode,
                    selectedDate: _selectedDate,
                    selectedCategory: _selectedCategory,
                    selectedWalletId: _selectedWalletId,
                    searchQuery: _searchQuery,
                    limit: _visibleLimit,
                  ),
                );
                _hasMoreItems = pageResult.hasMore;

                return _buildActivityList(
                  topInset: topInset,
                  totalRecordedCount: allItems.length,
                  tokens: tokens,
                  categories: categories,
                  wallets: wallets,
                  hasLegacySavings: hasLegacySavings,
                  effectiveFilter: effectiveFilter,
                  result: pageResult,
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
    required int totalRecordedCount,
    required PulseThemeTokens tokens,
    required List<String> categories,
    required List<WalletEntry> wallets,
    required bool hasLegacySavings,
    required UnifiedActivityFilter effectiveFilter,
    required UnifiedActivityPageResult result,
  }) {
    final headerItems = <Widget>[
      _buildHeader(tokens, totalRecordedCount),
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
      const SizedBox(height: 14),
      _buildTypeFilters(
        tokens,
        selectedFilter: effectiveFilter,
        includeSavings: hasLegacySavings,
      ),
      const SizedBox(height: 12),
      _buildHistoryScope(tokens),
      const SizedBox(height: 12),
      _buildAdditionalFilters(tokens, categories, wallets),
      const SizedBox(height: 20),
      _buildSummary(tokens, result),
      const SizedBox(height: 14),
      const RepaintBoundary(child: DemonCourtDailyReviewBanner()),
      const SizedBox(height: 20),
    ];

    final groupEntries = result.groups.entries.toList(growable: false);
    final hasGroups = groupEntries.isNotEmpty;
    final footerCount = (hasGroups && result.hasMore) ? 1 : 0;
    final contentCount = hasGroups ? groupEntries.length + footerCount : 1;

    return PulseRefreshIndicator(
      edgeOffset: topInset,
      onRefresh: () => ref
          .read(pulseRefreshCoordinatorProvider)
          .refresh(PulseRefreshScope.activity),
      child: ListView.builder(
        key: const PageStorageKey<String>('activity-list'),
        controller: _scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: EdgeInsets.fromLTRB(20, topInset + 22, 20, 112),
        itemCount: headerItems.length + contentCount,
        itemBuilder: (context, index) {
          if (index < headerItems.length) return headerItems[index];
          if (!hasGroups) return _buildEmptyState(tokens);

          final bodyIndex = index - headerItems.length;
          if (bodyIndex == groupEntries.length) {
            return _buildLoadMoreFooter(tokens, result);
          }

          final entry = groupEntries[bodyIndex];
          return RepaintBoundary(
            child: _buildDateGroup(tokens, entry.key, entry.value),
          );
        },
      ),
    );
  }

  Widget _buildHeader(PulseThemeTokens tokens, int totalCount) {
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
                '$totalCount activities recorded',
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

  Widget _buildSearchField(PulseThemeTokens tokens) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _searchController,
      builder: (context, value, child) {
        return TextField(
          key: const ValueKey('activity-search-field'),
          controller: _searchController,
          onChanged: _handleSearchChanged,
          decoration: InputDecoration(
            hintText: 'Search activity, borrower, wallet',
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

  Widget _buildTypeFilters(
    PulseThemeTokens tokens, {
    required UnifiedActivityFilter selectedFilter,
    required bool includeSavings,
  }) {
    final options = <UnifiedActivityFilter>[
      UnifiedActivityFilter.all,
      UnifiedActivityFilter.income,
      UnifiedActivityFilter.expense,
      UnifiedActivityFilter.loans,
      UnifiedActivityFilter.repayments,
      if (includeSavings) UnifiedActivityFilter.savings,
    ];

    return SizedBox(
      height: 38,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final option = options[index];
          final selected = option == selectedFilter;
          return _ActivityFilterChip(
            key: ValueKey('activity-filter-${option.name}'),
            label: option.label,
            selected: selected,
            onTap: () {
              if (option == _selectedFilter) return;
              setState(() {
                _selectedFilter = option;
                _visibleLimit = _pageSize;
                if (option == UnifiedActivityFilter.loans ||
                    option == UnifiedActivityFilter.repayments ||
                    option == UnifiedActivityFilter.savings) {
                  _selectedCategory = null;
                }
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildHistoryScope(PulseThemeTokens tokens) {
    final dateLabel = _selectedDate == null
        ? 'Date'
        : _shortDateFormatter.format(_selectedDate!);

    final helperText = switch (_historyMode) {
      UnifiedActivityHistoryMode.all => 'Showing all recorded activity.',
      UnifiedActivityHistoryMode.date =>
        'Showing activity on ${_fullDateFormatter.format(_selectedDate!)}.',
      UnifiedActivityHistoryMode.recent =>
        'Showing activity from today and yesterday.',
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        PulseSegmentedControl<UnifiedActivityHistoryMode>(
          options: [
            const PulseSegmentOption(
              value: UnifiedActivityHistoryMode.recent,
              label: 'Last 2 Days',
            ),
            const PulseSegmentOption(
              value: UnifiedActivityHistoryMode.all,
              label: 'All History',
            ),
            PulseSegmentOption(
              value: UnifiedActivityHistoryMode.date,
              label: dateLabel,
              icon: Icons.calendar_month_rounded,
            ),
          ],
          value: _historyMode,
          onChanged: (mode) {
            if (mode == UnifiedActivityHistoryMode.date) {
              unawaited(_pickDate());
              return;
            }

            setState(() {
              _historyMode = mode;
              _selectedDate = null;
              _visibleLimit = _pageSize;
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
                        _visibleLimit = _pageSize;
                      });
                    },
                  ),
                ),
              ),
            ),
            if (_hasActiveFilters)
              IconButton(
                tooltip: 'Clear filters',
                onPressed: _clearFilters,
                icon: Icon(Icons.filter_alt_off_rounded, color: tokens.muted),
              ),
          ],
        ),
        const SizedBox(height: 10),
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
                          wallet.isSavingsWallet
                              ? Icons.savings_outlined
                              : Icons.wallet_outlined,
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
                  setState(() {
                    _selectedWalletId = value;
                    _visibleLimit = _pageSize;
                  });
                }
              },
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSummary(
    PulseThemeTokens tokens,
    UnifiedActivityPageResult result,
  ) {
    final countLabel = result.hasMore
        ? '${result.visibleCount} of ${result.totalMatchingCount} items'
        : '${result.totalMatchingCount} items';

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
                countLabel,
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
                  value: PulseFormatter.rupiah(result.totalIncome),
                  color: tokens.income,
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _SummaryValue(
                  label: 'Expense',
                  value: PulseFormatter.rupiah(result.totalExpense),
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

  Widget _buildDateGroup(
    PulseThemeTokens tokens,
    DateTime date,
    List<UnifiedActivityItem> items,
  ) {
    var dailyIncome = 0;
    var dailyExpense = 0;
    for (final item in items) {
      if (item.isIncome) {
        dailyIncome += item.amount;
      } else if (item.isExpense) {
        dailyExpense += item.amount;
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
                  '+${PulseFormatter.rupiah(dailyIncome)}',
                  style: TextStyle(
                    fontSize: 10,
                    color: tokens.income,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              if (dailyIncome > 0 && dailyExpense > 0) const SizedBox(width: 8),
              if (dailyExpense > 0)
                Text(
                  '-${PulseFormatter.rupiah(dailyExpense)}',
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
                  _UnifiedActivityTile(
                    item: items[index],
                    timeLabel: _timeFormatter.format(items[index].timestamp),
                    onTap: () => unawaited(_openActivityItem(items[index])),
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

  Widget _buildLoadMoreFooter(
    PulseThemeTokens tokens,
    UnifiedActivityPageResult result,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Center(
        child: OutlinedButton.icon(
          key: const ValueKey('activity-load-more-button'),
          onPressed: _loadMore,
          icon: const Icon(Icons.expand_more_rounded, size: 18),
          label: Text('Load more (${result.remainingCount} remaining)'),
        ),
      ),
    );
  }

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
            'No activity found',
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

  String _dateGroupLabel(DateTime date) {
    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);
    final yesterday = todayOnly.subtract(const Duration(days: 1));

    if (date == todayOnly) return 'Today';
    if (date == yesterday) return 'Yesterday';

    return _dateGroupFormatter.format(date);
  }
}

class _ActivityFilterChip extends StatelessWidget {
  const _ActivityFilterChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final styleId = tokens.styleId;

    final radius = switch (styleId) {
      PulseInterfaceStyleId.neoBrutalism => 4.0,
      PulseInterfaceStyleId.retroTerminal => 2.0,
      PulseInterfaceStyleId.flatDesign => 6.0,
      PulseInterfaceStyleId.cyberpunkHud => 6.0,
      PulseInterfaceStyleId.bentoCards => 14.0,
      PulseInterfaceStyleId.claymorphism => 20.0,
      _ => 12.0,
    };

    final BoxDecoration decoration = selected
        ? BoxDecoration(
            color: styleId == PulseInterfaceStyleId.cleanMinimal
                ? (tokens.isDark ? tokens.primary : tokens.ink)
                : tokens.primary,
            borderRadius: BorderRadius.circular(radius),
            border: styleId == PulseInterfaceStyleId.neoBrutalism
                ? Border.all(color: tokens.ink, width: 1.5)
                : null,
          )
        : tokens.insetDecoration(radius: radius);

    final Color textColor = selected
        ? (styleId == PulseInterfaceStyleId.cleanMinimal && !tokens.isDark
              ? tokens.surface
              : tokens.onPrimary)
        : tokens.secondary;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
          alignment: Alignment.center,
          decoration: decoration,
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              color: textColor,
            ),
          ),
        ),
      ),
    );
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

class _UnifiedActivityTile extends StatelessWidget {
  const _UnifiedActivityTile({
    required this.item,
    required this.timeLabel,
    required this.onTap,
  });

  final UnifiedActivityItem item;
  final String timeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;

    final IconData icon;
    final Color iconColor;
    final Color iconSurface;
    final Color amountColor;
    final String amountText;
    final String? badgeLabel;
    final Color? badgeSurface;
    final Color? badgeColor;
    final String metaLine;

    switch (item.type) {
      case UnifiedActivityType.income:
        icon = Icons.arrow_downward_rounded;
        iconColor = tokens.income;
        iconSurface = tokens.incomeSurface;
        amountColor = tokens.income;
        amountText = '+ ${PulseFormatter.rupiah(item.amount)}';
        badgeLabel = null;
        badgeSurface = null;
        badgeColor = null;
        metaLine =
            '${item.category ?? 'Income'} • ${item.walletName} • $timeLabel';
      case UnifiedActivityType.expense:
        final category = item.category ?? 'Other';
        icon = _categoryIcon(category);
        iconColor = tokens.categoryIconColor(category);
        iconSurface = tokens.categoryIconSurface(category);
        amountColor = tokens.expense;
        amountText = '- ${PulseFormatter.rupiah(item.amount)}';
        badgeLabel = null;
        badgeSurface = null;
        badgeColor = null;
        metaLine = '$category • ${item.walletName} • $timeLabel';
      case UnifiedActivityType.loanDisbursement:
        icon = Icons.outbound_rounded;
        iconColor = tokens.warning;
        iconSurface = tokens.warningSurface;
        amountColor = tokens.warning;
        amountText = '- ${PulseFormatter.rupiah(item.amount)}';
        badgeLabel = 'Loan';
        badgeSurface = tokens.warningSurface;
        badgeColor = tokens.warning;
        metaLine = '${item.walletName} • $timeLabel';
      case UnifiedActivityType.loanRepayment:
        icon = Icons.payments_rounded;
        iconColor = tokens.info;
        iconSurface = tokens.infoSurface;
        amountColor = tokens.info;
        amountText = '+ ${PulseFormatter.rupiah(item.amount)}';
        badgeLabel = item.isSettledRepayment ? 'Settled' : 'Repayment';
        badgeSurface = item.isSettledRepayment
            ? tokens.incomeSurface
            : tokens.infoSurface;
        badgeColor = item.isSettledRepayment ? tokens.income : tokens.info;
        metaLine = '${item.walletName} • $timeLabel';
      case UnifiedActivityType.savingsLegacy:
        icon = item.isSavingsWithdrawal
            ? Icons.outbox_rounded
            : Icons.savings_outlined;
        iconColor = item.isSavingsWithdrawal
            ? tokens.warning
            : tokens.primaryText;
        iconSurface = item.isSavingsWithdrawal
            ? tokens.warningSurface
            : tokens.primarySurface;
        amountColor = iconColor;
        amountText = PulseFormatter.rupiah(item.amount);
        badgeLabel = 'Savings';
        badgeSurface = iconSurface;
        badgeColor = iconColor;
        metaLine = '${item.walletName} • $timeLabel';
    }

    return InkWell(
      key: ValueKey('activity-item-${item.id}'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(tokens.dynamicControlRadius),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: tokens.iconWellDecoration(
              fill: iconSurface,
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
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: isFlat
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: tokens.ink,
                        ),
                      ),
                    ),
                    if (badgeLabel != null) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: badgeSurface,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          badgeLabel,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            color: badgeColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                if (item.subtitle != null && item.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11.5, color: tokens.secondary),
                  ),
                ],
                const SizedBox(height: 3),
                Text(
                  metaLine,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            amountText,
            style: TextStyle(
              fontSize: 12,
              fontWeight: isFlat ? FontWeight.w800 : FontWeight.w600,
              color: amountColor,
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
