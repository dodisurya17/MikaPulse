import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/pulse_style_backdrop.dart';
import '../theme/app_theme.dart';
import 'pulse_startup_controller.dart';

/// Gates initial routing while essential local startup runs, transitioning
/// immediately once ready with zero artificial delay.
class PulseStartupGate extends ConsumerWidget {
  const PulseStartupGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final startupState = ref.watch(pulseStartupProvider);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    if (startupState.isReady && disableAnimations) {
      return child;
    }

    return AnimatedSwitcher(
      duration: disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 200),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      child: startupState.isReady
          ? KeyedSubtree(
              key: const ValueKey('pulse-startup-ready'),
              child: child,
            )
          : PulseStartupScreen(
              key: const ValueKey('pulse-startup-screen'),
              state: startupState,
              onRetry: () => ref.read(pulseStartupProvider.notifier).retry(),
            ),
    );
  }
}

/// Lightweight Flutter-native animated startup screen for Finance Pulse.
///
/// Features a floating financial orb/coin emblem with pulsing halo rings and
/// subtle 4-point sparkles, respecting reduced-motion accessibility and
/// adapting cleanly across Ocean Mist, Midnight, and all 4 Interface Styles.
class PulseStartupScreen extends StatefulWidget {
  const PulseStartupScreen({
    super.key,
    required this.state,
    required this.onRetry,
  });

  final PulseStartupState state;
  final VoidCallback onRetry;

  @override
  State<PulseStartupScreen> createState() => _PulseStartupScreenState();
}

