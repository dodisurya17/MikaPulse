import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/demon_court_achievement_models.dart';
import 'demon_court_share_card.dart';

/// Privacy-safe 4:5 portrait share card (`360x450` @ 3x = `1080x1350` PNG) for
/// sharing unlocked Demon Court achievements without private financial values.
class DemonCourtAchievementShareCard extends StatelessWidget {
  const DemonCourtAchievementShareCard({
    super.key,
    required this.achievement,
    required this.unlockedAt,
    this.displayName,
    this.equippedTitle,
  });

  final DemonCourtAchievementDefinition achievement;
  final DateTime unlockedAt;
  final String? displayName;
  final String? equippedTitle;

  @override
  Widget build(BuildContext context) {
    final trimmedName = displayName?.trim() ?? '';
    final trimmedTitle = equippedTitle?.trim() ?? '';
    final dateText = DateFormat('dd MMM yyyy').format(unlockedAt.toLocal());
    const accent = Color(0xFF709BFA);

    return SizedBox(
      width: DemonCourtShareCard.logicalSize.width,
      height: DemonCourtShareCard.logicalSize.height,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: <Color>[
              Color(0xFF0E1525),
              Color(0xFF1A2642),
              Color(0xFF0A0F1A),
            ],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Flexible(
                    child: Text(
                      'MIKA PULSE',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.4,
                        color: Color(0xFFF4F6FA),
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: accent.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(99),
                      border: Border.all(color: accent.withValues(alpha: 0.5)),
                    ),
                    child: Text(
                      achievement.category.label.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                        color: accent,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 36),
              Container(
                width: 112,
                height: 112,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent.withValues(alpha: 0.16),
                  border: Border.all(
                    color: accent.withValues(alpha: 0.55),
                    width: 2,
                  ),
                ),
                child: Icon(achievement.icon, size: 54, color: accent),
              ),
              const SizedBox(height: 22),
              const Text(
                'ACHIEVEMENT UNLOCKED',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5,
                  color: Color(0xFFA8B2C2),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                achievement.title,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFFF4F6FA),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Demon Court · ${achievement.category.label}',
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFB8C4D8),
                ),
              ),
              const Spacer(),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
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
                            trimmedName.isEmpty ? 'PULSE Member' : trimmedName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFF4F6FA),
                            ),
                          ),
                          if (trimmedTitle.isNotEmpty)
                            Text(
                              trimmedTitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: accent,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      dateText,
                      style: const TextStyle(
                        fontSize: 10.5,
                        color: Color(0xFF99A6BA),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
