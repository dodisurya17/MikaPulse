import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';

/// Badge rarity classification for the Demon Court hierarchy.
enum DemonCourtRarity {
  common('Common', Color(0xFF7D8FA6), Color(0xFF53647A)),
  rare('Rare', Color(0xFF3A86FF), Color(0xFF1D64D8)),
  epic('Epic', Color(0xFF9B5DE5), Color(0xFF7638C2)),
  legendary('Legendary', Color(0xFFE5A93B), Color(0xFFC28312)),
  mythic('Mythic', Color(0xFFE54B65), Color(0xFFC12744));

  const DemonCourtRarity(this.label, this.darkAccent, this.lightAccent);

  final String label;
  final Color darkAccent;
  final Color lightAccent;

  Color accentFor({required bool isDark}) => isDark ? darkAccent : lightAccent;
}

/// Export sizes available in `assets/images/demon_court/`.
enum DemonCourtBadgeSize {
  /// Compact indicators, profile avatar pills, and list chips.
  s128('128'),

  /// Gallery grid cards and rank showcase cards.
  s256('256'),

  /// Detail views, Level-Up celebration popup, and 1080x1350 share cards.
  s512('512');

  const DemonCourtBadgeSize(this.folder);

  final String folder;
}

/// Immutable definition of one Demon Court rank and its badge metadata.
@immutable
class DemonCourtRank {
  const DemonCourtRank({
    required this.level,
    required this.slug,
    required this.name,
    required this.rarity,
    required this.tier,
    required this.requiredExp,
    required this.badgeFile,
    required this.description,
  });

  final int level;
  final String slug;
  final String name;
  final DemonCourtRarity rarity;
  final int tier;
  final int requiredExp;
  final String badgeFile;
  final String description;

  bool get isMaxRank => level == DemonCourtCatalog.maxLevel;

  String assetPath(DemonCourtBadgeSize size) =>
      'assets/images/demon_court/${size.folder}/$badgeFile';
}

/// Centralized, immutable catalog of all ten Demon Court ranks and EXP policy
/// constants. All screens, services, and tests must read rank metadata here.
abstract final class DemonCourtCatalog {
  static const int fixedNonIncomeExp = 10;
  static const int maxLevel = 10;
  static final NumberFormat _expNumberFormat = NumberFormat('#,##0', 'en_US');

  /// Formats EXP totals consistently with thousands separators (e.g. `38,000`).
  static String formatExp(int exp) => _expNumberFormat.format(exp);

