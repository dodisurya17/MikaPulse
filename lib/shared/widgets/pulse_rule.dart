import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// A small recurring brand detail: a measured line with one cobalt pulse mark.
class PulseRule extends StatelessWidget {
  const PulseRule({
    super.key,
    this.color = AppTheme.line,
    this.accent = AppTheme.primary,
  });

  final Color color;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 2,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          ColoredBox(color: color, child: const SizedBox.expand()),
          Container(
            width: 28,
            height: 2,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ),
    );
  }
}
