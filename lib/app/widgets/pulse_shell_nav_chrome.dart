import 'package:material_ui/material_ui.dart';

import '../../shared/widgets/pulse_glass_surface.dart';
import '../theme/app_theme.dart';

/// Style-aware bottom navigation chrome for [PulseShell] across all ten
/// Mika PULSE Interface Styles.
class PulseShellNavChrome extends StatelessWidget {
  const PulseShellNavChrome({
    super.key,
    required this.selectedIndex,
    required this.onSelectPage,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelectPage;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    switch (tokens.styleId) {
      // 3. GLASSMORPHISM: Floating frosted glass dock.
      case PulseInterfaceStyleId.glassmorphism:
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: PulseGlassSurface(
              sigma: 10,
              borderRadius: BorderRadius.circular(28),
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 6),
                decoration: tokens.raisedDecoration(radius: 28, depth: 0.9),
                child: _buildDockedNavRow(),
              ),
            ),
          ),
        );

      // 6. BENTO CARDS: Floating modular pill dock.
      case PulseInterfaceStyleId.bentoCards:
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: tokens.raisedDecoration(radius: 26),
              child: _buildDockedNavRow(),
            ),
          ),
        );

      // 9. CYBERPUNK HUD: Floating neon-rimmed technical HUD dock.
      case PulseInterfaceStyleId.cyberpunkHud:
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
            child: Container(
              height: 66,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              decoration: tokens.raisedDecoration(radius: 10, depth: 1.0),
              child: _buildDockedNavRow(),
            ),
          ),
        );

      // 10. CLAYMORPHISM: Floating puffy 3D sculpted clay dock.
      case PulseInterfaceStyleId.claymorphism:
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
            child: Container(
              height: 66,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: tokens.raisedDecoration(radius: 32, depth: 0.9),
              child: _buildDockedNavRow(),
            ),
          ),
        );

      // 7. SKEUOMORPHISM: Physical beveled bar with vertical sheen gradient.
      case PulseInterfaceStyleId.skeuomorphism:
        final topSheen = tokens.isDark
            ? Color.lerp(tokens.surface, Colors.white, 0.1) ?? tokens.surface
            : Color.lerp(tokens.surface, Colors.white, 0.7) ?? tokens.surface;
        final bottomShade = tokens.isDark
            ? Color.lerp(tokens.surface, Colors.black, 0.25) ?? tokens.surface
            : Color.lerp(tokens.surface, tokens.accent, 0.16) ??
                  tokens.surfaceInset;
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [topSheen, tokens.surface, bottomShade],
            ),
            border: Border(
              top: BorderSide(
                color:
                    Color.lerp(tokens.line, tokens.primaryText, 0.25) ??
                    tokens.line,
                width: 1.4,
              ),
            ),
            boxShadow: [
              BoxShadow(
                color: tokens.shadowDark.withValues(alpha: 0.4),
                offset: const Offset(0, -3),
                blurRadius: 8,
              ),
            ],
          ),
          child: BottomAppBar(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            color: Colors.transparent,
            elevation: 0,
            notchMargin: 6,
            shape: const CircularNotchedRectangle(),
            child: _buildDockedNavRow(),
          ),
        );

      // 1 (Clean Minimal), 2 (Neumorphism), 4 (Neo-Brutalism),
      // 5 (Flat Design), 8 (Retro Terminal).
      case PulseInterfaceStyleId.cleanMinimal:
      case PulseInterfaceStyleId.neumorphism:
      case PulseInterfaceStyleId.neoBrutalism:
      case PulseInterfaceStyleId.flatDesign:
      case PulseInterfaceStyleId.retroTerminal:
        final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;
        final isBrutal = tokens.styleId == PulseInterfaceStyleId.neoBrutalism;
        final isTerminal =
            tokens.styleId == PulseInterfaceStyleId.retroTerminal;
        final isMinimal = tokens.styleId == PulseInterfaceStyleId.cleanMinimal;
        final topBorderColor = isBrutal
            ? tokens.brutalOutline
            : isTerminal
            ? (tokens.isDark ? tokens.primary : tokens.ink)
            : isFlat
            ? (tokens.isDark
                  ? tokens.line
                  : Color.lerp(tokens.line, tokens.ink, 0.35)!)
            : tokens.line;

        return Container(
          decoration: BoxDecoration(
            color: isMinimal || isFlat || isBrutal || isTerminal
                ? tokens.surface
                : tokens.background,
            border: Border(
              top: BorderSide(
                color: topBorderColor,
                width: isBrutal
                    ? 2.6
                    : isFlat || isTerminal
                    ? 1.6
                    : 0.75,
              ),
            ),
          ),
          child: BottomAppBar(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            color: Colors.transparent,
            elevation: 0,
            notchMargin: isFlat || isBrutal || isTerminal ? 4 : 6,
            shape: isFlat || isBrutal || isTerminal
                ? null
                : const CircularNotchedRectangle(),
            child: _buildDockedNavRow(),
          ),
        );
    }
  }

  Widget _buildDockedNavRow() {
    return Row(
      children: [
        _PulseShellNavItem(
          icon: Icons.home_rounded,
          label: 'Home',
          selected: selectedIndex == 0,
          onTap: () => onSelectPage(0),
        ),
        _PulseShellNavItem(
          icon: Icons.receipt_long_rounded,
          label: 'Activity',
          selected: selectedIndex == 1,
          onTap: () => onSelectPage(1),
        ),
        const Expanded(child: SizedBox()),
        _PulseShellNavItem(
          icon: Icons.analytics_outlined,
          label: 'Insights',
          selected: selectedIndex == 2,
          onTap: () => onSelectPage(2),
        ),
        _PulseShellNavItem(
          icon: Icons.person_outline_rounded,
          label: 'Profile',
          selected: selectedIndex == 3,
          onTap: () => onSelectPage(3),
        ),
      ],
    );
  }
}