  static const List<DemonCourtRank> ranks = <DemonCourtRank>[
    DemonCourtRank(
      level: 1,
      slug: 'imp',
      name: 'Imp',
      rarity: DemonCourtRarity.common,
      tier: 10,
      requiredExp: 0,
      badgeFile: '01_imp.png',
      description:
          'A mischievous ember-born familiar; the first mark of the Demon Court.',
    ),
    DemonCourtRank(
      level: 2,
      slug: 'fiend',
      name: 'Fiend',
      rarity: DemonCourtRarity.common,
      tier: 9,
      requiredExp: 500,
      badgeFile: '02_fiend.png',
      description:
          'A sharpened infernal visage, proving consistent discipline.',
    ),
    DemonCourtRank(
      level: 3,
      slug: 'hellion',
      name: 'Hellion',
      rarity: DemonCourtRarity.rare,
      tier: 8,
      requiredExp: 1500,
      badgeFile: '03_hellion.png',
      description: 'A flame-forged crest awakened by growing experience.',
    ),
    DemonCourtRank(
      level: 4,
      slug: 'baron_of_embers',
      name: 'Baron of Embers',
      rarity: DemonCourtRarity.rare,
      tier: 7,
      requiredExp: 3000,
      badgeFile: '04_baron_of_embers.png',
      description: 'A noble infernal helm crowned with ember-gold.',
    ),
    DemonCourtRank(
      level: 5,
      slug: 'archfiend',
      name: 'Archfiend',
      rarity: DemonCourtRarity.epic,
      tier: 6,
      requiredExp: 5500,
      badgeFile: '05_archfiend.png',
      description: 'A violet sovereign mask, strengthened by mastery.',
    ),
    DemonCourtRank(
      level: 6,
      slug: 'infernal_duke',
      name: 'Infernal Duke',
      rarity: DemonCourtRarity.epic,
      tier: 5,
      requiredExp: 9000,
      badgeFile: '06_infernal_duke.png',
      description: 'A silver-violet ducal crest of controlled infernal power.',
    ),
    DemonCourtRank(
      level: 7,
      slug: 'overlord',
      name: 'Overlord',
      rarity: DemonCourtRarity.legendary,
      tier: 4,
      requiredExp: 14000,
      badgeFile: '07_overlord.png',
      description: 'A gold-crowned ruler of the lower courts.',
    ),
    DemonCourtRank(
      level: 8,
      slug: 'archdemon',
      name: 'Archdemon',
      rarity: DemonCourtRarity.legendary,
      tier: 3,
      requiredExp: 20000,
      badgeFile: '08_archdemon.png',
      description: 'An ancient horned monarch crowned in pale flame.',
    ),
    DemonCourtRank(
      level: 9,
      slug: 'demon_king',
      name: 'Demon King',
      rarity: DemonCourtRarity.mythic,
      tier: 2,
      requiredExp: 28000,
      badgeFile: '09_demon_king.png',
      description: 'A crimson sovereign whose authority commands the court.',
    ),
    DemonCourtRank(
      level: 10,
      slug: 'abyssal_monarch',
      name: 'Abyssal Monarch',
      rarity: DemonCourtRarity.mythic,
      tier: 1,
      requiredExp: 38000,
      badgeFile: '10_abyssal_monarch.png',
      description: 'The ultimate abyssal crown, reserved for the highest rank.',
    ),
  ];

  static DemonCourtRank byLevel(int level) {
    final clamped = level.clamp(1, maxLevel);
    return ranks[clamped - 1];
  }

  static DemonCourtRank? bySlug(String slug) {
    for (final rank in ranks) {
      if (rank.slug == slug) return rank;
    }
    return null;
  }
}

/// Result of executing an EXP award or compensating adjustment inside a DB
/// transaction.
@immutable
class DemonCourtExpOutcome {
  const DemonCourtExpOutcome({
    required this.awardedExp,
    required this.rewardCategory,
    required this.lifetimeExpAfter,
    this.monthlyEligibleIncome,
    this.monthlyTargetExp,
    this.newlyUnlockedRanks = const <DemonCourtRank>[],
  });

  static const DemonCourtExpOutcome none = DemonCourtExpOutcome(
    awardedExp: 0,
    rewardCategory: 'none',
    lifetimeExpAfter: 0,
  );

  final int awardedExp;
  final String rewardCategory;
  final int lifetimeExpAfter;
  final int? monthlyEligibleIncome;
  final int? monthlyTargetExp;
  final List<DemonCourtRank> newlyUnlockedRanks;

  bool get hasPositiveReward => awardedExp > 0;
  bool get hasRankUnlock => newlyUnlockedRanks.isNotEmpty;
  bool get isIncomeReward => rewardCategory == 'monthly_income_progressive';
}

/// Complete derived Demon Court progression snapshot shared across Profile,
/// Badge Collection, and celebration surfaces.
@immutable
class DemonCourtProgressSummary {
  const DemonCourtProgressSummary({
    required this.lifetimeExp,
    required this.currentRank,
    required this.nextRank,
    required this.currentRankThreshold,
    required this.nextRankThreshold,
    required this.expRemaining,
    required this.progressFraction,
    required this.currentMonthKey,
    required this.currentMonthEligibleIncome,
    required this.currentMonthIncomeExp,
    required this.unlocksByLevel,
    required this.pendingPopupUnlocks,
  });

