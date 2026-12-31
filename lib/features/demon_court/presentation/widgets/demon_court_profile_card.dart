import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/demon_court_provider.dart';
import '../../domain/demon_court_models.dart';
import '../pages/demon_court_gallery_page.dart';
import 'demon_court_badge_artwork.dart';

/// Compact Demon Court rank showcase displayed in Profile with one-tap access
/// to the full 10-badge Demon Court gallery.
class DemonCourtProfileCard extends ConsumerWidget {
  const DemonCourtProfileCard({super.key});

  void _openGallery(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const DemonCourtGalleryPage()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final progressAsync = ref.watch(demonCourtProgressProvider);

    return progressAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (summary) {
        final rank = summary.currentRank;
        final rarityAccent = rank.rarity.accentFor(isDark: tokens.isDark);

        return Container(
          key: const ValueKey('profile-demon-court-card'),
          decoration: tokens.raisedDecoration(
            radius: AppTheme.radiusCard,
            emphasize: tokens.style.usesBentoFraming,
            accentEdgeColor: tokens.styleId == PulseInterfaceStyleId.flatDesign
                ? rarityAccent
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            child: InkWell(
              onTap: () => _openGallery(context),
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          padding: const EdgeInsets.all(3),
                          decoration: tokens.insetDecoration(radius: 14),
                          child: DemonCourtBadgeArtwork(
                            rank: rank,
                            assetSize: DemonCourtBadgeSize.s128,
                            dimension: 42,
                            unlocked: true,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      rank.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: tokens.ink,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: rarityAccent.withValues(
                                        alpha: 0.14,
                                      ),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      summary.isMaxRank
                                          ? 'MAX RANK'
                                          : rank.rarity.label,
                                      style: TextStyle(
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.w700,
                                        color: rarityAccent,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                'Level ${rank.level} · Tier ${rank.tier} · ${DemonCourtCatalog.formatExp(summary.lifetimeExp)} EXP',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: tokens.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.chevron_right_rounded,
                              color: tokens.muted,
                            ),
                            Text(
                              '${summary.unlockedCount}/10',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: tokens.muted,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: summary.progressFraction,
                        minHeight: 6,
                        backgroundColor: tokens.surfaceInset,
                        valueColor: AlwaysStoppedAnimation<Color>(rarityAccent),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          summary.isMaxRank
                              ? 'Abyssal Monarch · MAX RANK'
                              : '${DemonCourtCatalog.formatExp(summary.expRemaining)} EXP to ${summary.nextRank!.name}',
                          style: TextStyle(fontSize: 10.5, color: tokens.muted),
                        ),
                        Text(
                          'Badges',
                          style: TextStyle(
                            fontSize: 10.5,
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
        );
      },
    );
  }
}
