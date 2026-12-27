import 'package:material_ui/material_ui.dart';

import 'pulse_interface_style.dart';
import 'pulse_theme_extension.dart';
import 'pulse_theme_preset.dart';

export 'pulse_interface_style.dart';
export 'pulse_theme_extension.dart';
export 'pulse_theme_preset.dart';

/// Centralized Finance Pulse ThemeData factory & cached composition engine.
///
/// Composes 2 Color Themes x 4 Interface Styles (= 8 combinations) on demand
/// and caches each immutable [ThemeData] instance.
class AppTheme {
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

  static const Duration motionFast = Duration(milliseconds: 140);
  static const Duration motionStandard = Duration(milliseconds: 180);

  // Default (Ocean Mist) static aliases for fallback/test compatibility.
  static const Color primary = Color(0xFF6B9FE8);
  static const Color primarySurface = Color(0xFFE6F0FC);
  static const Color heroSurface = Color(0xFFDDE9F8);
  static const Color heroText = Color(0xFF203653);
  static const Color heroMuted = Color(0xFF5B6F89);
  static const Color primaryDeep = heroSurface;

  static const Color background = Color(0xFFF2F7FD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceRaised = Color(0xFFFFFFFF);
  static const Color surfaceInset = Color(0xFFE7EFF9);
  static const Color surfaceBright = Color(0xFFFFFFFF);
  static const Color line = Color(0xFFDCE7F3);
  static const Color shadowLight = Color(0xFFFFFFFF);
  static const Color shadowDark = Color(0xFFC4D4E6);

  // Category semantic colors (light/dark adaptive helpers below).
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
  static const Color otherCategory = Color(0xFF73859B);
  static const Color otherCategorySurface = Color(0xFFE9EFF5);

  static const List<Color> categoryChartColors = [
    Color(0xFFD99A68),
    Color(0xFF6B9FE8),
    Color(0xFF9B8AD9),
    Color(0xFF4CA4C9),
    Color(0xFFD67FA3),
    Color(0xFF32866A),
    Color(0xFFD8B66A),
    Color(0xFF8E9FB3),
  ];

  static Color categoryIconColor(String category, {bool isDark = false}) {
    if (isDark) {
      switch (category.trim().toLowerCase()) {
        case 'food & drink':
        case 'food':
          return const Color(0xFFF5A962);
        case 'transport':
          return const Color(0xFF7AB2FF);
        case 'shopping':
          return const Color(0xFFC09AF5);
        case 'bills':
          return const Color(0xFF65C2E3);
        case 'entertainment':
          return const Color(0xFFF08FB5);
        case 'health':
          return const Color(0xFF4FD1A5);
        case 'education':
          return const Color(0xFFE9C46A);
        case 'salary':
        case 'income':
          return PulseThemeCatalog.midnight.income;
        default:
          return const Color(0xFFA0AEC0);
      }
    }
    switch (category.trim().toLowerCase()) {
      case 'food & drink':
      case 'food':
        return foodCategory;
      case 'transport':
        return transportCategory;
      case 'shopping':
        return shoppingCategory;
      case 'bills':
        return billsCategory;
      case 'entertainment':
        return entertainmentCategory;
      case 'health':
        return healthCategory;
      case 'education':
        return educationCategory;
      case 'salary':
      case 'income':
        return income;
      default:
        return otherCategory;
    }
  }

  static Color categoryIconSurface(String category, {bool isDark = false}) {
    if (isDark) {
      switch (category.trim().toLowerCase()) {
        case 'food & drink':
        case 'food':
          return const Color(0xFF34271D);
        case 'transport':
          return const Color(0xFF1A2A42);
        case 'shopping':
          return const Color(0xFF2B223D);
        case 'bills':
          return const Color(0xFF182F3B);
        case 'entertainment':
          return const Color(0xFF38202D);
        case 'health':
          return const Color(0xFF143329);
        case 'education':
          return const Color(0xFF362D18);
        case 'salary':
        case 'income':
          return PulseThemeCatalog.midnight.incomeSurface;
        default:
          return const Color(0xFF243144);
      }
    }
    switch (category.trim().toLowerCase()) {
      case 'food & drink':
      case 'food':
        return foodCategorySurface;
      case 'transport':
        return transportCategorySurface;
      case 'shopping':
        return shoppingCategorySurface;
      case 'bills':
        return billsCategorySurface;
      case 'entertainment':
        return entertainmentCategorySurface;
      case 'health':
        return healthCategorySurface;
      case 'education':
        return educationCategorySurface;
      case 'salary':
      case 'income':
        return incomeSurface;
      default:
        return otherCategorySurface;
    }
  }

  static const Color ink = Color(0xFF1D2939);
  static const Color secondary = Color(0xFF475467);
  static const Color muted = Color(0xFF667085);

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

  static const Color income = Color(0xFF157A56);
  static const Color incomeSurface = Color(0xFFE7F6EF);
  static const Color expense = Color(0xFFC93C32);
  static const Color expenseSurface = Color(0xFFFDECEB);
  static const Color incomeOnDark = income;
  static const Color expenseOnDark = expense;

  static const Color heroLine = Color(0xFFB8CBE5);
  static const Color heroAccent = primary;

  static const Color chartMuted = Color(0xFFD2DFEE);
  static const Color chartMid = Color(0xFFAAC0DB);
  static const Color chartDark = Color(0xFF7B95B4);
  static const Color chartLight = Color(0xFFE6EEF8);
  static const Color chartGrid = Color(0xFFE6EEF8);

  static const double radiusControl = 13;
  static const double radiusCard = 20;
  static const double radiusPanel = 24;
  static const double radiusSheet = 26;

  static final BorderRadius controlRadius = BorderRadius.circular(
    radiusControl,
  );
  static final BorderRadius cardRadius = BorderRadius.circular(radiusCard);
  static final BorderRadius panelRadius = BorderRadius.circular(radiusPanel);

  static BoxDecoration raisedDecoration({
    double radius = radiusCard,
    Color? color,
    double depth = 1,
  }) {
    return BoxDecoration(
      color: color ?? surface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: line, width: 0.8),
    );
  }

