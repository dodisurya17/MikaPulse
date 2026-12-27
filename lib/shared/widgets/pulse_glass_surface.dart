import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Selectively applies a lightweight frosted glass blur when the active
/// Interface Style is [PulseInterfaceStyleId.glassmorphism].
///
/// Only intended for static or chrome surfaces (such as navigation chrome or
/// hero cards) — never wrap scrolling list items with [BackdropFilter].
/// Automatically falls back to a zero-blur translucent container when
/// reduced-motion / disableAnimations is enabled.
class PulseGlassSurface extends StatelessWidget {
  const PulseGlassSurface({
    super.key,
    required this.child,
    this.borderRadius = BorderRadius.zero,
    this.sigma = 10,
  });

  final Widget child;
  final BorderRadius borderRadius;
  final double sigma;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final useBlur =
        tokens.style.usesGlassEffect &&
        !MediaQuery.disableAnimationsOf(context);

    if (!useBlur) return child;

    return ClipRRect(
      borderRadius: borderRadius,
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
        child: child,
      ),
    );
  }
}
