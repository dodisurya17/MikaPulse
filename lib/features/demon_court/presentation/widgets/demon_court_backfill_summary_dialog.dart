import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../data/demon_court_provider.dart';
import '../../domain/demon_court_models.dart';
import 'demon_court_badge_artwork.dart';

enum DemonCourtBackfillAction { dismiss, viewBadges }

/// Consolidated one-time catch-up presentation displayed after the historical
/// EXP backfill completes with positive rewards.
///
/// Replaces multi-popup spam with a single clear summary showing historical
/// EXP earned, rank jump, all newly unlocked badges, and next-rank progress.
class DemonCourtBackfillSummaryDialog extends ConsumerWidget {
  const DemonCourtBackfillSummaryDialog({super.key, required this.run});

  final DemonCourtBackfillRunEntry run;

  List<DemonCourtRank> _parseUnlockedRanks() {
    final csv = run.newlyUnlockedLevelsCsv.trim();
    if (csv.isEmpty) return const <DemonCourtRank>[];
    final ranks = <DemonCourtRank>[];
    for (final raw in csv.split(',')) {
      final level = int.tryParse(raw.trim());
      if (level != null && level >= 1 && level <= DemonCourtCatalog.maxLevel) {
        ranks.add(DemonCourtCatalog.byLevel(level));
      }
    }
    return ranks;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final previousRank = DemonCourtCatalog.byLevel(run.previousRankLevel);
    final newRank = DemonCourtCatalog.byLevel(run.newRankLevel);
    final rarityAccent = newRank.rarity.accentFor(isDark: tokens.isDark);
    final unlockedRanks = _parseUnlockedRanks();
    final progressSummary = ref
        .watch(demonCourtProgressProvider)
        .maybeWhen(data: (value) => value, orElse: () => null);
    final lifetimeExp = progressSummary?.lifetimeExp ?? run.finalLifetimeExp;
    final progressFraction =
        progressSummary?.progressFraction ??
        DemonCourtCalculator.calculateProgressFraction(
          lifetimeExp: lifetimeExp,
          currentRank: newRank,
          nextRank: newRank.isMaxRank
              ? null
              : DemonCourtCatalog.byLevel(newRank.level + 1),
        );
    final nextRank = newRank.isMaxRank
        ? null
        : DemonCourtCatalog.byLevel(newRank.level + 1);
    final expRemaining = nextRank == null
        ? 0
        : (nextRank.requiredExp - lifetimeExp).clamp(0, nextRank.requiredExp);

    return Dialog(
      key: const ValueKey('demon-court-backfill-summary-dialog'),
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Container(
          padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
          decoration: tokens.raisedDecoration(radius: 26, emphasize: true),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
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
                        'HISTORICAL REWARDS',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                          color: rarityAccent,
                        ),
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: 'Close',
                      visualDensity: VisualDensity.compact,
                      onPressed: () => Navigator.of(
                        context,
                      ).pop(DemonCourtBackfillAction.dismiss),
                      icon: Icon(Icons.close_rounded, color: tokens.muted),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                DemonCourtBadgeArtwork(
                  rank: newRank,
                  assetSize: DemonCourtBadgeSize.s256,
                  dimension: 92,
                  unlocked: true,
                ),
                const SizedBox(height: 8),
                Text(
                  'Your History Has Earned You Rewards!',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.incomeSurface,
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '+${run.historicalExpEarned} Historical EXP',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: tokens.income,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: tokens.insetDecoration(radius: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (previousRank.level != newRank.level) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Rank Upgrade',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: tokens.muted,
                              ),
                            ),
                            Flexible(
                              child: Text(
                                '${previousRank.name} → ${newRank.name}',
                                textAlign: TextAlign.right,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: rarityAccent,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ] else ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Current Rank',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: tokens.muted,
                              ),
                            ),
                            Text(
                              newRank.name,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: rarityAccent,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                      ],
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Lifetime EXP',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: tokens.muted,
                            ),
                          ),
                          Text(
                            '${DemonCourtCatalog.formatExp(lifetimeExp)} EXP',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: tokens.ink,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(99),
                        child: LinearProgressIndicator(
                          value: progressFraction,
                          minHeight: 6,
                          backgroundColor: tokens.surface,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            rarityAccent,
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        nextRank == null
                            ? 'MAX RANK achieved'
                            : '${DemonCourtCatalog.formatExp(expRemaining)} EXP to ${nextRank.name}',
                        style: TextStyle(fontSize: 11, color: tokens.muted),
                      ),
                    ],
                  ),
                ),
                if (unlockedRanks.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Unlocked Badges (${unlockedRanks.length})',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: tokens.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      for (final rank in unlockedRanks)
                        Container(
                          width: 78,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 8,
                          ),
                          decoration: tokens.insetDecoration(radius: 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              DemonCourtBadgeArtwork(
                                rank: rank,
                                assetSize: DemonCourtBadgeSize.s128,
                                dimension: 42,
                                unlocked: true,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                rank.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                  color: tokens.ink,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        key: const ValueKey('backfill-dismiss-button'),
                        onPressed: () => Navigator.of(
                          context,
                        ).pop(DemonCourtBackfillAction.dismiss),
                        child: const Text('Continue'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        key: const ValueKey('backfill-view-badges-button'),
                        onPressed: () => Navigator.of(
                          context,
                        ).pop(DemonCourtBackfillAction.viewBadges),
                        icon: const Icon(
                          Icons.workspace_premium_outlined,
                          size: 18,
                        ),
                        label: const Text('View Badges'),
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
  }
}
