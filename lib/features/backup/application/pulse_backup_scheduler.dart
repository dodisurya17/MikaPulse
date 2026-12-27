import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/database/app_database.dart';
import 'pulse_backup_service.dart';

class PulseBackupScheduleSettings {
  const PulseBackupScheduleSettings({
    required this.enabled,
    required this.time,
  });

  final bool enabled;
  final TimeOfDay time;
}

/// Low-level platform background scheduler driver (abstracted for testing).
abstract class PulseBackgroundTaskDriver {
  bool get isSupported;

  Future<void> initialize();

  Future<void> registerDailyBackup({
    required String uniqueName,
    required String taskName,
    required String tag,
    required Duration initialDelay,
    required bool replaceExisting,
  });

  Future<void> cancelAll(String tag);
}

class _WorkmanagerTaskDriver implements PulseBackgroundTaskDriver {
  bool _initialized = false;

  @override
  bool get isSupported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  @override
  Future<void> initialize() async {
    if (_initialized || !isSupported) return;
    await Workmanager().initialize(pulseBackupCallbackDispatcher);
    _initialized = true;
  }

  @override
  Future<void> registerDailyBackup({
    required String uniqueName,
    required String taskName,
    required String tag,
    required Duration initialDelay,
    required bool replaceExisting,
  }) async {
    await Workmanager().registerOneOffTask(
      uniqueName,
      taskName,
      initialDelay: initialDelay.isNegative ? Duration.zero : initialDelay,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: replaceExisting
          ? ExistingWorkPolicy.replace
          : ExistingWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 15),
      tag: tag,
    );
  }

  @override
  Future<void> cancelAll(String tag) async {
    await Workmanager().cancelByTag(tag);
  }
}

/// Schedules a single Android WorkManager one-off job at the user's chosen
/// local time (default 02:00). Each completed run queues the next day's
/// occurrence, avoiding 24-hour periodic clock drift while preventing duplicate
/// jobs across updates, restarts, manual backups, and timezone changes.
class PulseBackupScheduler {
  PulseBackupScheduler._({
    PulseBackgroundTaskDriver? driver,
    DateTime Function()? clock,
  }) : _driver = driver ?? _WorkmanagerTaskDriver(),
       _clock = clock ?? DateTime.now;

  @visibleForTesting
  factory PulseBackupScheduler.forTesting({
    required PulseBackgroundTaskDriver driver,
    DateTime Function()? clock,
  }) {
    return PulseBackupScheduler._(driver: driver, clock: clock);
  }

  static final PulseBackupScheduler instance = PulseBackupScheduler._();

  static const String taskName = 'pulseDailyCloudBackup';
  static const String taskTag = 'pulse_daily_cloud_backup';

  /// Single stable unique work name so WorkManager never queues duplicate
  /// daily backup jobs across date boundaries or schedule edits.
  static const String uniqueWorkName = 'pulse_daily_cloud_backup_job';

  static const String _enabledKey = 'pulse_backup_auto_enabled';
  static const String _hourKey = 'pulse_backup_auto_hour';
  static const String _minuteKey = 'pulse_backup_auto_minute';
  static const String _nextScheduledAtKey = 'pulse_backup_next_scheduled_at';
  static const String _timezoneOffsetKey = 'pulse_backup_timezone_offset_min';
  static const String _retryCountKey = 'pulse_backup_retry_count';
  static const String _retryDayKey = 'pulse_backup_retry_day';

  static const int maxDailyRetries = 3;
  static const Duration _missedRunGraceWindow = Duration(minutes: 15);
  static const Duration _minRecoveryRetryGap = Duration(minutes: 30);

  final PulseBackgroundTaskDriver _driver;
  final DateTime Function() _clock;
  bool _initialized = false;

  bool get supportsAutomaticBackup => _driver.isSupported;

