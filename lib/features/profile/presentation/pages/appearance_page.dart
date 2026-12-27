import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/pulse_theme_provider.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';

/// Compact Appearance settings screen for Finance Pulse:
/// 2 Color Themes (Ocean Mist, Midnight) x 4 Interface Styles
/// (Clean Minimal, Neumorphism, Flat Design, Bento Cards).
class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeThemeId = ref.watch(pulseThemeIdProvider);
    final activeStyleId = ref.watch(pulseInterfaceStyleIdProvider);
    final strings = ref.watch(appStringsProvider);
    final tokens = context.pulseTheme;

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          strings.appearanceTitle,
          style: TextStyle(
            fontSize: 20,
            fontWeight: tokens.style.titleFontWeight,
            color: tokens.ink,
          ),
        ),
      ),
      body: PulseStyleBackdrop(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              _AppearanceSectionHeader(
                label: strings.colorThemeSection,
                tokens: tokens,
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: PulseThemeCatalog.all.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.08,
                ),
                itemBuilder: (context, index) {
                  final spec = PulseThemeCatalog.all[index];
                  final isSelected = spec.id == activeThemeId;

                  return _AppearancePresetTile(
                    tileKey: ValueKey('theme-preset-${spec.id.storageKey}'),
                    name: spec.name,
                    selected: isSelected,
                    onTap: () => ref
                        .read(pulseThemeIdProvider.notifier)
                        .selectTheme(spec.id),
                    preview: _ColorThemePalettePreview(spec: spec),
                  );
                },
              ),
              const SizedBox(height: 28),
              _AppearanceSectionHeader(
                label: strings.interfaceStyleSection,
                tokens: tokens,
              ),
              const SizedBox(height: 12),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: PulseInterfaceStyleCatalog.all.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.08,
                ),
                itemBuilder: (context, index) {
                  final styleSpec = PulseInterfaceStyleCatalog.all[index];
                  final isSelected = styleSpec.id == activeStyleId;

                  return _AppearancePresetTile(
                    tileKey: ValueKey(
                      'interface-style-${styleSpec.id.storageKey}',
                    ),
                    name: styleSpec.name,
                    selected: isSelected,
                    onTap: () => ref
                        .read(pulseInterfaceStyleIdProvider.notifier)
                        .selectStyle(styleSpec.id),
                    preview: _InterfaceStyleMiniPreview(
                      colorSpec: PulseThemeCatalog.byId(activeThemeId),
                      styleSpec: styleSpec,
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AppearanceSectionHeader extends StatelessWidget {
  const _AppearanceSectionHeader({required this.label, required this.tokens});

  final String label;
  final PulseThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    final style = tokens.style;
    final text = style.sectionTitleUppercase ? label.toUpperCase() : label;

    if (tokens.styleId == PulseInterfaceStyleId.flatDesign) {
      return Row(
        children: [
          Container(width: 4, height: 14, color: tokens.primary),
          const SizedBox(width: 8),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: style.sectionTitleLetterSpacing,
              color: tokens.ink,
            ),
          ),
        ],
      );
    }

    return Text(
      text,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        letterSpacing: style.sectionTitleLetterSpacing,
        color: tokens.muted,
      ),
    );
  }
}

class _AppearancePresetTile extends StatelessWidget {
  const _AppearancePresetTile({
    required this.tileKey,
    required this.name,
    required this.selected,
    required this.onTap,
    required this.preview,
  });

  final Key tileKey;
  final String name;
  final bool selected;
  final VoidCallback onTap;
  final Widget preview;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final radiusValue = tokens.dynamicCardRadius;
    final borderRadius = BorderRadius.circular(radiusValue);
    final baseDecoration = tokens.raisedDecoration(radius: AppTheme.radiusCard);
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;

