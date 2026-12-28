import 'package:material_ui/material_ui.dart';

import 'pulse_interface_style.dart';
import 'pulse_theme_preset.dart';

/// PULSE-specific design tokens exposed via [ThemeExtension].
///
/// Composes an independent Color Theme ([PulseThemeSpec]) with an independent
/// Interface Style ([PulseInterfaceStyleSpec]) across all 60 (6 x 10)
/// combinations without duplicating theme definitions.
@immutable
class PulseThemeTokens extends ThemeExtension<PulseThemeTokens> {
  const PulseThemeTokens({
    required this.id,
    required this.styleId,
    required this.brightness,
    required this.primary,
    required this.primaryText,
    required this.onPrimary,
    required this.primarySurface,
    required this.background,
    required this.surface,
    required this.surfaceInset,
    required this.surfaceBright,
    required this.accent,
    required this.heroSurface,
    required this.heroText,
    required this.heroMuted,
    required this.heroLine,
    required this.ink,
    required this.secondary,
    required this.muted,
    required this.line,
    required this.shadowLight,
    required this.shadowDark,
    required this.income,
    required this.incomeSurface,
    required this.expense,
    required this.expenseSurface,
    required this.warning,
    required this.warningSurface,
    required this.error,
    required this.errorSurface,
    required this.info,
    required this.infoSurface,
    required this.neutral,
    required this.neutralSurface,
    required this.chartMuted,
    required this.chartMid,
    required this.chartDark,
    required this.chartLight,
    required this.chartGrid,
  });

  factory PulseThemeTokens.fromSpec(
    PulseThemeSpec spec, {
    PulseInterfaceStyleSpec? style,
  }) {
    final resolvedStyle = style ?? PulseInterfaceStyleCatalog.defaultSpec;
    return PulseThemeTokens(
      id: spec.id,
      styleId: resolvedStyle.id,
      brightness: spec.brightness,
      primary: spec.primary,
      primaryText: spec.primaryText,
      onPrimary: spec.onPrimary,
      primarySurface: spec.primarySurface,
      background: spec.background,
      surface: spec.surface,
      surfaceInset: spec.surfaceInset,
      surfaceBright: spec.surfaceBright,
      accent: spec.accent,
      heroSurface: spec.heroSurface,
      heroText: spec.heroText,
      heroMuted: spec.heroMuted,
      heroLine: spec.heroLine,
      ink: spec.ink,
      secondary: spec.secondary,
      muted: spec.muted,
      line: spec.line,
      shadowLight: spec.shadowLight,
      shadowDark: spec.shadowDark,
      income: spec.income,
      incomeSurface: spec.incomeSurface,
      expense: spec.expense,
      expenseSurface: spec.expenseSurface,
      warning: spec.warning,
      warningSurface: spec.warningSurface,
      error: spec.error,
      errorSurface: spec.errorSurface,
      info: spec.info,
      infoSurface: spec.infoSurface,
      neutral: spec.neutral,
      neutralSurface: spec.neutralSurface,
      chartMuted: spec.chartMuted,
      chartMid: spec.chartMid,
      chartDark: spec.chartDark,
      chartLight: spec.chartLight,
      chartGrid: spec.chartGrid,
    );
  }

  final PulseThemeId id;
  final PulseInterfaceStyleId styleId;
  final Brightness brightness;
  final Color primary;
  final Color primaryText;
  final Color onPrimary;
  final Color primarySurface;
  final Color background;
  final Color surface;
  final Color surfaceInset;
  final Color surfaceBright;
  final Color accent;
  final Color heroSurface;
  final Color heroText;
  final Color heroMuted;
  final Color heroLine;
  final Color ink;
  final Color secondary;
  final Color muted;
  final Color line;
  final Color shadowLight;
  final Color shadowDark;
  final Color income;
  final Color incomeSurface;
  final Color expense;
  final Color expenseSurface;
  final Color warning;
  final Color warningSurface;
  final Color error;
  final Color errorSurface;
  final Color info;
  final Color infoSurface;
  final Color neutral;
  final Color neutralSurface;
  final Color chartMuted;
  final Color chartMid;
  final Color chartDark;
  final Color chartLight;
  final Color chartGrid;

  PulseInterfaceStyleSpec get style => PulseInterfaceStyleCatalog.byId(styleId);
  bool get isDark => brightness == Brightness.dark;
  Color get surfaceRaised => surface;
  Color get heroAccent => primaryText;
  String get fontFamily => style.fontFamily;

  /// Brutalist hard-outline color that stays high-contrast on light & Midnight.
  Color get brutalOutline => isDark ? primary : ink;

  /// Neon HUD edge color derived cleanly from the active Color Theme.
  Color get hudNeon => isDark ? primary : primaryText;

  static const double radiusControl = 13;
  static const double radiusCard = 20;
  static const double radiusPanel = 24;
  static const double radiusSheet = 26;

  /// Dynamic layout & shape tokens driven by the active Interface Style.
  double get dynamicControlRadius => style.controlRadius;
  double get dynamicCardRadius => style.cardRadius;
  double get dynamicPanelRadius => style.panelRadius;
  double get dynamicSheetRadius => style.sheetRadius;
  double get sectionSpacing => style.sectionSpacing;
  double get cardPadding => style.cardPadding;

