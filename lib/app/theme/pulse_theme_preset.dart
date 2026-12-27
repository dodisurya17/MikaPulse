import 'package:material_ui/material_ui.dart';

/// Stable, unique identifiers for the two Finance Pulse preset color themes.
enum PulseThemeId {
  oceanMist('ocean_mist'),
  midnight('midnight');

  const PulseThemeId(this.storageKey);

  final String storageKey;

  static PulseThemeId fromStorageKey(String? raw) {
    if (raw == null || raw.isEmpty) return PulseThemeCatalog.defaultThemeId;
    for (final value in PulseThemeId.values) {
      if (value.storageKey == raw) return value;
    }
    return PulseThemeCatalog.defaultThemeId;
  }
}

/// Immutable specification for a Finance Pulse color theme preset.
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

  final PulseThemeId id;
  final String name;
  final Brightness brightness;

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
}

/// Centralized catalog of the two Finance Pulse color themes.
abstract final class PulseThemeCatalog {
  static const PulseThemeId defaultThemeId = PulseThemeId.oceanMist;

  static const Color _lightIncome = Color(0xFF157A56);
  static const Color _lightIncomeSurface = Color(0xFFE7F6EF);
  static const Color _lightExpense = Color(0xFFC93C32);
  static const Color _lightExpenseSurface = Color(0xFFFDECEB);
  static const Color _lightWarning = Color(0xFFB45309);
  static const Color _lightWarningSurface = Color(0xFFFEF3C7);
  static const Color _lightError = Color(0xFFC93C32);
  static const Color _lightErrorSurface = Color(0xFFFDECEB);
  static const Color _lightInfo = Color(0xFF1D64D8);
  static const Color _lightInfoSurface = Color(0xFFE8F1FE);
  static const Color _lightNeutral = Color(0xFF5D6B7E);
  static const Color _lightNeutralSurface = Color(0xFFEDF1F5);

  static const Color _darkIncome = Color(0xFF34D399);
  static const Color _darkIncomeSurface = Color(0xFF133329);
  static const Color _darkExpense = Color(0xFFF87171);
  static const Color _darkExpenseSurface = Color(0xFF3A1F24);
  static const Color _darkWarning = Color(0xFFFBBF24);
  static const Color _darkWarningSurface = Color(0xFF382C15);
  static const Color _darkError = Color(0xFFF87171);
  static const Color _darkErrorSurface = Color(0xFF3A1F24);
  static const Color _darkInfo = Color(0xFF60A5FA);
  static const Color _darkInfoSurface = Color(0xFF182C4A);
  static const Color _darkNeutral = Color(0xFF94A3B8);
  static const Color _darkNeutralSurface = Color(0xFF253246);

  /// 1. Ocean Mist — Default Light Theme.
  static const PulseThemeSpec oceanMist = PulseThemeSpec(
    id: PulseThemeId.oceanMist,
    name: 'Ocean Mist',
    brightness: Brightness.light,
    primary: Color(0xFF6B9FE8),
    primaryText: Color(0xFF2B60AE),
    onPrimary: Color(0xFFFFFFFF),
    primarySurface: Color(0xFFE6F0FC),
    background: Color(0xFFF2F7FD),
    surface: Color(0xFFFFFFFF),
    surfaceInset: Color(0xFFE7EFF9),
    accent: Color(0xFFB8D5F5),
    ink: Color(0xFF1D2939),
    secondary: Color(0xFF475467),
    muted: Color(0xFF667085),
    line: Color(0xFFDCE7F3),
    shadowLight: Color(0xFFFFFFFF),
    shadowDark: Color(0xFFC4D4E6),
    heroStart: Color(0xFF2B5EA7),
    heroMid: Color(0xFF487CC8),
    heroEnd: Color(0xFF1E3A5F),
    heroAccent: Color(0xFFB8D5F5),
    income: _lightIncome,
    incomeSurface: _lightIncomeSurface,
    expense: _lightExpense,
    expenseSurface: _lightExpenseSurface,
    warning: _lightWarning,
    warningSurface: _lightWarningSurface,
    error: _lightError,
    errorSurface: _lightErrorSurface,
    info: _lightInfo,
    infoSurface: _lightInfoSurface,
    neutral: _lightNeutral,
    neutralSurface: _lightNeutralSurface,
    chartMuted: Color(0xFFD2DFEE),
    chartMid: Color(0xFFAAC0DB),
    chartDark: Color(0xFF7B95B4),
    chartLight: Color(0xFFE6EEF8),
    chartGrid: Color(0xFFE6EEF8),
  );

  /// 2. Midnight — Dark Theme.
  static const PulseThemeSpec midnight = PulseThemeSpec(
    id: PulseThemeId.midnight,
    name: 'Midnight',
    brightness: Brightness.dark,
    primary: Color(0xFF709BFA),
    primaryText: Color(0xFF93B4FC),
    onPrimary: Color(0xFF0E1624),
    primarySurface: Color(0xFF24344F),
    background: Color(0xFF101827),
    surface: Color(0xFF1B2638),
    surfaceInset: Color(0xFF151F30),
    accent: Color(0xFFD8B66A),
    ink: Color(0xFFF4F6FA),
    secondary: Color(0xFFC6CFDE),
    muted: Color(0xFFA8B2C2),
    line: Color(0xFF344256),
    shadowLight: Color(0xFF25344C),
    shadowDark: Color(0xFF070C15),
    heroStart: Color(0xFF1A2A47),
    heroMid: Color(0xFF263B63),
    heroEnd: Color(0xFF121C2E),
    heroAccent: Color(0xFFD8B66A),
    income: _darkIncome,
    incomeSurface: _darkIncomeSurface,
    expense: _darkExpense,
    expenseSurface: _darkExpenseSurface,
    warning: _darkWarning,
    warningSurface: _darkWarningSurface,
    error: _darkError,
    errorSurface: _darkErrorSurface,
    info: _darkInfo,
    infoSurface: _darkInfoSurface,
    neutral: _darkNeutral,
    neutralSurface: _darkNeutralSurface,
    chartMuted: Color(0xFF2D3C54),
    chartMid: Color(0xFF475B7B),
    chartDark: Color(0xFF738AAB),
    chartLight: Color(0xFF223047),
    chartGrid: Color(0xFF26344B),
  );

  static const List<PulseThemeSpec> all = <PulseThemeSpec>[oceanMist, midnight];

  static PulseThemeSpec get defaultSpec => oceanMist;

  static PulseThemeSpec byId(PulseThemeId id) {
    return switch (id) {
      PulseThemeId.oceanMist => oceanMist,
      PulseThemeId.midnight => midnight,
    };
  }
}
