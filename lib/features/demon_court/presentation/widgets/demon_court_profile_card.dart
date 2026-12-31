import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/demon_court_provider.dart';
import '../../domain/demon_court_models.dart';
import '../pages/demon_court_hub_page.dart';
import 'demon_court_badge_artwork.dart';

/// Compact Demon Court rank, equipped title, featured achievement, cosmetic
/// frame, and streak showcase displayed on Profile.
///
/// Opens the full [DemonCourtHubPage] (Quests, Achievements, Badges, Style).
class DemonCourtProfileCard extends ConsumerWidget {
  const DemonCourtProfileCard({super.key});

  void _openHub(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const DemonCourtHubPage()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final progressAsync = ref.watch(demonCourtProgressProvider);
    final cosmetics = ref
        .watch(demonCourtCosmeticsProvider)
        .maybeWhen(data: (v) => v, orElse: () => null);
    final streak = ref
        .watch(demonCourtStreakProvider)
        .maybeWhen(data: (v) => v, orElse: () => null);

    return progressAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (summary) {
        final rank = summary.currentRank;
        final rarityAccent = rank.rarity.accentFor(isDark: tokens.isDark);
        final frame = cosmetics?.selectedFrame;
        final equippedTitle = cosmetics?.equippedTitle;
        final featuredAchievement = cosmetics?.featuredAchievement;

        final BoxDecoration cardDecoration = frame != null
            ? BoxDecoration(
                color: tokens.surface,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                border: Border.all(
                  color: frame.primaryColor,
                  width: frame.borderWidth,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: frame.primaryColor.withValues(alpha: 0.2),
                    blurRadius: 10,
                    offset: const Offset(0, 3),
                  ),
                ],
              )
            : tokens.raisedDecoration(
                radius: AppTheme.radiusCard,
                emphasize: tokens.style.usesBentoFraming,
                accentEdgeColor:
                    tokens.styleId == PulseInterfaceStyleId.flatDesign
                    ? rarityAccent
                    : null,
              );

        return Container(
          key: const ValueKey('profile-demon-court-card'),
          decoration: cardDecoration,
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            child: InkWell(
              onTap: () => _openHub(context),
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
                              if (equippedTitle != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  '« ${equippedTitle.name} »',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color:
                                        frame?.primaryColor ??
                                        tokens.primaryText,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 2),
                              Text(
                                'Level ${rank.level} · Tier ${rank.tier} · ${DemonCourtCatalog.formatExp(summary.lifetimeExp)} EXP',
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
                    const SizedBox(height: 10),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: summary.progressFraction,
                        minHeight: 5,
                        backgroundColor: tokens.surfaceInset,
                        valueColor: AlwaysStoppedAnimation<Color>(rarityAccent),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            summary.isMaxRank
                                ? 'Abyssal Monarch · MAX RANK'
                                : '${DemonCourtCatalog.formatExp(summary.expRemaining)} EXP to ${summary.nextRank!.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 10.5,
                              color: tokens.muted,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (featuredAchievement != null) ...[
                          Icon(
                            featuredAchievement.icon,
                            size: 12,
                            color: tokens.primaryText,
                          ),
                          const SizedBox(width: 4),
                        ],
                        if (streak != null && streak.currentStreak > 0) ...[
                          Icon(
                            Icons.local_fire_department_rounded,
                            size: 12,
                            color: tokens.warning,
                          ),
                          Text(
                            '${streak.currentStreak}d · ',
                            style: TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: tokens.warning,
                            ),
                          ),
                        ],
                        Text(
                          'Demon Court',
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