  double _resolveRadius(double requestedRadius) {
    if ((requestedRadius - radiusControl).abs() <= 2.0) {
      return style.controlRadius;
    }
    if ((requestedRadius - radiusCard).abs() <= 2.5) {
      return style.cardRadius;
    }
    if ((requestedRadius - radiusPanel).abs() <= 2.5) {
      return style.panelRadius;
    }
    if ((requestedRadius - radiusSheet).abs() <= 2.5) {
      return style.sheetRadius;
    }
    if (styleId == PulseInterfaceStyleId.neoBrutalism) {
      return requestedRadius.clamp(2, 4);
    }
    if (styleId == PulseInterfaceStyleId.retroTerminal) {
      return requestedRadius.clamp(1, 3);
    }
    if (styleId == PulseInterfaceStyleId.flatDesign) {
      return requestedRadius.clamp(4, 8);
    }
    if (styleId == PulseInterfaceStyleId.cyberpunkHud) {
      return requestedRadius.clamp(4, 10);
    }
    if (styleId == PulseInterfaceStyleId.bentoCards) {
      return (requestedRadius + 4).clamp(14, 28);
    }
    if (styleId == PulseInterfaceStyleId.claymorphism) {
      return (requestedRadius + 8).clamp(18, 34);
    }
    return requestedRadius;
  }