  final int lifetimeExp;
  final DemonCourtRank currentRank;
  final DemonCourtRank? nextRank;
  final int currentRankThreshold;
  final int? nextRankThreshold;
  final int expRemaining;
  final double progressFraction;
  final String currentMonthKey;
  final int currentMonthEligibleIncome;
  final int currentMonthIncomeExp;
  final Map<int, DemonCourtBadgeUnlockEntry> unlocksByLevel;
  final List<DemonCourtBadgeUnlockEntry> pendingPopupUnlocks;

  bool get isMaxRank => nextRank == null;

  int get unlockedCount {
    var count = 0;
    for (final rank in DemonCourtCatalog.ranks) {
      if (isRankUnlocked(rank.level)) count++;
    }
    return count;
  }

  /// Whether [level] is currently unlocked under the active Demon Court EXP
  /// thresholds.
  ///
  /// Preserves unlocks earned at or above the current threshold even if later
  /// financial corrections reduce EXP, while distinguishing legacy-threshold
  /// audit records (`unlockedAtExp < requiredExp`) from active rank unlocks.
  bool isRankUnlocked(int level) {
    if (level == 1) return true;
    final rank = DemonCourtCatalog.byLevel(level);
    if (lifetimeExp >= rank.requiredExp) return true;
    final entry = unlocksByLevel[level];
    if (entry == null) return false;
    return entry.unlockedAtExp >= rank.requiredExp;
  }

  /// Whether an audit unlock row exists for [level] from an earlier lower EXP
  /// threshold scale, even though [level] is not yet reached under the active
  /// long-term thresholds.
  bool hasLegacyThresholdUnlock(int level) {
    if (isRankUnlocked(level)) return false;
    return unlocksByLevel.containsKey(level);
  }

  /// Preserved audit unlock entry for [level] (including legacy-threshold
  /// unlocks).
  DemonCourtBadgeUnlockEntry? unlockAuditFor(int level) =>
      unlocksByLevel[level];

  DateTime? unlockedAtFor(int level) =>
      isRankUnlocked(level) ? unlocksByLevel[level]?.unlockedAt : null;
}

/// Pure, deterministic domain calculator for progressive monthly income EXP
/// and Demon Court rank progression.
abstract final class DemonCourtCalculator {
  /// Tiny floating-point epsilon guarding exact integer log10 boundaries
  /// (e.g., `log10(10)` represented as `0.9999999999999999`).
  static const double _boundaryEpsilon = 1e-12;

  /// Formats a timestamp into a local calendar month key (`YYYY-MM`).
  static String formatLocalMonthKey(DateTime timestamp) {
    final local = timestamp.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    return '${local.year}-$month';
  }

  /// Calculates progressive monthly income EXP from cumulative monthly eligible
  /// ordinary income in IDR:
  ///
  /// ```text
  /// If monthlyEligibleIncome <= 0: 0
  /// Else: floor(10 + 20 * log10(1 + monthlyEligibleIncome / 100000))
  /// ```
  static int calculateMonthlyIncomeExp(int monthlyEligibleIncome) {
    if (monthlyEligibleIncome <= 0) return 0;
    final ratio = 1.0 + (monthlyEligibleIncome / 100000.0);
    final raw = 10.0 + (20.0 * (math.log(ratio) / math.ln10));
    return (raw + _boundaryEpsilon).floor();
  }

  /// Calculates incremental EXP to award given a new monthly income total and
  /// the previously granted net monthly EXP.
  static int calculateMonthlyIncomeDelta({
    required int newMonthlyEligibleIncome,
    required int previouslyGrantedMonthlyExp,
  }) {
    final target = calculateMonthlyIncomeExp(newMonthlyEligibleIncome);
    return target - previouslyGrantedMonthlyExp;
  }

  /// Clamps raw ledger sum so displayed/effective lifetime EXP never drops
  /// below zero.
  static int clampLifetimeExp(int rawExp) => rawExp < 0 ? 0 : rawExp;

