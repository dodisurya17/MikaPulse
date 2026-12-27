import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/app_locale_provider.dart';
import '../core/notifications/finance_reminder_notification_service.dart';
import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/insights/presentation/pages/insights_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/transactions/presentation/pages/activity_page.dart';
import '../features/transactions/presentation/widgets/add_transaction_sheet.dart';
import '../features/wallets/presentation/pages/wallets_page.dart';
import '../shared/widgets/pulse_toast.dart';
import 'theme/app_theme.dart';

/// Main tabbed application shell with lazy tab initialization.
///
/// Only the Home tab is constructed at startup; Activity, Insights, and Profile
/// are mounted on first visit and kept alive inside an IndexedStack thereafter.
class PulseShell extends ConsumerStatefulWidget {
  const PulseShell({super.key});

  @override
  ConsumerState<PulseShell> createState() => _PulseShellState();
}

class _PulseShellState extends ConsumerState<PulseShell>
    with WidgetsBindingObserver {
  int _selectedIndex = 0;
  bool _keyboardVisible = false;
  final Set<int> _mountedTabs = <int>{0};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final reminderService = FinanceReminderNotificationService.instance;
    reminderService.setOnReminderTap(_openAddTransactionFromReminder);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(() async {
        try {
          final granted = await reminderService.requestPermission();
          if (granted) await reminderService.syncEnabledSchedules();
        } catch (error, stackTrace) {
          debugPrint('Finance Pulse notification schedule sync failed: $error');
          debugPrintStack(stackTrace: stackTrace);
        }
      }());
    });
  }

  @override
  void didChangeMetrics() {
    final views = WidgetsBinding.instance.platformDispatcher.views;
    if (views.isEmpty) return;

    final keyboardVisible = views.first.viewInsets.bottom > 0;
    if (keyboardVisible == _keyboardVisible || !mounted) return;

    setState(() => _keyboardVisible = keyboardVisible);
  }

  void _openAddTransactionFromReminder() {
    if (!mounted) return;
    unawaited(_openAddTransaction());
  }

  late final List<Widget?> _pages = <Widget?>[
    DashboardPage(
      onSeeAll: () => _selectPage(1),
      onOpenNotifications: _openNotificationsPage,
    ),
    null,
    null,
    null,
  ];

  Widget _pageForIndex(int index) {
    if (!_mountedTabs.contains(index)) {
      return const SizedBox.shrink();
    }
    return _pages[index] ??= switch (index) {
      1 => const ActivityPage(),
      2 => const InsightsPage(),
      3 => ProfilePage(onOpenWallets: _openWalletsPage),
      _ => _pages[0]!,
    };
  }

  void _openWalletsPage() {
    Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => const WalletsPage()));
  }

  Future<void> _openNotificationsPage() async {
    await Navigator.of(
      context,
    ).push<void>(MaterialPageRoute(builder: (_) => const NotificationsPage()));
  }

  Future<void> _openAddTransaction() async {
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTransactionSheet(),
    );

    if (!mounted) return;

    if (result == true) {
      final strings = ref.read(appStringsProvider);
      PulseToast.show(
        context,
        strings.transactionSavedMsg,
        title: strings.transactionSavedTitle,
      );
    }
  }

  void _selectPage(int index) {
    if (_selectedIndex == index && _mountedTabs.contains(index)) return;
    setState(() {
      _mountedTabs.add(index);
      _selectedIndex = index;
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    FinanceReminderNotificationService.instance.setOnReminderTap(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: AppTheme.background,
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          _pageForIndex(0),
          _pageForIndex(1),
          _pageForIndex(2),
          _pageForIndex(3),
        ],
      ),
      floatingActionButton: Visibility(
        visible: !_keyboardVisible,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: _NeumorphicAddButton(
          tooltip: strings.addTransactionTooltip,
          onPressed: _openAddTransaction,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Visibility(
        visible: !_keyboardVisible,
        maintainState: true,
        maintainAnimation: true,
        maintainSize: true,
        child: BottomAppBar(
          height: 72,
          color: AppTheme.background,
          elevation: 0,
          notchMargin: 6,
          shape: const CircularNotchedRectangle(),
          child: Row(
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: strings.navHome,
                selected: _selectedIndex == 0,
                onTap: () => _selectPage(0),
              ),
              _NavItem(
                icon: Icons.receipt_long_rounded,
                label: strings.navActivity,
                selected: _selectedIndex == 1,
                onTap: () => _selectPage(1),
              ),
              const Expanded(child: SizedBox()),
              _NavItem(
                icon: Icons.analytics_outlined,
                label: strings.navInsights,
                selected: _selectedIndex == 2,
                onTap: () => _selectPage(2),
              ),
              _NavItem(
                icon: Icons.person_outline_rounded,
                label: strings.navProfile,
                selected: _selectedIndex == 3,
                onTap: () => _selectPage(3),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppTheme.primary : AppTheme.muted;

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: AppTheme.motionFast,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 4),
              decoration: selected
                  ? AppTheme.raisedDecoration(
                      radius: 13,
                      color: AppTheme.primarySurface,
                      depth: 0.5,
                    )
                  : BoxDecoration(borderRadius: BorderRadius.circular(13)),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NeumorphicAddButton extends StatefulWidget {
  const _NeumorphicAddButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<_NeumorphicAddButton> createState() => _NeumorphicAddButtonState();
}

class _NeumorphicAddButtonState extends State<_NeumorphicAddButton> {
  bool _isPressed = false;

  void _setPressed(bool pressed) {
    if (_isPressed == pressed || !mounted) return;
    setState(() => _isPressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    const radius = 22.0;

    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        key: const ValueKey('pulse-add-transaction-fab'),
        button: true,
        label: widget.tooltip,
        child: SizedBox(
          width: 64,
          height: 64,
          child: AnimatedContainer(
            duration: AppTheme.motionFast,
            curve: Curves.easeOutCubic,
            decoration: _isPressed
                ? AppTheme.fabPressedDecoration(radius: radius)
                : AppTheme.fabRaisedDecoration(radius: radius),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              child: InkWell(
                onTap: widget.onPressed,
                onHighlightChanged: _setPressed,
                borderRadius: BorderRadius.circular(radius),
                splashColor: AppTheme.primary.withValues(alpha: 0.12),
                highlightColor: Colors.transparent,
                child: const Center(
                  child: Icon(
                    Icons.add_rounded,
                    size: 36,
                    color: AppTheme.primary,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
