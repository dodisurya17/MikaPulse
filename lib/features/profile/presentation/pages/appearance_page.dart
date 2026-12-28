import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../app/theme/pulse_theme_provider.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/profile_media_image_service.dart';
import '../../data/profile_media_provider.dart';

/// Minimal Appearance settings screen with Color Theme, Interface Style,
/// Total Balance background, and Total Balance layout controls.
class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  Future<void> _changeBalanceBackground(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final tokens = context.pulseTheme;
    final service = ref.read(profileMediaImageServiceProvider);
    final oldPath = ref.read(profileMediaProvider).balanceBackgroundPath;
    String? newPath;
    var committed = false;

    try {
      newPath = await service.pickCropAndSave(
        filePrefix: 'total-balance-background',
        toolbarTitle: 'Adjust Total Balance background',
        aspectRatio: 2.08,
        circleCrop: false,
        toolbarColor: tokens.background,
        toolbarWidgetColor: tokens.primaryText,
        backgroundColor: tokens.background,
      );
      if (newPath == null) return;
      if (!context.mounted) {
        await service.deleteManagedFile(newPath);
        return;
      }

      await ref
          .read(profileMediaProvider.notifier)
          .setBalanceBackgroundPath(newPath);
      committed = true;
      try {
        await service.deleteManagedFile(oldPath);
      } catch (cleanupError) {
        debugPrint(
          'Old Total Balance background cleanup failed: $cleanupError',
        );
      }
      if (!context.mounted) return;
      PulseToast.show(
        context,
        'Total Balance background has been updated.',
        title: 'Appearance updated',
      );
    } catch (error) {
      if (!committed && newPath != null) {
        await service.deleteManagedFile(newPath);
      }
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Background could not be updated',
      );
    }
  }

  Future<void> _resetBalanceBackground(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final service = ref.read(profileMediaImageServiceProvider);
    final oldPath = ref.read(profileMediaProvider).balanceBackgroundPath;

    try {
      await ref
          .read(profileMediaProvider.notifier)
          .setBalanceBackgroundPath(null);
      await service.deleteManagedFile(oldPath);
      if (!context.mounted) return;
      PulseToast.show(
        context,
        'The original Mika background is active again.',
        title: 'Appearance restored',
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Background could not be restored',
      );
    }
  }

  Future<void> _changeBalanceContentAlignment(
    BuildContext context,
    WidgetRef ref,
    TotalBalanceContentAlignment alignment,
  ) async {
    try {
      await ref
          .read(profileMediaProvider.notifier)
          .setBalanceAlignment(alignment);
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Layout preference could not be saved',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeThemeId = ref.watch(pulseThemeIdProvider);
    final activeStyleId = ref.watch(pulseInterfaceStyleIdProvider);
    final profileMedia = ref.watch(profileMediaProvider);
    final tokens = context.pulseTheme;

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.styleId == PulseInterfaceStyleId.glassmorphism
            ? Colors.transparent
            : tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Appearance',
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
              _AppearanceSectionHeader(label: 'Color Theme', tokens: tokens),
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
                label: 'Interface Style',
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
              const SizedBox(height: 28),
              _AppearanceSectionHeader(label: 'Total Balance', tokens: tokens),
              const SizedBox(height: 12),
              _TotalBalanceBackgroundCard(
                imagePath: profileMedia.balanceBackgroundPath,
                onChange: () => _changeBalanceBackground(context, ref),
                onReset: profileMedia.balanceBackgroundPath == null
                    ? null
                    : () => _resetBalanceBackground(context, ref),
              ),
              const SizedBox(height: 12),
              _TotalBalanceLayoutCard(
                alignment: profileMedia.balanceAlignment,
                onChanged: (alignment) => unawaited(
                  _changeBalanceContentAlignment(context, ref, alignment),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TotalBalanceBackgroundCard extends StatelessWidget {
  const _TotalBalanceBackgroundCard({
    required this.imagePath,
    required this.onChange,
    this.onReset,
  });

  final String? imagePath;
  final VoidCallback onChange;
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 76,
                  height: 52,
                  child: imagePath == null
                      ? Image.asset(
                          pulseDefaultBalanceBackgroundAsset,
                          fit: BoxFit.cover,
                          alignment: Alignment.centerLeft,
                          cacheWidth: 228,
                          filterQuality: FilterQuality.medium,
                        )
                      : Image.file(
                          File(imagePath!),
                          fit: BoxFit.cover,
                          cacheWidth: 228,
                          filterQuality: FilterQuality.medium,
                          errorBuilder: (context, error, stackTrace) =>
                              Image.asset(
                                pulseDefaultBalanceBackgroundAsset,
                                fit: BoxFit.cover,
                                cacheWidth: 228,
                                filterQuality: FilterQuality.medium,
                              ),
                        ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Balance background',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose, crop, and position your photo.',
                      style: TextStyle(fontSize: 10, color: tokens.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onChange,
              icon: const Icon(Icons.crop, size: 18),
              label: const Text('Choose & crop photo'),
            ),
          ),
          if (onReset != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.restart_alt_rounded, size: 17),
                label: const Text('Use Mika default'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _TotalBalanceLayoutCard extends StatelessWidget {
  const _TotalBalanceLayoutCard({
    required this.alignment,
    required this.onChanged,
  });

  final TotalBalanceContentAlignment alignment;
  final ValueChanged<TotalBalanceContentAlignment> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Balance layout',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Choose how the balance information is aligned.',
            style: TextStyle(fontSize: 10, color: tokens.muted),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              _BalanceLayoutOption(
                label: 'Left',
                icon: Icons.format_align_left_rounded,
                selected: alignment == TotalBalanceContentAlignment.left,
                onTap: () => onChanged(TotalBalanceContentAlignment.left),
              ),
              const SizedBox(width: 8),
              _BalanceLayoutOption(
                label: 'Center',
                icon: Icons.format_align_center_rounded,
                selected: alignment == TotalBalanceContentAlignment.center,
                onTap: () => onChanged(TotalBalanceContentAlignment.center),
              ),
              const SizedBox(width: 8),
              _BalanceLayoutOption(
                label: 'Right',
                icon: Icons.format_align_right_rounded,
                selected: alignment == TotalBalanceContentAlignment.right,
                onTap: () => onChanged(TotalBalanceContentAlignment.right),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BalanceLayoutOption extends StatelessWidget {
  const _BalanceLayoutOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label alignment',
        child: Material(
          color: selected ? tokens.primarySurface : tokens.surface,
          borderRadius: BorderRadius.circular(13),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(13),
            child: AnimatedContainer(
              duration: AppTheme.motionFast,
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(13),
                border: Border.all(
                  color: selected ? tokens.primaryText : tokens.line,
                  width: selected ? 1.3 : 0.8,
                ),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 20,
                    color: selected ? tokens.primaryText : tokens.muted,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                      color: selected ? tokens.primaryText : tokens.secondary,
                    ),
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

class _AppearanceSectionHeader extends StatelessWidget {
  const _AppearanceSectionHeader({required this.label, required this.tokens});

  final String label;
  final PulseThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    final style = tokens.style;
    final text = style.sectionTitleUppercase ? label.toUpperCase() : label;

    if (tokens.styleId == PulseInterfaceStyleId.flatDesign ||
        tokens.styleId == PulseInterfaceStyleId.neoBrutalism) {
      return Row(
        children: [
          Container(
            width: tokens.styleId == PulseInterfaceStyleId.neoBrutalism ? 6 : 4,
            height: 14,
            color: tokens.primary,
          ),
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

    if (tokens.styleId == PulseInterfaceStyleId.retroTerminal ||
        tokens.styleId == PulseInterfaceStyleId.cyberpunkHud) {
      final accent = tokens.styleId == PulseInterfaceStyleId.cyberpunkHud
          ? tokens.hudNeon
          : tokens.primaryText;
      return Row(
        children: [
          Text(
            tokens.styleId == PulseInterfaceStyleId.retroTerminal ? '>' : '//',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              fontFamily: style.fontFamily,
              color: accent,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              fontFamily: style.fontFamily,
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
                          shape: _usesSquareCheck(tokens.styleId)
                              ? BoxShape.rectangle
                              : BoxShape.circle,
                          borderRadius: _usesSquareCheck(tokens.styleId)
                              ? BorderRadius.circular(
                                  tokens.styleId ==
                                          PulseInterfaceStyleId.retroTerminal
                                      ? 2
                                      : 4,
                                )
                              : null,
                          color: selected
                              ? (tokens.styleId ==
                                        PulseInterfaceStyleId.cyberpunkHud
                                    ? tokens.hudNeon
                                    : tokens.primaryText)
                              : Colors.transparent,
                          border: Border.all(
                            color: selected
                                ? (tokens.styleId ==
                                          PulseInterfaceStyleId.neoBrutalism
                                      ? tokens.brutalOutline
                                      : tokens.primaryText)
                                : tokens.line,
                            width:
                                tokens.styleId ==
                                    PulseInterfaceStyleId.neoBrutalism
                                ? 2.0
                                : 1.4,
                          ),
                        ),
                        child: selected
                            ? Icon(
                                Icons.check_rounded,
                                size: 13,
                                color:
                                    tokens.styleId ==
                                        PulseInterfaceStyleId.cyberpunkHud
                                    ? const Color(0xFF0A101D)
                                    : tokens.onPrimary,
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

/// Compact visual preview rendered strictly with the preset's own palette.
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

/// Miniature interface sample faithfully demonstrating each Interface Style's
/// signature visual architecture using the active Color Theme palette.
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
      PulseInterfaceStyleId.cyberpunkHud =>
        colorSpec.isDark
            ? const Color(0xFF090F1B)
            : (Color.lerp(
                    colorSpec.background,
                    const Color(0xFF101827),
                    0.16,
                  ) ??
                  colorSpec.background),
      PulseInterfaceStyleId.retroTerminal =>
        colorSpec.isDark
            ? const Color(0xFF0B111C)
            : (Color.lerp(colorSpec.background, colorSpec.surfaceInset, 0.45) ??
                  colorSpec.background),
      _ => colorSpec.background,
    };

    final double frameRadius = switch (styleSpec.id) {
      PulseInterfaceStyleId.retroTerminal => 3,
      PulseInterfaceStyleId.flatDesign ||
      PulseInterfaceStyleId.neoBrutalism ||
      PulseInterfaceStyleId.cyberpunkHud => 6,
      PulseInterfaceStyleId.claymorphism => 16,
      _ => 13,
    };

    final Color frameBorderColor = switch (styleSpec.id) {
      PulseInterfaceStyleId.neoBrutalism => previewTokens.brutalOutline,
      PulseInterfaceStyleId.cyberpunkHud => previewTokens.hudNeon.withValues(
        alpha: 0.75,
      ),
      PulseInterfaceStyleId.retroTerminal =>
        previewTokens.primaryText.withValues(alpha: 0.65),
      PulseInterfaceStyleId.flatDesign =>
        colorSpec.isDark
            ? colorSpec.line
            : Color.lerp(colorSpec.line, colorSpec.ink, 0.25)!,
      _ => colorSpec.line,
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(frameRadius),
        border: Border.all(
          color: frameBorderColor,
          width: styleSpec.id == PulseInterfaceStyleId.neoBrutalism
              ? 1.8
              : (styleSpec.usesFlatSurfaces ? 1.3 : 0.8),
        ),
      ),
      child: switch (styleSpec.id) {
        PulseInterfaceStyleId.cleanMinimal => _buildCleanMinimalSample(
          previewTokens,
        ),
        PulseInterfaceStyleId.neumorphism => _buildNeumorphismSample(
          previewTokens,
        ),
        PulseInterfaceStyleId.glassmorphism => _buildGlassSample(previewTokens),
        PulseInterfaceStyleId.neoBrutalism => _buildNeoBrutalismSample(
          previewTokens,
        ),
        PulseInterfaceStyleId.flatDesign => _buildFlatSample(previewTokens),
        PulseInterfaceStyleId.bentoCards => _buildBentoSample(previewTokens),
        PulseInterfaceStyleId.skeuomorphism => _buildSkeuomorphismSample(
          previewTokens,
        ),
        PulseInterfaceStyleId.retroTerminal => _buildRetroTerminalSample(
          previewTokens,
        ),
        PulseInterfaceStyleId.cyberpunkHud => _buildCyberpunkHudSample(
          previewTokens,
        ),
        PulseInterfaceStyleId.claymorphism => _buildClaymorphismSample(
          previewTokens,
        ),
      },
    );
  }

  /// 01. Clean Minimal: Open hairline-divided rows, generous space, dark accent.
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

  /// 02. Neumorphism: Raised extruded card + recessed inset control.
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

  /// 03. Glassmorphism: Vivid ambient orbs visible behind frosted glass panel.
  Widget _buildGlassSample(PulseThemeTokens t) {
    return Stack(
      children: [
        Positioned(
          top: -2,
          left: 2,
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  t.primary.withValues(alpha: 0.75),
                  t.primary.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -2,
          right: 2,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  t.accent.withValues(alpha: 0.85),
                  t.accent.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.all(8),
            decoration: t.raisedDecoration(radius: 12, depth: 0.5),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: t.ink.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 5,
                      decoration: BoxDecoration(
                        color: t.primaryText.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(3),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      width: 14,
                      height: 10,
                      decoration: BoxDecoration(
                        color: t.primary.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.8),
                          width: 0.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// 04. Neo-Brutalism: Thick black/ink outline + hard offset shadow + bold block.
  Widget _buildNeoBrutalismSample(PulseThemeTokens t) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: t.surface,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: t.brutalOutline, width: 2.0),
            boxShadow: [
              BoxShadow(
                color: t.brutalOutline,
                offset: const Offset(3, 3),
                blurRadius: 0,
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  color: t.accent,
                  border: Border.all(color: t.brutalOutline, width: 1.5),
                ),
              ),
              const SizedBox(width: 6),
              Expanded(child: Container(height: 6, color: t.ink)),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 14,
                decoration: BoxDecoration(
                  color: t.primary,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(color: t.brutalOutline, width: 1.8),
                  boxShadow: [
                    BoxShadow(
                      color: t.brutalOutline,
                      offset: const Offset(2, 2),
                      blurRadius: 0,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 24,
              height: 14,
              decoration: BoxDecoration(
                color: t.income,
                borderRadius: BorderRadius.circular(3),
                border: Border.all(color: t.brutalOutline, width: 1.8),
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 05. Flat Design: Sharp 4px geometric blocks, left accent stripe, 0 shadow.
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

  /// 06. Bento Cards: Asymmetrical 6:5 modular grid with varied tile sizes.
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

  /// 07. Skeuomorphism: Beveled ceramic/leather sheen + tactile gloss pill.
  Widget _buildSkeuomorphismSample(PulseThemeTokens t) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(7),
          decoration: t.raisedDecoration(radius: 10, depth: 0.7),
          child: Row(
            children: [
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color.lerp(t.primary, Colors.white, 0.35)!,
                      Color.lerp(t.primary, Colors.black, 0.18)!,
                    ],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.55),
                    width: 0.9,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      offset: const Offset(0, 2),
                      blurRadius: 3,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 4.5,
                      decoration: BoxDecoration(
                        color: t.ink.withValues(alpha: 0.78),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Container(
                      width: 20,
                      height: 3.5,
                      decoration: BoxDecoration(
                        color: t.muted.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(2),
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
          height: 15,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(7),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color.lerp(t.primary, Colors.white, 0.25)!,
                Color.lerp(t.primary, Colors.black, 0.12)!,
              ],
            ),
            border: Border.all(
              color: Color.lerp(t.primary, Colors.black, 0.25)!,
              width: 0.9,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                offset: const Offset(0, 2),
                blurRadius: 3,
              ),
            ],
          ),
        ),
      ],
    );
  }

  /// 08. Retro Terminal: Monospace telemetry rows + [OK] status indicator.
  Widget _buildRetroTerminalSample(PulseThemeTokens t) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Text(
              '> PULSE',
              style: TextStyle(
                fontSize: 8.5,
                fontWeight: FontWeight.w700,
                fontFamily: 'monospace',
                color: t.primaryText,
              ),
            ),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                border: Border.all(color: t.income, width: 1),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                'OK',
                style: TextStyle(
                  fontSize: 7,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                  color: t.income,
                ),
              ),
            ),
          ],
        ),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 4),
          decoration: BoxDecoration(
            color: t.surface,
            border: Border.all(
              color: t.primaryText.withValues(alpha: 0.55),
              width: 1,
            ),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'BAL:',
                style: TextStyle(
                  fontSize: 7.5,
                  fontFamily: 'monospace',
                  color: t.muted,
                ),
              ),
              Text(
                '+8.5M',
                style: TextStyle(
                  fontSize: 7.5,
                  fontWeight: FontWeight.w700,
                  fontFamily: 'monospace',
                  color: t.ink,
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Container(width: 24, height: 3, color: t.income),
            const SizedBox(width: 4),
            Container(width: 14, height: 3, color: t.expense),
            const Spacer(),
            Container(width: 6, height: 6, color: t.primary),
          ],
        ),
      ],
    );
  }

  /// 09. Cyberpunk HUD: Neon glowing frame, corner ticks, holographic strip.
  Widget _buildCyberpunkHudSample(PulseThemeTokens t) {
    final neon = t.hudNeon;
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: t.surface.withValues(alpha: t.isDark ? 0.82 : 0.9),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(color: neon, width: 1.2),
            boxShadow: [
              BoxShadow(
                color: neon.withValues(alpha: 0.32),
                blurRadius: 8,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(width: 6, height: 6, color: neon),
                  const SizedBox(width: 5),
                  Text(
                    'HUD//01',
                    style: TextStyle(
                      fontSize: 7.5,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                      color: t.ink,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: Container(
                      height: 4,
                      decoration: BoxDecoration(
                        color: neon,
                        boxShadow: [
                          BoxShadow(
                            color: neon.withValues(alpha: 0.55),
                            blurRadius: 5,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    flex: 2,
                    child: Container(height: 4, color: t.accent),
                  ),
                ],
              ),
            ],
          ),
        ),
        Row(
          children: [
            Container(
              width: 16,
              height: 8,
              decoration: BoxDecoration(
                border: Border.all(color: neon, width: 1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: Container(height: 2, color: neon.withValues(alpha: 0.45)),
            ),
            const SizedBox(width: 5),
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: neon,
                borderRadius: BorderRadius.circular(2),
                boxShadow: [
                  BoxShadow(color: neon.withValues(alpha: 0.5), blurRadius: 6),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  /// 10. Claymorphism: Plump sculpted 3D clay bubbles with soft layered volume.
  Widget _buildClaymorphismSample(PulseThemeTokens t) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(7),
          decoration: t.raisedDecoration(radius: 16, depth: 0.7),
          child: Row(
            children: [
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(
                  color: t.primary,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.65),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: t.primary.withValues(alpha: 0.32),
                      offset: const Offset(0, 4),
                      blurRadius: 6,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 32,
                      height: 5,
                      decoration: BoxDecoration(
                        color: t.ink.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 22,
                      height: 4,
                      decoration: BoxDecoration(
                        color: t.accent,
                        borderRadius: BorderRadius.circular(6),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Container(
                height: 14,
                decoration: BoxDecoration(
                  color: t.primarySurface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.75),
                    width: 1.4,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Container(
              width: 20,
              height: 14,
              decoration: BoxDecoration(
                color: t.income.withValues(alpha: 0.82),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.65),
                  width: 1.2,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

bool _usesSquareCheck(PulseInterfaceStyleId id) {
  return id == PulseInterfaceStyleId.flatDesign ||
      id == PulseInterfaceStyleId.neoBrutalism ||
      id == PulseInterfaceStyleId.retroTerminal ||
      id == PulseInterfaceStyleId.cyberpunkHud;
}
