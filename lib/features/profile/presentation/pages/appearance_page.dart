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

part 'appearance_style_previews.dart';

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
