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

/// Schedules one-off Android background jobs at the user's chosen local time.
/// Each successful/failed run queues the next local-day occurrence. This is
/// more suitable for a chosen clock time than a drifting 24-hour interval.
class PulseBackupScheduler {
  PulseBackupScheduler._();

  static final PulseBackupScheduler instance = PulseBackupScheduler._();

  static const String taskName = 'pulseDailyCloudBackup';
  static const String _taskTag = 'pulse_daily_cloud_backup';
  static const String _uniquePrefix = 'pulse_daily_cloud_backup_';

  static const String _enabledKey = 'pulse_backup_auto_enabled';
  static const String _hourKey = 'pulse_backup_auto_hour';
  static const String _minuteKey = 'pulse_backup_auto_minute';
  static const String _lastErrorKey = 'pulse_backup_auto_last_error';

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || !_supportsBackgroundBackup) return;
    await Workmanager().initialize(pulseBackupCallbackDispatcher);
    _initialized = true;
  }

  bool get _supportsBackgroundBackup =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool get supportsAutomaticBackup => _supportsBackgroundBackup;

  Future<PulseBackupScheduleSettings> getSettings() async {
    final preferences = await SharedPreferences.getInstance();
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
    if (enabled && !_supportsBackgroundBackup) {
      throw UnsupportedError(
        'Automatic cloud backup is currently available on Android only.',
      );
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, enabled);
    await preferences.setInt(_hourKey, time.hour);
    await preferences.setInt(_minuteKey, time.minute);

    if (!_supportsBackgroundBackup) return;

    await initialize();
    if (!enabled) {
      await Workmanager().cancelByTag(_taskTag);
      return;
    }

    // Replace older queued dates/times after an explicit user settings change.
    await Workmanager().cancelByTag(_taskTag);
    await scheduleNextRun();
  }

  Future<void> syncScheduleFromSavedSettings() async {
    if (!_supportsBackgroundBackup) return;
    final settings = await getSettings();
    if (!settings.enabled) return;
    await initialize();
    await scheduleNextRun();
  }

  Future<void> scheduleNextRun() async {
    if (!_supportsBackgroundBackup) return;

    final settings = await getSettings();
    if (!settings.enabled) return;

    final now = DateTime.now();
    final nextRun = nextOccurrence(settings.time, now);
    final delay = nextRun.difference(now);
    final uniqueName =
        '$_uniquePrefix'
        '${nextRun.year.toString().padLeft(4, '0')}'
        '${nextRun.month.toString().padLeft(2, '0')}'
        '${nextRun.day.toString().padLeft(2, '0')}';

    await Workmanager().registerOneOffTask(
      uniqueName,
      taskName,
      initialDelay: delay.isNegative ? Duration.zero : delay,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 15),
      tag: _taskTag,
    );
  }

  static DateTime nextOccurrence(TimeOfDay time, DateTime now) {
    var next = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    if (!next.isAfter(now)) {
      next = DateTime(now.year, now.month, now.day + 1, time.hour, time.minute);
    }
    return next;
  }

  Future<void> saveLastError(Object error) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_lastErrorKey, error.toString());
  }

  Future<void> clearLastError() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_lastErrorKey);
  }

  Future<String?> getLastError() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_lastErrorKey);
  }
}

@pragma('vm:entry-point')
void pulseBackupCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    if (task != PulseBackupScheduler.taskName) return true;

    final scheduler = PulseBackupScheduler.instance;
    AppDatabase? database;
    var succeeded = false;
    var requiresUserAction = false;

    try {
      final settings = await scheduler.getSettings();
      if (!settings.enabled) return true;

      database = AppDatabase();
      final service = PulseBackupService(database);
      await service.createBackup(allowInteractiveAuthentication: false);
      await scheduler.clearLastError();
      succeeded = true;
    } catch (error, stackTrace) {
      debugPrint('PULSE automatic backup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      await scheduler.saveLastError(error);
      final message = error.toString().toLowerCase();
      requiresUserAction =
          error is StateError ||
          message.contains('401') ||
          message.contains('403') ||
          message.contains('insufficient permission') ||
          message.contains('invalid_grant');
    } finally {
      await database?.close();
      // Queue tomorrow's task even when this run fails. WorkManager separately
      // retries a failed task according to the configured backoff policy.
      await scheduler.scheduleNextRun();
    }

    // Retry transient failures with backoff. Authentication/permission errors
    // wait for the user to reopen PULSE and reconnect the Google account.
    return succeeded || requiresUserAction;
  });
}
