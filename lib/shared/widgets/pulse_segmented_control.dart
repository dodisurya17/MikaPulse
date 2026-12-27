import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

class PulseSegmentOption<T> {
  const PulseSegmentOption({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

/// Equal-width style-aware segmented control adapted to all ten Interface Styles.
class PulseSegmentedControl<T> extends StatelessWidget {
  const PulseSegmentedControl({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.height = 42,
  });

  final List<PulseSegmentOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final outerRadius = switch (tokens.styleId) {
      PulseInterfaceStyleId.neoBrutalism => 4.0,
      PulseInterfaceStyleId.retroTerminal => 2.0,
      PulseInterfaceStyleId.flatDesign => 6.0,
      PulseInterfaceStyleId.cyberpunkHud => 6.0,
      PulseInterfaceStyleId.bentoCards => 18.0,
      PulseInterfaceStyleId.claymorphism => 24.0,
      _ => tokens.dynamicControlRadius,
    };

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: tokens.insetDecoration(radius: outerRadius),
      child: Row(
        children: [
          for (var index = 0; index < options.length; index++) ...[
            if (index > 0) const SizedBox(width: 4),
            Expanded(
              child: _PulseSegment<T>(
                option: options[index],
                selected: options[index].value == value,
                height: height,
                onTap: () => onChanged(options[index].value),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PulseSegment<T> extends StatelessWidget {
  const _PulseSegment({
    required this.option,
    required this.selected,
    required this.height,
    required this.onTap,
  });

  final PulseSegmentOption<T> option;
  final bool selected;
  final double height;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final styleId = tokens.styleId;

    final innerRadius = switch (styleId) {
      PulseInterfaceStyleId.neoBrutalism => 2.0,
      PulseInterfaceStyleId.retroTerminal => 2.0,
      PulseInterfaceStyleId.flatDesign => 4.0,
      PulseInterfaceStyleId.cyberpunkHud => 4.0,
      PulseInterfaceStyleId.bentoCards => 14.0,
      PulseInterfaceStyleId.claymorphism => 20.0,
      _ => (tokens.dynamicControlRadius - 3).clamp(6.0, 14.0),
    };

    final Color foreground = !selected
        ? tokens.secondary
        : switch (styleId) {
            PulseInterfaceStyleId.cleanMinimal =>
              tokens.isDark ? tokens.onPrimary : tokens.surface,
            PulseInterfaceStyleId.neoBrutalism =>
              tokens.isDark ? tokens.background : tokens.ink,
            PulseInterfaceStyleId.flatDesign => tokens.onPrimary,
            PulseInterfaceStyleId.bentoCards =>
              tokens.isDark ? tokens.onPrimary : tokens.surface,
            PulseInterfaceStyleId.skeuomorphism => Colors.white,
            PulseInterfaceStyleId.retroTerminal =>
              tokens.isDark ? tokens.primary : tokens.surface,
            PulseInterfaceStyleId.cyberpunkHud => tokens.hudNeon,
            PulseInterfaceStyleId.claymorphism => Colors.white,
            _ => tokens.primaryText,
          };

    final BoxDecoration? activeDecoration = !selected
        ? null
        : switch (styleId) {
            PulseInterfaceStyleId.cleanMinimal => BoxDecoration(
              color: tokens.isDark ? tokens.primary : tokens.ink,
              borderRadius: BorderRadius.circular(innerRadius),
            ),
            PulseInterfaceStyleId.neumorphism => tokens.raisedDecoration(
              radius: innerRadius,
              color: tokens.background,
              depth: 0.5,
            ),
            PulseInterfaceStyleId.glassmorphism => BoxDecoration(
              color: tokens.surface.withValues(
                alpha: tokens.isDark ? 0.72 : 0.84,
              ),
              borderRadius: BorderRadius.circular(innerRadius),
              border: Border.all(
                color: Colors.white.withValues(
                  alpha: tokens.isDark ? 0.25 : 0.9,
                ),
                width: 1.0,
              ),
            ),
            PulseInterfaceStyleId.neoBrutalism => BoxDecoration(
              color: tokens.accent,
              borderRadius: BorderRadius.circular(innerRadius),
              border: Border.all(color: tokens.brutalOutline, width: 1.8),
            ),
            PulseInterfaceStyleId.flatDesign => BoxDecoration(
              color: tokens.primary,
              borderRadius: BorderRadius.circular(innerRadius),
            ),
            PulseInterfaceStyleId.bentoCards => BoxDecoration(
              color: tokens.isDark ? tokens.primary : tokens.ink,
              borderRadius: BorderRadius.circular(innerRadius),
            ),
            PulseInterfaceStyleId.skeuomorphism => BoxDecoration(
              borderRadius: BorderRadius.circular(innerRadius),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.lerp(tokens.primary, Colors.white, 0.25) ??
                      tokens.primary,
                  tokens.primaryText,
                ],
              ),
            ),
            PulseInterfaceStyleId.retroTerminal => BoxDecoration(
              color: tokens.isDark ? tokens.primarySurface : tokens.ink,
              borderRadius: BorderRadius.circular(innerRadius),
              border: Border.all(
                color: tokens.isDark ? tokens.primary : tokens.ink,
                width: 1.1,
              ),
            ),
            PulseInterfaceStyleId.cyberpunkHud => BoxDecoration(
              color: tokens.hudNeon.withValues(
                alpha: tokens.isDark ? 0.18 : 0.12,
              ),
              borderRadius: BorderRadius.circular(innerRadius),
              border: Border.all(color: tokens.hudNeon, width: 1.2),
            ),
            PulseInterfaceStyleId.claymorphism => BoxDecoration(
              color: tokens.primary,
              borderRadius: BorderRadius.circular(innerRadius),
              border: Border.all(
                color: Colors.white.withValues(
                  alpha: tokens.isDark ? 0.28 : 0.9,
                ),
                width: 1.4,
              ),
            ),
          };

    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(innerRadius),
          child: AnimatedContainer(
            duration: AppTheme.motionFast,
            curve: Curves.easeOutCubic,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: activeDecoration,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.max,
              children: [
                if (option.icon != null) ...[
                  Icon(option.icon, size: 15, color: foreground),
                  const SizedBox(width: 5),
                ],
                Flexible(
                  child: Text(
                    option.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: tokens.fontFamily,
                      color: foreground,
                      fontSize: 12,
                      fontWeight: selected
                          ? (styleId == PulseInterfaceStyleId.neoBrutalism
                                ? FontWeight.w900
                                : styleId == PulseInterfaceStyleId.flatDesign
                                ? FontWeight.w800
                                : FontWeight.w600)
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
