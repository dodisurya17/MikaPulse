import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// A small recurring brand detail: a measured line with one accent pulse mark.
class PulseRule extends StatelessWidget {
  const PulseRule({super.key, this.color, this.accent});

  final Color? color;
  final Color? accent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return SizedBox(
      height: 2,
      child: Stack(
        alignment: Alignment.centerLeft,
        children: [
          ColoredBox(
            color: color ?? tokens.line,
            child: const SizedBox.expand(),
          ),
          Container(
            width: 28,
            height: 2,
            decoration: BoxDecoration(
              color: accent ?? tokens.primaryText,
              borderRadius: BorderRadius.circular(1),
            ),
          ),
        ],
      ),
    );
  }
}
