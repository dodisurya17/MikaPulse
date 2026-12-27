import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../core/notifications/finance_reminder_notification_service.dart';
import '../../features/backup/application/local_backup_scheduler.dart';

enum PulseStartupStatus { initializing, ready, error }

@immutable
class PulseStartupState {
  const PulseStartupState._({required this.status, this.errorMessage});

  const PulseStartupState.initializing()
    : this._(status: PulseStartupStatus.initializing);

  const PulseStartupState.ready() : this._(status: PulseStartupStatus.ready);

  const PulseStartupState.error(String message)
    : this._(status: PulseStartupStatus.error, errorMessage: message);

  final PulseStartupStatus status;
  final String? errorMessage;

  bool get isInitializing => status == PulseStartupStatus.initializing;
  bool get isReady => status == PulseStartupStatus.ready;
  bool get isError => status == PulseStartupStatus.error;
}

typedef PulseStartupInitializer = Future<void> Function(Ref ref);

/// Defaults to `null` so widget tests render the shell synchronously, while
/// `main.dart` wires [runFinancePulseStartup] for the real app launch.
final pulseStartupInitializerProvider = Provider<PulseStartupInitializer?>(
  (ref) => null,
);

/// Runs essential local Finance Pulse initialization without artificial delay.
Future<void> runFinancePulseStartup(Ref ref) async {
  await Future.wait([
    initializeDateFormatting('en_US'),
    initializeDateFormatting('id_ID'),
  ]);

  await Future.wait<void>([
    () async {
      try {
        await LocalBackupScheduler.instance.initialize();
        await LocalBackupScheduler.instance.syncScheduleFromSavedSettings();
      } catch (error, stackTrace) {
        debugPrint(
          'Finance Pulse backup scheduler initialization failed: $error',
        );
        debugPrintStack(stackTrace: stackTrace);
      }
    }(),
    () async {
      try {
        await FinanceReminderNotificationService.instance.initialize(
          scheduleNotifications: false,
        );
      } catch (error, stackTrace) {
        debugPrint('Finance Pulse notification initialization failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
    }(),
  ]);
}

class PulseStartupController extends Notifier<PulseStartupState> {
  int _runGeneration = 0;

  @override
  PulseStartupState build() {
    final initializer = ref.watch(pulseStartupInitializerProvider);
    if (initializer == null) {
      return const PulseStartupState.ready();
    }

    final generation = ++_runGeneration;
    unawaited(_execute(initializer, generation));
    return const PulseStartupState.initializing();
  }

  Future<void> retry() async {
    final initializer = ref.read(pulseStartupInitializerProvider);
    if (initializer == null) {
      state = const PulseStartupState.ready();
      return;
    }

    final generation = ++_runGeneration;
    state = const PulseStartupState.initializing();
    await _execute(initializer, generation);
  }

  Future<void> _execute(
    PulseStartupInitializer initializer,
    int generation,
  ) async {
    try {
      await initializer(ref);
      if (generation != _runGeneration || !ref.mounted) return;
      state = const PulseStartupState.ready();
    } catch (error, stackTrace) {
      debugPrint('Finance Pulse startup initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (generation != _runGeneration || !ref.mounted) return;
      state = const PulseStartupState.error('Couldn’t start Finance Pulse.');
    }
  }
}

final pulseStartupProvider =
    NotifierProvider<PulseStartupController, PulseStartupState>(
      PulseStartupController.new,
    );
