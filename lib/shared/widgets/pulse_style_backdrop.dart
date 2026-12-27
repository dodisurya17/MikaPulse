import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Style-aware canvas backdrop.
///
/// Deepens the canvas subtly for Bento Cards so modular tiles pop cleanly,
/// while staying zero-cost for Clean Minimal, Neumorphism, and Flat Design.
class PulseStyleBackdrop extends StatelessWidget {
  const PulseStyleBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    if (tokens.styleId == PulseInterfaceStyleId.bentoCards) {
      final bentoBg = tokens.isDark
          ? Color.lerp(tokens.background, Colors.black, 0.22) ??
                tokens.background
          : Color.lerp(tokens.background, tokens.surfaceInset, 0.65) ??
                tokens.surfaceInset;
      return ColoredBox(color: bentoBg, child: child);
    }

    return child;
  }
}