class _PulseShellNavItem extends StatelessWidget {
  const _PulseShellNavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final styleId = tokens.styleId;

    // 4. NEO-BRUTALISM: Accent block + thick black border + hard shadow.
    if (styleId == PulseInterfaceStyleId.neoBrutalism) {
      final fg = selected
          ? (tokens.isDark ? tokens.background : tokens.ink)
          : tokens.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(4),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: selected
                  ? BoxDecoration(
                      color: tokens.accent,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: tokens.brutalOutline,
                        width: 2.0,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: tokens.isDark ? tokens.primary : tokens.ink,
                          offset: const Offset(2, 2),
                          blurRadius: 0,
                        ),
                      ],
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 19),
                  const SizedBox(height: 1),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 9.5,
                      fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // 5. FLAT DESIGN: Solid geometric color block when selected.
    if (styleId == PulseInterfaceStyleId.flatDesign) {
      final fg = selected ? tokens.onPrimary : tokens.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: Material(
            color: selected ? tokens.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(5),
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(5),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: fg, size: 20),
                    const SizedBox(height: 2),
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: selected
                            ? FontWeight.w800
                            : FontWeight.w600,
                        color: fg,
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

    // 8. RETRO TERMINAL: Monospace grid cell highlight.
    if (styleId == PulseInterfaceStyleId.retroTerminal) {
      final fg = selected
          ? (tokens.isDark ? tokens.primary : tokens.ink)
          : tokens.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
          child: InkWell(
            onTap: onTap,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: selected
                  ? BoxDecoration(
                      color: tokens.primarySurface,
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(
                        color: tokens.isDark ? tokens.primary : tokens.ink,
                        width: 1.2,
                      ),
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 18),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // 9. CYBERPUNK HUD: Glowing neon tab frame.
    if (styleId == PulseInterfaceStyleId.cyberpunkHud) {
      final fg = selected ? tokens.hudNeon : tokens.muted;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 3),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(6),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 3),
              decoration: selected
                  ? BoxDecoration(
                      color: tokens.hudNeon.withValues(
                        alpha: tokens.isDark ? 0.16 : 0.12,
                      ),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: tokens.hudNeon, width: 1.2),
                    )
                  : null,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 18),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 9.5,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // 1. CLEAN MINIMAL: Quiet icon + tiny underline bar.
    if (styleId == PulseInterfaceStyleId.cleanMinimal) {
      final fg = selected ? tokens.ink : tokens.muted;
      return Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: fg, size: 21),
              const SizedBox(height: 3),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: fg,
                ),
              ),
              const SizedBox(height: 2),
              Container(
                width: selected ? 14 : 0,
                height: 2,
                decoration: BoxDecoration(
                  color: tokens.ink,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ],
          ),
        ),
      );
    }

    // 6. BENTO CARDS & 10. CLAYMORPHISM: Bold rounded pill indicator.
    if (styleId == PulseInterfaceStyleId.bentoCards ||
        styleId == PulseInterfaceStyleId.claymorphism) {
      final isClay = styleId == PulseInterfaceStyleId.claymorphism;
      final pillBg = !selected
          ? Colors.transparent
          : isClay
          ? tokens.primarySurface
          : (tokens.isDark ? tokens.primary : tokens.ink);
      final fg = !selected
          ? tokens.muted
          : isClay
          ? tokens.primaryText
          : (tokens.isDark ? tokens.onPrimary : tokens.surface);
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(isClay ? 22 : 18),
            child: AnimatedContainer(
              duration: AppTheme.motionFast,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              decoration: BoxDecoration(
                color: pillBg,
                borderRadius: BorderRadius.circular(isClay ? 22 : 18),
                border: selected && isClay
                    ? Border.all(
                        color: Colors.white.withValues(
                          alpha: tokens.isDark ? 0.25 : 0.9,
                        ),
                        width: 1.4,
                      )
                    : null,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, color: fg, size: 20),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // 2 (Neumorphism), 3 (Glassmorphism), 7 (Skeuomorphism).
    final color = selected ? tokens.primaryText : tokens.muted;
    final activeDecoration = switch (styleId) {
      PulseInterfaceStyleId.neumorphism => tokens.insetDecoration(
        radius: 14,
        color: tokens.surfaceInset,
      ),
      PulseInterfaceStyleId.skeuomorphism => tokens.iconWellDecoration(
        fill: tokens.primarySurface,
        accentColor: tokens.primary,
        radius: 10,
      ),
      _ => BoxDecoration(
        color: tokens.primarySurface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: Colors.white.withValues(alpha: tokens.isDark ? 0.25 : 0.8),
          width: 1,
        ),
      ),
    };

    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: AppTheme.motionFast,
              curve: Curves.easeOutCubic,
              padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 3),
              decoration: selected
                  ? activeDecoration
                  : BoxDecoration(borderRadius: BorderRadius.circular(14)),
              child: Icon(icon, color: color, size: 21),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Style-aware primary Add Transaction button adapted to all ten Interface Styles.