  static BoxDecoration insetDecoration({
    double radius = radiusControl,
    Color? color,
  }) {
    return BoxDecoration(
      color: color ?? surfaceInset,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: line, width: 0.8),
    );
  }

  static final Map<(PulseThemeId, PulseInterfaceStyleId), ThemeData>
  _themeCache = <(PulseThemeId, PulseInterfaceStyleId), ThemeData>{};

  static ThemeData get lightTheme => themeDataFor(
    PulseThemeCatalog.defaultThemeId,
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

  static TextTheme _buildTextTheme(
    PulseThemeSpec spec,
    PulseInterfaceStyleSpec style,
  ) {
    final base = spec.isDark
        ? ThemeData.dark().textTheme
        : ThemeData.light().textTheme;

    return base
        .apply(
          bodyColor: spec.ink,
          displayColor: spec.ink,
          fontFamily: 'Roboto',
        )
        .copyWith(
          displayLarge: TextStyle(
            fontSize: 34,
            height: 1.08,
            fontWeight: style.titleFontWeight,
            color: spec.ink,
          ),
          displayMedium: TextStyle(
            fontSize: 30,
            height: 1.12,
            fontWeight: style.titleFontWeight,
            color: spec.ink,
          ),
          headlineLarge: TextStyle(
            fontSize: 26,
            height: 1.16,
            fontWeight: style.titleFontWeight,
            color: spec.ink,
          ),
          headlineMedium: TextStyle(
            fontSize: 22,
            height: 1.2,
            fontWeight: style.titleFontWeight,
            color: spec.ink,
          ),
          titleLarge: TextStyle(
            fontSize: 18,
            height: 1.25,
            fontWeight: FontWeight.w600,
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
  }

  static ThemeData _buildThemeData(
    PulseThemeSpec spec,
    PulseInterfaceStyleSpec style,
  ) {
    final tokens = PulseThemeTokens.fromSpec(spec, style: style);
    final controlBorderRadius = BorderRadius.circular(style.controlRadius);
    final buttonBorderRadius = BorderRadius.circular(style.buttonRadius);
    final cardBorderRadius = BorderRadius.circular(style.cardRadius);
    final panelBorderRadius = BorderRadius.circular(style.panelRadius);

    final colorScheme = ColorScheme(
      brightness: spec.brightness,
      primary: spec.primary,
      onPrimary: spec.onPrimary,
      primaryContainer: spec.primarySurface,
      onPrimaryContainer: spec.primaryText,
      secondary: spec.accent,
      onSecondary: spec.ink,
      secondaryContainer: spec.surfaceInset,
      onSecondaryContainer: spec.ink,
      tertiary: spec.income,
      onTertiary: spec.onPrimary,
      error: spec.error,
      onError: spec.onPrimary,
      errorContainer: spec.errorSurface,
      onErrorContainer: spec.error,
      surface: spec.surface,
      onSurface: spec.ink,
      onSurfaceVariant: spec.secondary,
      outline: spec.line,
      outlineVariant: spec.line,
      shadow: spec.shadowDark,
      scrim: Colors.black54,
      inverseSurface: spec.ink,
      onInverseSurface: spec.surface,
      inversePrimary: spec.primaryText,
      surfaceContainerLowest: spec.background,
      surfaceContainerLow: spec.surface,
      surfaceContainer: spec.surface,
      surfaceContainerHigh: spec.surfaceInset,
      surfaceContainerHighest: spec.surfaceInset,
    );

    final isFlat = style.id == PulseInterfaceStyleId.flatDesign;
    final isMinimal = style.id == PulseInterfaceStyleId.cleanMinimal;
    final isBento = style.id == PulseInterfaceStyleId.bentoCards;
    final isNeuro = style.id == PulseInterfaceStyleId.neumorphism;

    final flatBorderColor = spec.isDark
        ? spec.line
        : Color.lerp(spec.line, spec.ink, 0.28) ?? spec.line;

    return ThemeData(
      useMaterial3: true,
      brightness: spec.brightness,
      scaffoldBackgroundColor: spec.background,
      colorScheme: colorScheme,
      extensions: <ThemeExtension<dynamic>>[tokens],
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return spec.onPrimary;
          return spec.surface;
        }),
        trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return spec.primary;
          return spec.surfaceInset;
        }),
        trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
          if (states.contains(WidgetState.selected)) return spec.primary;
          return isFlat ? flatBorderColor : spec.line;
        }),
      ),
      textTheme: _buildTextTheme(spec, style),
      appBarTheme: AppBarThemeData(
        backgroundColor: spec.background,
        foregroundColor: spec.ink,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          color: spec.ink,
          fontSize: 20,
          fontWeight: style.titleFontWeight,
        ),
      ),
      cardTheme: CardThemeData(
        color: isNeuro ? spec.background : spec.surface,
        surfaceTintColor: Colors.transparent,
        shadowColor: spec.shadowDark.withValues(
          alpha: spec.isDark ? 0.5 : 0.25,
        ),
        elevation: style.cardElevation,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: cardBorderRadius,
          side: BorderSide(
            color: isFlat ? flatBorderColor : spec.line,
            width: style.borderWidth,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: isMinimal ? spec.surface : spec.surfaceInset,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: TextStyle(color: spec.muted, fontSize: 14),
        border: OutlineInputBorder(
          borderRadius: controlBorderRadius,
          borderSide: BorderSide(
            color: isFlat ? flatBorderColor : spec.line,
            width: isFlat ? 1.5 : 0.9,
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: controlBorderRadius,
          borderSide: BorderSide(
            color: isFlat ? flatBorderColor : spec.line,
            width: isFlat ? 1.5 : 0.9,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: controlBorderRadius,
          borderSide: BorderSide(
            color: spec.primary,
            width: isFlat ? 2.0 : 1.4,
          ),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: controlBorderRadius,
          borderSide: BorderSide(color: spec.error, width: isFlat ? 1.6 : 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: controlBorderRadius,
          borderSide: BorderSide(color: spec.error, width: 1.5),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          backgroundColor: isFlat || isBento
              ? spec.primary
              : spec.primarySurface,
          foregroundColor: isFlat || isBento
              ? spec.onPrimary
              : spec.primaryText,
          elevation: isFlat || isMinimal ? 0 : 1.5,
          shadowColor: spec.shadowDark.withValues(alpha: 0.35),
          textStyle: TextStyle(
            fontSize: 14,
            fontWeight: isFlat ? FontWeight.w700 : FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: buttonBorderRadius,
            side: isFlat
                ? BorderSide(
                    color: spec.isDark ? spec.onPrimary : spec.ink,
                    width: 1.6,
                  )
                : BorderSide.none,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(0, 46),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          backgroundColor: isFlat || isBento
              ? spec.primary
              : isMinimal
              ? (spec.isDark ? spec.primary : spec.ink)
              : spec.primarySurface,
          foregroundColor: isFlat || isBento
              ? spec.onPrimary
              : isMinimal
              ? (spec.isDark ? spec.onPrimary : spec.surface)
              : spec.primaryText,
          elevation: 0,
          textStyle: TextStyle(
            fontSize: 14,
            fontWeight: isFlat ? FontWeight.w700 : FontWeight.w600,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: buttonBorderRadius,
            side: isFlat
                ? BorderSide(
                    color: spec.isDark ? spec.onPrimary : spec.ink,
                    width: 1.6,
                  )
                : BorderSide.none,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          foregroundColor: isMinimal ? spec.ink : spec.primaryText,
          backgroundColor: isNeuro ? spec.background : spec.surface,
          elevation: 0,
          side: BorderSide(
            color: isFlat ? flatBorderColor : spec.line,
            width: isFlat ? 1.6 : 1.0,
          ),
          textStyle: TextStyle(
            fontSize: 14,
            fontWeight: isFlat ? FontWeight.w700 : FontWeight.w500,
          ),
          shape: RoundedRectangleBorder(borderRadius: buttonBorderRadius),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: spec.primaryText,
          textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(borderRadius: buttonBorderRadius),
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
          fontWeight: FontWeight.w600,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        shape: RoundedRectangleBorder(
          borderRadius: controlBorderRadius,
          side: BorderSide(
            color: isFlat ? flatBorderColor : spec.line,
            width: isFlat ? 1.4 : 0.8,
          ),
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
          borderRadius: BorderRadius.circular(style.fabRadius),
        ),
      ),
      bottomAppBarTheme: BottomAppBarThemeData(
        color: isNeuro ? spec.background : spec.surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: spec.line,
        thickness: isFlat ? 1.4 : 0.8,
        space: 1,
      ),
      iconTheme: IconThemeData(color: spec.secondary, size: 20),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: spec.ink,
        contentTextStyle: TextStyle(
          color: spec.surface,
          fontSize: 13,
          fontWeight: FontWeight.w500,
        ),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: controlBorderRadius),
      ),
      splashFactory: InkRipple.splashFactory,
      visualDensity: VisualDensity.standard,
      dialogTheme: DialogThemeData(
        backgroundColor: spec.surface,
        surfaceTintColor: Colors.transparent,
        elevation: isFlat ? 0 : 6,
        shadowColor: spec.shadowDark.withValues(alpha: 0.35),
        shape: RoundedRectangleBorder(
          borderRadius: panelBorderRadius,
          side: BorderSide(
            color: isFlat ? flatBorderColor : spec.line,
            width: isFlat ? 1.6 : 0.8,
          ),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: spec.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(style.sheetRadius),
          ),
        ),
      ),
    );
  }
}
