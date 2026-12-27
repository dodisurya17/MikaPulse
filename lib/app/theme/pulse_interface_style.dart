import 'package:material_ui/material_ui.dart';

/// Stable persistence identifiers for Mika PULSE's ten preset Interface Styles.
///
/// Material 3 is intentionally NOT a selectable preset; Flutter's Material
/// infrastructure remains used internally.
enum PulseInterfaceStyleId {
  cleanMinimal('clean_minimal'),
  neumorphism('neumorphism'),
  glassmorphism('glassmorphism'),
  neoBrutalism('neo_brutalism'),
  flatDesign('flat_design'),
  bentoCards('bento_cards'),
  skeuomorphism('skeuomorphism'),
  retroTerminal('retro_terminal'),
  cyberpunkHud('cyberpunk_hud'),
  claymorphism('claymorphism');

  const PulseInterfaceStyleId(this.storageKey);

  /// Stable key persisted independently from Color Theme preferences.
  final String storageKey;

  /// Resolves a stored key safely, falling back to [PulseInterfaceStyleId.cleanMinimal].
  static PulseInterfaceStyleId fromStorageKey(String? rawKey) {
    if (rawKey == null || rawKey.isEmpty) {
      return PulseInterfaceStyleCatalog.defaultStyleId;
    }
    for (final value in PulseInterfaceStyleId.values) {
      if (value.storageKey == rawKey) return value;
    }
    return PulseInterfaceStyleCatalog.defaultStyleId;
  }
}

/// Immutable visual-design-system specification for an Interface Style.
///
/// Combines orthogonally with all six Color Themes (6 x 10 = 60 combinations)
/// without hardcoding 60 separate themes.
@immutable
class PulseInterfaceStyleSpec {
  const PulseInterfaceStyleSpec({
    required this.id,
    required this.name,
    required this.fontFamily,
    required this.controlRadius,
    required this.cardRadius,
    required this.panelRadius,
    required this.sheetRadius,
    required this.borderWidth,
    required this.borderOpacityLight,
    required this.borderOpacityDark,
    required this.cardElevationLight,
    required this.cardElevationDark,
    required this.surfaceOpacityLight,
    required this.surfaceOpacityDark,
    required this.sectionSpacing,
    required this.cardPadding,
    required this.titleFontWeight,
    required this.sectionTitleUppercase,
    required this.sectionTitleLetterSpacing,
    required this.usesOpenMinimalSections,
    required this.usesNeumorphicShadows,
    required this.usesGlassEffect,
    required this.usesNeoBrutalism,
    required this.usesFlatSurfaces,
    required this.usesBentoFraming,
    required this.usesSkeuomorphism,
    required this.usesRetroTerminal,
    required this.usesCyberpunkHud,
    required this.usesClaymorphism,
  });

  final PulseInterfaceStyleId id;
  final String name;
  final String fontFamily;
  final double controlRadius;
  final double cardRadius;
  final double panelRadius;
  final double sheetRadius;
  final double borderWidth;
  final double borderOpacityLight;
  final double borderOpacityDark;
  final double cardElevationLight;
  final double cardElevationDark;
  final double surfaceOpacityLight;
  final double surfaceOpacityDark;
  final double sectionSpacing;
  final double cardPadding;
  final FontWeight titleFontWeight;
  final bool sectionTitleUppercase;
  final double sectionTitleLetterSpacing;
  final bool usesOpenMinimalSections;
  final bool usesNeumorphicShadows;
  final bool usesGlassEffect;
  final bool usesNeoBrutalism;
  final bool usesFlatSurfaces;
  final bool usesBentoFraming;
  final bool usesSkeuomorphism;
  final bool usesRetroTerminal;
  final bool usesCyberpunkHud;
  final bool usesClaymorphism;
}

/// Centralized catalog of Mika PULSE's ten visually distinct Interface Styles.
abstract final class PulseInterfaceStyleCatalog {
  static const PulseInterfaceStyleId defaultStyleId =
      PulseInterfaceStyleId.cleanMinimal;