class PulseStyledAddButton extends StatefulWidget {
  const PulseStyledAddButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<PulseStyledAddButton> createState() => _PulseStyledAddButtonState();
}

class _PulseStyledAddButtonState extends State<PulseStyledAddButton> {
  bool _isPressed = false;

  void _setPressed(bool pressed) {
    if (_isPressed == pressed || !mounted) return;
    setState(() => _isPressed = pressed);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final radius = switch (tokens.styleId) {
      PulseInterfaceStyleId.cleanMinimal => 32.0,
      PulseInterfaceStyleId.neumorphism => 32.0,
      PulseInterfaceStyleId.skeuomorphism => 32.0,
      PulseInterfaceStyleId.claymorphism => 32.0,
      PulseInterfaceStyleId.neoBrutalism => 4.0,
      PulseInterfaceStyleId.retroTerminal => 2.0,
      PulseInterfaceStyleId.flatDesign => 6.0,
      PulseInterfaceStyleId.cyberpunkHud => 8.0,
      PulseInterfaceStyleId.bentoCards => 20.0,
      PulseInterfaceStyleId.glassmorphism => 24.0,
    };

    return Tooltip(
      message: 'Add transaction',
      child: Semantics(
        key: const ValueKey('pulse-add-transaction-fab'),
        button: true,
        label: 'Add transaction',
        child: SizedBox(
          width: 60,
          height: 60,
          child: AnimatedContainer(
            duration: AppTheme.motionFast,
            curve: Curves.easeOutCubic,
            decoration: _isPressed
                ? tokens.fabPressedDecoration(radius: radius)
                : tokens.fabRaisedDecoration(radius: radius),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              child: InkWell(
                onTap: widget.onPressed,
                onHighlightChanged: _setPressed,
                borderRadius: BorderRadius.circular(radius),
                splashColor: tokens.primary.withValues(alpha: 0.16),
                highlightColor: Colors.transparent,
                child: Center(
                  child: Icon(
                    Icons.add_rounded,
                    size: 32,
                    color: tokens.fabIconColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
