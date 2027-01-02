import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/notifications/mika_reminder_notification_service.dart';
import '../features/dashboard/presentation/pages/dashboard_page.dart';
import '../features/demon_court/data/demon_court_provider.dart';
import '../features/demon_court/presentation/widgets/demon_court_overlay_coordinator.dart';
import '../features/insights/presentation/pages/insights_page.dart';
import '../features/my_bike/presentation/pages/my_bike_dashboard_page.dart';
import '../features/my_bike/presentation/pages/odometer_input_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/profile/presentation/pages/profile_page.dart';
import '../features/savings/data/savings_provider.dart';
import '../features/savings/domain/savings_models.dart';
import '../features/savings/presentation/widgets/income_savings_reminder_sheet.dart';
import '../features/transactions/presentation/pages/activity_page.dart';
import '../features/transactions/presentation/widgets/add_transaction_sheet.dart';
import '../features/wallets/presentation/pages/wallets_page.dart';
import '../shared/widgets/pulse_toast.dart';
import 'router/pulse_navigator.dart';
import 'theme/app_theme.dart';
import 'widgets/pulse_shell_nav_chrome.dart';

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
    reminderService.setOnMyBikeOdometerTap(_openMyBikeOdometerFromReminder);
    reminderService.setOnMyBikeMaintenanceTap(_openMyBikeFromReminder);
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
    unawaited(
      PulseNavigator.push<void>(
        context,
        routePath: PulseRoutes.wallets,
        fallbackBuilder: (_) => const WalletsPage(),
      ),
    );
  }

  Future<void> _openNotificationsPage() async {
    await PulseNavigator.push<void>(
      context,
      routePath: PulseRoutes.notifications,
      fallbackBuilder: (_) => const NotificationsPage(),
    );
  }

  void _openMikaCorner() {
    if (!mounted) return;
    _selectPage(0);
  }

  void _openMyBikeOdometerFromReminder() {
    if (!mounted) return;
    unawaited(
      PulseNavigator.push<void>(
        context,
        routePath: PulseRoutes.myBikeOdometer,
        fallbackBuilder: (_) => const OdometerInputPage(),
      ),
    );
  }

  void _openMyBikeFromReminder() {
    if (!mounted) return;
    unawaited(
      PulseNavigator.push<void>(
        context,
        routePath: PulseRoutes.myBike,
        fallbackBuilder: (_) => const MyBikeDashboardPage(),
      ),
    );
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
    MikaReminderNotificationService.instance.setOnMyBikeOdometerTap(null);
    MikaReminderNotificationService.instance.setOnMyBikeMaintenanceTap(null);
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
          child: PulseStyledAddButton(onPressed: _openAddTransaction),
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
              builder: (context, selectedIndex, _) => PulseShellNavChrome(
                selectedIndex: selectedIndex,
                onSelectPage: _selectPage,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
