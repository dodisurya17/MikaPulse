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

/// Equal-width segmented control for compact filters and period selection.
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
      decoration: BoxDecoration(
        color: tokens.surfaceInset,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: tokens.line, width: 0.8),
      ),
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
    final foreground = selected ? tokens.primaryText : tokens.secondary;

    return Semantics(
      button: true,
      selected: selected,
      label: option.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(9),
          child: AnimatedContainer(
            duration: AppTheme.motionFast,
            curve: Curves.easeOutCubic,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            decoration: BoxDecoration(
              color: selected ? tokens.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              border: selected
                  ? Border.all(color: tokens.line, width: 0.8)
                  : null,
            ),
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
                      fontWeight: FontWeight.w500,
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
