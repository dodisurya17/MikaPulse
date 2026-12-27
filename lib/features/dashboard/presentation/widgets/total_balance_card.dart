import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../profile/data/profile_media_provider.dart';
import '../../../../shared/widgets/pulse_rule.dart';

/// Photo-backed balance card. Visibility is intentionally local to this widget
/// so toggling the eye does not rebuild the whole dashboard.
class TotalBalanceCard extends StatefulWidget {
  const TotalBalanceCard({
    super.key,
    required this.totalBalance,
    this.backgroundImagePath,
    this.contentAlignment = TotalBalanceContentAlignment.right,
  });

  final int totalBalance;
  final String? backgroundImagePath;
  final TotalBalanceContentAlignment contentAlignment;

  @override
  State<TotalBalanceCard> createState() => _TotalBalanceCardState();
}

class _TotalBalanceCardState extends State<TotalBalanceCard> {
  static final NumberFormat _rupiahFormatter = NumberFormat.currency(
    locale: 'id_ID',
    symbol: 'Rp ',
    decimalDigits: 0,
  );

  // Privacy-first: every newly created card starts with the balance hidden.
  bool _isBalanceHidden = true;

  Alignment get _contentAlignment => switch (widget.contentAlignment) {
    TotalBalanceContentAlignment.left => Alignment.centerLeft,
    TotalBalanceContentAlignment.center => Alignment.center,
    TotalBalanceContentAlignment.right => Alignment.centerRight,
  };

  CrossAxisAlignment get _crossAxisAlignment =>
      switch (widget.contentAlignment) {
        TotalBalanceContentAlignment.left => CrossAxisAlignment.start,
        TotalBalanceContentAlignment.center => CrossAxisAlignment.center,
        TotalBalanceContentAlignment.right => CrossAxisAlignment.end,
      };

  MainAxisAlignment get _mainAxisAlignment => switch (widget.contentAlignment) {
    TotalBalanceContentAlignment.left => MainAxisAlignment.start,
    TotalBalanceContentAlignment.center => MainAxisAlignment.center,
    TotalBalanceContentAlignment.right => MainAxisAlignment.end,
  };

  TextAlign get _textAlign => switch (widget.contentAlignment) {
    TotalBalanceContentAlignment.left => TextAlign.left,
    TotalBalanceContentAlignment.center => TextAlign.center,
    TotalBalanceContentAlignment.right => TextAlign.right,
  };

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final styleId = tokens.styleId;
    final radiusValue = switch (styleId) {
      PulseInterfaceStyleId.cleanMinimal => 14.0,
      PulseInterfaceStyleId.neumorphism => 24.0,
      PulseInterfaceStyleId.glassmorphism => 24.0,
      PulseInterfaceStyleId.neoBrutalism => 4.0,
      PulseInterfaceStyleId.flatDesign => 7.0,
      PulseInterfaceStyleId.bentoCards => 26.0,
      PulseInterfaceStyleId.skeuomorphism => 16.0,
      PulseInterfaceStyleId.retroTerminal => 2.0,
      PulseInterfaceStyleId.cyberpunkHud => 8.0,
      PulseInterfaceStyleId.claymorphism => 30.0,
    };
    final borderRadius = BorderRadius.circular(radiusValue);

    final BoxBorder? frameBorder = switch (styleId) {
      PulseInterfaceStyleId.neoBrutalism => Border.all(
        color: tokens.brutalOutline,
        width: 2.8,
      ),
      PulseInterfaceStyleId.flatDesign => Border.all(
        color: tokens.isDark ? tokens.primary : tokens.ink,
        width: 1.8,
      ),
      PulseInterfaceStyleId.retroTerminal => Border.all(
        color: tokens.isDark ? tokens.primary : tokens.ink,
        width: 1.5,
      ),
      PulseInterfaceStyleId.cyberpunkHud => Border.all(
        color: tokens.hudNeon,
        width: 1.6,
      ),
      PulseInterfaceStyleId.claymorphism => Border.all(
        color: Colors.white.withValues(alpha: tokens.isDark ? 0.25 : 0.9),
        width: 2.2,
      ),
      PulseInterfaceStyleId.glassmorphism => Border.all(
        color: Colors.white.withValues(alpha: tokens.isDark ? 0.35 : 0.88),
        width: 1.5,
      ),
      PulseInterfaceStyleId.bentoCards => Border.all(
        color: tokens.primary.withValues(alpha: 0.45),
        width: 1.4,
      ),
      PulseInterfaceStyleId.skeuomorphism => Border.all(
        color: Color.lerp(tokens.line, tokens.accent, 0.5) ?? tokens.line,
        width: 1.6,
      ),
      _ =>
        tokens.isDark
            ? Border.all(color: tokens.line.withValues(alpha: 0.7), width: 0.9)
            : null,
    };

