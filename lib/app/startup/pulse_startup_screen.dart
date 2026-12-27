import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/mika_avatar.dart';
import '../../shared/widgets/pulse_style_backdrop.dart';
import '../theme/app_theme.dart';
import 'pulse_startup_controller.dart';

/// Gates the initial route while essential startup initialization runs.
///
/// Immediately transitions to [child] as soon as [pulseStartupProvider] reaches
/// [PulseStartupStatus.ready], disposing all startup animation controllers so
/// zero background animation work remains after startup.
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
          : const Duration(milliseconds: 220),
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

/// Lightweight, Flutter-native animated startup screen featuring Mika.
///
/// Adapts automatically to all six preset color themes and respects the
/// system's reduced-motion accessibility setting.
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
      duration: const Duration(milliseconds: 1800),
    );

    final smoothCurve = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutSine,
    );
    _floatAnimation = Tween<double>(begin: 4, end: -6).animate(smoothCurve);
    _scaleAnimation = Tween<double>(
      begin: 0.985,
      end: 1.025,
    ).animate(smoothCurve);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    _reducedMotion = disableAnimations;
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
                    'Mika PULSE',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: tokens.style.titleFontWeight,
                      letterSpacing: 0.3,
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

  Widget _buildLoadingVisual(PulseThemeTokens tokens) {
    const mikaChild = MikaAvatar(
      expression: MikaExpression.cheerful,
      width: 112,
      height: 112,
    );

    if (_reducedMotion) {
      return Semantics(
        key: const ValueKey('pulse-startup-static-visual'),
        label: 'Loading Mika PULSE',
        child: SizedBox(
          width: 184,
          height: 184,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(184, 184),
                painter: _StartupHaloPainter(
                  progress: 0.5,
                  primary: tokens.primary,
                  accent: tokens.accent,
                  surface: tokens.primarySurface,
                  isDark: tokens.isDark,
                  staticMode: true,
                ),
              ),
              mikaChild,
            ],
          ),
        ),
      );
    }

    return RepaintBoundary(
      key: const ValueKey('pulse-startup-animated-visual'),
      child: SizedBox(
        width: 184,
        height: 184,
        child: AnimatedBuilder(
          animation: _controller,
          child: mikaChild,
          builder: (context, child) {
            final t = _controller.value;
            final shadowWidth = 66 - (t * 10);
            final shadowAlpha = tokens.isDark
                ? 0.32 - (t * 0.1)
                : 0.24 - (t * 0.08);

            return Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: const Size(184, 184),
                  painter: _StartupHaloPainter(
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
                    height: 10,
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
      width: 132,
      height: 132,
      decoration: tokens.raisedDecoration(
        radius: tokens.dynamicPanelRadius,
        color: tokens.expenseSurface,
        depth: 0.6,
      ),
      alignment: Alignment.center,
      child: const MikaAvatar(
        expression: MikaExpression.thinking,
        width: 94,
        height: 94,
      ),
    );
  }

  Widget _buildErrorActions(PulseThemeTokens tokens) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          widget.state.errorMessage ?? 'Couldn’t start Mika PULSE.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 13, color: tokens.muted),
        ),
        const SizedBox(height: 18),
        FilledButton.icon(
          key: const ValueKey('pulse-startup-retry-button'),
          onPressed: widget.onRetry,
          icon: const Icon(Icons.refresh_rounded, size: 18),
          label: const Text('Retry'),
          style: FilledButton.styleFrom(
            backgroundColor: tokens.primarySurface,
            foregroundColor: tokens.primaryText,
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
        ),
      ],
    );
  }
}

/// Lightweight custom painter for soft pulsing halo rings and 4-point sparkles.
/// Uses simple geometric paths only — no blur masks or particle allocations.
class _StartupHaloPainter extends CustomPainter {
  const _StartupHaloPainter({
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
    final baseRadius = size.shortestSide * 0.34;
    final pulse = staticMode ? 0.5 : progress;

    // Soft inner disc behind Mika
    final innerFill = Paint()
      ..color = surface.withValues(alpha: isDark ? 0.72 : 0.85)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, baseRadius, innerFill);

    // Subtle pulsing outer ring
    final ringRadius = baseRadius + 10 + (pulse * 12);
    final ringAlpha = (isDark ? 0.34 : 0.38) * (1 - (pulse * 0.55));
    final ringPaint = Paint()
      ..color = primary.withValues(alpha: ringAlpha.clamp(0.05, 0.5))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    canvas.drawCircle(center, ringRadius, ringPaint);

    // Secondary accent halo
    final accentRadius = baseRadius + 4 + ((1 - pulse) * 6);
    final accentPaint = Paint()
      ..color = accent.withValues(alpha: isDark ? 0.28 : 0.42)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1;
    canvas.drawCircle(center, accentRadius, accentPaint);

    if (staticMode) return;

    // Three gentle 4-point sparkles orbiting around Mika
    _drawSparkle(
      canvas,
      center: Offset(size.width * 0.20, size.height * 0.26 - (pulse * 4)),
      radius: 4.5 + (pulse * 2.2),
      color: accent.withValues(alpha: 0.45 + (pulse * 0.45)),
    );
    _drawSparkle(
      canvas,
      center: Offset(size.width * 0.82, size.height * 0.30 + (pulse * 3)),
      radius: 6.0 - (pulse * 2.0),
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
  bool shouldRepaint(covariant _StartupHaloPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.primary != primary ||
        oldDelegate.accent != accent ||
        oldDelegate.surface != surface ||
        oldDelegate.isDark != isDark ||
        oldDelegate.staticMode != staticMode;
  }
}
