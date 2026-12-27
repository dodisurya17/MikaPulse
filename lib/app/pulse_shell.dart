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

/// Main tabbed application shell with lazy tab initialization and style-aware
/// navigation chrome across Clean Minimal, Neumorphism, Flat Design, and Bento Cards.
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
      onOpenWallets: _openWalletsPage,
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
    final tokens = context.pulseTheme;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      extendBody: tokens.styleId == PulseInterfaceStyleId.bentoCards,
      backgroundColor: tokens.background,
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
        child: _StyledAddButton(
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
        child: _buildNavigationChrome(tokens, strings),
      ),
    );
  }

  Widget _buildNavigationChrome(PulseThemeTokens tokens, dynamic strings) {
    if (tokens.styleId == PulseInterfaceStyleId.bentoCards) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
          child: Container(
            height: 64,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: tokens.raisedDecoration(radius: 26),
            child: _buildDockedNavRow(strings),
          ),
        ),
      );
    }

    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;
    final isMinimal = tokens.styleId == PulseInterfaceStyleId.cleanMinimal;
    final topBorderColor = isFlat
        ? (tokens.isDark
              ? tokens.line
              : Color.lerp(tokens.line, tokens.ink, 0.35)!)
        : tokens.line;

    return Container(
      decoration: BoxDecoration(
        color: isMinimal || isFlat ? tokens.surface : tokens.background,
        border: Border(
          top: BorderSide(color: topBorderColor, width: isFlat ? 1.6 : 0.75),
        ),
      ),
      child: BottomAppBar(
        height: 70,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        color: Colors.transparent,
        elevation: 0,
        notchMargin: isFlat ? 4 : 6,
        shape: isFlat ? null : const CircularNotchedRectangle(),
        child: _buildDockedNavRow(strings),
      ),
    );
  }

  Widget _buildDockedNavRow(dynamic strings) {
    return Row(
      children: [
        _NavItem(
          icon: Icons.home_rounded,
          label: strings.navHome as String,
          selected: _selectedIndex == 0,
          onTap: () => _selectPage(0),
        ),
        _NavItem(
          icon: Icons.receipt_long_rounded,
          label: strings.navActivity as String,
          selected: _selectedIndex == 1,
          onTap: () => _selectPage(1),
        ),
        const Expanded(child: SizedBox()),
        _NavItem(
          icon: Icons.analytics_outlined,
          label: strings.navInsights as String,
          selected: _selectedIndex == 2,
          onTap: () => _selectPage(2),
        ),
        _NavItem(
          icon: Icons.person_outline_rounded,
          label: strings.navProfile as String,
          selected: _selectedIndex == 3,
          onTap: () => _selectPage(3),
        ),
      ],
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
    final tokens = context.pulseTheme;
    final styleId = tokens.styleId;

    if (styleId == PulseInterfaceStyleId.flatDesign) {
      final fg = selected ? tokens.onPrimary : tokens.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Material(
            color: selected ? tokens.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(5),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: fg, size: 20),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (styleId == PulseInterfaceStyleId.cleanMinimal) {
      final fg = selected ? tokens.ink : tokens.muted;
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: 21),
              const SizedBox(height: 3),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: fg,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                width: selected ? 14 : 0,
                height: 2,
                decoration: BoxDecoration(
                  color: tokens.ink,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (styleId == PulseInterfaceStyleId.bentoCards) {
      final pillBg = selected
          ? (tokens.isDark ? tokens.primary : tokens.ink)
          : Colors.transparent;
      final fg = selected
          ? (tokens.isDark ? tokens.onPrimary : tokens.surface)
          : tokens.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: AnimatedContainer(
              duration: AppTheme.motionFast,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 19),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Neumorphism: recessed/raised tactile pill well.
    final fg = selected ? tokens.primaryText : tokens.muted;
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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: selected
                  ? tokens.insetDecoration(radius: 14, color: tokens.background)
                  : BoxDecoration(borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: fg, size: 21),
            ),
            const SizedBox(height: 3),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StyledAddButton extends StatefulWidget {
  const _StyledAddButton({required this.tooltip, required this.onPressed});

  final String tooltip;
  final VoidCallback onPressed;

  @override
  State<_StyledAddButton> createState() => _StyledAddButtonState();
}

class _StyledAddButtonState extends State<_StyledAddButton> {
  bool _isPressed = false;

  void _setPressed(bool pressed) {
    if (_isPressed == pressed || !mounted) return;
    setState(() => _isPressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final radius = tokens.style.fabRadius;
    final size = tokens.styleId == PulseInterfaceStyleId.flatDesign
        ? 56.0
        : 60.0;

    return Tooltip(
      message: widget.tooltip,
      child: Semantics(
        key: const ValueKey('pulse-add-transaction-fab'),
        button: true,
        label: widget.tooltip,
        child: SizedBox(
          width: size,
          height: size,
          child: AnimatedContainer(
            duration: AppTheme.motionFast,
            curve: Curves.easeOutCubic,
            decoration: _isPressed
                ? tokens.fabPressedDecoration(radius: radius)
                : tokens.fabRaisedDecoration(radius: radius),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              child: InkWell(
                onTap: widget.onPressed,
                onHighlightChanged: _setPressed,
                borderRadius: BorderRadius.circular(radius),
                splashColor: tokens.primary.withValues(alpha: 0.14),
                highlightColor: Colors.transparent,
                child: Center(
                  child: Icon(
                    Icons.add_rounded,
                    size: 32,
                    color: tokens.fabIconColor,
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
