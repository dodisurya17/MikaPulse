import 'package:material_ui/material_ui.dart';

import 'pulse_interface_style.dart';
import 'pulse_theme_preset.dart';

/// Composable Finance Pulse ThemeExtension combining a Color Theme palette with
/// an independent Interface Style design language.
@immutable
class PulseThemeTokens extends ThemeExtension<PulseThemeTokens> {
  const PulseThemeTokens({
    required this.id,
    required this.name,
    required this.brightness,
    required this.style,
    required this.primary,
    required this.primaryText,
    required this.onPrimary,
    required this.primarySurface,
    required this.background,
    required this.surface,
    required this.surfaceInset,
    required this.accent,
    required this.ink,
    required this.secondary,
    required this.muted,
    required this.line,
    required this.shadowLight,
    required this.shadowDark,
    required this.heroStart,
    required this.heroMid,
    required this.heroEnd,
    required this.heroAccent,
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
    PulseInterfaceStyleSpec style = PulseInterfaceStyleCatalog.cleanMinimal,
  }) {
    return PulseThemeTokens(
      id: spec.id,
      name: spec.name,
      brightness: spec.brightness,
      style: style,
      primary: spec.primary,
      primaryText: spec.primaryText,
      onPrimary: spec.onPrimary,
      primarySurface: spec.primarySurface,
      background: spec.background,
      surface: spec.surface,
      surfaceInset: spec.surfaceInset,
      accent: spec.accent,
      ink: spec.ink,
      secondary: spec.secondary,
      muted: spec.muted,
      line: spec.line,
      shadowLight: spec.shadowLight,
      shadowDark: spec.shadowDark,
      heroStart: spec.heroStart,
      heroMid: spec.heroMid,
      heroEnd: spec.heroEnd,
      heroAccent: spec.heroAccent,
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
  final String name;
  final Brightness brightness;
  final PulseInterfaceStyleSpec style;

  final Color primary;
  final Color primaryText;
  final Color onPrimary;
  final Color primarySurface;
  final Color background;
  final Color surface;
  final Color surfaceInset;
  final Color accent;

  final Color ink;
  final Color secondary;
  final Color muted;
  final Color line;

  final Color shadowLight;
  final Color shadowDark;

  final Color heroStart;
  final Color heroMid;
  final Color heroEnd;
  final Color heroAccent;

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

  bool get isDark => brightness == Brightness.dark;
  PulseInterfaceStyleId get styleId => style.id;

  double get dynamicCardRadius => style.cardRadius;
  double get dynamicControlRadius => style.controlRadius;
  double get dynamicPanelRadius => style.panelRadius;

  double _resolveRadius(double requested) {
    if (requested >= 24) return style.panelRadius;
    if (requested >= 18) return style.cardRadius;
    if (requested >= 12) return style.controlRadius;
    return style.usesFlatSurfaces
        ? (requested * 0.4).clamp(3.0, 5.0)
        : requested;
  }

  TextStyle get pageTitleStyle => TextStyle(
    fontSize: styleId == PulseInterfaceStyleId.cleanMinimal ? 27 : 25,
    height: 1.12,
    fontWeight: style.titleFontWeight,
    letterSpacing: styleId == PulseInterfaceStyleId.flatDesign
        ? -0.4
        : styleId == PulseInterfaceStyleId.cleanMinimal
        ? -0.5
        : -0.2,
    color: ink,
  );

  TextStyle get sectionTitleStyle => TextStyle(
    fontSize: styleId == PulseInterfaceStyleId.flatDesign ? 13 : 16,
    height: 1.25,
    fontWeight: styleId == PulseInterfaceStyleId.flatDesign
        ? FontWeight.w800
        : styleId == PulseInterfaceStyleId.bentoCards
        ? FontWeight.w700
        : FontWeight.w600,
    letterSpacing: style.sectionTitleLetterSpacing,
    color: ink,
  );

  TextStyle get secondaryTextStyle => TextStyle(
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: muted,
  );

  /// Style-aware card & panel surface decoration.
  BoxDecoration raisedDecoration({
    double radius = 20,
    Color? color,
    double depth = 1,
    bool emphasize = false,
    Color? accentEdgeColor,
  }) {
    final r = _resolveRadius(radius);

    switch (style.id) {
      case PulseInterfaceStyleId.cleanMinimal:
        return BoxDecoration(
          color: color ?? surface,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(
            color: line.withValues(alpha: isDark ? 0.72 : 0.85),
            width: 0.75,
          ),
        );

      case PulseInterfaceStyleId.neumorphism:
        final baseColor = color ?? background;
        final d = depth.clamp(0.45, 1.2);
        return BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(r),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    Color.lerp(baseColor, Colors.white, 0.045) ?? baseColor,
                    Color.lerp(baseColor, Colors.black, 0.06) ?? baseColor,
                  ]
                : [
                    Color.lerp(baseColor, Colors.white, 0.55) ?? baseColor,
                    Color.lerp(baseColor, shadowDark, 0.08) ?? baseColor,
                  ],
          ),
          border: Border.all(
            color: isDark
                ? shadowLight.withValues(alpha: 0.28)
                : Colors.white.withValues(alpha: 0.72),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowLight.withValues(alpha: isDark ? 0.42 : 0.96),
              offset: Offset(-6 * d, -6 * d),
              blurRadius: 14 * d,
            ),
            BoxShadow(
              color: shadowDark.withValues(alpha: isDark ? 0.88 : 0.72),
              offset: Offset(7 * d, 7 * d),
              blurRadius: 16 * d,
            ),
          ],
        );

