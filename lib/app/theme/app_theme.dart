import 'package:material_ui/material_ui.dart';

import 'pulse_interface_style.dart';
import 'pulse_theme_extension.dart';
import 'pulse_theme_preset.dart';

export 'pulse_interface_style.dart';
export 'pulse_theme_extension.dart';
export 'pulse_theme_preset.dart';

/// Shared visual language and ThemeData factory for Mika PULSE.
///
/// Builds and caches immutable [ThemeData] instances for all six preset themes
/// defined in [PulseThemeCatalog].
class AppTheme {
  // Spacing scale: all primary layout values land on a 4px rhythm.
  static const double space4 = 4;
  static const double space8 = 8;
  static const double space12 = 12;
  static const double space16 = 16;
  static const double space20 = 20;
  static const double space24 = 24;
  static const double space32 = 32;
  static const double pageHorizontalPadding = 20;
  static const double sectionGap = 24;
  static const double compactGroupGap = 12;

  // Motion is short and functional; no looping or decorative movement.
  static const Duration motionFast = Duration(milliseconds: 140);
  static const Duration motionStandard = Duration(milliseconds: 180);

  // Shape rhythm.
  static const double radiusControl = PulseThemeTokens.radiusControl;
  static const double radiusCard = PulseThemeTokens.radiusCard;
  static const double radiusPanel = PulseThemeTokens.radiusPanel;
  static const double radiusSheet = PulseThemeTokens.radiusSheet;

  static final BorderRadius controlRadius = BorderRadius.circular(
    radiusControl,
  );
  static final BorderRadius cardRadius = BorderRadius.circular(radiusCard);
  static final BorderRadius panelRadius = BorderRadius.circular(radiusPanel);

