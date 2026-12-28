import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Provides a style-specific lightweight canvas backdrop behind page content.
///
/// Zero expensive blur filters are placed on the backdrop itself so scrolling
/// stays smooth across all 60 (6 Color Themes x 10 Interface Styles) combos.
class PulseStyleBackdrop extends StatelessWidget {
  const PulseStyleBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    switch (tokens.styleId) {
      case PulseInterfaceStyleId.glassmorphism:
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: ColoredBox(
                  color: tokens.background,
                  child: IgnorePointer(
                    child: CustomPaint(
                      isComplex: true,
                      willChange: false,
                      painter: _GlassAmbientBackdropPainter(
                        primary: tokens.primary,
                        accent: tokens.accent,
                        heroSurface: tokens.heroSurface,
                        isDark: tokens.isDark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            child,
          ],
        );

      case PulseInterfaceStyleId.bentoCards:
        final bentoCanvas = tokens.isDark
            ? Color.lerp(tokens.background, Colors.black, 0.25) ??
                  tokens.background
            : Color.lerp(tokens.background, tokens.surfaceInset, 0.72) ??
                  tokens.surfaceInset;
        return ColoredBox(color: bentoCanvas, child: child);

      case PulseInterfaceStyleId.skeuomorphism:
        final bottomWarm = tokens.isDark
            ? Color.lerp(tokens.background, Colors.black, 0.22) ??
                  tokens.background
            : Color.lerp(tokens.background, tokens.accent, 0.14) ??
                  tokens.surfaceInset;
        return DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [tokens.background, bottomWarm],
            ),
          ),
          child: child,
        );

      case PulseInterfaceStyleId.retroTerminal:
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: ColoredBox(
                  color: tokens.background,
                  child: IgnorePointer(
                    child: CustomPaint(
                      isComplex: true,
                      willChange: false,
                      painter: _TerminalGridBackdropPainter(
                        lineColor: tokens.isDark
                            ? tokens.primary.withValues(alpha: 0.08)
                            : tokens.ink.withValues(alpha: 0.055),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            child,
          ],
        );

      case PulseInterfaceStyleId.cyberpunkHud:
        return Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: ColoredBox(
                  color: tokens.background,
                  child: IgnorePointer(
                    child: CustomPaint(
                      isComplex: true,
                      willChange: false,
                      painter: _CyberpunkHudBackdropPainter(
                        primary: tokens.primary,
                        accent: tokens.accent,
                        isDark: tokens.isDark,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            child,
          ],
        );

      case PulseInterfaceStyleId.claymorphism:
        final clayCanvas = tokens.isDark
            ? Color.lerp(tokens.background, tokens.primarySurface, 0.22) ??
                  tokens.background
            : Color.lerp(tokens.background, tokens.primarySurface, 0.35) ??
                  tokens.background;
        return ColoredBox(color: clayCanvas, child: child);

      default:
        return ColoredBox(color: tokens.background, child: child);
    }
  }
}

class _GlassAmbientBackdropPainter extends CustomPainter {
  const _GlassAmbientBackdropPainter({
    required this.primary,
    required this.accent,
    required this.heroSurface,
    required this.isDark,
  });

  final Color primary;
  final Color accent;
  final Color heroSurface;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    void drawOrb(Offset center, double radius, Color color, double alpha) {
      final rect = Rect.fromCircle(center: center, radius: radius);
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ],
          stops: const [0.0, 1.0],
        ).createShader(rect);
      canvas.drawCircle(center, radius, paint);
    }

    drawOrb(
      Offset(w * 0.12, h * 0.12),
      w * 0.62,
      primary,
      isDark ? 0.36 : 0.42,
    );
    drawOrb(Offset(w * 0.90, h * 0.34), w * 0.56, accent, isDark ? 0.30 : 0.52);
    drawOrb(
      Offset(w * 0.22, h * 0.72),
      w * 0.65,
      primary,
      isDark ? 0.28 : 0.34,
    );
    drawOrb(
      Offset(w * 0.82, h * 0.88),
      w * 0.48,
      heroSurface,
      isDark ? 0.45 : 0.65,
    );
  }

  @override
  bool shouldRepaint(covariant _GlassAmbientBackdropPainter oldDelegate) {
    return oldDelegate.primary != primary ||
        oldDelegate.accent != accent ||
        oldDelegate.heroSurface != heroSurface ||
        oldDelegate.isDark != isDark;
  }
}

class _TerminalGridBackdropPainter extends CustomPainter {
  const _TerminalGridBackdropPainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 0.7;
    const step = 28.0;
    for (double x = 0; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TerminalGridBackdropPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}

class _CyberpunkHudBackdropPainter extends CustomPainter {
  const _CyberpunkHudBackdropPainter({
    required this.primary,
    required this.accent,
    required this.isDark,
  });

  final Color primary;
  final Color accent;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    // Subtle corner neon glow
    final topRect = Rect.fromCircle(
      center: Offset(size.width * 0.88, size.height * 0.08),
      radius: size.width * 0.58,
    );
    canvas.drawCircle(
      topRect.center,
      size.width * 0.58,
      Paint()
        ..shader = RadialGradient(
          colors: [
            primary.withValues(alpha: isDark ? 0.22 : 0.16),
            primary.withValues(alpha: 0),
          ],
        ).createShader(topRect),
    );

    final bottomRect = Rect.fromCircle(
      center: Offset(size.width * 0.12, size.height * 0.82),
      radius: size.width * 0.52,
    );
    canvas.drawCircle(
      bottomRect.center,
      size.width * 0.52,
      Paint()
        ..shader = RadialGradient(
          colors: [
            accent.withValues(alpha: isDark ? 0.18 : 0.22),
            accent.withValues(alpha: 0),
          ],
        ).createShader(bottomRect),
    );

    // Subtle HUD crosshair lines
    final hudPaint = Paint()
      ..color = primary.withValues(alpha: isDark ? 0.12 : 0.10)
      ..strokeWidth = 0.8;
    const spacing = 44.0;
    for (double y = spacing; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), hudPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _CyberpunkHudBackdropPainter oldDelegate) =>
      oldDelegate.primary != primary ||
      oldDelegate.accent != accent ||
      oldDelegate.isDark != isDark;
}
