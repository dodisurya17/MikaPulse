import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../profile/data/profile_provider.dart';
import '../../application/demon_court_share_service.dart';
import '../../data/demon_court_provider.dart';
import '../../domain/demon_court_models.dart';
import '../widgets/demon_court_badge_artwork.dart';

/// Dedicated Demon Court Badge Collection page accessible from Profile and
/// Level-Up celebrations.
class DemonCourtGalleryPage extends ConsumerWidget {
  const DemonCourtGalleryPage({super.key, this.initialFocusLevel});

  final int? initialFocusLevel;

  Future<void> _openBadgeDetail(
    BuildContext context,
    WidgetRef ref, {
    required DemonCourtRank rank,
    required DemonCourtProgressSummary summary,
  }) async {
    final unlocked = summary.isRankUnlocked(rank.level);
    final unlockedAt = summary.unlockedAtFor(rank.level);
    final legacyAudit = summary.hasLegacyThresholdUnlock(rank.level)
        ? summary.unlockAuditFor(rank.level)
        : null;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _DemonCourtBadgeDetailSheet(
        rank: rank,
        unlocked: unlocked,
        unlockedAt: unlockedAt,
        legacyAudit: legacyAudit,
        currentLifetimeExp: summary.lifetimeExp,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final progressAsync = ref.watch(demonCourtProgressProvider);

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Demon Court', style: tokens.sectionTitleStyle),
      ),
      body: PulseStyleBackdrop(
        child: progressAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) =>
              const Center(child: Text('Unable to load Demon Court ranks.')),
          data: (summary) {
            final currentRank = summary.currentRank;
            final rarityAccent = currentRank.rarity.accentFor(
              isDark: tokens.isDark,
            );

            return CustomScrollView(
              key: const PageStorageKey<String>('demon-court-gallery-scroll'),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  sliver: SliverToBoxAdapter(
                    child: Container(
                      padding: const EdgeInsets.all(18),
                      decoration: tokens.raisedDecoration(
                        radius: AppTheme.radiusCard,
                        emphasize: true,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              DemonCourtBadgeArtwork(
                                rank: currentRank,
                                assetSize: DemonCourtBadgeSize.s256,
                                dimension: 72,
                                unlocked: true,
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            currentRank.name,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                              color: tokens.ink,
                                            ),
                                          ),
                                        ),
                                        if (summary.isMaxRank) ...[
                                          const SizedBox(width: 6),
                                          _StatusPill(
                                            label: 'MAX RANK',
                                            color: rarityAccent,
                                            surface: rarityAccent.withValues(
                                              alpha: 0.16,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Level ${currentRank.level} · ${currentRank.rarity.label} · Tier ${currentRank.tier}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: rarityAccent,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${DemonCourtCatalog.formatExp(summary.lifetimeExp)} Lifetime EXP · ${summary.unlockedCount}/${DemonCourtCatalog.ranks.length} Badges',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        color: tokens.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(99),
                            child: LinearProgressIndicator(
                              value: summary.progressFraction,
                              minHeight: 7,
                              backgroundColor: tokens.surfaceInset,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                rarityAccent,
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                summary.isMaxRank
                                    ? 'MAX RANK achieved'
                                    : '${DemonCourtCatalog.formatExp(summary.expRemaining)} EXP to ${summary.nextRank!.name}',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: tokens.secondary,
                                ),
                              ),
                              Text(
                                'Month income EXP: +${summary.currentMonthIncomeExp}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: tokens.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
                  sliver: SliverGrid(
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                    delegate: SliverChildBuilderDelegate((context, index) {
                      final rank = DemonCourtCatalog.ranks[index];
                      final unlocked = summary.isRankUnlocked(rank.level);
                      final unlockedAt = summary.unlockedAtFor(rank.level);
                      final isCurrent = summary.currentRank.level == rank.level;
                      final isHighlighted = initialFocusLevel == rank.level;

                      return RepaintBoundary(
                        child: _BadgeGridTile(
                          rank: rank,
                          unlocked: unlocked,
                          unlockedAt: unlockedAt,
                          isCurrent: isCurrent,
                          isHighlighted: isHighlighted,
                          onTap: () => _openBadgeDetail(
                            context,
                            ref,
                            rank: rank,
                            summary: summary,
                          ),
                        ),
                      );
                    }, childCount: DemonCourtCatalog.ranks.length),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BadgeGridTile extends StatelessWidget {
  const _BadgeGridTile({
    required this.rank,
    required this.unlocked,
    required this.unlockedAt,
    required this.isCurrent,
    required this.isHighlighted,
    required this.onTap,
  });

  final DemonCourtRank rank;
  final bool unlocked;
  final DateTime? unlockedAt;
  final bool isCurrent;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final rarityAccent = rank.rarity.accentFor(isDark: tokens.isDark);
    final unlockedDateText = unlockedAt == null
        ? null
        : DateFormat('dd MMM yyyy').format(unlockedAt!.toLocal());

    return Container(
      key: ValueKey('demon-court-badge-card-${rank.level}'),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusCard,
        emphasize: isCurrent || isHighlighted,
        accentEdgeColor: isCurrent ? rarityAccent : null,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppTheme.radiusCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusCard),
          child: Padding(
            padding: const EdgeInsets.all(13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'LVL ${rank.level}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: tokens.muted,
                      ),
                    ),
                    _StatusPill(
                      label: unlocked ? rank.rarity.label : 'Locked',
                      color: unlocked ? rarityAccent : tokens.muted,
                      surface: unlocked
                          ? rarityAccent.withValues(alpha: 0.14)
                          : tokens.surfaceInset,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Expanded(
                  child: Center(
                    child: DemonCourtBadgeArtwork(
                      rank: rank,
                      assetSize: DemonCourtBadgeSize.s256,
                      dimension: 88,
                      unlocked: unlocked,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  rank.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: unlocked ? tokens.ink : tokens.muted,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Tier ${rank.tier} · ${DemonCourtCatalog.formatExp(rank.requiredExp)} EXP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10.5, color: tokens.muted),
                ),
                const SizedBox(height: 3),
                Text(
                  unlocked
                      ? (unlockedDateText != null
                            ? 'Earned $unlockedDateText'
                            : 'Unlocked')
                      : 'Requires ${DemonCourtCatalog.formatExp(rank.requiredExp)} EXP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: unlocked ? rarityAccent : tokens.muted,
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

class _DemonCourtBadgeDetailSheet extends ConsumerStatefulWidget {
  const _DemonCourtBadgeDetailSheet({
    required this.rank,
    required this.unlocked,
    required this.unlockedAt,
    required this.legacyAudit,
    required this.currentLifetimeExp,
  });

  final DemonCourtRank rank;
  final bool unlocked;
  final DateTime? unlockedAt;
  final DemonCourtBadgeUnlockEntry? legacyAudit;
  final int currentLifetimeExp;

  @override
  ConsumerState<_DemonCourtBadgeDetailSheet> createState() =>
      _DemonCourtBadgeDetailSheetState();
}

class _DemonCourtBadgeDetailSheetState
    extends ConsumerState<_DemonCourtBadgeDetailSheet> {
  bool _isSharing = false;

  Future<void> _share() async {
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
            achievedAt: widget.unlockedAt ?? DateTime.now(),
            displayName: profile?.displayName,
          );
    } catch (_) {
      if (!mounted) return;
      PulseToast.show(
        context,
        'Could not share badge image.',
        isError: true,
        title: 'Share failed',
      );
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final rank = widget.rank;
    final rarityAccent = rank.rarity.accentFor(isDark: tokens.isDark);
    final remaining = (rank.requiredExp - widget.currentLifetimeExp).clamp(
      0,
      rank.requiredExp,
    );
    final dateText = widget.unlockedAt == null
        ? null
        : DateFormat('dd MMM yyyy').format(widget.unlockedAt!.toLocal());

    return Container(
      key: ValueKey('demon-court-badge-detail-${rank.level}'),
      decoration: BoxDecoration(
        color: tokens.background,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 12, 22, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 42,
                height: 5,
                decoration: BoxDecoration(
                  color: tokens.line,
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 18),
              DemonCourtBadgeArtwork(
                rank: rank,
                assetSize: DemonCourtBadgeSize.s512,
                dimension: 154,
                unlocked: widget.unlocked,
              ),
              const SizedBox(height: 14),
              Text(
                rank.name,
                style: TextStyle(
                  fontSize: 21,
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
                  _StatusPill(
                    label: 'Level ${rank.level}',
                    color: tokens.primaryText,
                    surface: tokens.primarySurface,
                  ),
                  _StatusPill(
                    label: rank.rarity.label,
                    color: rarityAccent,
                    surface: rarityAccent.withValues(alpha: 0.14),
                  ),
                  _StatusPill(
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
                  fontSize: 12.5,
                  height: 1.45,
                  color: tokens.muted,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: tokens.insetDecoration(radius: 14),
                child: Column(
                  children: [
                    _DetailRow(
                      tokens: tokens,
                      label: 'Required EXP',
                      value:
                          '${DemonCourtCatalog.formatExp(rank.requiredExp)} EXP',
                    ),
                    const SizedBox(height: 6),
                    _DetailRow(
                      tokens: tokens,
                      label: 'Status',
                      value: widget.unlocked
                          ? (dateText != null
                                ? 'Unlocked · $dateText'
                                : 'Unlocked')
                          : 'Locked · ${DemonCourtCatalog.formatExp(remaining)} EXP remaining',
                    ),
                    if (widget.legacyAudit != null) ...[
                      const SizedBox(height: 6),
                      _DetailRow(
                        tokens: tokens,
                        label: 'Legacy history',
                        value:
                            'Earned ${DateFormat('dd MMM yyyy').format(widget.legacyAudit!.unlockedAt.toLocal())} '
                            '(${DemonCourtCatalog.formatExp(widget.legacyAudit!.unlockedAtExp)} EXP)',
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 18),
              if (widget.unlocked)
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const ValueKey('badge-detail-share-button'),
                    onPressed: _isSharing ? null : _share,
                    icon: _isSharing
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.share_rounded, size: 18),
                    label: const Text('Share Badge'),
                  ),
                )
              else
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Close'),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.tokens,
    required this.label,
    required this.value,
  });

  final PulseThemeTokens tokens;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: tokens.muted)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: tokens.ink,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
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
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
