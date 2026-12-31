import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/demon_court_models.dart';

/// Privacy-safe portrait social media share card designed at a 4:5 aspect ratio
/// (`360x450` logical -> `1080x1350` PNG at 3x pixel ratio).
///
/// Strictly excludes wallet balances, income/expense totals, transaction
/// descriptions, and private financial identifiers.
class DemonCourtShareCard extends StatelessWidget {
  const DemonCourtShareCard({
    super.key,
    required this.rank,
    required this.achievedAt,
    this.displayName,
  });

  static const Size logicalSize = Size(360, 450);
  static const double exportPixelRatio = 3.0; // 1080 x 1350 px

  final DemonCourtRank rank;
  final DateTime achievedAt;
  final String? displayName;

  @override
  Widget build(BuildContext context) {
    final rarityAccent = rank.rarity.accentFor(isDark: true);
    final trimmedName = displayName?.trim() ?? '';
    final formattedDate = DateFormat(
      'dd MMM yyyy',
    ).format(achievedAt.toLocal());

    return SizedBox(
      width: logicalSize.width,
      height: logicalSize.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              const Color(0xFF0D1422),
              Color.lerp(const Color(0xFF131D31), rarityAccent, 0.22)!,
              const Color(0xFF0A0F1A),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Subtle radial glow behind the badge artwork.
            Positioned(
              top: 52,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  width: 224,
                  height: 224,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: <Color>[
                        rarityAccent.withValues(alpha: 0.36),
                        rarityAccent.withValues(alpha: 0.08),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Top branding header.
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Flexible(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.auto_awesome_rounded,
                              size: 15,
                              color: Color(0xFF709BFA),
                            ),
                            SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                'MIKA PULSE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.2,
                                  color: Color(0xFFF4F6FA),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: rarityAccent.withValues(alpha: 0.18),
                            borderRadius: BorderRadius.circular(99),
                            border: Border.all(
                              color: rarityAccent.withValues(alpha: 0.55),
                            ),
                          ),
                          child: Text(
                            '${rank.rarity.label.toUpperCase()} · TIER ${rank.tier}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 8.5,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.6,
                              color: rarityAccent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // 512px badge illustration.
                  SizedBox(
                    width: 156,
                    height: 156,
                    child: Image.asset(
                      rank.assetPath(DemonCourtBadgeSize.s512),
                      fit: BoxFit.contain,
                      filterQuality: FilterQuality.high,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'DEMON COURT · LEVEL ${rank.level}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.3,
                      color: Color(0xFFA8B2C2),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    rank.name,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.4,
                      color: Color(0xFFF4F6FA),
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Unlocked a new Demon Court rank through consistent financial discipline.',
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10.5,
                      height: 1.35,
                      color: Color(0xFFB8C4D8),
                    ),
                  ),
                  const Spacer(),
                  // Footer with optional user name + achievement date.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.06),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                trimmedName.isEmpty
                                    ? 'PULSE Member'
                                    : trimmedName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFFF4F6FA),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Achieved $formattedDate',
                                style: const TextStyle(
                                  fontSize: 10,
                                  color: Color(0xFF99A6BA),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          rank.isMaxRank ? 'MAX RANK' : 'LVL ${rank.level}/10',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: rarityAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
