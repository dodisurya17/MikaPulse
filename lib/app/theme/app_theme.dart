import 'package:material_ui/material_ui.dart';

/// Shared visual language for Finance Pulse.
///
/// Direction: pastel, tactile, and quietly expressive.
/// PULSE blue remains the brand accent; category colours use a soft pastel
/// palette, while raised and inset surfaces create a clear neumorphic hierarchy.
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

  // Brand and surfaces.
  static const Color primary = Color(0xFF2563EB);
  static const Color primarySurface = Color(0xFFE5EEFF);
  // Pastel-blue hero surface replaces the old navy balance panels.
  static const Color heroSurface = Color(0xFFDDE9F8);
  static const Color heroText = Color(0xFF203653);
  static const Color heroMuted = Color(0xFF5B6F89);
  // Kept as a compatibility alias for any remaining feature references.
  static const Color primaryDeep = heroSurface;

  // Neumorphic canvas: raised components share the canvas colour so the
  // two soft shadows, rather than a white card fill, define elevation.
  static const Color background = Color(0xFFF0F3F8);
  static const Color surface = Color(0xFFF0F3F8);
  static const Color surfaceRaised = Color(0xFFF0F3F8);
  static const Color surfaceInset = Color(0xFFE8EDF5);
  static const Color surfaceBright = Color(0xFFF7F9FC);
  static const Color line = Color(0xFFDCE3ED);
  static const Color shadowLight = Color(0xFFFFFFFF);
  static const Color shadowDark = Color(0xFFBEC9D9);

  // Pastel category palette: soft backgrounds with stronger icon pigments
  // so categories remain recognizable without competing with financial values.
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
    Color(0xFFD99A68), // Food & Drink
    Color(0xFF83A5DD), // Transport
    Color(0xFFB49AD8), // Shopping
    Color(0xFF83B7CE), // Bills
    Color(0xFFD99AB4), // Entertainment
    Color(0xFF8FCAB3), // Health
    Color(0xFFD9BD79), // Education
    Color(0xFFA6B5C7), // Other
  ];

  static Color categoryIconColor(String category) {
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

  static Color categoryIconSurface(String category) {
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

  // Text ramp.
  static const Color ink = Color(0xFF17202E);
  static const Color secondary = Color(0xFF536174);
  static const Color muted = Color(0xFF768396);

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

  // Semantic data colors.
  static const Color income = Color(0xFF187A59);
  static const Color incomeSurface = Color(0xFFEAF5EF);
  static const Color expense = Color(0xFFD45E50);
  static const Color expenseSurface = Color(0xFFFBF0ED);
  // Legacy aliases retained for compatibility with any external UI code.
  static const Color incomeOnDark = income;
  static const Color expenseOnDark = expense;

  // Contrast accents for the pastel-blue summary panels.
  static const Color heroLine = Color(0xFFB8CBE5);
  static const Color heroAccent = primary;

  // Data visualization neutrals.
  static const Color chartMuted = Color(0xFFD7DEE8);
  static const Color chartMid = Color(0xFFBAC4D1);
  static const Color chartDark = Color(0xFF8C99AA);
  static const Color chartLight = Color(0xFFE8ECF1);
  static const Color chartGrid = Color(0xFFE8ECF1);

  // Shape rhythm.
  static const double radiusControl = 13;
  static const double radiusCard = 20;
  static const double radiusPanel = 24;
  static const double radiusSheet = 26;

  /// Soft double-shadow surface used by cards, controls, and icon wells.
  static BoxDecoration raisedDecoration({
    double radius = radiusCard,
    Color? color,
    double depth = 1,
  }) {
    return BoxDecoration(
      color: color ?? surface,
      borderRadius: BorderRadius.circular(radius),
      boxShadow: [
        BoxShadow(
          color: shadowLight.withValues(alpha: 0.98),
          offset: Offset(-6 * depth, -6 * depth),
          blurRadius: 15 * depth,
          spreadRadius: 0,
        ),
        BoxShadow(
          color: shadowDark.withValues(alpha: 0.80),
          offset: Offset(7 * depth, 7 * depth),
          blurRadius: 17 * depth,
          spreadRadius: 0,
        ),
      ],
    );
  }

  /// Raised pastel-blue surface for the primary floating action button.
  ///
  /// A white upper-left highlight and cool lower-right shadow create depth
  /// without reverting to the previous saturated blue button.
  static BoxDecoration fabRaisedDecoration({double radius = 22}) {
    return BoxDecoration(
      color: primarySurface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: shadowLight.withValues(alpha: 0.96),
        width: 1.4,
      ),
      boxShadow: [
        BoxShadow(
          color: shadowLight.withValues(alpha: 0.98),
          offset: const Offset(-5, -5),
          blurRadius: 12,
        ),
        BoxShadow(
          color: shadowDark.withValues(alpha: 0.76),
          offset: const Offset(6, 7),
          blurRadius: 14,
        ),
        BoxShadow(
          color: primary.withValues(alpha: 0.07),
          offset: const Offset(0, 2),
          blurRadius: 5,
        ),
      ],
    );
  }

  /// Recessed treatment shown while the floating action button is pressed.
  static BoxDecoration fabPressedDecoration({double radius = 22}) {
    return BoxDecoration(
      color: primarySurface,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(
        color: shadowLight.withValues(alpha: 0.78),
        width: 1.0,
      ),
      boxShadow: [
        BoxShadow(
          color: shadowDark.withValues(alpha: 0.48),
          offset: const Offset(3, 3),
          blurRadius: 7,
          spreadRadius: -1,
        ),
        BoxShadow(
          color: shadowLight.withValues(alpha: 0.96),
          offset: const Offset(-3, -3),
          blurRadius: 7,
          spreadRadius: -1,
        ),
      ],
    );
  }

  /// Recessed surface for search fields, selectors, and compact controls.
  static BoxDecoration insetDecoration({
    double radius = radiusControl,
    Color? color,
  }) {
    return BoxDecoration(
      color: color ?? surfaceInset,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: shadowLight.withValues(alpha: 0.82), width: 1),
      boxShadow: [
        BoxShadow(
          color: shadowDark.withValues(alpha: 0.48),
          offset: const Offset(4, 4),
          blurRadius: 7,
          spreadRadius: -1,
        ),
        BoxShadow(
          color: shadowLight.withValues(alpha: 0.92),
          offset: const Offset(-3, -3),
          blurRadius: 7,
          spreadRadius: -1,
        ),
      ],
    );
  }

  static final BorderRadius controlRadius = BorderRadius.circular(
    radiusControl,
  );
  static final BorderRadius cardRadius = BorderRadius.circular(radiusCard);
  static final BorderRadius panelRadius = BorderRadius.circular(radiusPanel);

  static TextTheme get _textTheme {
    return ThemeData.light().textTheme
        .apply(bodyColor: ink, displayColor: ink, fontFamily: 'Roboto')
        .copyWith(
          displayLarge: const TextStyle(
            fontSize: 34,
            height: 1.08,
            fontWeight: FontWeight.w500,
            color: ink,
          ),
          displayMedium: const TextStyle(
            fontSize: 30,
            height: 1.12,
            fontWeight: FontWeight.w500,
            color: ink,
          ),
          headlineLarge: const TextStyle(
            fontSize: 26,
            height: 1.16,
            fontWeight: FontWeight.w500,
            color: ink,
          ),
          headlineMedium: const TextStyle(
            fontSize: 22,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: ink,
          ),
          titleLarge: const TextStyle(
            fontSize: 18,
            height: 1.25,
            fontWeight: FontWeight.w500,
            color: ink,
          ),
          titleMedium: const TextStyle(
            fontSize: 15,
            height: 1.3,
            fontWeight: FontWeight.w500,
            color: ink,
          ),
          bodyLarge: const TextStyle(
            fontSize: 16,
            height: 1.45,
            fontWeight: FontWeight.w400,
            color: ink,
          ),
          bodyMedium: const TextStyle(
            fontSize: 14,
            height: 1.4,
            fontWeight: FontWeight.w400,
            color: secondary,
          ),
          bodySmall: const TextStyle(
            fontSize: 12,
            height: 1.35,
            fontWeight: FontWeight.w400,
            color: muted,
          ),
          labelLarge: const TextStyle(
            fontSize: 14,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: ink,
          ),
          labelMedium: const TextStyle(
            fontSize: 12,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: secondary,
          ),
          labelSmall: const TextStyle(
            fontSize: 11,
            height: 1.2,
            fontWeight: FontWeight.w500,
            color: muted,
          ),
        );
  }

  static final ThemeData lightTheme = ThemeData(
    useMaterial3: true,
    brightness: Brightness.light,
    scaffoldBackgroundColor: background,
    colorScheme: const ColorScheme.light(
      primary: primary,
      onPrimary: Colors.white,
      secondary: income,
      onSecondary: Colors.white,
      error: expense,
      onError: Colors.white,
      surface: surface,
      onSurface: ink,
      outline: line,
      outlineVariant: line,
      surfaceContainerLowest: background,
      surfaceContainerLow: surfaceRaised,
      surfaceContainer: surface,
      surfaceContainerHigh: surfaceInset,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) return Colors.white;
        return surfaceBright;
      }),
      trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) return primary;
        return surfaceInset;
      }),
      trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((states) {
        if (states.contains(WidgetState.selected)) return primary;
        return line;
      }),
    ),
    textTheme: _textTheme,
    appBarTheme: const AppBarThemeData(
      backgroundColor: background,
      foregroundColor: ink,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      centerTitle: false,
      titleTextStyle: TextStyle(
        color: ink,
        fontSize: 20,
        fontWeight: FontWeight.w600,
      ),
    ),
    cardTheme: CardThemeData(
      color: surface,
      surfaceTintColor: Colors.transparent,
      shadowColor: shadowDark.withValues(alpha: 0.45),
      elevation: 4,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusCard),
        side: BorderSide.none,
      ),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      filled: true,
      fillColor: surfaceInset,
      isDense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: const TextStyle(color: muted, fontSize: 14),
      border: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: const BorderSide(color: primary, width: 1.2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: const BorderSide(color: expense),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: controlRadius,
        borderSide: const BorderSide(color: expense, width: 1.2),
      ),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        backgroundColor: primarySurface,
        foregroundColor: primary,
        elevation: 2,
        shadowColor: shadowDark.withValues(alpha: 0.48),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        minimumSize: const Size(0, 46),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        backgroundColor: primarySurface,
        foregroundColor: primary,
        elevation: 2,
        shadowColor: shadowDark.withValues(alpha: 0.48),
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(0, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        foregroundColor: primary,
        backgroundColor: surfaceRaised,
        elevation: 1.5,
        shadowColor: shadowDark.withValues(alpha: 0.42),
        side: BorderSide.none,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: primary,
        textStyle: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
        shape: RoundedRectangleBorder(borderRadius: controlRadius),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: surfaceRaised,
      selectedColor: primarySurface,
      disabledColor: surfaceRaised,
      secondarySelectedColor: primarySurface,
      labelStyle: const TextStyle(
        color: secondary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      secondaryLabelStyle: const TextStyle(
        color: primary,
        fontSize: 12,
        fontWeight: FontWeight.w500,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: controlRadius,
        side: BorderSide.none,
      ),
      showCheckmark: false,
    ),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: primarySurface,
      foregroundColor: primary,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      splashColor: primary.withValues(alpha: 0.12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
    ),
    bottomAppBarTheme: const BottomAppBarThemeData(
      color: background,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    dividerTheme: const DividerThemeData(color: line, thickness: 0.8, space: 1),
    iconTheme: const IconThemeData(color: secondary, size: 20),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: ink,
      contentTextStyle: const TextStyle(
        color: Colors.white,
        fontSize: 13,
        fontWeight: FontWeight.w500,
      ),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: controlRadius),
    ),
    splashFactory: InkRipple.splashFactory,
    visualDensity: VisualDensity.standard,
    dialogTheme: DialogThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      elevation: 8,
      shadowColor: shadowDark.withValues(alpha: 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusPanel),
      ),
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: surface,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
    ),
  );
}