  /// 1. CLEAN MINIMAL — Default
  static const PulseInterfaceStyleSpec cleanMinimal = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.cleanMinimal,
    name: 'Clean Minimal',
    fontFamily: 'Roboto',
    controlRadius: 10,
    cardRadius: 14,
    panelRadius: 18,
    sheetRadius: 22,
    borderWidth: 0.75,
    borderOpacityLight: 0.68,
    borderOpacityDark: 0.80,
    cardElevationLight: 0,
    cardElevationDark: 0,
    surfaceOpacityLight: 1.0,
    surfaceOpacityDark: 1.0,
    sectionSpacing: 28,
    cardPadding: 16,
    titleFontWeight: FontWeight.w500,
    sectionTitleUppercase: false,
    sectionTitleLetterSpacing: 0.35,
    usesOpenMinimalSections: true,
    usesNeumorphicShadows: false,
    usesGlassEffect: false,
    usesNeoBrutalism: false,
    usesFlatSurfaces: false,
    usesBentoFraming: false,
    usesSkeuomorphism: false,
    usesRetroTerminal: false,
    usesCyberpunkHud: false,
    usesClaymorphism: false,
  );

  /// 2. NEUMORPHISM
  static const PulseInterfaceStyleSpec neumorphism = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.neumorphism,
    name: 'Neumorphism',
    fontFamily: 'Roboto',
    controlRadius: 16,
    cardRadius: 22,
    panelRadius: 26,
    sheetRadius: 28,
    borderWidth: 0.9,
    borderOpacityLight: 0.55,
    borderOpacityDark: 0.85,
    cardElevationLight: 3.0,
    cardElevationDark: 3.0,
    surfaceOpacityLight: 1.0,
    surfaceOpacityDark: 1.0,
    sectionSpacing: 24,
    cardPadding: 18,
    titleFontWeight: FontWeight.w600,
    sectionTitleUppercase: false,
    sectionTitleLetterSpacing: 0.1,
    usesOpenMinimalSections: false,
    usesNeumorphicShadows: true,
    usesGlassEffect: false,
    usesNeoBrutalism: false,
    usesFlatSurfaces: false,
    usesBentoFraming: false,
    usesSkeuomorphism: false,
    usesRetroTerminal: false,
    usesCyberpunkHud: false,
    usesClaymorphism: false,
  );

  /// 3. GLASSMORPHISM
  static const PulseInterfaceStyleSpec glassmorphism = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.glassmorphism,
    name: 'Glassmorphism',
    fontFamily: 'Roboto',
    controlRadius: 16,
    cardRadius: 22,
    panelRadius: 26,
    sheetRadius: 28,
    borderWidth: 1.25,
    borderOpacityLight: 0.92,
    borderOpacityDark: 0.42,
    cardElevationLight: 1.5,
    cardElevationDark: 1.5,
    surfaceOpacityLight: 0.62,
    surfaceOpacityDark: 0.56,
    sectionSpacing: 22,
    cardPadding: 17,
    titleFontWeight: FontWeight.w600,
    sectionTitleUppercase: false,
    sectionTitleLetterSpacing: 0.2,
    usesOpenMinimalSections: false,
    usesNeumorphicShadows: false,
    usesGlassEffect: true,
    usesNeoBrutalism: false,
    usesFlatSurfaces: false,
    usesBentoFraming: false,
    usesSkeuomorphism: false,
    usesRetroTerminal: false,
    usesCyberpunkHud: false,
    usesClaymorphism: false,
  );

  /// 4. NEO-BRUTALISM
  static const PulseInterfaceStyleSpec neoBrutalism = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.neoBrutalism,
    name: 'Neo-Brutalism',
    fontFamily: 'Roboto',
    controlRadius: 3,
    cardRadius: 4,
    panelRadius: 4,
    sheetRadius: 8,
    borderWidth: 2.6,
    borderOpacityLight: 1.0,
    borderOpacityDark: 1.0,
    cardElevationLight: 0,
    cardElevationDark: 0,
    surfaceOpacityLight: 1.0,
    surfaceOpacityDark: 1.0,
    sectionSpacing: 22,
    cardPadding: 15,
    titleFontWeight: FontWeight.w900,
    sectionTitleUppercase: true,
    sectionTitleLetterSpacing: 0.8,
    usesOpenMinimalSections: false,
    usesNeumorphicShadows: false,
    usesGlassEffect: false,
    usesNeoBrutalism: true,
    usesFlatSurfaces: false,
    usesBentoFraming: false,
    usesSkeuomorphism: false,
    usesRetroTerminal: false,
    usesCyberpunkHud: false,
    usesClaymorphism: false,
  );

  /// 5. FLAT DESIGN
  static const PulseInterfaceStyleSpec flatDesign = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.flatDesign,
    name: 'Flat Design',
    fontFamily: 'Roboto',
    controlRadius: 6,
    cardRadius: 7,
    panelRadius: 8,
    sheetRadius: 12,
    borderWidth: 1.45,
    borderOpacityLight: 0.95,
    borderOpacityDark: 0.95,
    cardElevationLight: 0,
    cardElevationDark: 0,
    surfaceOpacityLight: 1.0,
    surfaceOpacityDark: 1.0,
    sectionSpacing: 20,
    cardPadding: 14,
    titleFontWeight: FontWeight.w700,
    sectionTitleUppercase: true,
    sectionTitleLetterSpacing: 0.7,
    usesOpenMinimalSections: false,
    usesNeumorphicShadows: false,
    usesGlassEffect: false,
    usesNeoBrutalism: false,
    usesFlatSurfaces: true,
    usesBentoFraming: false,
    usesSkeuomorphism: false,
    usesRetroTerminal: false,
    usesCyberpunkHud: false,
    usesClaymorphism: false,
  );

  /// 6. BENTO CARDS
  static const PulseInterfaceStyleSpec bentoCards = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.bentoCards,
    name: 'Bento Cards',
    fontFamily: 'Roboto',
    controlRadius: 16,
    cardRadius: 26,
    panelRadius: 28,
    sheetRadius: 30,
    borderWidth: 1.15,
    borderOpacityLight: 0.88,
    borderOpacityDark: 0.95,
    cardElevationLight: 0.5,
    cardElevationDark: 1.0,
    surfaceOpacityLight: 1.0,
    surfaceOpacityDark: 1.0,
    sectionSpacing: 14,
    cardPadding: 16,
    titleFontWeight: FontWeight.w700,
    sectionTitleUppercase: false,
    sectionTitleLetterSpacing: -0.2,
    usesOpenMinimalSections: false,
    usesNeumorphicShadows: false,
    usesGlassEffect: false,
    usesNeoBrutalism: false,
    usesFlatSurfaces: false,
    usesBentoFraming: true,
    usesSkeuomorphism: false,
    usesRetroTerminal: false,
    usesCyberpunkHud: false,
    usesClaymorphism: false,
  );

  /// 7. SKEUOMORPHISM
  static const PulseInterfaceStyleSpec skeuomorphism = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.skeuomorphism,
    name: 'Skeuomorphism',
    fontFamily: 'Roboto',
    controlRadius: 11,
    cardRadius: 15,
    panelRadius: 18,
    sheetRadius: 20,
    borderWidth: 1.35,
    borderOpacityLight: 0.92,
    borderOpacityDark: 0.95,
    cardElevationLight: 3.5,
    cardElevationDark: 4.0,
    surfaceOpacityLight: 1.0,
    surfaceOpacityDark: 1.0,
    sectionSpacing: 22,
    cardPadding: 16,
    titleFontWeight: FontWeight.w600,
    sectionTitleUppercase: false,
    sectionTitleLetterSpacing: 0.15,
    usesOpenMinimalSections: false,
    usesNeumorphicShadows: false,
    usesGlassEffect: false,
    usesNeoBrutalism: false,
    usesFlatSurfaces: false,
    usesBentoFraming: false,
    usesSkeuomorphism: true,
    usesRetroTerminal: false,
    usesCyberpunkHud: false,
    usesClaymorphism: false,
  );

  /// 8. RETRO TERMINAL
  static const PulseInterfaceStyleSpec retroTerminal = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.retroTerminal,
    name: 'Retro Terminal',
    fontFamily: 'monospace',
    controlRadius: 2,
    cardRadius: 2,
    panelRadius: 3,
    sheetRadius: 6,
    borderWidth: 1.25,
    borderOpacityLight: 0.92,
    borderOpacityDark: 0.95,
    cardElevationLight: 0,
    cardElevationDark: 0,
    surfaceOpacityLight: 1.0,
    surfaceOpacityDark: 1.0,
    sectionSpacing: 18,
    cardPadding: 13,
    titleFontWeight: FontWeight.w700,
    sectionTitleUppercase: true,
    sectionTitleLetterSpacing: 1.1,
    usesOpenMinimalSections: false,
    usesNeumorphicShadows: false,
    usesGlassEffect: false,
    usesNeoBrutalism: false,
    usesFlatSurfaces: false,
    usesBentoFraming: false,
    usesSkeuomorphism: false,
    usesRetroTerminal: true,
    usesCyberpunkHud: false,
    usesClaymorphism: false,
  );

  /// 9. CYBERPUNK HUD
  static const PulseInterfaceStyleSpec cyberpunkHud = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.cyberpunkHud,
    name: 'Cyberpunk HUD',
    fontFamily: 'monospace',
    controlRadius: 4,
    cardRadius: 8,
    panelRadius: 10,
    sheetRadius: 14,
    borderWidth: 1.35,
    borderOpacityLight: 0.95,
    borderOpacityDark: 0.95,
    cardElevationLight: 1.5,
    cardElevationDark: 2.0,
    surfaceOpacityLight: 0.92,
    surfaceOpacityDark: 0.88,
    sectionSpacing: 20,
    cardPadding: 15,
    titleFontWeight: FontWeight.w700,
    sectionTitleUppercase: true,
    sectionTitleLetterSpacing: 1.2,
    usesOpenMinimalSections: false,
    usesNeumorphicShadows: false,
    usesGlassEffect: false,
    usesNeoBrutalism: false,
    usesFlatSurfaces: false,
    usesBentoFraming: false,
    usesSkeuomorphism: false,
    usesRetroTerminal: false,
    usesCyberpunkHud: true,
    usesClaymorphism: false,
  );

  /// 10. CLAYMORPHISM
  static const PulseInterfaceStyleSpec claymorphism = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.claymorphism,
    name: 'Claymorphism',
    fontFamily: 'Roboto',
    controlRadius: 20,
    cardRadius: 30,
    panelRadius: 32,
    sheetRadius: 34,
    borderWidth: 2.0,
    borderOpacityLight: 0.95,
    borderOpacityDark: 0.55,
    cardElevationLight: 2.5,
    cardElevationDark: 3.0,
    surfaceOpacityLight: 1.0,
    surfaceOpacityDark: 1.0,
    sectionSpacing: 22,
    cardPadding: 18,
    titleFontWeight: FontWeight.w700,
    sectionTitleUppercase: false,
    sectionTitleLetterSpacing: 0.0,
    usesOpenMinimalSections: false,
    usesNeumorphicShadows: false,
    usesGlassEffect: false,
    usesNeoBrutalism: false,
    usesFlatSurfaces: false,
    usesBentoFraming: false,
    usesSkeuomorphism: false,
    usesRetroTerminal: false,
    usesCyberpunkHud: false,
    usesClaymorphism: true,
  );

  static const List<PulseInterfaceStyleSpec> all = <PulseInterfaceStyleSpec>[
    cleanMinimal,
    neumorphism,
    glassmorphism,
    neoBrutalism,
    flatDesign,
    bentoCards,
    skeuomorphism,
    retroTerminal,
    cyberpunkHud,
    claymorphism,
  ];

  static PulseInterfaceStyleSpec get defaultSpec => cleanMinimal;

  static PulseInterfaceStyleSpec byId(PulseInterfaceStyleId id) {
    return switch (id) {
      PulseInterfaceStyleId.cleanMinimal => cleanMinimal,
      PulseInterfaceStyleId.neumorphism => neumorphism,
      PulseInterfaceStyleId.glassmorphism => glassmorphism,
      PulseInterfaceStyleId.neoBrutalism => neoBrutalism,
      PulseInterfaceStyleId.flatDesign => flatDesign,
      PulseInterfaceStyleId.bentoCards => bentoCards,
      PulseInterfaceStyleId.skeuomorphism => skeuomorphism,
      PulseInterfaceStyleId.retroTerminal => retroTerminal,
      PulseInterfaceStyleId.cyberpunkHud => cyberpunkHud,
      PulseInterfaceStyleId.claymorphism => claymorphism,
    };
  }
}
