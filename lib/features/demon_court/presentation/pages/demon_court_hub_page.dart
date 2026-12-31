import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../../profile/data/profile_provider.dart';
import '../../application/demon_court_share_service.dart';
import '../../data/demon_court_provider.dart';
import '../../domain/demon_court_achievement_models.dart';
import '../../domain/demon_court_cosmetic_models.dart';
import '../../domain/demon_court_models.dart';
import '../../domain/demon_court_quest_models.dart';
import '../../domain/demon_court_streak_models.dart';
import '../widgets/demon_court_badge_artwork.dart';
import 'demon_court_gallery_page.dart';

/// Unified Demon Court Hub accessible from Profile and Home without adding any
/// bottom navigation destination.
///
/// Organizes Quests + Financial Streak, Achievement Collection, 10 Rank Badges,
/// and Titles & Profile Customization cleanly into four tabs.
class DemonCourtHubPage extends StatefulWidget {
  const DemonCourtHubPage({super.key, this.initialTabIndex = 0});

  final int initialTabIndex;

  @override
  State<DemonCourtHubPage> createState() => _DemonCourtHubPageState();
}

class _DemonCourtHubPageState extends State<DemonCourtHubPage>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(
      length: 4,
      initialIndex: widget.initialTabIndex.clamp(0, 3),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text('Demon Court', style: tokens.sectionTitleStyle),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: false,
          labelColor: tokens.primaryText,
          unselectedLabelColor: tokens.muted,
          indicatorColor: tokens.primary,
          labelStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
          tabs: const <Tab>[
            Tab(text: 'Quests'),
            Tab(text: 'Achieve'),
            Tab(text: 'Badges'),
            Tab(text: 'Style'),
          ],
        ),
      ),
      body: PulseStyleBackdrop(
        child: TabBarView(
          controller: _tabController,
          children: const <Widget>[
            _QuestsAndStreakTab(),
            _AchievementsTab(),
            DemonCourtGalleryPage(embedded: true),
            _CustomizeTab(),
          ],
        ),
      ),
    );
  }
}

class _QuestsAndStreakTab extends ConsumerWidget {
  const _QuestsAndStreakTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final boardAsync = ref.watch(demonCourtQuestBoardProvider);
    final streakAsync = ref.watch(demonCourtStreakProvider);

