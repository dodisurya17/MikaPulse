import 'package:material_ui/material_ui.dart';

import 'pulse_theme_preset.dart';

/// PULSE-specific design tokens exposed via [ThemeExtension].
///
/// Widgets read the active theme through `context.pulseTheme`, keeping every
/// custom surface, financial semantic indicator, and chart consistent across
/// all six preset themes without scattering hardcoded hex values.
@immutable
class PulseThemeTokens extends ThemeExtension<PulseThemeTokens> {
  const PulseThemeTokens({
    required this.id,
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

  factory PulseThemeTokens.fromSpec(PulseThemeSpec spec) {
    return PulseThemeTokens(
      id: spec.id,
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

  bool get isDark => brightness == Brightness.dark;
  Color get surfaceRaised => surface;
  Color get heroAccent => primaryText;

  static const double radiusControl = 13;
  static const double radiusCard = 20;
  static const double radiusPanel = 24;
  static const double radiusSheet = 26;

  TextStyle get pageTitleStyle => TextStyle(
    fontSize: 25,
    height: 1.15,
    fontWeight: FontWeight.w600,
    color: ink,
  );

  TextStyle get sectionTitleStyle => TextStyle(
    fontSize: 17,
    height: 1.25,
    fontWeight: FontWeight.w500,
    color: ink,
  );

  TextStyle get secondaryTextStyle => TextStyle(
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: muted,
  );

  /// Clean elevated card surface adapted for both light pastel themes and
  /// the Midnight dark theme without harsh white glare.
  BoxDecoration raisedDecoration({
    double radius = radiusCard,
    Color? color,
    double depth = 1,
  }) {
    if (isDark) {
      return BoxDecoration(
        color: color ?? surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: line.withValues(alpha: 0.85), width: 0.9),
        boxShadow: [
          BoxShadow(
            color: shadowDark.withValues(alpha: 0.45),
            offset: Offset(0, 4 * depth),
            blurRadius: 12 * depth,
          ),
        ],
      );
    }

    return BoxDecoration(
      color: color ?? surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: line.withValues(alpha: 0.6), width: 0.8),
      boxShadow: [
        BoxShadow(
          color: shadowLight.withValues(alpha: 0.85),
          offset: Offset(-4 * depth, -4 * depth),
          blurRadius: 10 * depth,
        ),
        BoxShadow(
          color: shadowDark.withValues(alpha: 0.45),
          offset: Offset(5 * depth, 6 * depth),
          blurRadius: 14 * depth,
        ),
      ],
    );
  }

  /// Recessed container surface for search bars, dropdowns, and inset panels.
  BoxDecoration insetDecoration({double radius = radiusControl, Color? color}) {
    return BoxDecoration(
      color: color ?? surfaceInset,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: line.withValues(alpha: isDark ? 0.9 : 0.75),
        width: 0.9,
      ),
    );
  }

  BoxDecoration fabRaisedDecoration({double radius = 22}) {
    if (isDark) {
      return BoxDecoration(
        color: primarySurface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: primary.withValues(alpha: 0.5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: shadowDark.withValues(alpha: 0.6),
            offset: const Offset(0, 6),
            blurRadius: 14,
          ),
        ],
      );
    }

    return BoxDecoration(
      color: primarySurface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: shadowLight.withValues(alpha: 0.95),
        width: 1.2,
      ),
      boxShadow: [
        BoxShadow(
          color: shadowLight.withValues(alpha: 0.95),
          offset: const Offset(-4, -4),
          blurRadius: 10,
        ),
        BoxShadow(
          color: shadowDark.withValues(alpha: 0.6),
          offset: const Offset(5, 6),
          blurRadius: 12,
        ),
      ],
    );
  }

  BoxDecoration fabPressedDecoration({double radius = 22}) {
    return BoxDecoration(
      color: primarySurface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: line, width: 1),
      boxShadow: [
        BoxShadow(
          color: shadowDark.withValues(alpha: isDark ? 0.35 : 0.42),
          offset: const Offset(2, 2),
          blurRadius: 5,
        ),
      ],
    );
  }

  // Category semantic colors (kept readable and consistent in light & dark).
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
  );

  static PulseThemeTokens of(BuildContext context) {
    return Theme.of(context).extension<PulseThemeTokens>() ?? defaultTokens;
  }

  @override
  PulseThemeTokens copyWith({
    PulseThemeId? id,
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
