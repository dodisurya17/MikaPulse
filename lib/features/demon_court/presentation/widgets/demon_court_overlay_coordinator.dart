import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/demon_court_provider.dart';
import '../../domain/demon_court_models.dart';
import '../pages/demon_court_gallery_page.dart';
import 'demon_court_backfill_summary_dialog.dart';
import 'demon_court_level_up_dialog.dart';

/// Zero-size coordinator mounted once inside [PulseShell] so EXP toast feedback
/// and sequential Level-Up popups stay decoupled from shell layout rebuilds.
class DemonCourtOverlayCoordinator extends ConsumerStatefulWidget {
  const DemonCourtOverlayCoordinator({super.key});

  @override
  ConsumerState<DemonCourtOverlayCoordinator> createState() =>
      _DemonCourtOverlayCoordinatorState();
}

class _DemonCourtOverlayCoordinatorState
    extends ConsumerState<DemonCourtOverlayCoordinator> {
  bool _isPresentingPopups = false;
  bool _isPresentingBackfill = false;
  int? _lastAwardedExpForPopup;

  Future<void> _presentBackfillSummary(DemonCourtBackfillRunEntry run) async {
    if (_isPresentingBackfill ||
        _isPresentingPopups ||
        !mounted ||
        run.historicalExpEarned <= 0 ||
        run.acknowledgedAt != null) {
      return;
    }
    _isPresentingBackfill = true;

    try {
      final repo = ref.read(demonCourtRepositoryProvider);
      await repo.markBackfillAcknowledged(run.backfillVersion);
      if (!mounted) return;

      final action = await showDialog<DemonCourtBackfillAction>(
        context: context,
        barrierDismissible: true,
        builder: (_) => DemonCourtBackfillSummaryDialog(run: run),
      );

      if (action == DemonCourtBackfillAction.viewBadges && mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                DemonCourtGalleryPage(initialFocusLevel: run.newRankLevel),
          ),
        );
      }
    } finally {
      _isPresentingBackfill = false;
    }
  }

  void _handleFeedback(DemonCourtRewardFeedback? feedback) {
    if (!mounted || feedback == null) return;
    final outcome = feedback.outcome;
    if (!outcome.hasPositiveReward) return;

    // When a rank threshold is crossed, prioritize the Level-Up popup and
    // pass the earned EXP into it rather than showing competing popups.
    if (outcome.hasRankUnlock) {
      _lastAwardedExpForPopup = outcome.awardedExp;
      return;
    }

    if (outcome.isIncomeReward) {
      final monthlyIncome = outcome.monthlyEligibleIncome;
      final subtitle = monthlyIncome != null
          ? 'Monthly income progress: ${PulseFormatter.rupiah(monthlyIncome)}'
          : 'Monthly income EXP updated.';
      PulseToast.show(
        context,
        subtitle,
        title: 'Income EXP +${outcome.awardedExp}',
      );
      return;
    }

    PulseToast.show(
      context,
      '+${outcome.awardedExp} EXP',
      title: 'Demon Court',
    );
  }

  Future<void> _presentPendingPopups(
    List<DemonCourtBadgeUnlockEntry> pending,
  ) async {
    if (_isPresentingPopups || pending.isEmpty || !mounted) return;
    _isPresentingPopups = true;

    try {
      final repo = ref.read(demonCourtRepositoryProvider);
      final awardedExp = _lastAwardedExpForPopup;
      _lastAwardedExpForPopup = null;

      // Show every newly unlocked rank in ascending order without skipping any.
      final ordered = List<DemonCourtBadgeUnlockEntry>.of(pending)
        ..sort((a, b) => a.rankLevel.compareTo(b.rankLevel));

      var openGalleryLevel = -1;
      for (var i = 0; i < ordered.length; i++) {
        if (!mounted) break;
        final unlock = ordered[i];
        // Mark as shown immediately before opening so rebuilds/restarts can
        // never retrigger the same rank unlock popup.
        await repo.markPopupShown(unlock.rankLevel);
        if (!mounted) break;

        final rank = DemonCourtCatalog.byLevel(unlock.rankLevel);
        final action = await showDialog<DemonCourtLevelUpAction>(
          context: context,
          barrierDismissible: true,
          builder: (_) => DemonCourtLevelUpDialog(
            rank: rank,
            achievedAt: unlock.unlockedAt,
            lifetimeExp: unlock.unlockedAtExp,
            awardedExp: i == ordered.length - 1 ? awardedExp : null,
          ),
        );

        if (action == DemonCourtLevelUpAction.viewBadge) {
          openGalleryLevel = rank.level;
        }
      }

      if (openGalleryLevel > 0 && mounted) {
        await Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                DemonCourtGalleryPage(initialFocusLevel: openGalleryLevel),
          ),
        );
      }
    } finally {
      _isPresentingPopups = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<DemonCourtRewardFeedback?>(demonCourtFeedbackProvider, (
      previous,
      next,
    ) {
      if (next == null || next.sequence == previous?.sequence) return;
      _handleFeedback(next);
    });

    ref.listen<List<DemonCourtBadgeUnlockEntry>>(
      demonCourtPendingPopupsProvider,
      (previous, next) {
        if (next.isEmpty) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          unawaited(_presentPendingPopups(next));
        });
      },
    );

    ref.listen<AsyncValue<DemonCourtBackfillRunEntry?>>(
      demonCourtPendingBackfillProvider,
      (previous, next) {
        final run = next.maybeWhen(data: (value) => value, orElse: () => null);
        if (run == null) return;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          unawaited(_presentBackfillSummary(run));
        });
      },
    );

    // Handle the case where the backfill completed during startup before this
    // coordinator mounted, so its initial data value triggers once cleanly.
    final initialBackfill = ref
        .watch(demonCourtPendingBackfillProvider)
        .maybeWhen(data: (value) => value, orElse: () => null);
    if (initialBackfill != null &&
        !_isPresentingBackfill &&
        !_isPresentingPopups) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        unawaited(_presentBackfillSummary(initialBackfill));
      });
    }

    return const SizedBox.shrink();
  }
}
