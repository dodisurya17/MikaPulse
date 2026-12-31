import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/demon_court/data/demon_court_provider.dart';
import '../features/demon_court/presentation/widgets/demon_court_overlay_coordinator.dart';
import '../features/savings/data/savings_provider.dart';
import '../features/savings/domain/savings_models.dart';
import '../features/savings/presentation/widgets/income_savings_reminder_sheet.dart';
import '../features/transactions/presentation/widgets/add_transaction_sheet.dart';
import '../features/transactions/presentation/pages/activity_page.dart';
import '../features/insights/presentation/pages/insights_page.dart';
import '../features/wallets/presentation/pages/wallets_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../core/notifications/mika_reminder_notification_service.dart';
import 'theme/app_theme.dart';
import '../shared/widgets/pulse_glass_surface.dart';
import '../shared/widgets/pulse_toast.dart';

class PulseShell extends StatefulWidget {
  const PulseShell({super.key, this.onExitApp});

  /// Optional override used by widget tests to observe confirmed app exits
  /// without calling [SystemNavigator.pop].
  final VoidCallback? onExitApp;

  @override
  State<PulseShell> createState() => _PulseShellState();
}

class _PulseShellState extends State<PulseShell>
    with WidgetsBindingObserver, SingleTickerProviderStateMixin {
  static const double _swipeVelocityThreshold = 250;
  static const double _swipeDistanceThreshold = 64;
  static const Duration _tabTransitionDuration = Duration(milliseconds: 165);
  static const double _slideOffsetFraction = 0.055;

  late final ValueNotifier<int> _selectedIndexNotifier;
  late final AnimationController _transitionController;
  late final CurvedAnimation _slideCurve;
  late final CurvedAnimation _fadeCurve;
  late final Animation<double> _fadeAnimation;
  final Set<int> _mountedTabs = <int>{0};
  late final List<Widget?> _pages;
  double _slideDirection = 1.0;
  double _horizontalDragDelta = 0;
  bool _keyboardVisible = false;
  bool _isExitDialogOpen = false;

  @override
  void initState() {
    super.initState();
    _selectedIndexNotifier = ValueNotifier<int>(0);
    _transitionController = AnimationController(
      vsync: this,
      duration: _tabTransitionDuration,
      value: 1.0,
    );
    _slideCurve = CurvedAnimation(
      parent: _transitionController,
      curve: Curves.easeOutCubic,
    );
    _fadeCurve = CurvedAnimation(
      parent: _transitionController,
      curve: Curves.easeOut,
    );
    _fadeAnimation = Tween<double>(begin: 0.90, end: 1.0).animate(_fadeCurve);
    _pages = <Widget?>[
      DashboardPage(
        onSeeAll: () => _selectPage(1),
        onOpenNotifications: _openNotificationsPage,
      ),
      null,
      null,
      null,
    ];
    WidgetsBinding.instance.addObserver(this);
    final reminderService = MikaReminderNotificationService.instance;
    reminderService.setOnReminderTap(_openAddTransactionFromReminder);
    reminderService.setOnCornerNotificationTap(_openMikaCorner);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(() async {
        try {
          final granted = await reminderService.requestPermission();
          if (granted) await reminderService.syncEnabledSchedules();
        } catch (error, stackTrace) {
          debugPrint('Mika notification schedule sync failed: $error');
          debugPrintStack(stackTrace: stackTrace);
        }
      }());
    });
  }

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

  void _openMikaCorner() {
    if (!mounted) return;
    _selectPage(0);
  }

  Future<void> _openAddTransaction() async {
    final container = ProviderScope.containerOf(context, listen: false);
    final feedbackBefore = container.read(demonCourtFeedbackProvider)?.sequence;

    final result = await showModalBottomSheet<Object?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddTransactionSheet(),
    );

    if (!mounted) return;

    final feedbackAfter = container.read(demonCourtFeedbackProvider);
    final hasNewDemonCourtEvent =
        feedbackAfter != null && feedbackAfter.sequence != feedbackBefore;

    if ((result == true || result is RecordedIncomeEvent) &&
        !hasNewDemonCourtEvent) {
      PulseToast.show(
        context,
        'Transaction saved successfully.',
        title: 'Transaction successful',
      );
    }

    if (result is RecordedIncomeEvent) {
      await _maybePromptIncomeSavingsReminder(result);
    }
  }

  Future<void> _maybePromptIncomeSavingsReminder(
    RecordedIncomeEvent incomeEvent,
  ) async {
    try {
      final container = ProviderScope.containerOf(context, listen: false);
      final savingsRepo = container.read(savingsRepositoryProvider);
      final plan = await savingsRepo.findIncomeReminderPlan(
        incomeTransactionId: incomeEvent.transactionId,
        incomeWalletId: incomeEvent.walletId,
      );

      if (!mounted || plan == null) return;

      final outcome = await showModalBottomSheet<IncomeSavingsReminderOutcome>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) =>
            IncomeSavingsReminderSheet(incomeEvent: incomeEvent, plan: plan),
      );

      if (outcome == null) {
        // User dismissed the sheet without picking a button — record skip so
        // this income transaction never re-prompts.
        await savingsRepo.markIncomeReminderSkipped(incomeEvent.transactionId);
        return;
      }

      if (!mounted) return;
      if (outcome == IncomeSavingsReminderOutcome.contributed) {
        PulseToast.show(context, 'Savings transfer recorded.', title: 'Saved!');
      }
    } catch (error) {
      debugPrint('Income savings reminder check skipped: $error');
    }
  }

  void _selectPage(int index) {
    if (index < 0 || index >= _pages.length) return;
    final previousIndex = _selectedIndexNotifier.value;
    if (previousIndex == index && _mountedTabs.contains(index)) {
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();
    _mountedTabs.add(index);
    _slideDirection = index >= previousIndex ? 1.0 : -1.0;
    _selectedIndexNotifier.value = index;

    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _transitionController.value = 1.0;
    } else {
      _transitionController.forward(from: 0.0);
    }
  }

  void _handleHorizontalDragStart(DragStartDetails details) {
    _horizontalDragDelta = 0;
  }

  void _handleHorizontalDragUpdate(DragUpdateDetails details) {
    if (_keyboardVisible) return;
    _horizontalDragDelta += details.primaryDelta ?? 0;
  }

  void _handleHorizontalDragEnd(DragEndDetails details) {
    final delta = _horizontalDragDelta;
    _horizontalDragDelta = 0;
    if (_keyboardVisible) return;

    final velocity = details.primaryVelocity ?? 0;
    final currentIndex = _selectedIndexNotifier.value;

    if (velocity < -_swipeVelocityThreshold ||
        (velocity.abs() <= _swipeVelocityThreshold &&
            delta < -_swipeDistanceThreshold)) {
      _selectPage(currentIndex + 1);
    } else if (velocity > _swipeVelocityThreshold ||
        (velocity.abs() <= _swipeVelocityThreshold &&
            delta > _swipeDistanceThreshold)) {
      _selectPage(currentIndex - 1);
    }
  }

  void _handleHorizontalDragCancel() {
    _horizontalDragDelta = 0;
  }

  Future<void> _confirmExitApp() async {
    if (_isExitDialogOpen || !mounted) return;
    _isExitDialogOpen = true;
    try {
      final shouldExit = await showDialog<bool>(
        context: context,
        builder: (dialogContext) {
          final tokens = dialogContext.pulseTheme;
          return AlertDialog(
            key: const ValueKey('pulse-exit-confirm-dialog'),
            backgroundColor: tokens.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.dynamicCardRadius),
            ),
            title: Text(
              'Exit Mika PULSE?',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: tokens.ink,
              ),
            ),
            content: Text(
              'Are you sure you want to close the app?',
              style: TextStyle(fontSize: 13.5, color: tokens.muted),
            ),
            actions: [
              TextButton(
                key: const ValueKey('pulse-exit-cancel-button'),
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text('Cancel', style: TextStyle(color: tokens.muted)),
              ),
              TextButton(
                key: const ValueKey('pulse-exit-confirm-button'),
                onPressed: () => Navigator.of(dialogContext).pop(true),
                style: TextButton.styleFrom(foregroundColor: tokens.expense),
                child: const Text(
                  'Exit',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          );
        },
      );

      if (!mounted || shouldExit != true) return;
      final exitHandler = widget.onExitApp;
      if (exitHandler != null) {
        exitHandler();
      } else {
        await SystemNavigator.pop();
      }
    } finally {
      _isExitDialogOpen = false;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _slideCurve.dispose();
    _fadeCurve.dispose();
    _transitionController.dispose();
    _selectedIndexNotifier.dispose();
    MikaReminderNotificationService.instance.setOnReminderTap(null);
    MikaReminderNotificationService.instance.setOnCornerNotificationTap(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final styleId = tokens.styleId;
    final isFloatingDock =
        styleId == PulseInterfaceStyleId.glassmorphism ||
        styleId == PulseInterfaceStyleId.bentoCards ||
        styleId == PulseInterfaceStyleId.claymorphism ||
        styleId == PulseInterfaceStyleId.cyberpunkHud;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        unawaited(_confirmExitApp());
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        extendBody: isFloatingDock,
        backgroundColor: tokens.background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            GestureDetector(
              key: const ValueKey('pulse-main-swipe-area'),
              behavior: HitTestBehavior.translucent,
              onHorizontalDragStart: _keyboardVisible
                  ? null
                  : _handleHorizontalDragStart,
              onHorizontalDragUpdate: _keyboardVisible
                  ? null
                  : _handleHorizontalDragUpdate,
              onHorizontalDragEnd: _keyboardVisible
                  ? null
                  : _handleHorizontalDragEnd,
              onHorizontalDragCancel: _keyboardVisible
                  ? null
                  : _handleHorizontalDragCancel,
              child: AnimatedBuilder(
                animation: _slideCurve,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: RepaintBoundary(
                    child: ValueListenableBuilder<int>(
                      valueListenable: _selectedIndexNotifier,
                      builder: (context, selectedIndex, _) => IndexedStack(
                        index: selectedIndex,
                        children: [
                          _pageForIndex(0),
                          _pageForIndex(1),
                          _pageForIndex(2),
                          _pageForIndex(3),
                        ],
                      ),
                    ),
                  ),
                ),
                builder: (context, child) {
                  final t = 1.0 - _slideCurve.value;
                  return FractionalTranslation(
                    key: const ValueKey('pulse-main-tab-slide'),
                    translation: Offset(
                      _slideDirection * _slideOffsetFraction * t,
                      0,
                    ),
                    child: child,
                  );
                },
              ),
            ),
            const Positioned(
              left: 0,
              top: 0,
              width: 0,
              height: 0,
              child: DemonCourtOverlayCoordinator(),
            ),
          ],
        ),
        floatingActionButton: Visibility(
          visible: !_keyboardVisible,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: _StyledAddButton(onPressed: _openAddTransaction),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        bottomNavigationBar: Visibility(
          visible: !_keyboardVisible,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: RepaintBoundary(
            child: ValueListenableBuilder<int>(
              valueListenable: _selectedIndexNotifier,
              builder: (context, selectedIndex, _) =>
                  _buildNavigationChrome(tokens, selectedIndex),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationChrome(PulseThemeTokens tokens, int selectedIndex) {
    switch (tokens.styleId) {
      // 3. GLASSMORPHISM: Floating frosted glass dock.
      case PulseInterfaceStyleId.glassmorphism:
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: PulseGlassSurface(
              sigma: 10,
              borderRadius: BorderRadius.circular(28),
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: tokens.raisedDecoration(radius: 28, depth: 0.9),
                child: _buildDockedNavRow(tokens, selectedIndex),
              ),
            ),
          ),
        );

      // 6. BENTO CARDS: Floating modular pill dock.
      case PulseInterfaceStyleId.bentoCards:
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: tokens.raisedDecoration(radius: 26),
              child: _buildDockedNavRow(tokens, selectedIndex),
            ),
          ),
        );

      // 9. CYBERPUNK HUD: Floating neon-rimmed technical HUD dock.
      case PulseInterfaceStyleId.cyberpunkHud:
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Container(
              height: 66,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: tokens.raisedDecoration(radius: 10, depth: 1.0),
              child: _buildDockedNavRow(tokens, selectedIndex),
            ),
          ),
        );

      // 10. CLAYMORPHISM: Floating puffy 3D sculpted clay dock.
      case PulseInterfaceStyleId.claymorphism:
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Container(
              height: 66,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: tokens.raisedDecoration(radius: 32, depth: 0.9),
              child: _buildDockedNavRow(tokens, selectedIndex),
            ),
          ),
        );

      // 7. SKEUOMORPHISM: Physical beveled bar with vertical sheen gradient.
      case PulseInterfaceStyleId.skeuomorphism:
        final topSheen = tokens.isDark
            ? Color.lerp(tokens.surface, Colors.white, 0.1) ?? tokens.surface
            : Color.lerp(tokens.surface, Colors.white, 0.7) ?? tokens.surface;
        final bottomShade = tokens.isDark
            ? Color.lerp(tokens.surface, Colors.black, 0.25) ?? tokens.surface
            : Color.lerp(tokens.surface, tokens.accent, 0.16) ??
                  tokens.surfaceInset;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topSheen, tokens.surface, bottomShade],
            ),
            border: Border(
              top: BorderSide(
                color:
                    Color.lerp(tokens.line, tokens.primaryText, 0.25) ??
                    tokens.line,
                width: 1.4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: tokens.shadowDark.withValues(alpha: 0.4),
                offset: const Offset(0, -3),
                blurRadius: 8,
              ),
            ],
          ),
          child: BottomAppBar(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            color: Colors.transparent,
            elevation: 0,
            notchMargin: 6,
            shape: const CircularNotchedRectangle(),
            child: _buildDockedNavRow(tokens, selectedIndex),
          ),
        );

      // 1 (Clean Minimal), 2 (Neumorphism), 4 (Neo-Brutalism),
      // 5 (Flat Design), 8 (Retro Terminal).
      case PulseInterfaceStyleId.cleanMinimal:
      case PulseInterfaceStyleId.neumorphism:
      case PulseInterfaceStyleId.neoBrutalism:
      case PulseInterfaceStyleId.flatDesign:
      case PulseInterfaceStyleId.retroTerminal:
        final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;
        final isBrutal = tokens.styleId == PulseInterfaceStyleId.neoBrutalism;
        final isTerminal =
            tokens.styleId == PulseInterfaceStyleId.retroTerminal;
        final isMinimal = tokens.styleId == PulseInterfaceStyleId.cleanMinimal;
        final topBorderColor = isBrutal
            ? tokens.brutalOutline
            : isTerminal
            ? (tokens.isDark ? tokens.primary : tokens.ink)
            : isFlat
            ? (tokens.isDark
                  ? tokens.line
                  : Color.lerp(tokens.line, tokens.ink, 0.35)!)
            : tokens.line;

        return Container(
          decoration: BoxDecoration(
            color: isMinimal || isFlat || isBrutal || isTerminal
                ? tokens.surface
                : tokens.background,
            border: Border(
              top: BorderSide(
                color: topBorderColor,
                width: isBrutal
                    ? 2.6
                    : isFlat || isTerminal
                    ? 1.6
                    : 0.75,
              ),
            ),
          ),
          child: BottomAppBar(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            color: Colors.transparent,
            elevation: 0,
            notchMargin: isFlat || isBrutal || isTerminal ? 4 : 6,
            shape: isFlat || isBrutal || isTerminal
                ? null
                : const CircularNotchedRectangle(),
            child: _buildDockedNavRow(tokens, selectedIndex),
          ),
        );
    }
  }

  Widget _buildDockedNavRow(PulseThemeTokens tokens, int selectedIndex) {
    return Row(
      children: [
        _NavItem(
          icon: Icons.home_rounded,
          label: 'Home',
          selected: selectedIndex == 0,
          onTap: () => _selectPage(0),
        ),
        _NavItem(
          icon: Icons.receipt_long_rounded,
          label: 'Activity',
          selected: selectedIndex == 1,
          onTap: () => _selectPage(1),
        ),
        const Expanded(child: SizedBox()),
        _NavItem(
          icon: Icons.analytics_outlined,
          label: 'Insights',
          selected: selectedIndex == 2,
          onTap: () => _selectPage(2),
        ),
        _NavItem(
          icon: Icons.person_outline_rounded,
          label: 'Profile',
          selected: selectedIndex == 3,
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

    // 4. NEO-BRUTALISM: Accent block + thick black border + hard shadow.
    if (styleId == PulseInterfaceStyleId.neoBrutalism) {
      final fg = selected
          ? (tokens.isDark ? tokens.background : tokens.ink)
          : tokens.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: selected
                  ? BoxDecoration(
                      color: tokens.accent,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: tokens.brutalOutline,
                        width: 2.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: tokens.isDark ? tokens.primary : tokens.ink,
                          offset: const Offset(2, 2),
                          blurRadius: 0,
                        ),
                      ],
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 19),
                  const SizedBox(height: 1),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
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

    // 5. FLAT DESIGN: Solid geometric color block when selected.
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

    // 8. RETRO TERMINAL: Monospace grid cell highlight.
    if (styleId == PulseInterfaceStyleId.retroTerminal) {
      final fg = selected
          ? (tokens.isDark ? tokens.primary : tokens.ink)
          : tokens.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: selected
                  ? BoxDecoration(
                      color: tokens.primarySurface,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(
                        color: tokens.isDark ? tokens.primary : tokens.ink,
                        width: 1.2,
                      ),
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 18),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'monospace',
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

    // 9. CYBERPUNK HUD: Glowing neon tab frame.
    if (styleId == PulseInterfaceStyleId.cyberpunkHud) {
      final fg = selected ? tokens.hudNeon : tokens.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: selected
                  ? BoxDecoration(
                      color: tokens.hudNeon.withValues(
                        alpha: tokens.isDark ? 0.16 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: tokens.hudNeon, width: 1.2),
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 18),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'monospace',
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

    // 1. CLEAN MINIMAL: Quiet icon + tiny underline bar.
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

    // 6. BENTO CARDS & 10. CLAYMORPHISM: Bold rounded pill indicator.
    if (styleId == PulseInterfaceStyleId.bentoCards ||
        styleId == PulseInterfaceStyleId.claymorphism) {
      final isClay = styleId == PulseInterfaceStyleId.claymorphism;
      final pillBg = !selected
          ? Colors.transparent
          : isClay
          ? tokens.primarySurface
          : (tokens.isDark ? tokens.primary : tokens.ink);
      final fg = !selected
          ? tokens.muted
          : isClay
          ? tokens.primaryText
          : (tokens.isDark ? tokens.onPrimary : tokens.surface);
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(isClay ? 22 : 18),
            child: AnimatedContainer(
              duration: AppTheme.motionFast,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(isClay ? 22 : 18),
                border: selected && isClay
                    ? Border.all(
                        color: Colors.white.withValues(
                          alpha: tokens.isDark ? 0.25 : 0.9,
                        ),
                        width: 1.4,
                      )
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 20),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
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

    // 2 (Neumorphism), 3 (Glassmorphism), 7 (Skeuomorphism).
    final color = selected ? tokens.primaryText : tokens.muted;
    final activeDecoration = switch (styleId) {
      PulseInterfaceStyleId.neumorphism => tokens.insetDecoration(
        radius: 14,
        color: tokens.surfaceInset,
      ),
      PulseInterfaceStyleId.skeuomorphism => tokens.iconWellDecoration(
        fill: tokens.primarySurface,
        accentColor: tokens.primary,
        radius: 10,
      ),
      _ => BoxDecoration(
        color: tokens.primarySurface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: tokens.isDark ? 0.25 : 0.8),
          width: 1,
        ),
      ),
    };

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
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
              decoration: selected
                  ? activeDecoration
                  : BoxDecoration(borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(height: 2),
            Text(
              label,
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

/// Style-aware primary Add Transaction button adapted to all ten Interface Styles.
class _StyledAddButton extends StatefulWidget {
  const _StyledAddButton({required this.onPressed});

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
    final radius = switch (tokens.styleId) {
      PulseInterfaceStyleId.cleanMinimal => 32.0,
      PulseInterfaceStyleId.neumorphism => 32.0,
      PulseInterfaceStyleId.skeuomorphism => 32.0,
      PulseInterfaceStyleId.claymorphism => 32.0,
      PulseInterfaceStyleId.neoBrutalism => 4.0,
      PulseInterfaceStyleId.retroTerminal => 2.0,
      PulseInterfaceStyleId.flatDesign => 6.0,
      PulseInterfaceStyleId.cyberpunkHud => 8.0,
      PulseInterfaceStyleId.bentoCards => 20.0,
      PulseInterfaceStyleId.glassmorphism => 24.0,
    };

    return Tooltip(
      message: 'Add transaction',
      child: Semantics(
        key: const ValueKey('pulse-add-transaction-fab'),
        button: true,
        label: 'Add transaction',
        child: SizedBox(
          width: 60,
          height: 60,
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
                splashColor: tokens.primary.withValues(alpha: 0.16),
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