      case PulseInterfaceStyleId.flatDesign:
        final baseColor = color ?? surface;
        final borderColor = isDark ? line : Color.lerp(line, ink, 0.28) ?? line;
        final stripeColor = accentEdgeColor;
        return BoxDecoration(
          color: stripeColor == null ? baseColor : null,
          gradient: stripeColor != null
              ? LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [stripeColor, stripeColor, baseColor, baseColor],
                  stops: const [0.0, 0.024, 0.024, 1.0],
                )
              : null,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(color: borderColor, width: 1.5),
        );

      case PulseInterfaceStyleId.bentoCards:
        final tileColor =
            color ??
            (emphasize
                ? (Color.lerp(surface, primarySurface, isDark ? 0.4 : 0.35) ??
                      surface)
                : surface);
        return BoxDecoration(
          color: tileColor,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(
            color: emphasize
                ? primary.withValues(alpha: isDark ? 0.45 : 0.35)
                : line.withValues(alpha: isDark ? 0.75 : 0.9),
            width: emphasize ? 1.25 : 0.9,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowDark.withValues(alpha: isDark ? 0.34 : 0.16),
              offset: const Offset(0, 4),
              blurRadius: 12,
            ),
          ],
        );
    }
  }

  /// Style-aware recessed/inset decoration for inputs, search bars, and chips.
  BoxDecoration insetDecoration({double radius = 13, Color? color}) {
    final r = _resolveRadius(radius);

    switch (style.id) {
      case PulseInterfaceStyleId.cleanMinimal:
        return BoxDecoration(
          color: color ?? (isDark ? surfaceInset : background),
          borderRadius: BorderRadius.circular(r),
          border: Border.all(color: line, width: 0.75),
        );

      case PulseInterfaceStyleId.neumorphism:
        final base = color ?? surfaceInset;
        return BoxDecoration(
          borderRadius: BorderRadius.circular(r),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    Color.lerp(base, Colors.black, 0.32) ?? base,
                    base,
                    Color.lerp(base, shadowLight, 0.18) ?? base,
                  ]
                : [
                    Color.lerp(base, shadowDark, 0.28) ?? base,
                    base,
                    Color.lerp(base, Colors.white, 0.65) ?? base,
                  ],
            stops: const [0.0, 0.45, 1.0],
          ),
          border: Border.all(
            color: isDark
                ? shadowDark.withValues(alpha: 0.7)
                : shadowDark.withValues(alpha: 0.42),
            width: 1.0,
          ),
        );

      case PulseInterfaceStyleId.flatDesign:
        return BoxDecoration(
          color: color ?? surfaceInset,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(
            color: isDark ? line : Color.lerp(line, ink, 0.24) ?? line,
            width: 1.5,
          ),
        );

      case PulseInterfaceStyleId.bentoCards:
        return BoxDecoration(
          color: color ?? surfaceInset,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(color: line.withValues(alpha: 0.85), width: 0.85),
        );
    }
  }

  /// Style-aware icon container decoration.
  BoxDecoration iconWellDecoration({
    required Color tintColor,
    required Color softBackground,
    double radius = 12,
  }) {
    switch (style.id) {
      case PulseInterfaceStyleId.cleanMinimal:
        return BoxDecoration(
          color: softBackground,
          borderRadius: BorderRadius.circular(radius),
        );

      case PulseInterfaceStyleId.neumorphism:
        return insetDecoration(radius: radius + 2, color: background);

      case PulseInterfaceStyleId.flatDesign:
        return BoxDecoration(
          color: tintColor,
          borderRadius: BorderRadius.circular(4),
        );

      case PulseInterfaceStyleId.bentoCards:
        return BoxDecoration(
          color: softBackground,
          borderRadius: BorderRadius.circular(radius + 2),
          border: Border.all(
            color: tintColor.withValues(alpha: 0.25),
            width: 0.8,
          ),
        );
    }
  }

  /// Appropriate icon foreground inside [iconWellDecoration].
  Color iconWellForeground(Color tintColor) {
    if (style.id == PulseInterfaceStyleId.flatDesign) {
      return isDark ? background : Colors.white;
    }
    return tintColor;
  }

  /// Style-aware Floating Action Button decoration (resting).
  BoxDecoration fabRaisedDecoration({double? radius}) {
    final r = radius ?? style.fabRadius;
    switch (style.id) {
      case PulseInterfaceStyleId.cleanMinimal:
        return BoxDecoration(
          color: isDark ? primary : ink,
          borderRadius: BorderRadius.circular(r),
          boxShadow: [
            BoxShadow(
              color: shadowDark.withValues(alpha: isDark ? 0.45 : 0.25),
              offset: const Offset(0, 4),
              blurRadius: 12,
            ),
          ],
        );

      case PulseInterfaceStyleId.neumorphism:
        return BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(r),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    Color.lerp(background, Colors.white, 0.08) ?? background,
                    Color.lerp(background, Colors.black, 0.12) ?? background,
                  ]
                : [
                    Color.lerp(background, Colors.white, 0.72) ?? background,
                    Color.lerp(background, shadowDark, 0.14) ?? background,
                  ],
          ),
          border: Border.all(
            color: isDark
                ? shadowLight.withValues(alpha: 0.42)
                : Colors.white.withValues(alpha: 0.9),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: shadowLight.withValues(alpha: isDark ? 0.55 : 0.98),
              offset: const Offset(-5, -5),
              blurRadius: 12,
            ),
            BoxShadow(
              color: shadowDark.withValues(alpha: isDark ? 0.92 : 0.78),
              offset: const Offset(6, 7),
              blurRadius: 15,
            ),
          ],
        );

      case PulseInterfaceStyleId.flatDesign:
        return BoxDecoration(
          color: primary,
          borderRadius: BorderRadius.circular(r),
          border: Border.all(color: isDark ? onPrimary : ink, width: 2.0),
        );

      case PulseInterfaceStyleId.bentoCards:
        return BoxDecoration(
          color: primary,
          borderRadius: BorderRadius.circular(r),
          boxShadow: [
            BoxShadow(
              color: primary.withValues(alpha: isDark ? 0.4 : 0.32),
              offset: const Offset(0, 5),
              blurRadius: 14,
            ),
          ],
        );
    }
  }

  /// Style-aware Floating Action Button decoration (pressed).
  BoxDecoration fabPressedDecoration({double? radius}) {
    final r = radius ?? style.fabRadius;
    if (style.id == PulseInterfaceStyleId.neumorphism) {
      return insetDecoration(radius: r, color: surfaceInset);
    }
    return fabRaisedDecoration(radius: r).copyWith(boxShadow: const []);
  }

  /// Appropriate icon color for the FAB under the active style.
  Color get fabIconColor => switch (style.id) {
    PulseInterfaceStyleId.cleanMinimal => isDark ? onPrimary : surface,
    PulseInterfaceStyleId.neumorphism => primaryText,
    PulseInterfaceStyleId.flatDesign => onPrimary,
    PulseInterfaceStyleId.bentoCards => onPrimary,
  };

  @override
  PulseThemeTokens copyWith({
    PulseThemeId? id,
    String? name,
    Brightness? brightness,
    PulseInterfaceStyleSpec? style,
    Color? primary,
    Color? primaryText,
    Color? onPrimary,
    Color? primarySurface,
    Color? background,
    Color? surface,
    Color? surfaceInset,
    Color? accent,
    Color? ink,
    Color? secondary,
    Color? muted,
    Color? line,
    Color? shadowLight,
    Color? shadowDark,
    Color? heroStart,
    Color? heroMid,
    Color? heroEnd,
    Color? heroAccent,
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
      name: name ?? this.name,
      brightness: brightness ?? this.brightness,
      style: style ?? this.style,
      primary: primary ?? this.primary,
      primaryText: primaryText ?? this.primaryText,
      onPrimary: onPrimary ?? this.onPrimary,
      primarySurface: primarySurface ?? this.primarySurface,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceInset: surfaceInset ?? this.surfaceInset,
      accent: accent ?? this.accent,
      ink: ink ?? this.ink,
      secondary: secondary ?? this.secondary,
      muted: muted ?? this.muted,
      line: line ?? this.line,
      shadowLight: shadowLight ?? this.shadowLight,
      shadowDark: shadowDark ?? this.shadowDark,
      heroStart: heroStart ?? this.heroStart,
      heroMid: heroMid ?? this.heroMid,
      heroEnd: heroEnd ?? this.heroEnd,
      heroAccent: heroAccent ?? this.heroAccent,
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
  PulseThemeTokens lerp(
    covariant ThemeExtension<PulseThemeTokens>? other,
    double t,
  ) {
    if (other is! PulseThemeTokens) return this;
    return PulseThemeTokens(
      id: t < 0.5 ? id : other.id,
      name: t < 0.5 ? name : other.name,
      brightness: t < 0.5 ? brightness : other.brightness,
      style: t < 0.5 ? style : other.style,
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryText: Color.lerp(primaryText, other.primaryText, t) ?? primaryText,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      primarySurface:
          Color.lerp(primarySurface, other.primarySurface, t) ?? primarySurface,
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      surfaceInset:
          Color.lerp(surfaceInset, other.surfaceInset, t) ?? surfaceInset,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      ink: Color.lerp(ink, other.ink, t) ?? ink,
      secondary: Color.lerp(secondary, other.secondary, t) ?? secondary,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
      line: Color.lerp(line, other.line, t) ?? line,
      shadowLight: Color.lerp(shadowLight, other.shadowLight, t) ?? shadowLight,
      shadowDark: Color.lerp(shadowDark, other.shadowDark, t) ?? shadowDark,
      heroStart: Color.lerp(heroStart, other.heroStart, t) ?? heroStart,
      heroMid: Color.lerp(heroMid, other.heroMid, t) ?? heroMid,
      heroEnd: Color.lerp(heroEnd, other.heroEnd, t) ?? heroEnd,
      heroAccent: Color.lerp(heroAccent, other.heroAccent, t) ?? heroAccent,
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

/// Convenient BuildContext accessor with Ocean Mist + Clean Minimal fallback.
extension PulseThemeContext on BuildContext {
  static final PulseThemeTokens _fallbackTokens = PulseThemeTokens.fromSpec(
    PulseThemeCatalog.defaultSpec,
    style: PulseInterfaceStyleCatalog.defaultSpec,
  );

  PulseThemeTokens get pulseTheme =>
      Theme.of(this).extension<PulseThemeTokens>() ?? _fallbackTokens;
}