  Future<SharedPreferences> _freshPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    try {
      await preferences.reload();
    } catch (_) {
      // Ignore in test environments using in-memory mock SharedPreferences.
    }
    return preferences;
  }

  Future<void> initialize() async {
    if (_initialized || !_driver.isSupported) return;
    await _driver.initialize();
    _initialized = true;
  }

  Future<PulseBackupScheduleSettings> getSettings() async {
    final preferences = await _freshPreferences();
    return PulseBackupScheduleSettings(
      enabled: preferences.getBool(_enabledKey) ?? false,
      time: TimeOfDay(
        hour: preferences.getInt(_hourKey) ?? 2,
        minute: preferences.getInt(_minuteKey) ?? 0,
      ),
    );
  }

  Future<void> configure({
    required bool enabled,
    required TimeOfDay time,
  }) async {
    if (enabled && !_driver.isSupported) {
      throw UnsupportedError(
        'Automatic cloud backup is currently available on Android only.',
      );
    }

    final preferences = await _freshPreferences();
    await preferences.setBool(_enabledKey, enabled);
    await preferences.setInt(_hourKey, time.hour);
    await preferences.setInt(_minuteKey, time.minute);
    await preferences.remove(_retryCountKey);
    await preferences.remove(_retryDayKey);

    if (!_driver.isSupported) return;

    await initialize();
    // Always cancel by tag first to clean up any legacy date-suffixed jobs
    // from older app versions before registering the single canonical job.
    await _driver.cancelAll(taskTag);
    await preferences.remove(_nextScheduledAtKey);

    if (!enabled) return;
    await scheduleNextRun(replaceExisting: true);
  }

  /// Ensures the WorkManager schedule matches saved settings and adapts cleanly
  /// after app updates, device restarts, or timezone/clock changes.
  Future<void> syncScheduleFromSavedSettings() async {
    if (!_driver.isSupported) return;
    final settings = await getSettings();
    if (!settings.enabled) return;

    await initialize();
    final preferences = await _freshPreferences();
    final now = _clock();
    final currentOffset = now.timeZoneOffset.inMinutes;
    final savedOffset = preferences.getInt(_timezoneOffsetKey);
    final savedNextRaw = preferences.getString(_nextScheduledAtKey);
    final savedNext = savedNextRaw == null
        ? null
        : DateTime.tryParse(savedNextRaw);
    final expectedNext = nextOccurrence(settings.time, now);

    final timezoneChanged = savedOffset != null && savedOffset != currentOffset;
    final scheduleDrifted =
        savedNext == null ||
        savedNext.difference(expectedNext).abs() > const Duration(minutes: 2);

    if (timezoneChanged || scheduleDrifted) {
      await _driver.cancelAll(taskTag);
      await scheduleNextRun(replaceExisting: true);
      return;
    }

    await scheduleNextRun(replaceExisting: false);
  }

  Future<void> scheduleNextRun({bool replaceExisting = false}) async {
    if (!_driver.isSupported) return;

    final settings = await getSettings();
    if (!settings.enabled) return;

    final now = _clock();
    final nextRun = nextOccurrence(settings.time, now);
    final delay = nextRun.difference(now);

    await _driver.registerDailyBackup(
      uniqueName: uniqueWorkName,
      taskName: taskName,
      tag: taskTag,
      initialDelay: delay.isNegative ? Duration.zero : delay,
      replaceExisting: replaceExisting,
    );

    final preferences = await _freshPreferences();
    await preferences.setString(_nextScheduledAtKey, nextRun.toIso8601String());
    await preferences.setInt(_timezoneOffsetKey, now.timeZoneOffset.inMinutes);
  }

  static DateTime nextOccurrence(TimeOfDay time, DateTime now) {
    var next = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (!next.isAfter(now)) {
      next = DateTime(now.year, now.month, now.day + 1, time.hour, time.minute);
    }
    return next;
  }

  /// Checks whether today's scheduled backup was missed (for example due to
  /// Android Doze, offline window, or device reboot) and triggers one safe
  /// non-interactive catch-up run without duplicating WorkManager execution.
  Future<bool> recoverMissedBackupIfNeeded({
    required PulseBackupService backupService,
  }) async {
    if (!_driver.isSupported) return false;

    final settings = await getSettings();
    if (!settings.enabled) return false;

    final state = await backupService.getBackupState();
    if (!state.hasLinkedAccount ||
        state.reconnectionRequired ||
        state.isInProgress) {
      return false;
    }

    final now = _clock();
    final todayScheduled = DateTime(
      now.year,
      now.month,
      now.day,
      settings.time.hour,
      settings.time.minute,
    );

    // Not yet past today's scheduled time + grace window.
    if (now.isBefore(todayScheduled.add(_missedRunGraceWindow))) {
      return false;
    }

    // Already succeeded at or after today's scheduled slot.
    if (state.lastBackupAt != null &&
        !state.lastBackupAt!.isBefore(todayScheduled)) {
      return false;
    }

    // Avoid rapid retries if an attempt already happened recently.
    if (state.lastAttemptAt != null &&
        now.difference(state.lastAttemptAt!).abs() < _minRecoveryRetryGap) {
      return false;
    }

    try {
      await backupService.createBackup(allowInteractiveAuthentication: false);
      await _resetRetryCounter();
      await scheduleNextRun(replaceExisting: true);
      return true;
    } on PulseBackupException catch (error) {
      debugPrint('PULSE missed-backup recovery skipped/failed: ${error.code}');
      return false;
    } catch (error) {
      debugPrint('PULSE missed-backup recovery error: ${error.runtimeType}');
      return false;
    }
  }

  /// Executes a single scheduled background backup run.
  ///
  /// Returns `true` when WorkManager should finish the job (success,
  /// non-retryable auth issue, or retry limit reached), or `false` when
  /// WorkManager should retry with exponential backoff for a transient failure.
  Future<bool> executeBackgroundBackup({
    required PulseBackupService backupService,
  }) async {
    final settings = await getSettings();
    if (!settings.enabled) return true;

    var shouldRetryWithBackoff = false;

    try {
      await backupService.createBackup(allowInteractiveAuthentication: false);
      await _resetRetryCounter();
      return true;
    } on PulseBackupException catch (error) {
      if (error.code == PulseBackupErrorCode.alreadyRunning) {
        return true;
      }

      if (error.requiresUserAction) {
        // Never spin in a background retry loop when user reconnection is needed.
        await _resetRetryCounter();
        return true;
      }

      final attempts = await _incrementRetryCounter();
      shouldRetryWithBackoff = error.isTransient && attempts < maxDailyRetries;
      return !shouldRetryWithBackoff;
    } catch (error) {
      final classified = PulseBackupException.classify(error);
      await saveLastError(classified);
      if (classified.requiresUserAction) {
        await _resetRetryCounter();
        return true;
      }
      final attempts = await _incrementRetryCounter();
      shouldRetryWithBackoff =
          classified.isTransient && attempts < maxDailyRetries;
      return !shouldRetryWithBackoff;
    } finally {
      // Only enqueue tomorrow's occurrence when this job is not being retried
      // in-place by WorkManager; otherwise replacing uniqueWorkName would
      // cancel the active exponential backoff retry.
      if (!shouldRetryWithBackoff && _driver.isSupported) {
        try {
          await scheduleNextRun(replaceExisting: true);
        } catch (error) {
          debugPrint('Could not schedule next PULSE backup: $error');
        }
      }
    }
  }

  String _dayKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}'
      '${dt.month.toString().padLeft(2, '0')}'
      '${dt.day.toString().padLeft(2, '0')}';

  Future<int> _incrementRetryCounter() async {
    final preferences = await _freshPreferences();
    final today = _dayKey(_clock());
    final savedDay = preferences.getString(_retryDayKey);
    final nextCount = savedDay == today
        ? (preferences.getInt(_retryCountKey) ?? 0) + 1
        : 1;
    await preferences.setString(_retryDayKey, today);
    await preferences.setInt(_retryCountKey, nextCount);
    return nextCount;
  }

  Future<void> _resetRetryCounter() async {
    final preferences = await _freshPreferences();
    await preferences.remove(_retryCountKey);
    await preferences.remove(_retryDayKey);
  }

  Future<void> saveLastError(Object error) async {
    final classified = PulseBackupException.classify(error);
    final preferences = await _freshPreferences();
    await preferences.setString(
      PulseBackupService.lastErrorCodeKey,
      classified.code.storageKey,
    );
    await preferences.setString(
      PulseBackupService.lastErrorKey,
      classified.userMessage,
    );
    if (classified.code == PulseBackupErrorCode.reconnectionRequired ||
        classified.code == PulseBackupErrorCode.drivePermissionDenied) {
      await preferences.setBool(
        PulseBackupService.reconnectionRequiredKey,
        true,
      );
    }
  }

  Future<void> clearLastError() async {
    final preferences = await _freshPreferences();
    await preferences.remove(PulseBackupService.lastErrorKey);
    await preferences.remove(PulseBackupService.lastErrorCodeKey);
    await preferences.setBool(
      PulseBackupService.reconnectionRequiredKey,
      false,
    );
  }

  Future<String?> getLastError() async {
    final preferences = await _freshPreferences();
    final sanitized = PulseBackupException.sanitizeStoredError(
      storedCode: preferences.getString(PulseBackupService.lastErrorCodeKey),
      storedMessage: preferences.getString(PulseBackupService.lastErrorKey),
    );
    return sanitized.message;
  }
}

@pragma('vm:entry-point')
void pulseBackupCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    if (task != PulseBackupScheduler.taskName) return true;

    AppDatabase? database;
    try {
      database = AppDatabase();
      final service = PulseBackupService(database);
      return await PulseBackupScheduler.instance.executeBackgroundBackup(
        backupService: service,
      );
    } finally {
      await database?.close();
    }
  });
}
