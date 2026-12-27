import 'package:material_ui/material_ui.dart';

/// Stable identifiers for Mika PULSE's six preset Color Themes.
enum PulseThemeId {
  oceanMist('ocean_mist'),
  midnight('midnight'),
  sageGarden('sage_garden'),
  warmSand('warm_sand'),
  lavenderDream('lavender_dream'),
  emeraldVault('emerald_vault');

  const PulseThemeId(this.storageKey);

  /// Stable persistence key saved in SharedPreferences.
  final String storageKey;

  /// Resolves a stored key safely, falling back to [PulseThemeId.oceanMist].
  static PulseThemeId fromStorageKey(String? rawKey) {
    if (rawKey == null || rawKey.isEmpty) {
      return PulseThemeCatalog.defaultThemeId;
    }
    for (final value in PulseThemeId.values) {
      if (value.storageKey == rawKey) return value;
    }
    return PulseThemeCatalog.defaultThemeId;
  }
}

/// Immutable specification for a preset Mika PULSE Color Theme.
@immutable
class PulseThemeSpec {
  const PulseThemeSpec({
    required this.id,
    required this.name,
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

  final PulseThemeId id;
  final String name;
  final Brightness brightness;

  // Core palette
  final Color primary;

  /// High-contrast primary foreground color for text & icons on light/dark surfaces.
  final Color primaryText;
  final Color onPrimary;
  final Color primarySurface;
  final Color background;
  final Color surface;
  final Color surfaceInset;
  final Color surfaceBright;
  final Color accent;

  // Hero panel surfaces
  final Color heroSurface;
  final Color heroText;
  final Color heroMuted;
  final Color heroLine;

  // Typography & borders
  final Color ink;
  final Color secondary;
  final Color muted;
  final Color line;
  final Color shadowLight;
  final Color shadowDark;

  // Dedicated financial semantic tokens (never derived from theme primary)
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

  // Chart neutrals
  final Color chartMuted;
  final Color chartMid;
  final Color chartDark;
  final Color chartLight;
  final Color chartGrid;

  bool get isDark => brightness == Brightness.dark;
}

/// Centralized catalog of Mika PULSE's six preset Color Themes.
abstract final class PulseThemeCatalog {
  static const PulseThemeId defaultThemeId = PulseThemeId.oceanMist;

  // Shared financial semantic palette for light themes (WCAG AA contrast).
  static const Color _lightIncome = Color(0xFF187A59);
  static const Color _lightIncomeSurface = Color(0xFFE6F4ED);
  static const Color _lightExpense = Color(0xFFC94A3D);
  static const Color _lightExpenseSurface = Color(0xFFFCEEEB);
  static const Color _lightWarning = Color(0xFFB56A14);
  static const Color _lightWarningSurface = Color(0xFFFEF3E2);
  static const Color _lightInfo = Color(0xFF2563EB);
  static const Color _lightInfoSurface = Color(0xFFE7EFFD);
  static const Color _lightNeutral = Color(0xFF64748B);
  static const Color _lightNeutralSurface = Color(0xFFEDF1F7);

  // Shared financial semantic palette for the Midnight dark theme (WCAG AA contrast).
  static const Color _darkIncome = Color(0xFF34D399);
  static const Color _darkIncomeSurface = Color(0xFF14352B);
  static const Color _darkExpense = Color(0xFFF87171);
  static const Color _darkExpenseSurface = Color(0xFF3B1F24);
  static const Color _darkWarning = Color(0xFFFBBF24);
  static const Color _darkWarningSurface = Color(0xFF3B2E16);
  static const Color _darkInfo = Color(0xFF60A5FA);
  static const Color _darkInfoSurface = Color(0xFF172C49);
  static const Color _darkNeutral = Color(0xFF94A3B8);
  static const Color _darkNeutralSurface = Color(0xFF243249);

  static const PulseThemeSpec oceanMist = PulseThemeSpec(
    id: PulseThemeId.oceanMist,
    name: 'Ocean Mist',
    brightness: Brightness.light,
    primary: Color(0xFF6B9FE8),
    primaryText: Color(0xFF2B62B8),
    onPrimary: Color(0xFFFFFFFF),
    primarySurface: Color(0xFFE4EFFC),
    background: Color(0xFFF2F7FD),
    surface: Color(0xFFFFFFFF),
    surfaceInset: Color(0xFFE7EFF9),
    surfaceBright: Color(0xFFF8FBFF),
    accent: Color(0xFFB8D5F5),
    heroSurface: Color(0xFFDFECFC),
    heroText: Color(0xFF1D2939),
    heroMuted: Color(0xFF4F6785),
    heroLine: Color(0xFFB8D5F5),
    ink: Color(0xFF1D2939),
    secondary: Color(0xFF475467),
    muted: Color(0xFF667085),
    line: Color(0xFFDCE7F3),
    shadowLight: Color(0xFFFFFFFF),
    shadowDark: Color(0xFFC2D1E3),
    income: _lightIncome,
    incomeSurface: _lightIncomeSurface,
    expense: _lightExpense,
    expenseSurface: _lightExpenseSurface,
    warning: _lightWarning,
    warningSurface: _lightWarningSurface,
    error: _lightExpense,
    errorSurface: _lightExpenseSurface,
    info: _lightInfo,
    infoSurface: _lightInfoSurface,
    neutral: _lightNeutral,
    neutralSurface: _lightNeutralSurface,
    chartMuted: Color(0xFFD3DFEE),
    chartMid: Color(0xFFAEC1D9),
    chartDark: Color(0xFF7D93AE),
    chartLight: Color(0xFFE8F0FA),
    chartGrid: Color(0xFFE3ECF7),
  );

  static const PulseThemeSpec midnight = PulseThemeSpec(
    id: PulseThemeId.midnight,
    name: 'Midnight',
    brightness: Brightness.dark,
    primary: Color(0xFF709BFA),
    primaryText: Color(0xFF93B4FD),
    onPrimary: Color(0xFF0E1726),
    primarySurface: Color(0xFF213250),
    background: Color(0xFF101827),
    surface: Color(0xFF1B2638),
    surfaceInset: Color(0xFF141E2F),
    surfaceBright: Color(0xFF24334B),
    accent: Color(0xFFD8B66A),
    heroSurface: Color(0xFF1E2D44),
    heroText: Color(0xFFF4F6FA),
    heroMuted: Color(0xFFA8B2C2),
    heroLine: Color(0xFF344256),
    ink: Color(0xFFF4F6FA),
    secondary: Color(0xFFCBD5E1),
    muted: Color(0xFFA8B2C2),
    line: Color(0xFF344256),
    shadowLight: Color(0xFF25344C),
    shadowDark: Color(0xFF070C15),
    income: _darkIncome,
    incomeSurface: _darkIncomeSurface,
    expense: _darkExpense,
    expenseSurface: _darkExpenseSurface,
    warning: _darkWarning,
    warningSurface: _darkWarningSurface,
    error: _darkExpense,
    errorSurface: _darkExpenseSurface,
    info: _darkInfo,
    infoSurface: _darkInfoSurface,
    neutral: _darkNeutral,
    neutralSurface: _darkNeutralSurface,
    chartMuted: Color(0xFF334663),
    chartMid: Color(0xFF566D8F),
    chartDark: Color(0xFF8EA3C2),
    chartLight: Color(0xFF213047),
    chartGrid: Color(0xFF26354D),
  );

  static const PulseThemeSpec sageGarden = PulseThemeSpec(
    id: PulseThemeId.sageGarden,
    name: 'Sage Garden',
    brightness: Brightness.light,
    primary: Color(0xFF719B83),
    primaryText: Color(0xFF3B6B52),
    onPrimary: Color(0xFFFFFFFF),
    primarySurface: Color(0xFFE4EFE6),
    background: Color(0xFFF2F6F0),
    surface: Color(0xFFFFFFFF),
    surfaceInset: Color(0xFFE7EFE4),
    surfaceBright: Color(0xFFF8FBF7),
    accent: Color(0xFFB7CCAD),
    heroSurface: Color(0xFFE1ECE0),
    heroText: Color(0xFF23332A),
    heroMuted: Color(0xFF516B5C),
    heroLine: Color(0xFFB7CCAD),
    ink: Color(0xFF23332A),
    secondary: Color(0xFF4A5E52),
    muted: Color(0xFF66776C),
    line: Color(0xFFDCE6DA),
    shadowLight: Color(0xFFFFFFFF),
    shadowDark: Color(0xFFC2D1BE),
    income: _lightIncome,
    incomeSurface: _lightIncomeSurface,
    expense: _lightExpense,
    expenseSurface: _lightExpenseSurface,
    warning: _lightWarning,
    warningSurface: _lightWarningSurface,
    error: _lightExpense,
    errorSurface: _lightExpenseSurface,
    info: _lightInfo,
    infoSurface: _lightInfoSurface,
    neutral: _lightNeutral,
    neutralSurface: _lightNeutralSurface,
    chartMuted: Color(0xFFD1DFCE),
    chartMid: Color(0xFFAEC2AA),
    chartDark: Color(0xFF7C9478),
    chartLight: Color(0xFFE7F0E5),
    chartGrid: Color(0xFFE2ECE0),
  );

  static const PulseThemeSpec warmSand = PulseThemeSpec(
    id: PulseThemeId.warmSand,
    name: 'Warm Sand',
    brightness: Brightness.light,
    primary: Color(0xFFB68B64),
    primaryText: Color(0xFF7C5532),
    onPrimary: Color(0xFFFFFFFF),
    primarySurface: Color(0xFFF2E6D8),
    background: Color(0xFFF8F3EC),
    surface: Color(0xFFFFFCF7),
    surfaceInset: Color(0xFFEFE6DA),
    surfaceBright: Color(0xFFFFFDF9),
    accent: Color(0xFFD9BFA3),
    heroSurface: Color(0xFFF1E5D6),
    heroText: Color(0xFF352B23),
    heroMuted: Color(0xFF6B5949),
    heroLine: Color(0xFFD9BFA3),
    ink: Color(0xFF352B23),
    secondary: Color(0xFF5B4E42),
    muted: Color(0xFF76685C),
    line: Color(0xFFE8DDD0),
    shadowLight: Color(0xFFFFFFFF),
    shadowDark: Color(0xFFD7C8B5),
    income: _lightIncome,
    incomeSurface: _lightIncomeSurface,
    expense: _lightExpense,
    expenseSurface: _lightExpenseSurface,
    warning: _lightWarning,
    warningSurface: _lightWarningSurface,
    error: _lightExpense,
    errorSurface: _lightExpenseSurface,
    info: _lightInfo,
    infoSurface: _lightInfoSurface,
    neutral: _lightNeutral,
    neutralSurface: _lightNeutralSurface,
    chartMuted: Color(0xFFE4D6C5),
    chartMid: Color(0xFFC5B19A),
    chartDark: Color(0xFF968068),
    chartLight: Color(0xFFF2EAE0),
    chartGrid: Color(0xFFECE2D6),
  );

  static const PulseThemeSpec lavenderDream = PulseThemeSpec(
    id: PulseThemeId.lavenderDream,
    name: 'Lavender Dream',
    brightness: Brightness.light,
    primary: Color(0xFF9B8AD9),
    primaryText: Color(0xFF5A499E),
    onPrimary: Color(0xFFFFFFFF),
    primarySurface: Color(0xFFECE7FA),
    background: Color(0xFFF6F3FC),
    surface: Color(0xFFFFFFFF),
    surfaceInset: Color(0xFFECE7F7),
    surfaceBright: Color(0xFFFAF8FE),
    accent: Color(0xFFD1C5F2),
    heroSurface: Color(0xFFEAE3FA),
    heroText: Color(0xFF302B40),
    heroMuted: Color(0xFF5E547D),
    heroLine: Color(0xFFD1C5F2),
    ink: Color(0xFF302B40),
    secondary: Color(0xFF524B6B),
    muted: Color(0xFF716A85),
    line: Color(0xFFE7E0F4),
    shadowLight: Color(0xFFFFFFFF),
    shadowDark: Color(0xFFCDC4E5),
    income: _lightIncome,
    incomeSurface: _lightIncomeSurface,
    expense: _lightExpense,
    expenseSurface: _lightExpenseSurface,
    warning: _lightWarning,
    warningSurface: _lightWarningSurface,
    error: _lightExpense,
    errorSurface: _lightExpenseSurface,
    info: _lightInfo,
    infoSurface: _lightInfoSurface,
    neutral: _lightNeutral,
    neutralSurface: _lightNeutralSurface,
    chartMuted: Color(0xFFDBD3EE),
    chartMid: Color(0xFFB7ACD4),
    chartDark: Color(0xFF887CA8),
    chartLight: Color(0xFFEEEAF9),
    chartGrid: Color(0xFFE8E2F5),
  );

  static const PulseThemeSpec emeraldVault = PulseThemeSpec(
    id: PulseThemeId.emeraldVault,
    name: 'Emerald Vault',
    brightness: Brightness.light,
    primary: Color(0xFF32866A),
    primaryText: Color(0xFF1F634C),
    onPrimary: Color(0xFFFFFFFF),
    primarySurface: Color(0xFFDFEFE8),
    background: Color(0xFFEFF5F1),
    surface: Color(0xFFFFFFFF),
    surfaceInset: Color(0xFFE3ECE6),
    surfaceBright: Color(0xFFF6FAF7),
    accent: Color(0xFFC5A96B),
    heroSurface: Color(0xFFDCEDE4),
    heroText: Color(0xFF20382F),
    heroMuted: Color(0xFF466558),
    heroLine: Color(0xFFB7D3C5),
    ink: Color(0xFF20382F),
    secondary: Color(0xFF455A51),
    muted: Color(0xFF65796E),
    line: Color(0xFFDBE8DF),
    shadowLight: Color(0xFFFFFFFF),
    shadowDark: Color(0xFFBDD0C5),
    income: _lightIncome,
    incomeSurface: _lightIncomeSurface,
    expense: _lightExpense,
    expenseSurface: _lightExpenseSurface,
    warning: _lightWarning,
    warningSurface: _lightWarningSurface,
    error: _lightExpense,
    errorSurface: _lightExpenseSurface,
    info: _lightInfo,
    infoSurface: _lightInfoSurface,
    neutral: _lightNeutral,
    neutralSurface: _lightNeutralSurface,
    chartMuted: Color(0xFFCDDFD5),
    chartMid: Color(0xFFA7C1B4),
    chartDark: Color(0xFF749283),
    chartLight: Color(0xFFE5EFE9),
    chartGrid: Color(0xFFDFEAE4),
  );

  static const List<PulseThemeSpec> all = <PulseThemeSpec>[
    oceanMist,
    midnight,
    sageGarden,
    warmSand,
    lavenderDream,
    emeraldVault,
  ];

  static PulseThemeSpec get defaultSpec => oceanMist;

  static PulseThemeSpec byId(PulseThemeId id) {
    return switch (id) {
      PulseThemeId.oceanMist => oceanMist,
      PulseThemeId.midnight => midnight,
      PulseThemeId.sageGarden => sageGarden,
      PulseThemeId.warmSand => warmSand,
      PulseThemeId.lavenderDream => lavenderDream,
      PulseThemeId.emeraldVault => emeraldVault,
    };
  }
}
