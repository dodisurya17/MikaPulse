import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';
import 'demon_court_achievement_models.dart';
import 'demon_court_models.dart';

/// Immutable cosmetic profile title definition unlocked via achievements,
/// streaks, quests, or Demon Court ranks.
@immutable
class DemonCourtTitleDefinition {
  const DemonCourtTitleDefinition({
    required this.id,
    required this.name,
    required this.requirementLabel,
    this.requiredAchievementId,
    this.requiredMinRankLevel,
    this.requiredBestStreakDays,
    this.requiredCompletedQuests,
  });

  final String id;
  final String name;
  final String requirementLabel;
  final String? requiredAchievementId;
  final int? requiredMinRankLevel;
  final int? requiredBestStreakDays;
  final int? requiredCompletedQuests;

  bool isUnlocked({
    required DemonCourtProgressSummary rankSummary,
    required DemonCourtAchievementSummary achievementSummary,
    required int bestStreak,
    required int totalCompletedQuests,
  }) {
    if (requiredAchievementId != null &&
        achievementSummary.isUnlocked(requiredAchievementId!)) {
      return true;
    }
    if (requiredMinRankLevel != null &&
        rankSummary.isRankUnlocked(requiredMinRankLevel!)) {
      return true;
    }
    if (requiredBestStreakDays != null &&
        bestStreak >= requiredBestStreakDays!) {
      return true;
    }
    if (requiredCompletedQuests != null &&
        totalCompletedQuests >= requiredCompletedQuests!) {
      return true;
    }
    return false;
  }
}

/// Lightweight Flutter-native cosmetic profile frame unlocked by Demon Court
/// rank progression.
@immutable
class DemonCourtFrameDefinition {
  const DemonCourtFrameDefinition({
    required this.id,
    required this.name,
    required this.requiredRankLevel,
    required this.requirementLabel,
    required this.primaryColor,
    required this.secondaryColor,
    required this.borderWidth,
  });

  final String id;
  final String name;
  final int requiredRankLevel;
  final String requirementLabel;
  final Color primaryColor;
  final Color secondaryColor;
  final double borderWidth;

  bool isUnlocked(DemonCourtProgressSummary rankSummary) =>
      rankSummary.isRankUnlocked(requiredRankLevel);
}

/// Centralized catalog of all 10 cosmetic titles and 4 Flutter-native frames.
abstract final class DemonCourtCosmeticCatalog {
  static const List<DemonCourtTitleDefinition>
  titles = <DemonCourtTitleDefinition>[
    DemonCourtTitleDefinition(
      id: 'ledger_initiate',
      name: 'Ledger Initiate',
      requirementLabel: 'Unlock First Ledger',
      requiredAchievementId: DemonCourtAchievementCatalog.firstLedgerId,
    ),
    DemonCourtTitleDefinition(
      id: 'master_archivist',
      name: 'Master Archivist',
      requirementLabel: 'Unlock Master Archivist achievement',
      requiredAchievementId: DemonCourtAchievementCatalog.masterArchivistId,
    ),
    DemonCourtTitleDefinition(
      id: 'keeper_of_gold',
      name: 'Keeper of Gold',
      requirementLabel: 'Unlock First Contribution',
      requiredAchievementId: DemonCourtAchievementCatalog.firstContributionId,
    ),
    DemonCourtTitleDefinition(
      id: 'goal_guardian',
      name: 'Goal Guardian',
      requirementLabel: 'Unlock Goal Guardian achievement',
      requiredAchievementId: DemonCourtAchievementCatalog.goalGuardianId,
    ),
    DemonCourtTitleDefinition(
      id: 'trust_returned',
      name: 'Trust Returned',
      requirementLabel: 'Unlock Trust Returned achievement',
      requiredAchievementId: DemonCourtAchievementCatalog.trustReturnedId,
    ),
    DemonCourtTitleDefinition(
      id: 'steady_hand',
      name: 'Steady Hand',
      requirementLabel: 'Reach a 7-day streak',
      requiredAchievementId: DemonCourtAchievementCatalog.steadyHandId,
      requiredBestStreakDays: 7,
    ),
    DemonCourtTitleDefinition(
      id: 'iron_resolve',
      name: 'Iron Resolve',
      requirementLabel: 'Reach a 30-day streak',
      requiredAchievementId: DemonCourtAchievementCatalog.ironResolveId,
      requiredBestStreakDays: 30,
    ),
    DemonCourtTitleDefinition(
      id: 'questbound',
      name: 'Questbound',
      requirementLabel: 'Complete 10 quests',
      requiredAchievementId: DemonCourtAchievementCatalog.questInitiateId,
      requiredCompletedQuests: 10,
    ),
    DemonCourtTitleDefinition(
      id: 'court_ascendant',
      name: 'Court Ascendant',
      requirementLabel: 'Reach Archdemon',
      requiredAchievementId: DemonCourtAchievementCatalog.courtAscendantId,
      requiredMinRankLevel: 8,
    ),
    DemonCourtTitleDefinition(
      id: 'abyssal_sovereign',
      name: 'Abyssal Sovereign',
      requirementLabel: 'Reach Abyssal Monarch',
      requiredAchievementId: DemonCourtAchievementCatalog.abyssalSovereignId,
      requiredMinRankLevel: 10,
    ),
  ];