  /// Resolves the highest Demon Court rank whose threshold is <= [lifetimeExp].
  static DemonCourtRank resolveRankForExp(int lifetimeExp) {
    final effective = clampLifetimeExp(lifetimeExp);
    var resolved = DemonCourtCatalog.ranks.first;
    for (final rank in DemonCourtCatalog.ranks) {
      if (effective >= rank.requiredExp) {
        resolved = rank;
      } else {
        break;
      }
    }
    return resolved;
  }

  /// Returns all ranks whose threshold is <= [lifetimeExp], ordered from
  /// lowest level to highest level.
  static List<DemonCourtRank> ranksEligibleForExp(int lifetimeExp) {
    final effective = clampLifetimeExp(lifetimeExp);
    return DemonCourtCatalog.ranks
        .where((rank) => effective >= rank.requiredExp)
        .toList(growable: false);
  }

  /// Computes normalized visual progress in `[0.0, 1.0]` toward [nextRank].
  static double calculateProgressFraction({
    required int lifetimeExp,
    required DemonCourtRank currentRank,
    required DemonCourtRank? nextRank,
  }) {
    if (nextRank == null) return 1.0;
    final span = nextRank.requiredExp - currentRank.requiredExp;
    if (span <= 0) return 1.0;
    final effective = clampLifetimeExp(lifetimeExp);
    final ratio = (effective - currentRank.requiredExp) / span;
    return ratio.clamp(0.0, 1.0).toDouble();
  }

  /// Builds a complete immutable [DemonCourtProgressSummary] from database
  /// projections.
  static DemonCourtProgressSummary buildSummary({
    required int rawLifetimeExp,
    required List<DemonCourtBadgeUnlockEntry> unlocks,
    required List<MonthlyIncomeExpBucketEntry> monthlyBuckets,
    DateTime? now,
  }) {
    final lifetimeExp = clampLifetimeExp(rawLifetimeExp);
    final currentRank = resolveRankForExp(lifetimeExp);
    final nextRank = currentRank.isMaxRank
        ? null
        : DemonCourtCatalog.byLevel(currentRank.level + 1);

    final expRemaining = nextRank == null
        ? 0
        : (nextRank.requiredExp - lifetimeExp).clamp(0, nextRank.requiredExp);

    final progress = calculateProgressFraction(
      lifetimeExp: lifetimeExp,
      currentRank: currentRank,
      nextRank: nextRank,
    );

    final currentMonthKey = formatLocalMonthKey(now ?? DateTime.now());
    MonthlyIncomeExpBucketEntry? currentBucket;
    for (final bucket in monthlyBuckets) {
      if (bucket.rewardMonth == currentMonthKey) {
        currentBucket = bucket;
        break;
      }
    }

    final unlocksByLevel = <int, DemonCourtBadgeUnlockEntry>{
      for (final entry in unlocks) entry.rankLevel: entry,
    };

    final pendingPopups =
        unlocks
            .where((entry) {
              if (entry.rankLevel <= 1 || entry.popupShownAt != null) {
                return false;
              }
              final rank = DemonCourtCatalog.byLevel(entry.rankLevel);
              return lifetimeExp >= rank.requiredExp ||
                  entry.unlockedAtExp >= rank.requiredExp;
            })
            .toList(growable: false)
          ..sort((a, b) => a.rankLevel.compareTo(b.rankLevel));

    return DemonCourtProgressSummary(
      lifetimeExp: lifetimeExp,
      currentRank: currentRank,
      nextRank: nextRank,
      currentRankThreshold: currentRank.requiredExp,
      nextRankThreshold: nextRank?.requiredExp,
      expRemaining: expRemaining,
      progressFraction: progress,
      currentMonthKey: currentMonthKey,
      currentMonthEligibleIncome: currentBucket?.eligibleIncomeTotal ?? 0,
      currentMonthIncomeExp: currentBucket?.grantedExp ?? 0,
      unlocksByLevel: Map<int, DemonCourtBadgeUnlockEntry>.unmodifiable(
        unlocksByLevel,
      ),
      pendingPopupUnlocks: List<DemonCourtBadgeUnlockEntry>.unmodifiable(
        pendingPopups,
      ),
    );
  }
}
