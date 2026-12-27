import 'package:material_ui/material_ui.dart';

/// Stable, unique identifiers for the four Finance Pulse Interface Style presets.
enum PulseInterfaceStyleId {
  cleanMinimal('clean_minimal'),
  neumorphism('neumorphism'),
  flatDesign('flat_design'),
  bentoCards('bento_cards');

  const PulseInterfaceStyleId(this.storageKey);

  final String storageKey;

  static PulseInterfaceStyleId fromStorageKey(String? raw) {
    if (raw == null || raw.isEmpty) {
      return PulseInterfaceStyleCatalog.defaultStyleId;
    }
    for (final value in PulseInterfaceStyleId.values) {
      if (value.storageKey == raw) return value;
    }
    return PulseInterfaceStyleCatalog.defaultStyleId;
  }
}

/// Immutable structural design tokens for a Finance Pulse Interface Style.
@immutable
class PulseInterfaceStyleSpec {
  const PulseInterfaceStyleSpec({
    required this.id,
    required this.name,
    required this.cardRadius,
    required this.controlRadius,
    required this.panelRadius,
    required this.sheetRadius,
    required this.buttonRadius,
    required this.fabRadius,
    required this.borderWidth,
    required this.cardElevation,
    required this.usesDualNeumorphicShadows,
    required this.usesFlatSurfaces,
    required this.usesBentoGrid,
    required this.usesHairlineMinimalLayout,
    required this.usesElevatedFabShadow,
    required this.cardPadding,
    required this.sectionSpacing,
    required this.titleFontWeight,
    required this.sectionTitleUppercase,
    required this.sectionTitleLetterSpacing,
  });

  final PulseInterfaceStyleId id;
  final String name;

  final double cardRadius;
  final double controlRadius;
  final double panelRadius;
  final double sheetRadius;
  final double buttonRadius;
  final double fabRadius;

  final double borderWidth;
  final double cardElevation;

  final bool usesDualNeumorphicShadows;
  final bool usesFlatSurfaces;
  final bool usesBentoGrid;
  final bool usesHairlineMinimalLayout;
  final bool usesElevatedFabShadow;

  final double cardPadding;
  final double sectionSpacing;
  final FontWeight titleFontWeight;
  final bool sectionTitleUppercase;
  final double sectionTitleLetterSpacing;
}

/// Centralized catalog of the four Finance Pulse Interface Styles.
abstract final class PulseInterfaceStyleCatalog {
  static const PulseInterfaceStyleId defaultStyleId =
      PulseInterfaceStyleId.cleanMinimal;

  /// 1. Clean Minimal — Default.
  static const PulseInterfaceStyleSpec cleanMinimal = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.cleanMinimal,
    name: 'Clean Minimal',
    cardRadius: 16,
    controlRadius: 12,
    panelRadius: 20,
    sheetRadius: 24,
    buttonRadius: 12,
    fabRadius: 20,
    borderWidth: 0.75,
    cardElevation: 0,
    usesDualNeumorphicShadows: false,
    usesFlatSurfaces: false,
    usesBentoGrid: false,
    usesHairlineMinimalLayout: true,
    usesElevatedFabShadow: false,
    cardPadding: 18,
    sectionSpacing: 28,
    titleFontWeight: FontWeight.w500,
    sectionTitleUppercase: false,
    sectionTitleLetterSpacing: 0.2,
  );

  /// 2. Neumorphism — Sculpted raised & recessed surfaces.
  static const PulseInterfaceStyleSpec neumorphism = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.neumorphism,
    name: 'Neumorphism',
    cardRadius: 24,
    controlRadius: 16,
    panelRadius: 28,
    sheetRadius: 30,
    buttonRadius: 16,
    fabRadius: 28,
    borderWidth: 0.9,
    cardElevation: 0,
    usesDualNeumorphicShadows: true,
    usesFlatSurfaces: false,
    usesBentoGrid: false,
    usesHairlineMinimalLayout: false,
    usesElevatedFabShadow: true,
    cardPadding: 17,
    sectionSpacing: 24,
    titleFontWeight: FontWeight.w600,
    sectionTitleUppercase: false,
    sectionTitleLetterSpacing: 0.1,
  );

  /// 3. Flat Design — Sharp geometric blocks & crisp boundaries.
  static const PulseInterfaceStyleSpec flatDesign = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.flatDesign,
    name: 'Flat Design',
    cardRadius: 5,
    controlRadius: 4,
    panelRadius: 6,
    sheetRadius: 8,
    buttonRadius: 4,
    fabRadius: 8,
    borderWidth: 1.6,
    cardElevation: 0,
    usesDualNeumorphicShadows: false,
    usesFlatSurfaces: true,
    usesBentoGrid: false,
    usesHairlineMinimalLayout: false,
    usesElevatedFabShadow: false,
    cardPadding: 14,
    sectionSpacing: 20,
    titleFontWeight: FontWeight.w800,
    sectionTitleUppercase: true,
    sectionTitleLetterSpacing: 1.0,
  );

  /// 4. Bento Cards — Modular asymmetric financial dashboard grid.
  static const PulseInterfaceStyleSpec bentoCards = PulseInterfaceStyleSpec(
    id: PulseInterfaceStyleId.bentoCards,
    name: 'Bento Cards',
    cardRadius: 24,
    controlRadius: 14,
    panelRadius: 28,
    sheetRadius: 28,
    buttonRadius: 14,
    fabRadius: 20,
    borderWidth: 1.0,
    cardElevation: 1.2,
    usesDualNeumorphicShadows: false,
    usesFlatSurfaces: false,
    usesBentoGrid: true,
    usesHairlineMinimalLayout: false,
    usesElevatedFabShadow: true,
    cardPadding: 15,
    sectionSpacing: 14,
    titleFontWeight: FontWeight.w700,
    sectionTitleUppercase: false,
    sectionTitleLetterSpacing: -0.1,
  );

  static const List<PulseInterfaceStyleSpec> all = <PulseInterfaceStyleSpec>[
    cleanMinimal,
    neumorphism,
    flatDesign,
    bentoCards,
  ];

  static PulseInterfaceStyleSpec get defaultSpec => cleanMinimal;

  static PulseInterfaceStyleSpec byId(PulseInterfaceStyleId id) {
    return switch (id) {
      PulseInterfaceStyleId.cleanMinimal => cleanMinimal,
      PulseInterfaceStyleId.neumorphism => neumorphism,
      PulseInterfaceStyleId.flatDesign => flatDesign,
      PulseInterfaceStyleId.bentoCards => bentoCards,
    };
  }
}