  static const List<DemonCourtFrameDefinition> frames =
      <DemonCourtFrameDefinition>[
        DemonCourtFrameDefinition(
          id: 'ember',
          name: 'Ember Frame',
          requiredRankLevel: 3, // Hellion
          requirementLabel: 'Unlock Hellion (Level 3)',
          primaryColor: Color(0xFFEA7A36),
          secondaryColor: Color(0xFFF6C25B),
          borderWidth: 1.8,
        ),
        DemonCourtFrameDefinition(
          id: 'infernal',
          name: 'Infernal Frame',
          requiredRankLevel: 5, // Archfiend
          requirementLabel: 'Unlock Archfiend (Level 5)',
          primaryColor: Color(0xFF9B5DE5),
          secondaryColor: Color(0xFFD56BF5),
          borderWidth: 2.0,
        ),
        DemonCourtFrameDefinition(
          id: 'royal',
          name: 'Royal Frame',
          requiredRankLevel: 7, // Overlord
          requirementLabel: 'Unlock Overlord (Level 7)',
          primaryColor: Color(0xFFE5A93B),
          secondaryColor: Color(0xFFFFE082),
          borderWidth: 2.2,
        ),
        DemonCourtFrameDefinition(
          id: 'abyssal',
          name: 'Abyssal Frame',
          requiredRankLevel: 9, // Demon King
          requirementLabel: 'Unlock Demon King (Level 9)',
          primaryColor: Color(0xFFE54B65),
          secondaryColor: Color(0xFF709BFA),
          borderWidth: 2.4,
        ),
      ];

  static DemonCourtTitleDefinition? titleById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final item in titles) {
      if (item.id == id) return item;
    }
    return null;
  }

  static DemonCourtFrameDefinition? frameById(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final item in frames) {
      if (item.id == id) return item;
    }
    return null;
  }
}

/// Resolved profile cosmetic customization state validated against actual
/// unlocked achievements and ranks.
@immutable
class DemonCourtCosmeticOverview {
  const DemonCourtCosmeticOverview({
    required this.equippedTitle,
    required this.featuredAchievement,
    required this.selectedFrame,
    required this.unlockedTitleIds,
    required this.unlockedFrameIds,
  });

  final DemonCourtTitleDefinition? equippedTitle;
  final DemonCourtAchievementDefinition? featuredAchievement;
  final DemonCourtFrameDefinition? selectedFrame;
  final Set<String> unlockedTitleIds;
  final Set<String> unlockedFrameIds;

  bool isTitleUnlocked(String id) => unlockedTitleIds.contains(id);
  bool isFrameUnlocked(String id) => unlockedFrameIds.contains(id);

  static DemonCourtCosmeticOverview resolve({
    required DemonCourtProfileCosmeticEntry? stored,
    required DemonCourtProgressSummary rankSummary,
    required DemonCourtAchievementSummary achievementSummary,
    required int bestStreak,
    required int totalCompletedQuests,
  }) {
    final unlockedTitles = <String>{
      for (final title in DemonCourtCosmeticCatalog.titles)
        if (title.isUnlocked(
          rankSummary: rankSummary,
          achievementSummary: achievementSummary,
          bestStreak: bestStreak,
          totalCompletedQuests: totalCompletedQuests,
        ))
          title.id,
    };

    final unlockedFrames = <String>{
      for (final frame in DemonCourtCosmeticCatalog.frames)
        if (frame.isUnlocked(rankSummary)) frame.id,
    };

    final equippedTitle =
        stored?.equippedTitleId != null &&
            unlockedTitles.contains(stored!.equippedTitleId)
        ? DemonCourtCosmeticCatalog.titleById(stored.equippedTitleId)
        : null;

    final featuredAchievement =
        stored?.featuredAchievementId != null &&
            achievementSummary.isUnlocked(stored!.featuredAchievementId!)
        ? DemonCourtAchievementCatalog.byId(stored.featuredAchievementId!)
        : null;

    final selectedFrame =
        stored?.selectedFrameId != null &&
            unlockedFrames.contains(stored!.selectedFrameId)
        ? DemonCourtCosmeticCatalog.frameById(stored.selectedFrameId)
        : null;

    return DemonCourtCosmeticOverview(
      equippedTitle: equippedTitle,
      featuredAchievement: featuredAchievement,
      selectedFrame: selectedFrame,
      unlockedTitleIds: Set<String>.unmodifiable(unlockedTitles),
      unlockedFrameIds: Set<String>.unmodifiable(unlockedFrames),
    );
  }
}