    return Semantics(
      key: tileKey,
      button: true,
      selected: selected,
      label: name,
      child: AnimatedContainer(
        duration: AppTheme.motionFast,
        curve: Curves.easeOutCubic,
        decoration: baseDecoration.copyWith(
          border: Border.all(
            color: selected
                ? tokens.primaryText
                : (baseDecoration.border?.top.color ?? tokens.line),
            width: selected ? 2 : tokens.style.borderWidth,
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          borderRadius: borderRadius,
          child: InkWell(
            onTap: onTap,
            borderRadius: borderRadius,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(child: preview),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: selected
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: tokens.ink,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      AnimatedContainer(
                        duration: AppTheme.motionFast,
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          shape: isFlat ? BoxShape.rectangle : BoxShape.circle,
                          borderRadius: isFlat
                              ? BorderRadius.circular(4)
                              : null,
                          color: selected
                              ? tokens.primaryText
                              : Colors.transparent,
                          border: Border.all(
                            color: selected ? tokens.primaryText : tokens.line,
                            width: 1.4,
                          ),
                        ),
                        child: selected
                            ? Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: tokens.onPrimary,
                              )
                            : null,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorThemePalettePreview extends StatelessWidget {
  const _ColorThemePalettePreview({required this.spec});

  final PulseThemeSpec spec;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: spec.background,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: spec.line, width: 0.8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 7,
                decoration: BoxDecoration(
                  color: spec.ink.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const Spacer(),
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: spec.accent,
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: spec.surface,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: spec.line, width: 0.7),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 6,
                  decoration: BoxDecoration(
                    color: spec.primary,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 30,
                      height: 5,
                      decoration: BoxDecoration(
                        color: spec.muted.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 10,
                      height: 5,
                      decoration: BoxDecoration(
                        color: spec.income,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Container(
                      width: 10,
                      height: 5,
                      decoration: BoxDecoration(
                        color: spec.expense,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InterfaceStyleMiniPreview extends StatelessWidget {
  const _InterfaceStyleMiniPreview({
    required this.colorSpec,
    required this.styleSpec,
  });

  final PulseThemeSpec colorSpec;
  final PulseInterfaceStyleSpec styleSpec;

  @override
  Widget build(BuildContext context) {
    final previewTokens = PulseThemeTokens.fromSpec(
      colorSpec,
      style: styleSpec,
    );

    final bgColor = switch (styleSpec.id) {
      PulseInterfaceStyleId.bentoCards =>
        colorSpec.isDark
            ? (Color.lerp(colorSpec.background, Colors.black, 0.25) ??
                  colorSpec.background)
            : (Color.lerp(colorSpec.background, colorSpec.surfaceInset, 0.75) ??
                  colorSpec.surfaceInset),
      _ => colorSpec.background,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(
          styleSpec.usesFlatSurfaces ? 6 : 13,
        ),
        border: Border.all(
          color: styleSpec.usesFlatSurfaces
              ? (colorSpec.isDark
                    ? colorSpec.line
                    : Color.lerp(colorSpec.line, colorSpec.ink, 0.25)!)
              : colorSpec.line,
          width: styleSpec.usesFlatSurfaces ? 1.4 : 0.8,
        ),
      ),
      child: switch (styleSpec.id) {
        PulseInterfaceStyleId.cleanMinimal => _buildCleanMinimalSample(
          previewTokens,
        ),
        PulseInterfaceStyleId.neumorphism => _buildNeumorphismSample(
          previewTokens,
        ),
        PulseInterfaceStyleId.flatDesign => _buildFlatSample(previewTokens),
        PulseInterfaceStyleId.bentoCards => _buildBentoSample(previewTokens),
      },
    );
  }

  Widget _buildCleanMinimalSample(PulseThemeTokens t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 40,
              height: 6,
              decoration: BoxDecoration(
                color: t.ink.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Spacer(),
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: t.isDark ? t.primary : t.ink,
              ),
            ),
          ],
        ),
        Divider(height: 1, color: t.line),
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 20, height: 3, color: t.muted),
                  const SizedBox(height: 4),
                  Container(width: 32, height: 5, color: t.income),
                ],
              ),
            ),
            Container(width: 0.8, height: 18, color: t.line),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(width: 20, height: 3, color: t.muted),
                  const SizedBox(height: 4),
                  Container(width: 28, height: 5, color: t.expense),
                ],
              ),
            ),
          ],
        ),
        Divider(height: 1, color: t.line),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Container(width: 12, height: 3, color: t.ink),
            Container(
              width: 10,
              height: 3,
              color: t.muted.withValues(alpha: 0.4),
            ),
            Container(
              width: 10,
              height: 3,
              color: t.muted.withValues(alpha: 0.4),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildNeumorphismSample(PulseThemeTokens t) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(8),
          decoration: t.raisedDecoration(radius: 11, depth: 0.65),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: t.insetDecoration(radius: 9),
                alignment: Alignment.center,
                child: Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: t.primaryText,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 34,
                      height: 5,
                      decoration: BoxDecoration(
                        color: t.ink.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 22,
                      height: 4,
                      decoration: BoxDecoration(
                        color: t.muted.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Container(
          width: double.infinity,
          height: 18,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: t.insetDecoration(radius: 9),
          alignment: Alignment.centerLeft,
          child: Container(
            width: 32,
            height: 4,
            decoration: BoxDecoration(
              color: t.primaryText.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFlatSample(PulseThemeTokens t) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(6),
          decoration: t.raisedDecoration(radius: 4, accentEdgeColor: t.primary),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: t.income,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(child: Container(height: 5, color: t.ink)),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 16,
                decoration: t.insetDecoration(radius: 4),
              ),
            ),
            const SizedBox(width: 5),
            Container(
              width: 26,
              height: 16,
              decoration: BoxDecoration(
                color: t.primary,
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: t.isDark ? t.onPrimary : t.ink,
                  width: 1.2,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBentoSample(PulseThemeTokens t) {
    return Row(
      children: [
        Expanded(
          flex: 6,
          child: Container(
            height: double.infinity,
            padding: const EdgeInsets.all(7),
            decoration: t.raisedDecoration(radius: 13, emphasize: true),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: t.primary,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 28,
                      height: 5,
                      decoration: BoxDecoration(
                        color: t.ink.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 20,
                      height: 4,
                      decoration: BoxDecoration(
                        color: t.income,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 5),
        Expanded(
          flex: 5,
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: t.raisedDecoration(radius: 11),
                  padding: const EdgeInsets.all(5),
                  alignment: Alignment.bottomLeft,
                  child: Container(
                    width: 18,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.expense,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 5),
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: t.raisedDecoration(
                    radius: 11,
                    color: t.primarySurface,
                  ),
                  padding: const EdgeInsets.all(5),
                  alignment: Alignment.center,
                  child: Container(
                    width: 16,
                    height: 4,
                    decoration: BoxDecoration(
                      color: t.primaryText,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
