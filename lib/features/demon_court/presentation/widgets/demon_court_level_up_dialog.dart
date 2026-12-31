import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../profile/data/profile_provider.dart';
import '../../application/demon_court_share_service.dart';
import '../../data/demon_court_provider.dart';
import '../../domain/demon_court_models.dart';
import 'demon_court_badge_artwork.dart';

enum DemonCourtLevelUpAction { dismiss, viewBadge }

/// Smooth, Flutter-native Level-Up celebration popup shown once per newly
/// unlocked Demon Court rank.
class DemonCourtLevelUpDialog extends ConsumerStatefulWidget {
  const DemonCourtLevelUpDialog({
    super.key,
    required this.rank,
    required this.achievedAt,
    required this.lifetimeExp,
    this.awardedExp,
  });

  final DemonCourtRank rank;
  final DateTime achievedAt;
  final int lifetimeExp;
  final int? awardedExp;

  @override
  ConsumerState<DemonCourtLevelUpDialog> createState() =>
      _DemonCourtLevelUpDialogState();
}

class _DemonCourtLevelUpDialogState
    extends ConsumerState<DemonCourtLevelUpDialog>
    with SingleTickerProviderStateMixin {
  static const Duration _revealDuration = Duration(milliseconds: 720);

  late final AnimationController _controller;
  late final Animation<double> _badgeScale;
  late final Animation<double> _badgeOpacity;
  late final Animation<double> _contentSlide;
  late final Animation<double> _particleProgress;

  bool _isSharing = false;
  bool _animationStarted = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: _revealDuration);
    _badgeScale = Tween<double>(begin: 0.62, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.08, 0.72, curve: Curves.easeOutBack),
      ),
    );
    _badgeOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.42, curve: Curves.easeOut),
      ),
    );
    _contentSlide = Tween<double>(begin: 18.0, end: 0.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.32, 0.88, curve: Curves.easeOutCubic),
      ),
    );
    _particleProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 1.0, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_animationStarted) return;
    _animationStarted = true;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduceMotion) {
      _controller.value = 1.0;
    } else {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _shareBadge() async {
    if (_isSharing) return;
    setState(() => _isSharing = true);
    try {
      final profile = ref
          .read(appProfileProvider)
          .maybeWhen(data: (p) => p, orElse: () => null);
      await ref
          .read(demonCourtShareServiceProvider)
          .shareRankBadge(
            context,
            rank: widget.rank,
            achievedAt: widget.achievedAt,
            displayName: profile?.displayName,
          );
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        'Could not share badge image.',
        isError: true,
        title: 'Share failed',
      );
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final rank = widget.rank;
    final rarityAccent = rank.rarity.accentFor(isDark: tokens.isDark);
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final progressAsync = ref.watch(demonCourtProgressProvider);
    final summary = progressAsync.maybeWhen(
      data: (value) => value,
      orElse: () => null,
    );
    final nextRank = rank.isMaxRank
        ? null
        : DemonCourtCatalog.byLevel(rank.level + 1);
    final effectiveExp = summary?.lifetimeExp ?? widget.lifetimeExp;
    final achievedText = DateFormat(
      'dd MMM yyyy',
    ).format(widget.achievedAt.toLocal());

    return Dialog(
      key: ValueKey('demon-court-level-up-dialog-${rank.level}'),
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          decoration: tokens.raisedDecoration(radius: 26, emphasize: true),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Top label & close button.
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: rarityAccent.withValues(alpha: 0.16),
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        'LEVEL UP!',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.4,
                          color: rarityAccent,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (widget.awardedExp != null && widget.awardedExp! > 0)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 9,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.incomeSurface,
                          borderRadius: BorderRadius.circular(99),
                        ),
                        child: Text(
                          '+${widget.awardedExp} EXP',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: tokens.income,
                          ),
                        ),
                      ),
                    const SizedBox(width: 4),
                    IconButton(
                      tooltip: 'Close',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(DemonCourtLevelUpAction.dismiss),
                      icon: Icon(Icons.close_rounded, color: tokens.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                // Animated ambient glow + particles + 512px badge reveal.
                SizedBox(
                  width: 196,
                  height: 196,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          if (!reduceMotion)
                            CustomPaint(
                              size: const Size(196, 196),
                              painter: _LevelUpCelebrationPainter(
                                progress: _particleProgress.value,
                                accentColor: rarityAccent,
                              ),
                            )
                          else
                            Container(
                              width: 152,
                              height: 152,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: rarityAccent.withValues(alpha: 0.14),
                              ),
                            ),
                          Opacity(
                            opacity: _badgeOpacity.value,
                            child: Transform.scale(
                              scale: _badgeScale.value,
                              child: child,
                            ),
                          ),
                        ],
                      );
                    },
                    child: DemonCourtBadgeArtwork(
                      rank: rank,
                      assetSize: DemonCourtBadgeSize.s512,
                      dimension: 148,
                      unlocked: true,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                AnimatedBuilder(
                  animation: _contentSlide,
                  builder: (context, child) => Transform.translate(
                    offset: Offset(0, _contentSlide.value),
                    child: child,
                  ),
                  child: Column(
                    children: [
                      Text(
                        rank.name,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: tokens.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        alignment: WrapAlignment.center,
                        children: [
                          _MetaPill(
                            label: 'Level ${rank.level}',
                            color: tokens.primaryText,
                            surface: tokens.primarySurface,
                          ),
                          _MetaPill(
                            label: rank.rarity.label,
                            color: rarityAccent,
                            surface: rarityAccent.withValues(alpha: 0.14),
                          ),
                          _MetaPill(
                            label: 'Tier ${rank.tier}',
                            color: tokens.secondary,
                            surface: tokens.surfaceInset,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        rank.description,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.4,
                          color: tokens.muted,
                        ),
                      ),
                      const SizedBox(height: 14),
                      // EXP progression summary card.
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 11,
                        ),
                        decoration: tokens.insetDecoration(radius: 14),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${DemonCourtCatalog.formatExp(effectiveExp)} Lifetime EXP',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: tokens.ink,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    nextRank == null
                                        ? 'MAX RANK · Unlocked $achievedText'
                                        : 'Next: ${nextRank.name} (${DemonCourtCatalog.formatExp(nextRank.requiredExp)} EXP)',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (rank.isMaxRank) ...[
                              const SizedBox(width: 8),
                              _MetaPill(
                                label: 'MAX RANK',
                                color: rarityAccent,
                                surface: rarityAccent.withValues(alpha: 0.18),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              key: const ValueKey('level-up-view-badge-button'),
                              onPressed: () => Navigator.of(
                                context,
                              ).pop(DemonCourtLevelUpAction.viewBadge),
                              icon: const Icon(
                                Icons.workspace_premium_outlined,
                                size: 18,
                              ),
                              label: const Text('View Badge'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: FilledButton.icon(
                              key: const ValueKey('level-up-share-button'),
                              onPressed: _isSharing ? null : _shareBadge,
                              icon: _isSharing
                                  ? const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    )
                                  : const Icon(Icons.share_rounded, size: 18),
                              label: const Text('Share'),
                            ),
                          ),
                        ],
                      ),
                    ],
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

class _MetaPill extends StatelessWidget {
  const _MetaPill({
    required this.label,
    required this.color,
    required this.surface,
  });

  final String label;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

class _LevelUpCelebrationPainter extends CustomPainter {
  const _LevelUpCelebrationPainter({
    required this.progress,
    required this.accentColor,
  });

  final double progress;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);

    // Expanding ambient energy pulse ring.
    final ringRadius = 42.0 + (48.0 * progress);
    final ringAlpha = (1.0 - progress).clamp(0.0, 1.0) * 0.45;
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6 * (1.0 - progress * 0.5)
      ..color = accentColor.withValues(alpha: ringAlpha);
    canvas.drawCircle(center, ringRadius, ringPaint);

    // Soft resting aura behind the badge.
    final auraPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          accentColor.withValues(alpha: 0.28 * progress),
          accentColor.withValues(alpha: 0.0),
        ],
      ).createShader(Rect.fromCircle(center: center, radius: 84));
    canvas.drawCircle(center, 84, auraPaint);

    // Controlled burst of 14 crisp particles (zero heavy blur).
    const particleCount = 14;
    final particleAlpha = (1.0 - math.pow(progress, 1.5)).clamp(0.0, 1.0);
    if (particleAlpha <= 0.01) return;

    final particlePaint = Paint()..style = PaintingStyle.fill;
    for (var i = 0; i < particleCount; i++) {
      final angle = (2 * math.pi * i) / particleCount;
      final distance = 36.0 + (54.0 + (i.isEven ? 10.0 : 0.0)) * progress;
      final dx = center.dx + math.cos(angle) * distance;
      final dy = center.dy + math.sin(angle) * distance;
      final radius = i.isEven ? 3.2 : 2.2;
      particlePaint.color = (i % 3 == 0 ? Colors.white : accentColor)
          .withValues(alpha: (particleAlpha * 0.85).toDouble());
      canvas.drawCircle(Offset(dx, dy), radius, particlePaint);
    }
  }

  @override
  bool shouldRepaint(_LevelUpCelebrationPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.accentColor != accentColor;
  }
}
