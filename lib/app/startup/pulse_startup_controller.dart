import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/database/database_provider.dart';
import '../../core/notifications/mika_reminder_notification_service.dart';
import '../../features/backup/application/pulse_backup_scheduler.dart';
import '../../features/backup/application/pulse_backup_service.dart';
import '../../features/demon_court/application/demon_court_historical_backfill_service.dart';
import '../../features/demon_court/data/demon_court_progression_engine.dart';
import '../../features/loans/data/loan_provider.dart';
import '../../features/my_bike/data/my_bike_provider.dart';

enum PulseStartupStatus { initializing, ready, error }

@immutable
class PulseStartupState {
  const PulseStartupState({required this.status, this.errorMessage});

  const PulseStartupState.initializing()
    : status = PulseStartupStatus.initializing,
      errorMessage = null;

  const PulseStartupState.ready()
    : status = PulseStartupStatus.ready,
      errorMessage = null;

  const PulseStartupState.error(String message)
    : status = PulseStartupStatus.error,
      errorMessage = message;

  final PulseStartupStatus status;
  final String? errorMessage;

  bool get isReady => status == PulseStartupStatus.ready;
  bool get isError => status == PulseStartupStatus.error;
  bool get isInitializing => status == PulseStartupStatus.initializing;
}

/// Optional startup initializer executed by [PulseStartupController].
///
/// Left `null` in isolated widget tests so [PulseApp] renders immediately;
/// overridden in `main.dart` with [runMikaPulseStartup] for real app launches.
typedef PulseStartupInitializer = Future<void> Function(Ref ref);

final pulseStartupInitializerProvider = Provider<PulseStartupInitializer?>(
  (ref) => null,
);

final pulseStartupProvider =
    NotifierProvider<PulseStartupController, PulseStartupState>(
      PulseStartupController.new,
    );

/// Default essential local initialization for Mika PULSE.
///
/// Runs database warm-up and local background service setup in parallel with
/// zero artificial delay and zero network calls.
Future<void> runMikaPulseStartup(Ref ref) async {
  final database = ref.read(appDatabaseProvider);

  Future<void> initBackupScheduler() async {
    try {
      await PulseBackupScheduler.instance.initialize();
      await PulseBackupScheduler.instance.syncScheduleFromSavedSettings();
    } catch (error, stackTrace) {
      debugPrint('PULSE backup scheduler initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> initNotifications() async {
    try {
      await MikaReminderNotificationService.instance.initialize(
        scheduleNotifications: false,
      );
    } catch (error, stackTrace) {
      debugPrint('Mika notification initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> initLoanReminders() async {
    try {
      await ref.read(loanRepositoryProvider).resyncAllReminders();
    } catch (error, stackTrace) {
      debugPrint('Loan reminder resync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> initMyBikeReminders() async {
    try {
      await ref.read(myBikeRepositoryProvider).resyncReminders();
    } catch (error, stackTrace) {
      debugPrint('My Bike reminder resync failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> initHistoricalExpBackfill() async {
    try {
      await DemonCourtHistoricalBackfillService.runIfNeeded(database);
      await DemonCourtProgressionEngine.syncRankAchievements(database);
    } catch (error, stackTrace) {
      debugPrint('Demon Court historical EXP backfill failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  // Database availability is essential; notifications, backup scheduling, and
  // one-time historical EXP reconciliation run locally in parallel so Home
  // immediately reflects the reconciled Demon Court progression.
  await Future.wait<void>([
    database.select(database.appProfiles).get().then((_) {}),
    initBackupScheduler(),
    initNotifications(),
    initLoanReminders(),
    initMyBikeReminders(),
    initHistoricalExpBackfill(),
  ]);

  // Recover a missed daily cloud backup asynchronously AFTER local startup
  // completes so the Home screen never waits on network I/O.
  final backupService = ref.read(pulseBackupServiceProvider);
  unawaited(
    PulseBackupScheduler.instance
        .recoverMissedBackupIfNeeded(backupService: backupService)
        .catchError((_) => false),
  );
}

class PulseStartupController extends Notifier<PulseStartupState> {
  bool _disposed = false;
  int _attemptId = 0;

  @override
  PulseStartupState build() {
    _disposed = false;
    ref.onDispose(() {
      _disposed = true;
    });

    final initializer = ref.watch(pulseStartupInitializerProvider);
    if (initializer == null) {
      return const PulseStartupState.ready();
    }

    unawaited(_execute(initializer));
    return const PulseStartupState.initializing();
  }

  /// Retries essential initialization after a recoverable startup error.
  Future<void> retry() async {
    final initializer = ref.read(pulseStartupInitializerProvider);
    if (initializer == null) {
      state = const PulseStartupState.ready();
      return;
    }

    state = const PulseStartupState.initializing();
    await _execute(initializer);
  }

  Future<void> _execute(PulseStartupInitializer initializer) async {
    final attempt = ++_attemptId;
    try {
      await initializer(ref);
      if (_disposed || attempt != _attemptId) return;
      state = const PulseStartupState.ready();
    } catch (error, stackTrace) {
      debugPrint('Mika PULSE startup initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (_disposed || attempt != _attemptId) return;
      state = const PulseStartupState.error('Unable to prepare local data.');
    }
  }
}