class _PulseStartupScreenState extends State<PulseStartupScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _floatAnimation;
  late final Animation<double> _scaleAnimation;

  bool _reducedMotion = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1700),
    );
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutSine,
    );
    _floatAnimation = Tween<double>(begin: 4, end: -6).animate(curve);
    _scaleAnimation = Tween<double>(begin: 0.975, end: 1.035).animate(curve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reducedMotion = MediaQuery.disableAnimationsOf(context);
    _syncController();
  }

  @override
  void didUpdateWidget(covariant PulseStartupScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.state.status != widget.state.status) {
      _syncController();
    }
  }

  void _syncController() {
    final shouldAnimate = widget.state.isInitializing && !_reducedMotion;
    if (shouldAnimate) {
      if (!_controller.isAnimating) {
        _controller.repeat(reverse: true);
      }
    } else if (_controller.isAnimating) {
      _controller.stop();
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final isError = widget.state.isError;

    return Scaffold(
      backgroundColor: tokens.background,
      body: PulseStyleBackdrop(
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isError)
                    _buildErrorVisual(tokens)
                  else
                    _buildLoadingVisual(tokens),
                  const SizedBox(height: 20),
                  Text(
                    'Finance Pulse',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: tokens.style.titleFontWeight,
                      letterSpacing: 0.25,
                      color: tokens.ink,
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (isError)
                    _buildErrorActions(tokens)
                  else
                    _buildProgressIndicator(tokens),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmblem(PulseThemeTokens tokens) {
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;
    return Container(
      width: 82,
      height: 82,
      decoration: BoxDecoration(
        shape: isFlat ? BoxShape.rectangle : BoxShape.circle,
        borderRadius: isFlat ? BorderRadius.circular(14) : null,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tokens.heroStart, tokens.primary],
        ),
        border: Border.all(
          color: tokens.accent.withValues(alpha: tokens.isDark ? 0.55 : 0.8),
          width: isFlat ? 2.0 : 1.5,
        ),
        boxShadow: isFlat
            ? const []
            : [
                BoxShadow(
                  color: tokens.primary.withValues(alpha: 0.28),
                  offset: const Offset(0, 8),
                  blurRadius: 18,
                ),
              ],
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.account_balance_wallet_rounded,
        size: 38,
        color: Colors.white,
      ),
    );
  }

  Widget _buildLoadingVisual(PulseThemeTokens tokens) {
    final emblem = _buildEmblem(tokens);

    if (_reducedMotion) {
      return Semantics(
        key: const ValueKey('pulse-startup-static-visual'),
        label: 'Loading Finance Pulse',
        child: SizedBox(
          width: 176,
          height: 176,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(176, 176),
                painter: _FinanceHaloPainter(
                  progress: 0.5,
                  primary: tokens.primary,
                  accent: tokens.accent,
                  surface: tokens.primarySurface,
                  isDark: tokens.isDark,
                  staticMode: true,
                ),
              ),
              emblem,
            ],
          ),
        ),
      );
    }

    return RepaintBoundary(
      key: const ValueKey('pulse-startup-animated-visual'),
      child: SizedBox(
        width: 176,
        height: 176,
        child: AnimatedBuilder(
          animation: _controller,
          child: emblem,
          builder: (context, child) {
            final t = _controller.value;
            final shadowWidth = 54 - (t * 10);
            final shadowAlpha = tokens.isDark
                ? 0.30 - (t * 0.08)
                : 0.22 - (t * 0.06);

            return Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(176, 176),
                  painter: _FinanceHaloPainter(
                    progress: t,
                    primary: tokens.primary,
                    accent: tokens.accent,
                    surface: tokens.primarySurface,
                    isDark: tokens.isDark,
                    staticMode: false,
                  ),
                ),
                Positioned(
                  bottom: 24,
                  child: Container(
                    width: shadowWidth,
                    height: 9,
                    decoration: BoxDecoration(
                      color: tokens.shadowDark.withValues(alpha: shadowAlpha),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(0, _floatAnimation.value),
                  child: Transform.scale(
                    scale: _scaleAnimation.value,
                    child: child,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(PulseThemeTokens tokens) {
    if (_reducedMotion) {
      return Text(
        'Starting…',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: tokens.muted,
        ),
      );
    }

    return RepaintBoundary(
      child: SizedBox(
        width: 44,
        height: 12,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List<Widget>.generate(3, (index) {
                final phase = (_controller.value * math.pi * 2) - (index * 0.8);
                final pulse = (math.sin(phase) + 1) * 0.5;
                final scale = 0.72 + (pulse * 0.42);
                final alpha = 0.35 + (pulse * 0.65);

                return Transform.scale(
                  scale: scale,
                  child: Container(
                    width: 7,
                    height: 7,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: tokens.primaryText.withValues(alpha: alpha),
                    ),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }

  Widget _buildErrorVisual(PulseThemeTokens tokens) {
    return Container(
      width: 96,
      height: 96,
      decoration: tokens.raisedDecoration(
        radius: tokens.dynamicPanelRadius,
        color: tokens.expenseSurface,
        depth: 0.6,
      ),
      alignment: Alignment.center,
      child: Icon(Icons.error_outline_rounded, size: 42, color: tokens.expense),
    );
  }

  Widget _buildErrorActions(PulseThemeTokens tokens) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.state.errorMessage ?? 'Couldn’t start Finance Pulse.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: tokens.muted),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const ValueKey('pulse-startup-retry-button'),
          onPressed: widget.onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Retry'),
        ),
      ],
    );
  }
}

class _FinanceHaloPainter extends CustomPainter {
  const _FinanceHaloPainter({
    required this.progress,
    required this.primary,
    required this.accent,
    required this.surface,
    required this.isDark,
    required this.staticMode,
  });

  final double progress;
  final Color primary;
  final Color accent;
  final Color surface;
  final bool isDark;
  final bool staticMode;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.shortestSide * 0.32;
    final pulse = staticMode ? 0.5 : progress;

    canvas.drawCircle(
      center,
      baseRadius,
      Paint()..color = surface.withValues(alpha: isDark ? 0.68 : 0.85),
    );

    final ringRadius = baseRadius + 10 + (pulse * 12);
    final ringAlpha = (isDark ? 0.34 : 0.38) * (1 - (pulse * 0.55));
    canvas.drawCircle(
      center,
      ringRadius,
      Paint()
        ..color = primary.withValues(alpha: ringAlpha.clamp(0.05, 0.5))
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6,
    );

    final accentRadius = baseRadius + 4 + ((1 - pulse) * 6);
    canvas.drawCircle(
      center,
      accentRadius,
      Paint()
        ..color = accent.withValues(alpha: isDark ? 0.28 : 0.42)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1,
    );

    if (staticMode) return;

    _drawSparkle(
      canvas,
      center: Offset(size.width * 0.20, size.height * 0.25 - (pulse * 4)),
      radius: 4.5 + (pulse * 2.0),
      color: accent.withValues(alpha: 0.45 + (pulse * 0.45)),
    );
    _drawSparkle(
      canvas,
      center: Offset(size.width * 0.82, size.height * 0.30 + (pulse * 3)),
      radius: 5.8 - (pulse * 1.8),
      color: primary.withValues(alpha: 0.80 - (pulse * 0.40)),
    );
    _drawSparkle(
      canvas,
      center: Offset(size.width * 0.76, size.height * 0.74 - (pulse * 3)),
      radius: 3.6 + (math.sin(pulse * math.pi) * 2.0),
      color: accent.withValues(alpha: 0.35 + (math.sin(pulse * math.pi) * 0.5)),
    );
  }

  void _drawSparkle(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    final inner = radius * 0.34;
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..lineTo(center.dx + inner, center.dy - inner)
      ..lineTo(center.dx + radius, center.dy)
      ..lineTo(center.dx + inner, center.dy + inner)
      ..lineTo(center.dx, center.dy + radius)
      ..lineTo(center.dx - inner, center.dy + inner)
      ..lineTo(center.dx - radius, center.dy)
      ..lineTo(center.dx - inner, center.dy - inner)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _FinanceHaloPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primary != primary ||
        oldDelegate.accent != accent ||
        oldDelegate.surface != surface ||
        oldDelegate.isDark != isDark ||
        oldDelegate.staticMode != staticMode;
  }
}