  TextStyle get pageTitleStyle => switch (styleId) {
    PulseInterfaceStyleId.cleanMinimal => TextStyle(
      fontFamily: fontFamily,
      fontSize: 27,
      height: 1.12,
      fontWeight: FontWeight.w400,
      letterSpacing: -0.6,
      color: ink,
    ),
    PulseInterfaceStyleId.neoBrutalism => TextStyle(
      fontFamily: fontFamily,
      fontSize: 26,
      height: 1.1,
      fontWeight: FontWeight.w900,
      letterSpacing: -0.3,
      color: ink,
    ),
    PulseInterfaceStyleId.flatDesign => TextStyle(
      fontFamily: fontFamily,
      fontSize: 25,
      height: 1.12,
      fontWeight: FontWeight.w800,
      letterSpacing: -0.3,
      color: ink,
    ),
    PulseInterfaceStyleId.bentoCards => TextStyle(
      fontFamily: fontFamily,
      fontSize: 26,
      height: 1.12,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.5,
      color: ink,
    ),
    PulseInterfaceStyleId.retroTerminal => TextStyle(
      fontFamily: fontFamily,
      fontSize: 22,
      height: 1.18,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.4,
      color: ink,
    ),
    PulseInterfaceStyleId.cyberpunkHud => TextStyle(
      fontFamily: fontFamily,
      fontSize: 23,
      height: 1.15,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.9,
      color: ink,
    ),
    PulseInterfaceStyleId.claymorphism => TextStyle(
      fontFamily: fontFamily,
      fontSize: 26,
      height: 1.14,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.3,
      color: ink,
    ),
    _ => TextStyle(
      fontFamily: fontFamily,
      fontSize: 25,
      height: 1.15,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
  };

  TextStyle get sectionTitleStyle => switch (styleId) {
    PulseInterfaceStyleId.cleanMinimal => TextStyle(
      fontFamily: fontFamily,
      fontSize: 15,
      height: 1.25,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      color: ink,
    ),
    PulseInterfaceStyleId.neoBrutalism => TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      height: 1.2,
      fontWeight: FontWeight.w900,
      letterSpacing: 0.4,
      color: ink,
    ),
    PulseInterfaceStyleId.flatDesign => TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      height: 1.2,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.3,
      color: ink,
    ),
    PulseInterfaceStyleId.retroTerminal => TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.6,
      color: primaryText,
    ),
    PulseInterfaceStyleId.cyberpunkHud => TextStyle(
      fontFamily: fontFamily,
      fontSize: 14,
      height: 1.25,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.9,
      color: hudNeon,
    ),
    PulseInterfaceStyleId.bentoCards ||
    PulseInterfaceStyleId.claymorphism => TextStyle(
      fontFamily: fontFamily,
      fontSize: 16,
      height: 1.2,
      fontWeight: FontWeight.w700,
      letterSpacing: -0.2,
      color: ink,
    ),
    _ => TextStyle(
      fontFamily: fontFamily,
      fontSize: 17,
      height: 1.25,
      fontWeight: FontWeight.w600,
      color: ink,
    ),
  };

  TextStyle get secondaryTextStyle => TextStyle(
    fontFamily: fontFamily,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: muted,
  );

  /// Distinctive surface decoration for each of the ten Interface Styles.
  BoxDecoration raisedDecoration({
    double radius = radiusCard,
    Color? color,
    double depth = 1,
    bool emphasize = false,
    Color? accentEdgeColor,
  }) {
    final resolvedRadius = BorderRadius.circular(_resolveRadius(radius));
    final currentStyle = style;

    switch (styleId) {
      // 1. CLEAN MINIMAL: quiet solid surface, hairline border, ZERO shadow.
      case PulseInterfaceStyleId.cleanMinimal:
        return BoxDecoration(
          color: color ?? surface,
          borderRadius: resolvedRadius,
          border: Border.all(
            color: line.withValues(alpha: isDark ? 0.72 : 0.62),
            width: currentStyle.borderWidth,
          ),
        );

      // 2. NEUMORPHISM: canvas-tone extrusion with directional dual shadows.
      case PulseInterfaceStyleId.neumorphism:
        final baseColor = color ?? (isDark ? surface : background);
        if (isDark) {
          return BoxDecoration(
            color: baseColor,
            borderRadius: resolvedRadius,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color.lerp(baseColor, shadowLight, 0.22) ?? baseColor,
                baseColor,
              ],
            ),
            border: Border.all(
              color: shadowLight.withValues(alpha: 0.55),
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: shadowLight.withValues(alpha: 0.48),
                offset: Offset(-3.5 * depth, -3.5 * depth),
                blurRadius: 8 * depth,
              ),
              BoxShadow(
                color: shadowDark.withValues(alpha: 0.82),
                offset: Offset(5 * depth, 6 * depth),
                blurRadius: 11 * depth,
              ),
            ],
          );
        }
        return BoxDecoration(
          color: baseColor,
          borderRadius: resolvedRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(baseColor, Colors.white, 0.35) ?? baseColor,
              baseColor,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.72),
            width: 0.9,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.96),
              offset: Offset(-4 * depth, -4 * depth),
              blurRadius: 9 * depth,
            ),
            BoxShadow(
              color: shadowDark.withValues(alpha: 0.78),
              offset: Offset(5 * depth, 6 * depth),
              blurRadius: 11 * depth,
            ),
          ],
        );

      // 3. GLASSMORPHISM: frosted translucent sheen gradient + luminous edge.
      case PulseInterfaceStyleId.glassmorphism:
        final baseColor = color ?? surface;
        final topAlpha = isDark ? 0.62 : 0.72;
        final bottomAlpha = isDark ? 0.42 : 0.48;
        final rimColor = isDark
            ? Colors.white.withValues(alpha: 0.24)
            : Colors.white.withValues(alpha: 0.95);
        return BoxDecoration(
          borderRadius: resolvedRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              baseColor.withValues(alpha: topAlpha),
              (isDark ? surface : primarySurface).withValues(
                alpha: bottomAlpha,
              ),
            ],
          ),
          border: Border.all(color: rimColor, width: currentStyle.borderWidth),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : primary).withValues(
                alpha: isDark ? 0.35 : 0.14,
              ),
              offset: Offset(0, 6 * depth),
              blurRadius: 12 * depth,
              spreadRadius: -2,
            ),
          ],
        );

      // 4. NEO-BRUTALISM: thick bold outline + hard zero-blur offset shadow.
      case PulseInterfaceStyleId.neoBrutalism:
        final baseColor =
            color ?? (emphasize ? accent.withValues(alpha: 0.32) : surface);
        final hardShadowOffset = (4.0 * depth).clamp(2.5, 5.0);
        return BoxDecoration(
          color: baseColor,
          borderRadius: resolvedRadius,
          border: Border.all(
            color: brutalOutline,
            width: currentStyle.borderWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark ? primary.withValues(alpha: 0.75) : ink,
              offset: Offset(hardShadowOffset, hardShadowOffset),
              blurRadius: 0,
              spreadRadius: 0,
            ),
          ],
        );

      // 5. FLAT DESIGN: solid surface, ZERO shadow, crisp geometric border,
      // optional solid left accent stripe via hard-stop gradient.
      case PulseInterfaceStyleId.flatDesign:
        final baseColor = color ?? surface;
        final crispBorder = isDark ? line : Color.lerp(line, ink, 0.22) ?? line;
        return BoxDecoration(
          color: accentEdgeColor == null ? baseColor : null,
          gradient: accentEdgeColor == null
              ? null
              : LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    accentEdgeColor,
                    accentEdgeColor,
                    baseColor,
                    baseColor,
                  ],
                  stops: const [0.0, 0.024, 0.024, 1.0],
                ),
          borderRadius: resolvedRadius,
          border: Border.all(
            color: crispBorder,
            width: currentStyle.borderWidth,
          ),
        );

      // 6. BENTO CARDS: modular squircle tiles with clear tonal emphasis.
      case PulseInterfaceStyleId.bentoCards:
        final baseColor =
            color ??
            (emphasize ? (isDark ? surfaceBright : heroSurface) : surface);
        return BoxDecoration(
          color: baseColor,
          borderRadius: resolvedRadius,
          border: Border.all(
            color: emphasize
                ? primary.withValues(alpha: isDark ? 0.50 : 0.40)
                : line.withValues(alpha: isDark ? 0.90 : 0.78),
            width: emphasize ? 1.4 : currentStyle.borderWidth,
          ),
        );

      // 7. SKEUOMORPHISM: physical beveled material (paper/ceramic/brushed
      // sheen gradient, crisp beveled top-highlight rim, layered contact shadow).
      case PulseInterfaceStyleId.skeuomorphism:
        final baseColor = color ?? surface;
        final topSheen = isDark
            ? (Color.lerp(baseColor, Colors.white, 0.12) ?? baseColor)
            : (Color.lerp(baseColor, Colors.white, 0.75) ?? baseColor);
        final bottomShade = isDark
            ? (Color.lerp(baseColor, Colors.black, 0.22) ?? baseColor)
            : (Color.lerp(baseColor, accent, 0.14) ?? surfaceInset);
        final bevelRim = isDark
            ? (Color.lerp(line, accent, 0.35) ?? line)
            : (Color.lerp(line, primaryText, 0.24) ?? line);
        return BoxDecoration(
          borderRadius: resolvedRadius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [topSheen, baseColor, bottomShade],
            stops: const [0.0, 0.38, 1.0],
          ),
          border: Border.all(color: bevelRim, width: currentStyle.borderWidth),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : shadowDark).withValues(
                alpha: isDark ? 0.65 : 0.45,
              ),
              offset: Offset(0, 1.5 * depth),
              blurRadius: 2.5 * depth,
            ),
            BoxShadow(
              color: (isDark ? Colors.black : shadowDark).withValues(
                alpha: isDark ? 0.45 : 0.32,
              ),
              offset: Offset(0, 5 * depth),
              blurRadius: 9 * depth,
              spreadRadius: -2,
            ),
          ],
        );

      // 8. RETRO TERMINAL: crisp 1px monochrome/restrained grid panel, 0 shadow.
      case PulseInterfaceStyleId.retroTerminal:
        final baseColor = color ?? surface;
        final gridEdge = isDark
            ? primary.withValues(alpha: 0.72)
            : Color.lerp(ink, primaryText, 0.35) ?? ink;
        return BoxDecoration(
          color: baseColor,
          borderRadius: resolvedRadius,
          border: Border.all(color: gridEdge, width: currentStyle.borderWidth),
        );

      // 9. CYBERPUNK HUD: holographic technical frame + subtle neon edge glow.
      case PulseInterfaceStyleId.cyberpunkHud:
        final baseColor = color ?? surface;
        final panelTop = isDark
            ? Color.alphaBlend(primary.withValues(alpha: 0.14), baseColor)
            : Color.alphaBlend(primary.withValues(alpha: 0.08), baseColor);
        final panelBottom = isDark
            ? Color.alphaBlend(accent.withValues(alpha: 0.08), baseColor)
            : baseColor;
        return BoxDecoration(
          borderRadius: resolvedRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [panelTop, panelBottom],
          ),
          border: Border.all(
            color: (emphasize ? accent : hudNeon).withValues(
              alpha: isDark ? 0.85 : 0.72,
            ),
            width: currentStyle.borderWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: (emphasize ? accent : primary).withValues(
                alpha: isDark ? 0.34 : 0.22,
              ),
              offset: Offset.zero,
              blurRadius: 12 * depth,
              spreadRadius: -1,
            ),
          ],
        );

      // 10. CLAYMORPHISM: plush 3D inflated clay shape with puffy highlight
      // volume and soft colored depth (distinct from flat-tone Neumorphism).
      case PulseInterfaceStyleId.claymorphism:
        final baseColor =
            color ??
            (isDark
                ? (Color.lerp(surface, primarySurface, 0.35) ?? surface)
                : (Color.lerp(surface, primarySurface, 0.28) ?? surface));
        final puffyTop = isDark
            ? (Color.lerp(baseColor, Colors.white, 0.14) ?? baseColor)
            : Colors.white;
        final puffyBottom = isDark
            ? (Color.lerp(baseColor, Colors.black, 0.25) ?? baseColor)
            : (Color.lerp(baseColor, primary, 0.18) ?? primarySurface);
        return BoxDecoration(
          borderRadius: resolvedRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [puffyTop, baseColor, puffyBottom],
            stops: const [0.0, 0.45, 1.0],
          ),
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.22)
                : Colors.white.withValues(alpha: 0.96),
            width: currentStyle.borderWidth,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : primary).withValues(
                alpha: isDark ? 0.55 : 0.22,
              ),
              offset: Offset(0, 8 * depth),
              blurRadius: 13 * depth,
              spreadRadius: -3,
            ),
            BoxShadow(
              color: shadowDark.withValues(alpha: isDark ? 0.42 : 0.30),
              offset: Offset(0, 2.5 * depth),
              blurRadius: 5 * depth,
            ),
          ],
        );
    }
  }

  /// Recessed container surface for search bars, dropdowns, and inset inputs.
  BoxDecoration insetDecoration({double radius = radiusControl, Color? color}) {
    final resolvedRadius = BorderRadius.circular(_resolveRadius(radius));

    switch (styleId) {
      case PulseInterfaceStyleId.neumorphism:
        final wellBase = color ?? surfaceInset;
        return BoxDecoration(
          borderRadius: resolvedRadius,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(wellBase, shadowDark, isDark ? 0.55 : 0.34) ??
                  wellBase,
              wellBase,
              Color.lerp(wellBase, shadowLight, isDark ? 0.18 : 0.48) ??
                  wellBase,
            ],
            stops: const [0.0, 0.35, 1.0],
          ),
          border: Border.all(
            color: shadowDark.withValues(alpha: isDark ? 0.62 : 0.30),
            width: 1.0,
          ),
        );

      case PulseInterfaceStyleId.glassmorphism:
        return BoxDecoration(
          color: (color ?? surface).withValues(alpha: isDark ? 0.44 : 0.52),
          borderRadius: resolvedRadius,
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.20)
                : Colors.white.withValues(alpha: 0.88),
            width: 1.1,
          ),
        );

      case PulseInterfaceStyleId.neoBrutalism:
        return BoxDecoration(
          color: color ?? surface,
          borderRadius: resolvedRadius,
          border: Border.all(color: brutalOutline, width: 2.2),
        );

      case PulseInterfaceStyleId.flatDesign:
        final crispBorder = isDark ? line : Color.lerp(line, ink, 0.25) ?? line;
        return BoxDecoration(
          color: color ?? surface,
          borderRadius: resolvedRadius,
          border: Border.all(color: crispBorder, width: 1.5),
        );

      case PulseInterfaceStyleId.skeuomorphism:
        final wellBase = color ?? surfaceInset;
        return BoxDecoration(
          borderRadius: resolvedRadius,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(wellBase, shadowDark, isDark ? 0.45 : 0.22) ??
                  wellBase,
              wellBase,
            ],
          ),
          border: Border.all(
            color: Color.lerp(line, ink, 0.2) ?? line,
            width: 1.2,
          ),
        );

      case PulseInterfaceStyleId.retroTerminal:
        return BoxDecoration(
          color: color ?? background,
          borderRadius: resolvedRadius,
          border: Border.all(
            color: isDark ? primary.withValues(alpha: 0.7) : ink,
            width: 1.2,
          ),
        );

      case PulseInterfaceStyleId.cyberpunkHud:
        return BoxDecoration(
          color: (color ?? surfaceInset).withValues(alpha: isDark ? 0.85 : 0.9),
          borderRadius: resolvedRadius,
          border: Border.all(
            color: hudNeon.withValues(alpha: 0.65),
            width: 1.2,
          ),
        );

      case PulseInterfaceStyleId.claymorphism:
        return BoxDecoration(
          color: color ?? surfaceInset,
          borderRadius: resolvedRadius,
          border: Border.all(
            color: isDark
                ? Colors.white.withValues(alpha: 0.15)
                : Colors.white.withValues(alpha: 0.9),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : primary).withValues(alpha: 0.12),
              offset: const Offset(0, 4),
              blurRadius: 10,
            ),
          ],
        );

      case PulseInterfaceStyleId.bentoCards:
        return BoxDecoration(
          color: color ?? surface,
          borderRadius: resolvedRadius,
          border: Border.all(color: line, width: 1.1),
        );

      case PulseInterfaceStyleId.cleanMinimal:
        return BoxDecoration(
          color: color ?? surfaceInset.withValues(alpha: 0.72),
          borderRadius: resolvedRadius,
          border: Border.all(color: line.withValues(alpha: 0.72), width: 0.75),
        );
    }
  }

  /// Style-specific icon container decoration across all ten Interface Styles.
  BoxDecoration iconWellDecoration({
    Color? fill,
    Color? accentColor,
    double radius = 12,
  }) {
    final resolvedFill = fill ?? primarySurface;
    final resolvedAccent = accentColor ?? primary;
    switch (styleId) {
      case PulseInterfaceStyleId.cleanMinimal:
        return BoxDecoration(
          color: resolvedFill.withValues(alpha: isDark ? 0.65 : 0.75),
          borderRadius: BorderRadius.circular(10),
        );

      case PulseInterfaceStyleId.neumorphism:
        return insetDecoration(radius: radius, color: background);

      case PulseInterfaceStyleId.glassmorphism:
        return BoxDecoration(
          color: resolvedFill.withValues(alpha: isDark ? 0.55 : 0.65),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.85),
            width: 1.0,
          ),
        );

      case PulseInterfaceStyleId.neoBrutalism:
        return BoxDecoration(
          color: resolvedAccent,
          borderRadius: BorderRadius.circular(3),
          border: Border.all(color: brutalOutline, width: 2.0),
          boxShadow: [
            BoxShadow(
              color: isDark ? primary.withValues(alpha: 0.7) : ink,
              offset: const Offset(2, 2),
              blurRadius: 0,
            ),
          ],
        );

      case PulseInterfaceStyleId.flatDesign:
        return BoxDecoration(
          color: resolvedAccent,
          borderRadius: BorderRadius.circular(4),
        );

      case PulseInterfaceStyleId.bentoCards:
        return BoxDecoration(
          color: resolvedFill,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: resolvedAccent.withValues(alpha: 0.25),
            width: 1.0,
          ),
        );

      case PulseInterfaceStyleId.skeuomorphism:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(resolvedFill, Colors.white, isDark ? 0.18 : 0.6) ??
                  resolvedFill,
              resolvedFill,
              Color.lerp(resolvedFill, resolvedAccent, 0.25) ?? resolvedFill,
            ],
          ),
          border: Border.all(
            color: resolvedAccent.withValues(alpha: 0.45),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowDark.withValues(alpha: isDark ? 0.5 : 0.35),
              offset: const Offset(0, 2),
              blurRadius: 4,
            ),
          ],
        );

      case PulseInterfaceStyleId.retroTerminal:
        return BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: isDark ? resolvedAccent : ink, width: 1.2),
        );

      case PulseInterfaceStyleId.cyberpunkHud:
        return BoxDecoration(
          color: resolvedAccent.withValues(alpha: isDark ? 0.20 : 0.14),
          borderRadius: BorderRadius.circular(5),
          border: Border.all(color: resolvedAccent, width: 1.2),
          boxShadow: [
            BoxShadow(
              color: resolvedAccent.withValues(alpha: 0.28),
              blurRadius: 6,
            ),
          ],
        );

      case PulseInterfaceStyleId.claymorphism:
        return BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(resolvedFill, Colors.white, isDark ? 0.22 : 0.72) ??
                  resolvedFill,
              resolvedFill,
              Color.lerp(resolvedFill, resolvedAccent, 0.32) ?? resolvedFill,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: isDark ? 0.22 : 0.92),
            width: 1.6,
          ),
          boxShadow: [
            BoxShadow(
              color: resolvedAccent.withValues(alpha: isDark ? 0.35 : 0.24),
              offset: const Offset(0, 4),
              blurRadius: 8,
            ),
          ],
        );
    }
  }

  /// Foreground color for icons inside [iconWellDecoration].
  Color iconWellForeground(Color defaultForeground) {
    if (styleId == PulseInterfaceStyleId.flatDesign ||
        styleId == PulseInterfaceStyleId.neoBrutalism) {
      return isDark ? background : Colors.white;
    }
    return defaultForeground;
  }

  BoxDecoration fabRaisedDecoration({double radius = 22}) {
    switch (styleId) {
      case PulseInterfaceStyleId.cleanMinimal:
        return BoxDecoration(
          color: isDark ? primary : ink,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: shadowDark.withValues(alpha: isDark ? 0.35 : 0.22),
              offset: const Offset(0, 3),
              blurRadius: 8,
            ),
          ],
        );

      case PulseInterfaceStyleId.neumorphism:
        return raisedDecoration(radius: 32, color: background, depth: 1.15);

      case PulseInterfaceStyleId.glassmorphism:
        return BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              primary.withValues(alpha: 0.86),
              primaryText.withValues(alpha: 0.72),
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: isDark ? 0.38 : 0.85),
            width: 1.3,
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: 0.32),
              offset: const Offset(0, 8),
              blurRadius: 18,
            ),
          ],
        );

      case PulseInterfaceStyleId.neoBrutalism:
        return BoxDecoration(
          color: accent,
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: brutalOutline, width: 2.6),
          boxShadow: [
            BoxShadow(
              color: isDark ? primary : ink,
              offset: const Offset(4, 4),
              blurRadius: 0,
            ),
          ],
        );

      case PulseInterfaceStyleId.flatDesign:
        return BoxDecoration(
          color: primary,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: isDark ? onPrimary : ink, width: 1.6),
        );

      case PulseInterfaceStyleId.bentoCards:
        return BoxDecoration(
          color: primary,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: primaryText.withValues(alpha: 0.35),
            width: 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: 0.28),
              offset: const Offset(0, 6),
              blurRadius: 14,
            ),
          ],
        );

      case PulseInterfaceStyleId.skeuomorphism:
        return BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(primary, Colors.white, 0.38) ?? primary,
              primary,
              primaryText,
            ],
          ),
          border: Border.all(
            color: Color.lerp(primaryText, Colors.black, 0.25) ?? primaryText,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowDark.withValues(alpha: isDark ? 0.75 : 0.55),
              offset: const Offset(0, 5),
              blurRadius: 10,
            ),
          ],
        );

      case PulseInterfaceStyleId.retroTerminal:
        return BoxDecoration(
          color: isDark ? background : surface,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: isDark ? primary : ink, width: 1.6),
        );

      case PulseInterfaceStyleId.cyberpunkHud:
        return BoxDecoration(
          color: isDark ? surfaceBright : surface,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: hudNeon, width: 1.6),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: isDark ? 0.55 : 0.38),
              blurRadius: 14,
            ),
          ],
        );

      case PulseInterfaceStyleId.claymorphism:
        return BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.lerp(primary, Colors.white, 0.45) ?? primary,
              primary,
              primaryText,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: isDark ? 0.30 : 0.92),
            width: 2.2,
          ),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: isDark ? 0.48 : 0.36),
              offset: const Offset(0, 8),
              blurRadius: 16,
            ),
          ],
        );
    }
  }

  BoxDecoration fabPressedDecoration({double radius = 22}) {
    if (styleId == PulseInterfaceStyleId.neumorphism) {
      return insetDecoration(radius: 32, color: surfaceInset);
    }
    if (styleId == PulseInterfaceStyleId.neoBrutalism) {
      return BoxDecoration(
        color: accent,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: brutalOutline, width: 2.6),
      );
    }
    if (styleId == PulseInterfaceStyleId.flatDesign) {
      return BoxDecoration(
        color: primaryText,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: isDark ? onPrimary : ink, width: 1.6),
      );
    }
    return fabRaisedDecoration(radius: radius).copyWith(boxShadow: const []);
  }

  Color get fabIconColor => switch (styleId) {
    PulseInterfaceStyleId.cleanMinimal => isDark ? onPrimary : surface,
    PulseInterfaceStyleId.neumorphism => primaryText,
    PulseInterfaceStyleId.glassmorphism => Colors.white,
    PulseInterfaceStyleId.neoBrutalism => isDark ? background : ink,
    PulseInterfaceStyleId.flatDesign => onPrimary,
    PulseInterfaceStyleId.bentoCards => onPrimary,
    PulseInterfaceStyleId.skeuomorphism => Colors.white,
    PulseInterfaceStyleId.retroTerminal => isDark ? primary : ink,
    PulseInterfaceStyleId.cyberpunkHud => hudNeon,
    PulseInterfaceStyleId.claymorphism => Colors.white,
  };

  // Category semantic colors (kept readable and consistent across all 60 combos).
  List<Color> get categoryChartColors => isDark
      ? const [
          Color(0xFFE8A878), // Food & Drink
          Color(0xFF7FA9ED), // Transport
          Color(0xFFC1A6EB), // Shopping
          Color(0xFF7BC0DB), // Bills
          Color(0xFFE69EB9), // Entertainment
          Color(0xFF7ED4B4), // Health
          Color(0xFFE5C87A), // Education
          Color(0xFFA2B2C6), // Other
        ]
      : const [
          Color(0xFFD99A68), // Food & Drink
          Color(0xFF83A5DD), // Transport
          Color(0xFFB49AD8), // Shopping
          Color(0xFF83B7CE), // Bills
          Color(0xFFD99AB4), // Entertainment
          Color(0xFF8FCAB3), // Health
          Color(0xFFD9BD79), // Education
          Color(0xFFA6B5C7), // Other
        ];

  Color categoryIconColor(String category) {
    final key = category.trim().toLowerCase();
    if (isDark) {
      return switch (key) {
        'food & drink' || 'food' => const Color(0xFFF2B07B),
        'transport' => const Color(0xFF82B3FA),
        'shopping' => const Color(0xFFC5A8F5),
        'bills' => const Color(0xFF7CC7E3),
        'entertainment' => const Color(0xFFED9BBF),
        'health' => const Color(0xFF6AD9AE),
        'education' => const Color(0xFFEBC873),
        'salary' || 'income' => income,
        _ => neutral,
      };
    }

    return switch (key) {
      'food & drink' || 'food' => const Color(0xFFC27638),
      'transport' => const Color(0xFF3978C8),
      'shopping' => const Color(0xFF8B5FC5),
      'bills' => const Color(0xFF2F83A8),
      'entertainment' => const Color(0xFFC05F88),
      'health' => const Color(0xFF288B69),
      'education' => const Color(0xFFAE7D28),
      'salary' || 'income' => income,
      _ => neutral,
    };
  }

  Color categoryIconSurface(String category) {
    final key = category.trim().toLowerCase();
    if (isDark) {
      return switch (key) {
        'food & drink' || 'food' => const Color(0xFF36281E),
        'transport' => const Color(0xFF1C2C46),
        'shopping' => const Color(0xFF2B2340),
        'bills' => const Color(0xFF1A303E),
        'entertainment' => const Color(0xFF37212F),
        'health' => const Color(0xFF17332A),
        'education' => const Color(0xFF342C1B),
        'salary' || 'income' => incomeSurface,
        _ => neutralSurface,
      };
    }

    return switch (key) {
      'food & drink' || 'food' => const Color(0xFFFFEFDF),
      'transport' => const Color(0xFFE3EDFF),
      'shopping' => const Color(0xFFF0E7FF),
      'bills' => const Color(0xFFE2F3FA),
      'entertainment' => const Color(0xFFFBE7F0),
      'health' => const Color(0xFFE0F4E9),
      'education' => const Color(0xFFFFF2D9),
      'salary' || 'income' => incomeSurface,
      _ => neutralSurface,
    };
  }

  static final PulseThemeTokens defaultTokens = PulseThemeTokens.fromSpec(
    PulseThemeCatalog.defaultSpec,
    style: PulseInterfaceStyleCatalog.defaultSpec,
  );

  static PulseThemeTokens of(BuildContext context) {
    return Theme.of(context).extension<PulseThemeTokens>() ?? defaultTokens;
  }

  @override
  PulseThemeTokens copyWith({
    PulseThemeId? id,
    PulseInterfaceStyleId? styleId,
    Brightness? brightness,
    Color? primary,
    Color? primaryText,
    Color? onPrimary,
    Color? primarySurface,
    Color? background,
    Color? surface,
    Color? surfaceInset,
    Color? surfaceBright,
    Color? accent,
    Color? heroSurface,
    Color? heroText,
    Color? heroMuted,
    Color? heroLine,
    Color? ink,
    Color? secondary,
    Color? muted,
    Color? line,
    Color? shadowLight,
    Color? shadowDark,
    Color? income,
    Color? incomeSurface,
    Color? expense,
    Color? expenseSurface,
    Color? warning,
    Color? warningSurface,
    Color? error,
    Color? errorSurface,
    Color? info,
    Color? infoSurface,
    Color? neutral,
    Color? neutralSurface,
    Color? chartMuted,
    Color? chartMid,
    Color? chartDark,
    Color? chartLight,
    Color? chartGrid,
  }) {
    return PulseThemeTokens(
      id: id ?? this.id,
      styleId: styleId ?? this.styleId,
      brightness: brightness ?? this.brightness,
      primary: primary ?? this.primary,
      primaryText: primaryText ?? this.primaryText,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySurface: primarySurface ?? this.primarySurface,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceInset: surfaceInset ?? this.surfaceInset,
      surfaceBright: surfaceBright ?? this.surfaceBright,
      accent: accent ?? this.accent,
      heroSurface: heroSurface ?? this.heroSurface,
      heroText: heroText ?? this.heroText,
      heroMuted: heroMuted ?? this.heroMuted,
      heroLine: heroLine ?? this.heroLine,
      ink: ink ?? this.ink,
      secondary: secondary ?? this.secondary,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      shadowLight: shadowLight ?? this.shadowLight,
      shadowDark: shadowDark ?? this.shadowDark,
      income: income ?? this.income,
      incomeSurface: incomeSurface ?? this.incomeSurface,
      expense: expense ?? this.expense,
      expenseSurface: expenseSurface ?? this.expenseSurface,
      warning: warning ?? this.warning,
      warningSurface: warningSurface ?? this.warningSurface,
      error: error ?? this.error,
      errorSurface: errorSurface ?? this.errorSurface,
      info: info ?? this.info,
      infoSurface: infoSurface ?? this.infoSurface,
      neutral: neutral ?? this.neutral,
      neutralSurface: neutralSurface ?? this.neutralSurface,
      chartMuted: chartMuted ?? this.chartMuted,
      chartMid: chartMid ?? this.chartMid,
      chartDark: chartDark ?? this.chartDark,
      chartLight: chartLight ?? this.chartLight,
      chartGrid: chartGrid ?? this.chartGrid,
    );
  }

  @override
  PulseThemeTokens lerp(ThemeExtension<PulseThemeTokens>? other, double t) {
    if (other is! PulseThemeTokens) return this;
    return PulseThemeTokens(
      id: t < 0.5 ? id : other.id,
      styleId: t < 0.5 ? styleId : other.styleId,
      brightness: t < 0.5 ? brightness : other.brightness,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryText: Color.lerp(primaryText, other.primaryText, t) ?? primaryText,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      primarySurface:
          Color.lerp(primarySurface, other.primarySurface, t) ?? primarySurface,
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceInset:
          Color.lerp(surfaceInset, other.surfaceInset, t) ?? surfaceInset,
      surfaceBright:
          Color.lerp(surfaceBright, other.surfaceBright, t) ?? surfaceBright,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      heroSurface: Color.lerp(heroSurface, other.heroSurface, t) ?? heroSurface,
      heroText: Color.lerp(heroText, other.heroText, t) ?? heroText,
      heroMuted: Color.lerp(heroMuted, other.heroMuted, t) ?? heroMuted,
      heroLine: Color.lerp(heroLine, other.heroLine, t) ?? heroLine,
      ink: Color.lerp(ink, other.ink, t) ?? ink,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
      line: Color.lerp(line, other.line, t) ?? line,
      shadowLight: Color.lerp(shadowLight, other.shadowLight, t) ?? shadowLight,
      shadowDark: Color.lerp(shadowDark, other.shadowDark, t) ?? shadowDark,
      income: Color.lerp(income, other.income, t) ?? income,
      incomeSurface:
          Color.lerp(incomeSurface, other.incomeSurface, t) ?? incomeSurface,
      expense: Color.lerp(expense, other.expense, t) ?? expense,
      expenseSurface:
          Color.lerp(expenseSurface, other.expenseSurface, t) ?? expenseSurface,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      warningSurface:
          Color.lerp(warningSurface, other.warningSurface, t) ?? warningSurface,
      error: Color.lerp(error, other.error, t) ?? error,
      errorSurface:
          Color.lerp(errorSurface, other.errorSurface, t) ?? errorSurface,
      info: Color.lerp(info, other.info, t) ?? info,
      infoSurface: Color.lerp(infoSurface, other.infoSurface, t) ?? infoSurface,
      neutral: Color.lerp(neutral, other.neutral, t) ?? neutral,
      neutralSurface:
          Color.lerp(neutralSurface, other.neutralSurface, t) ?? neutralSurface,
      chartMuted: Color.lerp(chartMuted, other.chartMuted, t) ?? chartMuted,
      chartMid: Color.lerp(chartMid, other.chartMid, t) ?? chartMid,
      chartDark: Color.lerp(chartDark, other.chartDark, t) ?? chartDark,
      chartLight: Color.lerp(chartLight, other.chartLight, t) ?? chartLight,
      chartGrid: Color.lerp(chartGrid, other.chartGrid, t) ?? chartGrid,
    );
  }
}

extension PulseThemeContext on BuildContext {
  PulseThemeTokens get pulseTheme => PulseThemeTokens.of(this);
}
