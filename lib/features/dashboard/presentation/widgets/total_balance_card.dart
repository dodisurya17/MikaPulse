import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_rule.dart';
import '../../../profile/data/profile_media_provider.dart';

/// Balance hero card with default Finance Pulse gradient backdrop and optional
/// user-chosen background image. Visibility state stays local to avoid
/// rebuilding the rest of the dashboard when toggling the eye icon.
class TotalBalanceCard extends ConsumerStatefulWidget {
  const TotalBalanceCard({
    super.key,
    required this.totalBalance,
    this.backgroundImagePath,
    this.contentAlignment = TotalBalanceContentAlignment.left,
  });

  final int totalBalance;
  final String? backgroundImagePath;
  final TotalBalanceContentAlignment contentAlignment;

  @override
  ConsumerState<TotalBalanceCard> createState() => _TotalBalanceCardState();
}

class _TotalBalanceCardState extends ConsumerState<TotalBalanceCard> {
  // Privacy-first: starts hidden until tapped.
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
    final strings = ref.watch(appStringsProvider);
    final tokens = context.pulseTheme;
    final radiusValue = tokens.dynamicCardRadius;
    final borderRadius = BorderRadius.circular(radiusValue);
    final hasCustomImage =
        widget.backgroundImagePath != null &&
        widget.backgroundImagePath!.isNotEmpty;
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        border: isFlat
            ? Border.all(
                color: tokens.isDark ? tokens.line : tokens.ink,
                width: 1.8,
              )
            : null,
        boxShadow: isFlat
            ? const []
            : [
                BoxShadow(
                  color: tokens.shadowDark.withValues(
                    alpha: tokens.isDark ? 0.45 : 0.28,
                  ),
                  offset: const Offset(0, 8),
                  blurRadius: 18,
                ),
              ],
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
                  if (hasCustomImage)
                    _buildCustomBackgroundImage(pixelWidth)
                  else
                    const _DefaultFinanceCardBackdrop(),
                  if (hasCustomImage)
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
                          _buildHeader(strings),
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
                          const PulseRule(
                            color: Color(0x80FFFFFF),
                            accent: Color(0xFF82AEFF),
                          ),
                          SizedBox(
                            width: double.infinity,
                            child: Row(
                              mainAxisAlignment: _mainAxisAlignment,
                              children: [
                                const Icon(
                                  Icons.account_balance_wallet_outlined,
                                  color: Colors.white,
                                  size: 17,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  strings.acrossWallets,
                                  style: const TextStyle(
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
      TotalBalanceContentAlignment.left => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0xE8203653), Color(0x80304460), Color(0x10111F33)],
        stops: [0.0, 0.48, 1.0],
      ),
      TotalBalanceContentAlignment.center => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0x30111F33), Color(0xC8203653), Color(0x30111F33)],
        stops: [0.0, 0.5, 1.0],
      ),
      TotalBalanceContentAlignment.right => const LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [Color(0x10111F33), Color(0x60203653), Color(0xE8203653)],
        stops: [0.18, 0.52, 1.0],
      ),
    };
  }

  Widget _buildHeader(AppStrings strings) {
    final title = Text(
      strings.totalBalance,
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
        tooltip: _isBalanceHidden ? strings.showBalance : strings.hideBalance,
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

  Widget _buildCustomBackgroundImage(int pixelWidth) {
    return Image.file(
      File(widget.backgroundImagePath!),
      fit: BoxFit.cover,
      alignment: Alignment.center,
      cacheWidth: pixelWidth,
      filterQuality: FilterQuality.medium,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stackTrace) =>
          const _DefaultFinanceCardBackdrop(),
    );
  }

  Widget _buildBalanceText() {
    if (!_isBalanceHidden) {
      return Text(
        FinanceFormatter.rupiah(widget.totalBalance),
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

/// Lightweight vector/gradient default backdrop matching Finance Pulse blue.
class _DefaultFinanceCardBackdrop extends StatelessWidget {
  const _DefaultFinanceCardBackdrop();

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: isFlat ? tokens.heroStart : null,
        gradient: isFlat
            ? null
            : LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [tokens.heroStart, tokens.heroMid, tokens.heroEnd],
                stops: const [0.0, 0.52, 1.0],
              ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -36,
            right: -24,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: isFlat ? BoxShape.rectangle : BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.09),
              ),
            ),
          ),
          Positioned(
            bottom: -48,
            left: -20,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: isFlat ? BoxShape.rectangle : BoxShape.circle,
                color: tokens.heroAccent.withValues(alpha: 0.16),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