    return boardAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => const Center(child: Text('Unable to load quests.')),
      data: (board) {
        final streak = streakAsync.maybeWhen(
          data: (v) => v,
          orElse: () => null,
        );
        return ListView(
          key: const PageStorageKey<String>('demon-court-quests-list'),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            if (streak != null) ...[
              _StreakCard(streak: streak),
              const SizedBox(height: 18),
            ],
            _SectionHeading(
              title: 'Daily Quests',
              trailing:
                  '${board.dailyCompletedCount}/${board.dailyTotalCount} · Resets daily',
            ),
            const SizedBox(height: 10),
            for (final quest in board.dailyQuests) ...[
              _QuestTile(quest: quest),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 10),
            _SectionHeading(
              title: 'Weekly Quests',
              trailing:
                  '${board.weeklyCompletedCount}/${board.weeklyTotalCount} · Resets Monday',
            ),
            const SizedBox(height: 10),
            for (final quest in board.weeklyQuests) ...[
              _QuestTile(quest: quest),
              const SizedBox(height: 10),
            ],
            const SizedBox(height: 6),
            Text(
              'Total quests completed: ${board.totalCompletedAllTime}',
              style: TextStyle(fontSize: 11, color: tokens.muted),
            ),
          ],
        );
      },
    );
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({required this.streak});

  final DemonCourtStreakSummary streak;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final statusText = switch (streak.status) {
      DemonCourtStreakStatus.activeToday => 'Qualified today',
      DemonCourtStreakStatus.awaitingToday =>
        'Active · awaiting today\'s activity',
      DemonCourtStreakStatus.inactive => 'Start with a financial activity',
    };
    final statusColor = switch (streak.status) {
      DemonCourtStreakStatus.activeToday => tokens.income,
      DemonCourtStreakStatus.awaitingToday => tokens.warning,
      DemonCourtStreakStatus.inactive => tokens.muted,
    };

    return Container(
      key: const ValueKey('demon-court-streak-card'),
      padding: const EdgeInsets.all(16),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusCard,
        emphasize: true,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: tokens.iconWellDecoration(
                  fill: tokens.warningSurface,
                  accentColor: tokens.warning,
                  radius: 14,
                ),
                child: Icon(
                  Icons.local_fire_department_rounded,
                  color: tokens.warning,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${streak.currentStreak}-Day Financial Streak',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: tokens.insetDecoration(radius: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      'Best',
                      style: TextStyle(fontSize: 9.5, color: tokens.muted),
                    ),
                    Text(
                      '${streak.bestStreak}d',
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                        color: tokens.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: streak.progressToNextMilestone,
              minHeight: 6,
              backgroundColor: tokens.surfaceInset,
              valueColor: AlwaysStoppedAnimation<Color>(tokens.warning),
            ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                streak.nextMilestone == null
                    ? 'All streak milestones achieved'
                    : 'Next milestone: ${streak.nextMilestone!.days} days',
                style: TextStyle(fontSize: 11, color: tokens.muted),
              ),
              if (streak.nextMilestone != null)
                Text(
                  '+${streak.nextMilestone!.rewardExp} EXP',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: tokens.warning,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _QuestTile extends StatelessWidget {
  const _QuestTile({required this.quest});

  final DemonCourtQuestView quest;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final done = quest.isCompleted;

    return Container(
      key: ValueKey('quest-tile-${quest.definition.id}'),
      padding: const EdgeInsets.all(14),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: tokens.iconWellDecoration(
                  fill: done ? tokens.incomeSurface : tokens.primarySurface,
                  accentColor: done ? tokens.income : tokens.primary,
                  radius: 12,
                ),
                child: Icon(
                  done ? Icons.check_rounded : quest.definition.icon,
                  color: done ? tokens.income : tokens.primaryText,
                  size: 20,
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quest.definition.title,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      quest.definition.description,
                      style: TextStyle(fontSize: 11, color: tokens.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: done ? tokens.incomeSurface : tokens.primarySurface,
                  borderRadius: BorderRadius.circular(99),
                ),
                child: Text(
                  quest.isClaimed ? 'Claimed' : '+${quest.rewardExp} EXP',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: done ? tokens.income : tokens.primaryText,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              value: quest.progressFraction,
              minHeight: 5,
              backgroundColor: tokens.surfaceInset,
              valueColor: AlwaysStoppedAnimation<Color>(
                done ? tokens.income : tokens.primary,
              ),
            ),
          ),
          const SizedBox(height: 5),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Progress: ${quest.progress} / ${quest.target}',
                style: TextStyle(fontSize: 10.5, color: tokens.muted),
              ),
              Text(
                done ? 'Completed' : 'Reward: +${quest.rewardExp} EXP',
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: done ? tokens.income : tokens.secondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AchievementsTab extends ConsumerStatefulWidget {
  const _AchievementsTab();

  @override
  ConsumerState<_AchievementsTab> createState() => _AchievementsTabState();
}

class _AchievementsTabState extends ConsumerState<_AchievementsTab> {
  DemonCourtAchievementCategory? _selectedCategory;

  Future<void> _shareAchievement(
    BuildContext context,
    DemonCourtAchievementView view,
  ) async {
    if (!view.isUnlocked || view.unlockedAt == null) return;
    try {
      final profile = ref
          .read(appProfileProvider)
          .maybeWhen(data: (p) => p, orElse: () => null);
      final cosmetics = ref
          .read(demonCourtCosmeticsProvider)
          .maybeWhen(data: (c) => c, orElse: () => null);
      await ref
          .read(demonCourtShareServiceProvider)
          .shareAchievement(
            context,
            achievement: view.definition,
            unlockedAt: view.unlockedAt!,
            displayName: profile?.displayName,
            equippedTitle: cosmetics?.equippedTitle?.name,
          );
    } catch (_) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        'Could not share achievement.',
        isError: true,
        title: 'Share failed',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final achAsync = ref.watch(demonCourtAchievementsProvider);

    return achAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) =>
          const Center(child: Text('Unable to load achievements.')),
      data: (summary) {
        final filtered = _selectedCategory == null
            ? summary.items
            : summary.items
                  .where((i) => i.definition.category == _selectedCategory)
                  .toList(growable: false);

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Achievements',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: tokens.ink,
                    ),
                  ),
                  Text(
                    '${summary.unlockedCount}/${summary.totalCount} unlocked',
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: tokens.primaryText,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                children: [
                  _CategoryChip(
                    label: 'All',
                    selected: _selectedCategory == null,
                    onTap: () => setState(() => _selectedCategory = null),
                  ),
                  for (final cat in DemonCourtAchievementCategory.values) ...[
                    const SizedBox(width: 8),
                    _CategoryChip(
                      label: cat.label,
                      selected: _selectedCategory == cat,
                      onTap: () => setState(() => _selectedCategory = cat),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.separated(
                key: const PageStorageKey<String>('demon-court-achievements'),
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
                itemCount: filtered.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final view = filtered[index];
                  return RepaintBoundary(
                    child: _AchievementTile(
                      view: view,
                      onShare: view.isUnlocked
                          ? () => _shareAchievement(context, view)
                          : null,
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.view, this.onShare});

  final DemonCourtAchievementView view;
  final VoidCallback? onShare;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final def = view.definition;
    final unlocked = view.isUnlocked;
    final dateText = view.unlockedAt == null
        ? null
        : DateFormat('dd MMM yyyy').format(view.unlockedAt!.toLocal());

    return Container(
      key: ValueKey('achievement-tile-${def.id}'),
      padding: const EdgeInsets.all(14),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusCard,
        emphasize: unlocked,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: tokens.iconWellDecoration(
              fill: unlocked ? tokens.primarySurface : tokens.surfaceInset,
              accentColor: unlocked ? tokens.primary : tokens.muted,
              radius: 14,
            ),
            child: Icon(
              def.icon,
              size: 22,
              color: unlocked ? tokens.primaryText : tokens.muted,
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
                        def.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: unlocked ? tokens.ink : tokens.muted,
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
                        color: unlocked
                            ? tokens.incomeSurface
                            : tokens.surfaceInset,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        def.isCosmeticOnly
                            ? 'Cosmetic'
                            : '+${def.rewardExp} EXP',
                        style: TextStyle(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w700,
                          color: unlocked ? tokens.income : tokens.muted,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  def.description,
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
                const SizedBox(height: 4),
                Text(
                  unlocked
                      ? 'Unlocked · $dateText'
                      : 'Locked · ${def.category.label}',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: unlocked ? tokens.primaryText : tokens.muted,
                  ),
                ),
              ],
            ),
          ),
          if (onShare != null)
            IconButton(
              tooltip: 'Share achievement',
              onPressed: onShare,
              icon: Icon(
                Icons.share_outlined,
                size: 19,
                color: tokens.primaryText,
              ),
            ),
        ],
      ),
    );
  }
}

class _CustomizeTab extends ConsumerWidget {
  const _CustomizeTab();

  Future<void> _updateCosmetics(
    BuildContext context,
    WidgetRef ref, {
    required String? titleId,
    required String? featuredId,
    required String? frameId,
  }) async {
    try {
      await ref
          .read(demonCourtRepositoryProvider)
          .saveCosmetics(
            equippedTitleId: titleId,
            featuredAchievementId: featuredId,
            selectedFrameId: frameId,
          );
      if (!context.mounted) return;
      PulseToast.show(
        context,
        'Profile customization updated.',
        title: 'Saved',
      );
    } catch (error) {
      if (!context.mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Bad state: ', ''),
        isError: true,
        title: 'Locked item',
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final rankAsync = ref.watch(demonCourtProgressProvider);
    final achAsync = ref.watch(demonCourtAchievementsProvider);
    final cosmeticsAsync = ref.watch(demonCourtCosmeticsProvider);
    final profile = ref
        .watch(appProfileProvider)
        .maybeWhen(data: (p) => p, orElse: () => null);

    return cosmeticsAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) =>
          const Center(child: Text('Unable to load customization.')),
      data: (cosmetics) {
        final rankSummary = rankAsync.maybeWhen(
          data: (v) => v,
          orElse: () => null,
        );
        final achSummary = achAsync.maybeWhen(
          data: (v) => v,
          orElse: () => null,
        );
        if (rankSummary == null || achSummary == null) {
          return const Center(child: CircularProgressIndicator());
        }

        final activeTitleId = cosmetics.equippedTitle?.id;
        final activeFeaturedId = cosmetics.featuredAchievement?.id;
        final activeFrameId = cosmetics.selectedFrame?.id;
        final displayName = (profile?.displayName.trim().isNotEmpty ?? false)
            ? profile!.displayName.trim()
            : 'PULSE Member';

        final unlockedAchievements = achSummary.items
            .where((a) => a.isUnlocked)
            .toList(growable: false);

        return ListView(
          key: const PageStorageKey<String>('demon-court-customize-list'),
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
          children: [
            // Live privacy-safe Profile preview card.
            _CosmeticPreviewCard(
              displayName: displayName,
              rankSummary: rankSummary,
              cosmetics: cosmetics,
            ),
            const SizedBox(height: 20),

            // Profile Frames
            const _SectionHeading(
              title: 'Profile Frames',
              trailing: 'Rank unlocks',
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _SelectableCosmeticChip(
                  key: const ValueKey('frame-option-none'),
                  label: 'Default',
                  unlocked: true,
                  selected: activeFrameId == null,
                  onTap: () => _updateCosmetics(
                    context,
                    ref,
                    titleId: activeTitleId,
                    featuredId: activeFeaturedId,
                    frameId: null,
                  ),
                ),
                for (final frame in DemonCourtCosmeticCatalog.frames)
                  _SelectableCosmeticChip(
                    key: ValueKey('frame-option-${frame.id}'),
                    label: frame.name,
                    subtitle: cosmetics.isFrameUnlocked(frame.id)
                        ? null
                        : frame.requirementLabel,
                    accentColor: frame.primaryColor,
                    unlocked: cosmetics.isFrameUnlocked(frame.id),
                    selected: activeFrameId == frame.id,
                    onTap: cosmetics.isFrameUnlocked(frame.id)
                        ? () => _updateCosmetics(
                            context,
                            ref,
                            titleId: activeTitleId,
                            featuredId: activeFeaturedId,
                            frameId: frame.id,
                          )
                        : null,
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Featured Achievement
            const _SectionHeading(
              title: 'Featured Achievement',
              trailing: 'Shown on Profile',
            ),
            const SizedBox(height: 10),
            if (unlockedAchievements.isEmpty)
              Text(
                'Unlock achievements to feature one on your Profile.',
                style: TextStyle(fontSize: 11.5, color: tokens.muted),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _SelectableCosmeticChip(
                    key: const ValueKey('featured-option-none'),
                    label: 'None',
                    unlocked: true,
                    selected: activeFeaturedId == null,
                    onTap: () => _updateCosmetics(
                      context,
                      ref,
                      titleId: activeTitleId,
                      featuredId: null,
                      frameId: activeFrameId,
                    ),
                  ),
                  for (final item in unlockedAchievements)
                    _SelectableCosmeticChip(
                      key: ValueKey('featured-option-${item.definition.id}'),
                      label: item.definition.title,
                      unlocked: true,
                      selected: activeFeaturedId == item.definition.id,
                      onTap: () => _updateCosmetics(
                        context,
                        ref,
                        titleId: activeTitleId,
                        featuredId: item.definition.id,
                        frameId: activeFrameId,
                      ),
                    ),
                ],
              ),
            const SizedBox(height: 20),

            // Titles Catalogue (10 titles)
            _SectionHeading(
              title: 'Titles',
              trailing:
                  '${cosmetics.unlockedTitleIds.length}/${DemonCourtCosmeticCatalog.titles.length} unlocked',
            ),
            const SizedBox(height: 10),
            if (activeTitleId != null) ...[
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () => _updateCosmetics(
                    context,
                    ref,
                    titleId: null,
                    featuredId: activeFeaturedId,
                    frameId: activeFrameId,
                  ),
                  child: const Text('Remove equipped title'),
                ),
              ),
            ],
            for (final title in DemonCourtCosmeticCatalog.titles) ...[
              _TitleSelectionTile(
                title: title,
                unlocked: cosmetics.isTitleUnlocked(title.id),
                equipped: activeTitleId == title.id,
                onTap: cosmetics.isTitleUnlocked(title.id)
                    ? () => _updateCosmetics(
                        context,
                        ref,
                        titleId: title.id,
                        featuredId: activeFeaturedId,
                        frameId: activeFrameId,
                      )
                    : null,
              ),
              const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}

class _CosmeticPreviewCard extends StatelessWidget {
  const _CosmeticPreviewCard({
    required this.displayName,
    required this.rankSummary,
    required this.cosmetics,
  });

  final String displayName;
  final DemonCourtProgressSummary rankSummary;
  final DemonCourtCosmeticOverview cosmetics;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final rank = rankSummary.currentRank;
    final frame = cosmetics.selectedFrame;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: frame == null
          ? tokens.raisedDecoration(radius: AppTheme.radiusCard)
          : BoxDecoration(
              color: tokens.surface,
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              border: Border.all(
                color: frame.primaryColor,
                width: frame.borderWidth,
              ),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: frame.primaryColor.withValues(alpha: 0.22),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
      child: Row(
        children: [
          DemonCourtBadgeArtwork(
            rank: rank,
            assetSize: DemonCourtBadgeSize.s128,
            dimension: 52,
            unlocked: true,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${rank.name} · Level ${rank.level} · ${DemonCourtCatalog.formatExp(rankSummary.lifetimeExp)} EXP',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
                if (cosmetics.equippedTitle != null ||
                    cosmetics.featuredAchievement != null) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      if (cosmetics.equippedTitle != null)
                        _TinyBadge(
                          label: '« ${cosmetics.equippedTitle!.name} »',
                          color: frame?.primaryColor ?? tokens.primaryText,
                          surface: (frame?.primaryColor ?? tokens.primary)
                              .withValues(alpha: 0.14),
                        ),
                      if (cosmetics.featuredAchievement != null)
                        _TinyBadge(
                          label: cosmetics.featuredAchievement!.title,
                          color: tokens.secondary,
                          surface: tokens.surfaceInset,
                        ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TitleSelectionTile extends StatelessWidget {
  const _TitleSelectionTile({
    required this.title,
    required this.unlocked,
    required this.equipped,
    this.onTap,
  });

  final DemonCourtTitleDefinition title;
  final bool unlocked;
  final bool equipped;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return Container(
      key: ValueKey('title-option-${title.id}'),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusControl,
        emphasize: equipped,
      ),
      child: Material(
        type: MaterialType.transparency,
        borderRadius: BorderRadius.circular(AppTheme.radiusControl),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppTheme.radiusControl),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
            child: Row(
              children: [
                Icon(
                  equipped
                      ? Icons.check_circle_rounded
                      : (unlocked ? Icons.badge_outlined : Icons.lock_outline),
                  size: 18,
                  color: equipped
                      ? tokens.income
                      : (unlocked ? tokens.primaryText : tokens.muted),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title.name,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: unlocked ? tokens.ink : tokens.muted,
                        ),
                      ),
                      Text(
                        title.requirementLabel,
                        style: TextStyle(fontSize: 10.5, color: tokens.muted),
                      ),
                    ],
                  ),
                ),
                Text(
                  equipped ? 'Equipped' : (unlocked ? 'Equip' : 'Locked'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: equipped
                        ? tokens.income
                        : (unlocked ? tokens.primaryText : tokens.muted),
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

class _SelectableCosmeticChip extends StatelessWidget {
  const _SelectableCosmeticChip({
    super.key,
    required this.label,
    required this.unlocked,
    required this.selected,
    this.subtitle,
    this.accentColor,
    this.onTap,
  });

  final String label;
  final String? subtitle;
  final Color? accentColor;
  final bool unlocked;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final activeAccent = accentColor ?? tokens.primary;

    return Material(
      type: MaterialType.transparency,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
          decoration: BoxDecoration(
            color: selected
                ? activeAccent.withValues(alpha: 0.16)
                : tokens.surfaceInset,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? activeAccent
                  : (unlocked ? tokens.line : Colors.transparent),
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (!unlocked) ...[
                Icon(Icons.lock_outline, size: 13, color: tokens.muted),
                const SizedBox(width: 5),
              ],
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: unlocked ? tokens.ink : tokens.muted,
                    ),
                  ),
                  if (subtitle != null)
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 9.5, color: tokens.muted),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? tokens.primary : tokens.surfaceInset,
          borderRadius: BorderRadius.circular(99),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: selected ? tokens.onPrimary : tokens.secondary,
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  const _SectionHeading({required this.title, required this.trailing});

  final String title;
  final String trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: tokens.ink,
          ),
        ),
        Text(trailing, style: TextStyle(fontSize: 11, color: tokens.muted)),
      ],
    );
  }
}

class _TinyBadge extends StatelessWidget {
  const _TinyBadge({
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
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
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
