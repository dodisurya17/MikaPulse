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

/// Equal-width segmented control adapted to Finance Pulse's 4 Interface Styles.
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

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: tokens.insetDecoration(radius: 12),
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
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;
    final isMinimal = tokens.styleId == PulseInterfaceStyleId.cleanMinimal;
    final segRadius = isFlat ? 3.0 : 9.0;

    final foreground = !selected
        ? tokens.secondary
        : isFlat
        ? tokens.onPrimary
        : isMinimal
        ? tokens.ink
        : tokens.primaryText;

    final BoxDecoration decoration;
    if (!selected) {
      decoration = BoxDecoration(
        borderRadius: BorderRadius.circular(segRadius),
      );
    } else if (isFlat) {
      decoration = BoxDecoration(
        color: tokens.primary,
        borderRadius: BorderRadius.circular(segRadius),
      );
    } else if (tokens.styleId == PulseInterfaceStyleId.neumorphism) {
      decoration = tokens.raisedDecoration(
        radius: segRadius,
        color: tokens.background,
        depth: 0.45,
      );
    } else {
      decoration = BoxDecoration(
        color: tokens.surface,
        borderRadius: BorderRadius.circular(segRadius),
        border: Border.all(color: tokens.line, width: 0.8),
      );
    }

    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(segRadius),
          child: AnimatedContainer(
            duration: AppTheme.motionFast,
            curve: Curves.easeOutCubic,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: decoration,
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
                      color: foreground,
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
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