  // Default (Ocean Mist) static aliases preserved for non-context call sites
  // and backwards compatibility in tests.
  static const Color primary = Color(0xFF6B9FE8);
  static const Color primarySurface = Color(0xFFE4EFFC);
  static const Color heroSurface = Color(0xFFDFECFC);
  static const Color heroText = Color(0xFF1C3352);
  static const Color heroMuted = Color(0xFF4F6785);
  static const Color primaryDeep = heroSurface;
  static const Color background = Color(0xFFF2F7FD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceRaised = Color(0xFFFFFFFF);
  static const Color surfaceInset = Color(0xFFE7EFF9);
  static const Color surfaceBright = Color(0xFFF8FBFF);
  static const Color line = Color(0xFFD8E4F2);
  static const Color shadowLight = Color(0xFFFFFFFF);
  static const Color shadowDark = Color(0xFFC2D1E3);
  static const Color ink = Color(0xFF17202E);
  static const Color secondary = Color(0xFF4C5D73);
  static const Color muted = Color(0xFF67778C);
  static const Color income = Color(0xFF187A59);
  static const Color incomeSurface = Color(0xFFE6F4ED);
  static const Color expense = Color(0xFFC94A3D);
  static const Color expenseSurface = Color(0xFFFCEEEB);
  static const Color incomeOnDark = income;
  static const Color expenseOnDark = expense;
  static const Color heroLine = Color(0xFFB8D5F5);
  static const Color heroAccent = Color(0xFF2B62B8);
  static const Color chartMuted = Color(0xFFD3DFEE);
  static const Color chartMid = Color(0xFFAEC1D9);
  static const Color chartDark = Color(0xFF7D93AE);
  static const Color chartLight = Color(0xFFE8F0FA);
  static const Color chartGrid = Color(0xFFE3ECF7);

  static const Color foodCategory = Color(0xFFC27638);
  static const Color foodCategorySurface = Color(0xFFFFEFDF);
  static const Color transportCategory = Color(0xFF3978C8);
  static const Color transportCategorySurface = Color(0xFFE3EDFF);
  static const Color shoppingCategory = Color(0xFF8B5FC5);
  static const Color shoppingCategorySurface = Color(0xFFF0E7FF);
  static const Color billsCategory = Color(0xFF2F83A8);
  static const Color billsCategorySurface = Color(0xFFE2F3FA);
  static const Color entertainmentCategory = Color(0xFFC05F88);
  static const Color entertainmentCategorySurface = Color(0xFFFBE7F0);
  static const Color healthCategory = Color(0xFF288B69);
  static const Color healthCategorySurface = Color(0xFFE0F4E9);
  static const Color educationCategory = Color(0xFFAE7D28);
  static const Color educationCategorySurface = Color(0xFFFFF2D9);
  static const Color otherCategory = Color(0xFF64748B);
  static const Color otherCategorySurface = Color(0xFFEDF1F7);

  static const List<Color> categoryChartColors = [
    Color(0xFFD99A68),
    Color(0xFF83A5DD),
    Color(0xFFB49AD8),
    Color(0xFF83B7CE),
    Color(0xFFD99AB4),
    Color(0xFF8FCAB3),
    Color(0xFFD9BD79),
    Color(0xFFA6B5C7),
  ];

  static const TextStyle pageTitleStyle = TextStyle(
    fontSize: 25,
    height: 1.15,
    fontWeight: FontWeight.w600,
    color: ink,
  );

  static const TextStyle sectionTitleStyle = TextStyle(
    fontSize: 17,
    height: 1.25,
    fontWeight: FontWeight.w500,
    color: ink,
  );

  static const TextStyle secondaryTextStyle = TextStyle(
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w400,
    color: muted,
  );

  static Color categoryIconColor(String category) =>
      PulseThemeTokens.defaultTokens.categoryIconColor(category);

  static Color categoryIconSurface(String category) =>
      PulseThemeTokens.defaultTokens.categoryIconSurface(category);

  static BoxDecoration raisedDecoration({
    double radius = radiusCard,
    Color? color,
    double depth = 1,
  }) => PulseThemeTokens.defaultTokens.raisedDecoration(
    radius: radius,
    color: color,
    depth: depth,
  );

  static BoxDecoration insetDecoration({
    double radius = radiusControl,
    Color? color,
  }) => PulseThemeTokens.defaultTokens.insetDecoration(
    radius: radius,
    color: color,
  );

  static BoxDecoration fabRaisedDecoration({double radius = 22}) =>
      PulseThemeTokens.defaultTokens.fabRaisedDecoration(radius: radius);

  static BoxDecoration fabPressedDecoration({double radius = 22}) =>
      PulseThemeTokens.defaultTokens.fabPressedDecoration(radius: radius);

  // Lazy per-combination cache so switching themes or styles never rebuilds
  // ThemeData repeatedly.
  static final Map<(PulseThemeId, PulseInterfaceStyleId), ThemeData>
  _themeCache = <(PulseThemeId, PulseInterfaceStyleId), ThemeData>{};

  static ThemeData get lightTheme => themeDataFor(
    PulseThemeId.oceanMist,
    styleId: PulseInterfaceStyleCatalog.defaultStyleId,
  );

  static ThemeData themeDataFor(
    PulseThemeId id, {
    PulseInterfaceStyleId styleId = PulseInterfaceStyleCatalog.defaultStyleId,
  }) {
    return _themeCache.putIfAbsent(
      (id, styleId),
      () => _buildThemeData(
        PulseThemeCatalog.byId(id),
        PulseInterfaceStyleCatalog.byId(styleId),
      ),
    );
  }

  static ThemeData _buildThemeData(
    PulseThemeSpec spec,
    PulseInterfaceStyleSpec style,
  ) {
    final tokens = PulseThemeTokens.fromSpec(spec, style: style);
    final isDark = spec.isDark;
    final styledControlRadius = BorderRadius.circular(style.controlRadius);
    final styledCardRadius = BorderRadius.circular(style.cardRadius);
    final styledPanelRadius = BorderRadius.circular(style.panelRadius);
    final buttonElevation =
        style.usesFlatSurfaces ||
            style.usesNeoBrutalism ||
            style.usesRetroTerminal ||
            isDark
        ? 0.0
        : style.usesSkeuomorphism || style.usesClaymorphism
        ? 3.0
        : style.usesNeumorphicShadows
        ? 2.0
        : 0.5;
    final baseTextTheme =
        (isDark ? ThemeData.dark() : ThemeData.light()).textTheme;

    final textTheme = baseTextTheme
        .apply(
          bodyColor: spec.ink,
          displayColor: spec.ink,
          fontFamily: style.fontFamily,
        )
        .copyWith(
          displayLarge: TextStyle(
            fontSize: 34,
            height: 1.08,
            fontWeight: FontWeight.w500,
            color: spec.ink,
          ),
          displayMedium: TextStyle(
            fontSize: 30,
            height: 1.12,
            fontWeight: FontWeight.w500,
            color: spec.ink,
          ),
          headlineLarge: TextStyle(
            fontSize: 26,
            height: 1.16,
            fontWeight: FontWeight.w500,
            color: spec.ink,
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: spec.ink,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            height: 1.25,
            fontWeight: FontWeight.w500,
            color: spec.ink,
          ),
          titleMedium: TextStyle(
            fontSize: 15,
            height: 1.3,
            fontWeight: FontWeight.w500,
            color: spec.ink,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            height: 1.45,
            fontWeight: FontWeight.w400,
            color: spec.ink,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w400,
            color: spec.secondary,
          ),
          bodySmall: TextStyle(
            fontSize: 12,
            height: 1.35,
            fontWeight: FontWeight.w400,
            color: spec.muted,
          ),
          labelLarge: TextStyle(
            fontSize: 14,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: spec.ink,
          ),
          labelMedium: TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: spec.secondary,
          ),
          labelSmall: TextStyle(
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: spec.muted,
          ),
        );

    final colorScheme = isDark
        ? ColorScheme.dark(
            primary: spec.primary,
            onPrimary: spec.onPrimary,
            primaryContainer: spec.primarySurface,
            onPrimaryContainer: spec.ink,
            secondary: spec.accent,
            onSecondary: spec.background,
            error: spec.error,
            onError: spec.background,
            surface: spec.surface,
            onSurface: spec.ink,
            onSurfaceVariant: spec.secondary,
            outline: spec.line,
            outlineVariant: spec.line,
            surfaceContainerLowest: spec.background,
            surfaceContainerLow: spec.surfaceInset,
            surfaceContainer: spec.surface,
            surfaceContainerHigh: spec.surfaceBright,
          )
        : ColorScheme.light(
            primary: spec.primaryText,
            onPrimary: spec.onPrimary,
            primaryContainer: spec.primarySurface,
            onPrimaryContainer: spec.primaryText,
            secondary: spec.accent,
            onSecondary: spec.ink,
            error: spec.error,
            onError: Colors.white,
            surface: spec.surface,
            onSurface: spec.ink,
            onSurfaceVariant: spec.secondary,
            outline: spec.line,
            outlineVariant: spec.line,
            surfaceContainerLowest: spec.background,
            surfaceContainerLow: spec.surfaceBright,
            surfaceContainer: spec.surface,
            surfaceContainerHigh: spec.surfaceInset,
          );

    return ThemeData(
      useMaterial3: true,
      fontFamily: style.fontFamily,
      brightness: spec.brightness,
      scaffoldBackgroundColor: spec.background,
      canvasColor: spec.surface,
      colorScheme: colorScheme,
      extensions: <ThemeExtension<dynamic>>[tokens],
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return spec.onPrimary;
          return isDark ? spec.muted : spec.surfaceBright;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return spec.primary;
          return spec.surfaceInset;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return spec.primary;
          return spec.line;
        }),
      ),
      textTheme: textTheme,
      appBarTheme: AppBarThemeData(
        backgroundColor: spec.background,
        foregroundColor: spec.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: spec.ink,
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      cardTheme: CardThemeData(
        color: style.usesGlassEffect
            ? spec.surface.withValues(alpha: isDark ? 0.82 : 0.86)
            : spec.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: spec.shadowDark.withValues(alpha: isDark ? 0.5 : 0.35),
        elevation: isDark ? style.cardElevationDark : style.cardElevationLight,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: styledCardRadius,
          side: BorderSide(
            color: style.usesNeoBrutalism
                ? tokens.brutalOutline
                : style.usesCyberpunkHud
                ? tokens.hudNeon
                : spec.line.withValues(
                    alpha: isDark
                        ? style.borderOpacityDark
                        : style.borderOpacityLight,
                  ),
            width: style.borderWidth,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled:
            !style.usesFlatSurfaces &&
            !style.usesNeoBrutalism &&
            !style.usesRetroTerminal,
        fillColor: style.usesGlassEffect
            ? spec.surface.withValues(alpha: isDark ? 0.45 : 0.56)
            : spec.surfaceInset,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: TextStyle(
          fontFamily: style.fontFamily,
          color: spec.muted,
          fontSize: 14,
        ),
        labelStyle: TextStyle(
          fontFamily: style.fontFamily,
          color: spec.secondary,
          fontSize: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: styledControlRadius,
          borderSide: BorderSide(
            color: style.usesNeoBrutalism
                ? tokens.brutalOutline
                : style.usesCyberpunkHud
                ? tokens.hudNeon
                : style.usesFlatSurfaces || style.usesRetroTerminal
                ? (isDark ? spec.line : Color.lerp(spec.line, spec.ink, 0.25)!)
                : spec.line,
            width: style.borderWidth,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: styledControlRadius,
          borderSide: BorderSide(
            color: style.usesNeoBrutalism
                ? tokens.brutalOutline
                : style.usesCyberpunkHud
                ? tokens.hudNeon
                : style.usesFlatSurfaces || style.usesRetroTerminal
                ? (isDark ? spec.line : Color.lerp(spec.line, spec.ink, 0.25)!)
                : spec.line,
            width: style.borderWidth,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: styledControlRadius,
          borderSide: BorderSide(
            color: style.usesNeoBrutalism
                ? tokens.brutalOutline
                : spec.primaryText,
            width: style.usesNeoBrutalism ? 2.6 : 1.6,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: styledControlRadius,
          borderSide: BorderSide(color: spec.error, width: style.borderWidth),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: styledControlRadius,
          borderSide: BorderSide(color: spec.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          backgroundColor: switch (style.id) {
            PulseInterfaceStyleId.cleanMinimal =>
              isDark ? spec.primary : spec.ink,
            PulseInterfaceStyleId.neoBrutalism => spec.accent,
            PulseInterfaceStyleId.flatDesign => spec.primary,
            PulseInterfaceStyleId.bentoCards => spec.primaryText,
            PulseInterfaceStyleId.skeuomorphism => spec.primaryText,
            PulseInterfaceStyleId.retroTerminal =>
              isDark ? spec.background : spec.surface,
            PulseInterfaceStyleId.cyberpunkHud =>
              isDark ? spec.surfaceBright : spec.surface,
            PulseInterfaceStyleId.claymorphism => spec.primary,
            PulseInterfaceStyleId.glassmorphism => spec.primary.withValues(
              alpha: 0.85,
            ),
            PulseInterfaceStyleId.neumorphism => spec.background,
          },
          foregroundColor: switch (style.id) {
            PulseInterfaceStyleId.cleanMinimal =>
              isDark ? spec.onPrimary : spec.surface,
            PulseInterfaceStyleId.neoBrutalism =>
              isDark ? spec.background : spec.ink,
            PulseInterfaceStyleId.flatDesign => spec.onPrimary,
            PulseInterfaceStyleId.bentoCards => spec.onPrimary,
            PulseInterfaceStyleId.skeuomorphism => Colors.white,
            PulseInterfaceStyleId.retroTerminal =>
              isDark ? spec.primary : spec.ink,
            PulseInterfaceStyleId.cyberpunkHud => tokens.hudNeon,
            PulseInterfaceStyleId.claymorphism => Colors.white,
            PulseInterfaceStyleId.glassmorphism => Colors.white,
            PulseInterfaceStyleId.neumorphism => spec.primaryText,
          },
          elevation: buttonElevation,
          shadowColor: spec.shadowDark.withValues(alpha: 0.45),
          side: switch (style.id) {
            PulseInterfaceStyleId.neoBrutalism => BorderSide(
              color: tokens.brutalOutline,
              width: 2.4,
            ),
            PulseInterfaceStyleId.flatDesign => BorderSide(
              color: isDark ? spec.onPrimary : spec.ink,
              width: 1.4,
            ),
            PulseInterfaceStyleId.retroTerminal => BorderSide(
              color: isDark ? spec.primary : spec.ink,
              width: 1.3,
            ),
            PulseInterfaceStyleId.cyberpunkHud => BorderSide(
              color: tokens.hudNeon,
              width: 1.4,
            ),
            PulseInterfaceStyleId.claymorphism => BorderSide(
              color: Colors.white.withValues(alpha: isDark ? 0.28 : 0.9),
              width: 1.8,
            ),
            PulseInterfaceStyleId.glassmorphism => BorderSide(
              color: Colors.white.withValues(alpha: isDark ? 0.35 : 0.82),
              width: 1.1,
            ),
            PulseInterfaceStyleId.neumorphism => BorderSide(
              color: spec.shadowLight.withValues(alpha: 0.8),
              width: 0.9,
            ),
            _ => BorderSide.none,
          },
          textStyle: TextStyle(
            fontFamily: style.fontFamily,
            fontSize: 14,
            fontWeight: style.usesNeoBrutalism
                ? FontWeight.w900
                : style.usesFlatSurfaces || style.usesRetroTerminal
                ? FontWeight.w700
                : FontWeight.w600,
          ),
          shape: style.usesClaymorphism
              ? const StadiumBorder()
              : RoundedRectangleBorder(borderRadius: styledControlRadius),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          backgroundColor: switch (style.id) {
            PulseInterfaceStyleId.cleanMinimal =>
              isDark ? spec.primary : spec.ink,
            PulseInterfaceStyleId.neoBrutalism => spec.accent,
            PulseInterfaceStyleId.flatDesign => spec.primary,
            PulseInterfaceStyleId.bentoCards => spec.primaryText,
            PulseInterfaceStyleId.skeuomorphism => spec.primaryText,
            PulseInterfaceStyleId.retroTerminal =>
              isDark ? spec.background : spec.ink,
            PulseInterfaceStyleId.cyberpunkHud =>
              isDark ? spec.surfaceBright : spec.primarySurface,
            PulseInterfaceStyleId.claymorphism => spec.primary,
            PulseInterfaceStyleId.glassmorphism => spec.primary.withValues(
              alpha: 0.84,
            ),
            PulseInterfaceStyleId.neumorphism => spec.primarySurface,
          },
          foregroundColor: switch (style.id) {
            PulseInterfaceStyleId.cleanMinimal =>
              isDark ? spec.onPrimary : spec.surface,
            PulseInterfaceStyleId.neoBrutalism =>
              isDark ? spec.background : spec.ink,
            PulseInterfaceStyleId.flatDesign => spec.onPrimary,
            PulseInterfaceStyleId.bentoCards => spec.onPrimary,
            PulseInterfaceStyleId.skeuomorphism => Colors.white,
            PulseInterfaceStyleId.retroTerminal =>
              isDark ? spec.primary : spec.surface,
            PulseInterfaceStyleId.cyberpunkHud => tokens.hudNeon,
            PulseInterfaceStyleId.claymorphism => Colors.white,
            PulseInterfaceStyleId.glassmorphism => Colors.white,
            PulseInterfaceStyleId.neumorphism => spec.primaryText,
          },
          elevation: buttonElevation,
          shadowColor: spec.shadowDark.withValues(alpha: 0.45),
          side: switch (style.id) {
            PulseInterfaceStyleId.neoBrutalism => BorderSide(
              color: tokens.brutalOutline,
              width: 2.4,
            ),
            PulseInterfaceStyleId.flatDesign => BorderSide(
              color: isDark ? spec.onPrimary : spec.ink,
              width: 1.4,
            ),
            PulseInterfaceStyleId.retroTerminal => BorderSide(
              color: isDark ? spec.primary : spec.ink,
              width: 1.3,
            ),
            PulseInterfaceStyleId.cyberpunkHud => BorderSide(
              color: tokens.hudNeon,
              width: 1.4,
            ),
            PulseInterfaceStyleId.claymorphism => BorderSide(
              color: Colors.white.withValues(alpha: isDark ? 0.28 : 0.9),
              width: 1.8,
            ),
            PulseInterfaceStyleId.glassmorphism => BorderSide(
              color: Colors.white.withValues(alpha: isDark ? 0.35 : 0.85),
              width: 1.1,
            ),
            _ => BorderSide.none,
          },
          textStyle: TextStyle(
            fontFamily: style.fontFamily,
            fontSize: 14,
            fontWeight: style.usesNeoBrutalism
                ? FontWeight.w900
                : style.usesFlatSurfaces || style.usesRetroTerminal
                ? FontWeight.w700
                : FontWeight.w600,
          ),
          shape: style.usesClaymorphism
              ? const StadiumBorder()
              : RoundedRectangleBorder(borderRadius: styledControlRadius),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          foregroundColor: style.usesCyberpunkHud
              ? tokens.hudNeon
              : style.usesNeoBrutalism
              ? spec.ink
              : spec.primaryText,
          backgroundColor: style.usesGlassEffect
              ? spec.surface.withValues(alpha: isDark ? 0.45 : 0.56)
              : spec.surface,
          elevation: 0,
          side: BorderSide(
            color: style.usesNeoBrutalism
                ? tokens.brutalOutline
                : style.usesCyberpunkHud
                ? tokens.hudNeon
                : style.usesFlatSurfaces || style.usesRetroTerminal
                ? (isDark ? spec.line : spec.ink.withValues(alpha: 0.72))
                : spec.line,
            width: style.borderWidth,
          ),
          textStyle: TextStyle(
            fontFamily: style.fontFamily,
            fontSize: 14,
            fontWeight: style.usesNeoBrutalism
                ? FontWeight.w800
                : style.usesFlatSurfaces || style.usesRetroTerminal
                ? FontWeight.w700
                : FontWeight.w500,
          ),
          shape: style.usesClaymorphism
              ? const StadiumBorder()
              : RoundedRectangleBorder(borderRadius: styledControlRadius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: spec.primaryText,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          shape: RoundedRectangleBorder(borderRadius: styledControlRadius),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: spec.surface,
        selectedColor: spec.primarySurface,
        disabledColor: spec.surfaceInset,
        secondarySelectedColor: spec.primarySurface,
        labelStyle: TextStyle(
          color: spec.secondary,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        secondaryLabelStyle: TextStyle(
          color: spec.primaryText,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: styledControlRadius,
          side: BorderSide(color: spec.line, width: style.borderWidth),
        ),
        showCheckmark: false,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: spec.primarySurface,
        foregroundColor: spec.primaryText,
        elevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        highlightElevation: 0,
        splashColor: spec.primary.withValues(alpha: 0.14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(style.usesFlatSurfaces ? 16 : 22),
        ),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: style.usesGlassEffect
            ? spec.surface.withValues(alpha: isDark ? 0.78 : 0.82)
            : spec.background,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: spec.line,
        thickness: style.usesFlatSurfaces ? 1.0 : 0.8,
        space: 1,
      ),
      iconTheme: IconThemeData(color: spec.secondary, size: 20),
      popupMenuTheme: PopupMenuThemeData(
        color: spec.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: styledControlRadius,
          side: BorderSide(color: spec.line, width: style.borderWidth),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? spec.surfaceBright : spec.ink,
        contentTextStyle: TextStyle(
          color: isDark ? spec.ink : Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: styledControlRadius),
      ),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      dialogTheme: DialogThemeData(
        backgroundColor: spec.surface,
        surfaceTintColor: Colors.transparent,
        elevation: style.usesFlatSurfaces ? 0 : 8,
        shadowColor: spec.shadowDark.withValues(alpha: 0.45),
        shape: RoundedRectangleBorder(
          borderRadius: styledPanelRadius,
          side: isDark || style.usesFlatSurfaces || style.usesBentoFraming
              ? BorderSide(color: spec.line, width: style.borderWidth)
              : BorderSide.none,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: spec.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: spec.line,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(style.sheetRadius),
          ),
        ),
      ),
      datePickerTheme: DatePickerThemeData(
        backgroundColor: spec.surface,
        surfaceTintColor: Colors.transparent,
        headerBackgroundColor: spec.heroSurface,
        headerForegroundColor: spec.heroText,
      ),
      timePickerTheme: TimePickerThemeData(
        backgroundColor: spec.surface,
        dialBackgroundColor: spec.surfaceInset,
      ),
    );
  }
}
