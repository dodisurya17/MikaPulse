import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_strings.dart';
import '../../data/profile_media_provider.dart';

class TotalBalanceBackgroundCard extends StatelessWidget {
  const TotalBalanceBackgroundCard({
    super.key,
    required this.imagePath,
    required this.strings,
    required this.onChange,
    this.onReset,
  });

  final String? imagePath;
  final AppStrings strings;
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
                      ? const _DefaultThemePreview()
                      : Image.file(
                          File(imagePath!),
                          fit: BoxFit.cover,
                          cacheWidth: 228,
                          errorBuilder: (context, error, stackTrace) =>
                              const _DefaultThemePreview(),
                        ),
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.totalBalanceBg,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.totalBalanceBgSubtitle,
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
              label: Text(strings.chooseAndCropBtn),
            ),
          ),
          if (onReset != null) ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: onReset,
                icon: const Icon(Icons.restart_alt_rounded, size: 17),
                label: Text(strings.useDefaultTheme),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DefaultThemePreview extends StatelessWidget {
  const _DefaultThemePreview();

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [tokens.heroStart, tokens.heroMid, tokens.heroEnd],
        ),
      ),
      child: const Center(
        child: Icon(
          Icons.account_balance_wallet_outlined,
          color: Colors.white,
          size: 22,
        ),
      ),
    );
  }
}

class TotalBalanceLayoutCard extends StatelessWidget {
  const TotalBalanceLayoutCard({
    super.key,
    required this.alignment,
    required this.strings,
    required this.onChanged,
  });

  final TotalBalanceContentAlignment alignment;
  final AppStrings strings;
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
            strings.totalBalanceLayout,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            strings.totalBalanceLayoutSubtitle,
            style: TextStyle(fontSize: 10, color: tokens.muted),
          ),
          const SizedBox(height: 13),
          Row(
            children: [
              _BalanceLayoutOption(
                label: strings.alignLeft,
                icon: Icons.format_align_left_rounded,
                selected: alignment == TotalBalanceContentAlignment.left,
                onTap: () => onChanged(TotalBalanceContentAlignment.left),
              ),
              const SizedBox(width: 8),
              _BalanceLayoutOption(
                label: strings.alignCenter,
                icon: Icons.format_align_center_rounded,
                selected: alignment == TotalBalanceContentAlignment.center,
                onTap: () => onChanged(TotalBalanceContentAlignment.center),
              ),
              const SizedBox(width: 8),
              _BalanceLayoutOption(
                label: strings.alignRight,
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
    final radius = BorderRadius.circular(tokens.dynamicControlRadius);
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: '$label alignment',
        child: Material(
          color: selected ? tokens.primarySurface : tokens.surface,
          borderRadius: radius,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            child: AnimatedContainer(
              duration: AppTheme.motionFast,
              padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 4),
              decoration: BoxDecoration(
                borderRadius: radius,
                border: Border.all(
                  color: selected ? tokens.primaryText : tokens.line,
                  width: selected ? 1.4 : 0.8,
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
