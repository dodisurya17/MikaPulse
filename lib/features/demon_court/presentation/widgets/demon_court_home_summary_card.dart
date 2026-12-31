import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/demon_court_provider.dart';
import '../../domain/demon_court_models.dart';
import '../../domain/demon_court_streak_models.dart';
import '../pages/demon_court_hub_page.dart';
import 'demon_court_badge_artwork.dart';

/// Compact single-card Demon Court summary for Home showing current streak,
/// daily quest progress, and next rank progress without crowding the dashboard.
class DemonCourtHomeSummaryCard extends ConsumerWidget {
  const DemonCourtHomeSummaryCard({super.key});

  void _openHub(BuildContext context) {
    Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const DemonCourtHubPage()));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final rankAsync = ref.watch(demonCourtProgressProvider);
    final questAsync = ref.watch(demonCourtQuestBoardProvider);
    final streakAsync = ref.watch(demonCourtStreakProvider);

    return rankAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (rankSummary) {
        final questBoard = questAsync.maybeWhen(
          data: (v) => v,
          orElse: () => null,
        );
        final streak = streakAsync.maybeWhen(
          data: (v) => v,
          orElse: () => null,
        );
        final rank = rankSummary.currentRank;
        final rarityAccent = rank.rarity.accentFor(isDark: tokens.isDark);
        final streakDays = streak?.currentStreak ?? 0;
        final streakLabel = switch (streak?.status) {
          DemonCourtStreakStatus.activeToday => '${streakDays}d streak',
          DemonCourtStreakStatus.awaitingToday => '${streakDays}d · due today',
          _ => '0d streak',
        };
        final questLabel = questBoard == null
            ? 'Quests'
            : '${questBoard.dailyCompletedCount}/${questBoard.dailyTotalCount} daily';

        return Container(
          key: const ValueKey('home-demon-court-summary-card'),
          decoration: tokens.raisedDecoration(
            radius: AppTheme.radiusCard,
            accentEdgeColor: tokens.styleId == PulseInterfaceStyleId.flatDesign
                ? rarityAccent
                : null,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            child: InkWell(
              onTap: () => _openHub(context),
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        DemonCourtBadgeArtwork(
                          rank: rank,
                          assetSize: DemonCourtBadgeSize.s128,
                          dimension: 34,
                          unlocked: true,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                rank.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: tokens.ink,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                rankSummary.isMaxRank
                                    ? 'MAX RANK · ${DemonCourtCatalog.formatExp(rankSummary.lifetimeExp)} EXP'
                                    : '${DemonCourtCatalog.formatExp(rankSummary.expRemaining)} EXP to ${rankSummary.nextRank!.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 10.5,
                                  color: tokens.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        _CompactPill(
                          icon: Icons.local_fire_department_rounded,
                          label: streakLabel,
                          color: streak?.qualifiedToday == true
                              ? tokens.warning
                              : tokens.secondary,
                          surface: streak?.qualifiedToday == true
                              ? tokens.warningSurface
                              : tokens.surfaceInset,
                        ),
                        const SizedBox(width: 6),
                        _CompactPill(
                          icon: Icons.task_alt_rounded,
                          label: questLabel,
                          color: tokens.primaryText,
                          surface: tokens.primarySurface,
                        ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: LinearProgressIndicator(
                        value: rankSummary.progressFraction,
                        minHeight: 5,
                        backgroundColor: tokens.surfaceInset,
                        valueColor: AlwaysStoppedAnimation<Color>(rarityAccent),
                      ),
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

class _CompactPill extends StatelessWidget {
  const _CompactPill({
    required this.icon,
    required this.label,
    required this.color,
    required this.surface,
  });

  final IconData icon;
  final String label;
  final Color color;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
