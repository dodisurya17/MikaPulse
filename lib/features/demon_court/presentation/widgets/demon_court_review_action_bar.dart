import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/demon_court_provider.dart';

/// Compact explicit daily reflection confirmation banner embedded in Activity.
///
/// Never auto-completes merely by opening Activity — the user must actively
/// confirm their daily review to earn +5 EXP and qualify their streak.
class DemonCourtDailyReviewBanner extends ConsumerStatefulWidget {
  const DemonCourtDailyReviewBanner({super.key});

  @override
  ConsumerState<DemonCourtDailyReviewBanner> createState() =>
      _DemonCourtDailyReviewBannerState();
}

class _DemonCourtDailyReviewBannerState
    extends ConsumerState<DemonCourtDailyReviewBanner> {
  bool _submitting = false;

  Future<void> _confirmDailyReview() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final outcome = await ref
          .read(demonCourtRepositoryProvider)
          .completeDailyReview();
      if (!mounted) return;
      if (outcome.bonusExpAwarded > 0) {
        PulseToast.show(
          context,
          'Daily Reflection complete · +${outcome.bonusExpAwarded} EXP',
          title: 'Quest Completed',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final board = ref
        .watch(demonCourtQuestBoardProvider)
        .maybeWhen(data: (v) => v, orElse: () => null);
    final isDone = board?.isDailyReviewCompleted ?? false;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: tokens.insetDecoration(radius: AppTheme.radiusControl),
      child: Row(
        children: [
          Icon(
            isDone ? Icons.check_circle_rounded : Icons.fact_check_outlined,
            size: 19,
            color: isDone ? tokens.income : tokens.primaryText,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDone ? 'Daily Reflection complete' : 'Daily Reflection',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                Text(
                  isDone
                      ? 'Today\'s activity review confirmed (+5 EXP)'
                      : 'Confirm you reviewed today\'s activity (+5 EXP)',
                  style: TextStyle(fontSize: 10.5, color: tokens.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (!isDone)
            FilledButton.tonal(
              key: const ValueKey('activity-daily-review-button'),
              onPressed: _submitting ? null : _confirmDailyReview,
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: const Text('Confirm', style: TextStyle(fontSize: 11.5)),
            )
          else
            Text(
              'Done',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: tokens.income,
              ),
            ),
        ],
      ),
    );
  }
}

/// Compact explicit weekly reflection confirmation banner embedded in Insights.
class DemonCourtWeeklyReviewBanner extends ConsumerStatefulWidget {
  const DemonCourtWeeklyReviewBanner({super.key});

  @override
  ConsumerState<DemonCourtWeeklyReviewBanner> createState() =>
      _DemonCourtWeeklyReviewBannerState();
}

class _DemonCourtWeeklyReviewBannerState
    extends ConsumerState<DemonCourtWeeklyReviewBanner> {
  bool _submitting = false;

  Future<void> _confirmWeeklyReview() async {
    if (_submitting) return;
    setState(() => _submitting = true);
    try {
      final outcome = await ref
          .read(demonCourtRepositoryProvider)
          .completeWeeklyReview();
      if (!mounted) return;
      if (outcome.bonusExpAwarded > 0) {
        PulseToast.show(
          context,
          'Weekly Reflection complete · +${outcome.bonusExpAwarded} EXP',
          title: 'Weekly Quest Completed',
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final board = ref
        .watch(demonCourtQuestBoardProvider)
        .maybeWhen(data: (v) => v, orElse: () => null);
    final isDone = board?.isWeeklyReviewCompleted ?? false;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: tokens.iconWellDecoration(
              fill: isDone ? tokens.incomeSurface : tokens.primarySurface,
              accentColor: isDone ? tokens.income : tokens.primary,
              radius: 12,
            ),
            child: Icon(
              isDone ? Icons.check_circle_rounded : Icons.insights_rounded,
              size: 19,
              color: isDone ? tokens.income : tokens.primaryText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isDone ? 'Weekly Reflection complete' : 'Weekly Reflection',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: tokens.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isDone
                      ? 'Weekly insights reviewed (+25 EXP)'
                      : 'Confirm you reviewed this week\'s insights (+25 EXP)',
                  style: TextStyle(fontSize: 11, color: tokens.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          if (!isDone)
            FilledButton.tonal(
              key: const ValueKey('insights-weekly-review-button'),
              onPressed: _submitting ? null : _confirmWeeklyReview,
              style: FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              child: const Text('Confirm', style: TextStyle(fontSize: 11.5)),
            )
          else
            Text(
              'Done',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: tokens.income,
              ),
            ),
        ],
      ),
    );
  }
}
