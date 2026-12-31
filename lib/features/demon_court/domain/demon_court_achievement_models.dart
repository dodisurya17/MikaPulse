import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';

enum DemonCourtAchievementCategory {
  records('records', 'Records'),
  savings('savings', 'Savings'),
  loans('loans', 'Loans'),
  quests('quests', 'Quests'),
  consistency('consistency', 'Consistency'),
  demonCourt('demon_court', 'Demon Court');

  const DemonCourtAchievementCategory(this.storageKey, this.label);

  final String storageKey;
  final String label;
}

/// Immutable centralized specification for a permanent Demon Court achievement.
@immutable
class DemonCourtAchievementDefinition {
  const DemonCourtAchievementDefinition({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.target,
    required this.rewardExp,
    required this.icon,
    this.isCosmeticOnly = false,
  });

  final String id;
  final String title;
  final String description;
  final DemonCourtAchievementCategory category;
  final int target;
  final int rewardExp;
  final IconData icon;
  final bool isCosmeticOnly;
}

/// Centralized catalog of all 13 permanent Demon Court achievements.
abstract final class DemonCourtAchievementCatalog {
  static const String firstLedgerId = 'first_ledger';
  static const String ledgerKeeperId = 'ledger_keeper';
  static const String masterArchivistId = 'master_archivist';
  static const String firstContributionId = 'first_contribution';
  static const String goalGuardianId = 'goal_guardian';
  static const String treasureKeeperId = 'treasure_keeper';
  static const String trustReturnedId = 'trust_returned';
  static const String questInitiateId = 'quest_initiate';
  static const String questVeteranId = 'quest_veteran';
  static const String steadyHandId = 'steady_hand';
  static const String ironResolveId = 'iron_resolve';
  static const String courtAscendantId = 'court_ascendant';
  static const String abyssalSovereignId = 'abyssal_sovereign';

  static const int treasureKeeperTargetRupiah = 10000000;

  static const List<DemonCourtAchievementDefinition> all =
      <DemonCourtAchievementDefinition>[
        // Record Keeping
        DemonCourtAchievementDefinition(
          id: firstLedgerId,
          title: 'First Ledger',
          description: 'Record your first valid eligible financial record.',
          category: DemonCourtAchievementCategory.records,
          target: 1,
          rewardExp: 25,
          icon: Icons.menu_book_rounded,
        ),
        DemonCourtAchievementDefinition(
          id: ledgerKeeperId,
          title: 'Ledger Keeper',
          description: 'Record 50 valid eligible financial records.',
          category: DemonCourtAchievementCategory.records,
          target: 50,
          rewardExp: 50,
          icon: Icons.library_books_rounded,
        ),
        DemonCourtAchievementDefinition(
          id: masterArchivistId,
          title: 'Master Archivist',
          description: 'Record 250 valid eligible financial records.',
          category: DemonCourtAchievementCategory.records,
          target: 250,
          rewardExp: 100,
          icon: Icons.auto_stories_rounded,
        ),
        // Savings
        DemonCourtAchievementDefinition(
          id: firstContributionId,
          title: 'First Contribution',
          description: 'Complete your first real Savings Wallet contribution.',
          category: DemonCourtAchievementCategory.savings,
          target: 1,
          rewardExp: 25,
          icon: Icons.savings_rounded,
        ),
        DemonCourtAchievementDefinition(
          id: goalGuardianId,
          title: 'Goal Guardian',
          description: 'Complete your first savings goal target.',
          category: DemonCourtAchievementCategory.savings,
          target: 1,
          rewardExp: 75,
          icon: Icons.flag_circle_rounded,
        ),
        DemonCourtAchievementDefinition(
          id: treasureKeeperId,
          title: 'Treasure Keeper',
          description:
              'Reach Rp 10.000.000 in combined actual Savings Wallet balances.',
          category: DemonCourtAchievementCategory.savings,
          target: treasureKeeperTargetRupiah,
          rewardExp: 100,
          icon: Icons.account_balance_rounded,
        ),
        // Loans
        DemonCourtAchievementDefinition(
          id: trustReturnedId,
          title: 'Trust Returned',
          description: 'Receive a fully settled loan repayment.',
          category: DemonCourtAchievementCategory.loans,
          target: 1,
          rewardExp: 50,
          icon: Icons.handshake_rounded,
        ),
        // Quests
        DemonCourtAchievementDefinition(
          id: questInitiateId,
          title: 'Quest Initiate',
          description: 'Complete 10 unique Demon Court quests.',
          category: DemonCourtAchievementCategory.quests,
          target: 10,
          rewardExp: 50,
          icon: Icons.task_alt_rounded,
        ),
        DemonCourtAchievementDefinition(
          id: questVeteranId,
          title: 'Quest Veteran',
          description: 'Complete 50 unique Demon Court quests.',
          category: DemonCourtAchievementCategory.quests,
          target: 50,
          rewardExp: 100,
          icon: Icons.military_tech_rounded,
        ),
        // Consistency / Streak
        DemonCourtAchievementDefinition(
          id: steadyHandId,
          title: 'Steady Hand',
          description: 'Reach a 7-day qualifying financial streak.',
          category: DemonCourtAchievementCategory.consistency,
          target: 7,
          rewardExp: 50,
          icon: Icons.local_fire_department_rounded,
        ),
        DemonCourtAchievementDefinition(
          id: ironResolveId,
          title: 'Iron Resolve',
          description: 'Reach a 30-day qualifying financial streak.',
          category: DemonCourtAchievementCategory.consistency,
          target: 30,
          rewardExp: 150,
          icon: Icons.whatshot_rounded,
        ),
        // Demon Court Progression (cosmetic only -> zero circular EXP)
        DemonCourtAchievementDefinition(
          id: courtAscendantId,
          title: 'Court Ascendant',
          description: 'Reach Archdemon rank (Level 8).',
          category: DemonCourtAchievementCategory.demonCourt,
          target: 8,
          rewardExp: 0,
          icon: Icons.shield_rounded,
          isCosmeticOnly: true,
        ),
        DemonCourtAchievementDefinition(
          id: abyssalSovereignId,
          title: 'Abyssal Sovereign',
          description: 'Reach Abyssal Monarch rank (Level 10).',
          category: DemonCourtAchievementCategory.demonCourt,
          target: 10,
          rewardExp: 0,
          icon: Icons.workspace_premium_rounded,
          isCosmeticOnly: true,
        ),
      ];

  static DemonCourtAchievementDefinition? byId(String id) {
    for (final item in all) {
      if (item.id == id) return item;
    }
    return null;
  }

  static String ledgerEventKeyFor(String achievementId) =>
      'achievement:$achievementId';
}

/// Runtime view combining centralized achievement definition with persisted
/// unlock status.
@immutable
class DemonCourtAchievementView {
  const DemonCourtAchievementView({
    required this.definition,
    required this.unlockedAt,
    required this.persistedProgress,
  });

  final DemonCourtAchievementDefinition definition;
  final DateTime? unlockedAt;
  final int persistedProgress;

  bool get isUnlocked => unlockedAt != null;
}

@immutable
class DemonCourtAchievementSummary {
  const DemonCourtAchievementSummary({
    required this.items,
    required this.unlockedById,
  });

  final List<DemonCourtAchievementView> items;
  final Map<String, DemonCourtAchievementEntry> unlockedById;

  int get unlockedCount => unlockedById.length;
  int get totalCount => items.length;

  bool isUnlocked(String achievementId) =>
      unlockedById.containsKey(achievementId);
}