    final List<BoxShadow>? frameShadows = switch (styleId) {
      PulseInterfaceStyleId.cleanMinimal => null,
      PulseInterfaceStyleId.flatDesign => null,
      PulseInterfaceStyleId.retroTerminal => null,
      PulseInterfaceStyleId.neoBrutalism => [
        BoxShadow(
          color: tokens.isDark ? tokens.primary : tokens.ink,
          offset: const Offset(5, 5),
          blurRadius: 0,
        ),
      ],
      PulseInterfaceStyleId.cyberpunkHud => [
        BoxShadow(
          color: tokens.primary.withValues(alpha: tokens.isDark ? 0.45 : 0.3),
          blurRadius: 16,
        ),
      ],
      PulseInterfaceStyleId.claymorphism => [
        BoxShadow(
          color: tokens.primary.withValues(alpha: tokens.isDark ? 0.45 : 0.28),
          offset: const Offset(0, 12),
          blurRadius: 22,
          spreadRadius: -3,
        ),
      ],
      PulseInterfaceStyleId.neumorphism => [
        BoxShadow(
          color: tokens.isDark
              ? tokens.shadowLight.withValues(alpha: 0.42)
              : Colors.white.withValues(alpha: 0.94),
          offset: const Offset(-5, -5),
          blurRadius: 12,
        ),
        BoxShadow(
          color: tokens.shadowDark.withValues(alpha: tokens.isDark ? 0.8 : 0.7),
          offset: const Offset(6, 8),
          blurRadius: 16,
        ),
      ],
      _ => [
        BoxShadow(
          color: tokens.shadowDark.withValues(
            alpha: tokens.isDark ? 0.5 : 0.28,
          ),
          offset: const Offset(0, 8),
          blurRadius: 18,
        ),
      ],
    };

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: frameBorder,
        boxShadow: frameShadows,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: AspectRatio(
          aspectRatio: 2.08,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final pixelWidth =
                  (constraints.maxWidth *
                          MediaQuery.devicePixelRatioOf(context))
                      .round()
                      .clamp(1, 1215)
                      .toInt();

              return Stack(
                fit: StackFit.expand,
                children: [
                  _buildBackgroundImage(pixelWidth),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: _buildAlignmentGradient(),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 13, 18, 13),
                    child: SizedBox.expand(
                      key: const ValueKey(
                        'total-balance-full-card-content-region',
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: _crossAxisAlignment,
                        children: [
                          _buildHeader(),
                          AnimatedSwitcher(
                            duration: AppTheme.motionStandard,
                            child: SizedBox(
                              key: ValueKey(_isBalanceHidden),
                              width: double.infinity,
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                alignment: _contentAlignment,
                                child: _buildBalanceText(),
                              ),
                            ),
                          ),
                          PulseRule(
                            color: const Color(0x80FFFFFF),
                            accent: tokens.accent,
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: Row(
                              mainAxisAlignment: _mainAxisAlignment,
                              children: const [
                                Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: Colors.white,
                                  size: 17,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  'Across wallets',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  LinearGradient _buildAlignmentGradient() {
    return switch (widget.contentAlignment) {
      // When the content moves left, move the dark readability zone with it.
      TotalBalanceContentAlignment.left => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xE8203653), Color(0x80304460), Color(0x10111F33)],
        stops: [0.0, 0.48, 1.0],
      ),
      // Center alignment gets a darker center band while retaining the
      // portrait at both outer edges.
      TotalBalanceContentAlignment.center => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0x30111F33), Color(0xC8203653), Color(0x30111F33)],
        stops: [0.0, 0.5, 1.0],
      ),
      // Preserve the existing right-side contrast for the default layout.
      TotalBalanceContentAlignment.right => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0x10111F33), Color(0x60203653), Color(0xE8203653)],
        stops: [0.18, 0.52, 1.0],
      ),
    };
  }

  Widget _buildHeader() {
    final title = Text(
      'Total balance',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      textAlign: _textAlign,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 12,
        fontWeight: FontWeight.w600,
      ),
    );

    final eyeButton = SizedBox(
      width: 34,
      height: 34,
      child: IconButton(
        tooltip: _isBalanceHidden ? 'Show balance' : 'Hide balance',
        onPressed: () {
          setState(() {
            _isBalanceHidden = !_isBalanceHidden;
          });
        },
        padding: EdgeInsets.zero,
        visualDensity: VisualDensity.compact,
        iconSize: 20,
        color: Colors.white,
        icon: Icon(
          _isBalanceHidden
              ? Icons.visibility_off_rounded
              : Icons.visibility_rounded,
        ),
      ),
    );

    // The eye control is anchored to the card's right edge independently of
    // the selected content alignment. Reserve its width only for a right-
    // aligned title so the label can never overlap the control.
    final titleRightInset =
        widget.contentAlignment == TotalBalanceContentAlignment.right
        ? 42.0
        : 0.0;

    return SizedBox(
      width: double.infinity,
      height: 34,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            right: titleRightInset,
            child: Align(alignment: _contentAlignment, child: title),
          ),
          Positioned(top: 0, right: 0, child: eyeButton),
        ],
      ),
    );
  }

  Widget _buildBackgroundImage(int pixelWidth) {
    final imagePath = widget.backgroundImagePath;
    if (imagePath == null || imagePath.isEmpty) {
      return _buildDefaultBackgroundImage(pixelWidth);
    }

    return Image.file(
      File(imagePath),
      fit: BoxFit.cover,
      alignment: Alignment.center,
      cacheWidth: pixelWidth,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) =>
          _buildDefaultBackgroundImage(pixelWidth),
    );
  }

  Widget _buildDefaultBackgroundImage(int pixelWidth) {
    return Image.asset(
      pulseDefaultBalanceBackgroundAsset,
      fit: BoxFit.cover,
      alignment: Alignment.centerLeft,
      cacheWidth: pixelWidth,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) =>
          const ColoredBox(color: AppTheme.heroText),
    );
  }

  Widget _buildBalanceText() {
    if (!_isBalanceHidden) {
      return Text(
        _rupiahFormatter.format(widget.totalBalance),
        maxLines: 1,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          height: 1.05,
        ),
      );
    }

    return const Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Rp '),
          TextSpan(
            text: '••••••••',
            style: TextStyle(
              fontSize: 19,
              letterSpacing: 1.6,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
      maxLines: 1,
      style: TextStyle(
        color: Colors.white,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.05,
      ),
    );
  }
}
