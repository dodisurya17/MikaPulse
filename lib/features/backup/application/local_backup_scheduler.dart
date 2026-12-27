import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../../../core/database/app_database.dart';
import 'local_backup_service.dart';

class LocalBackupScheduleSettings {
  const LocalBackupScheduleSettings({
    required this.enabled,
    required this.time,
  });

  final bool enabled;
  final TimeOfDay time;
}

/// Schedules daily offline encrypted local backups on Android at the user's
/// chosen local time. Requires no network connection.
class LocalBackupScheduler {
  LocalBackupScheduler._();

  static final LocalBackupScheduler instance = LocalBackupScheduler._();

  static const String taskName = 'financePulseDailyLocalBackup';
  static const String _taskTag = 'finance_pulse_daily_local_backup';
  static const String _uniquePrefix = 'finance_pulse_daily_local_backup_';

  static const String _enabledKey = 'fp_local_backup_auto_enabled';
  static const String _hourKey = 'fp_local_backup_auto_hour';
  static const String _minuteKey = 'fp_local_backup_auto_minute';
  static const String _lastErrorKey = 'fp_local_backup_auto_last_error';

  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || !_supportsBackgroundBackup) return;
    await Workmanager().initialize(localBackupCallbackDispatcher);
    _initialized = true;
  }

  bool get _supportsBackgroundBackup =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool get supportsAutomaticBackup => _supportsBackgroundBackup;

  Future<LocalBackupScheduleSettings> getSettings() async {
    final preferences = await SharedPreferences.getInstance();
    return LocalBackupScheduleSettings(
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
        'Automatic local backup is currently available on Android only.',
      );
    }

    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool(_enabledKey, enabled);
    await preferences.setInt(_hourKey, time.hour);
    await preferences.setInt(_minuteKey, time.minute);

    if (!_supportsBackgroundBackup) return;

    await initialize();
    await Workmanager().cancelByTag(_taskTag);
    if (!enabled) return;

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
      constraints: Constraints(networkType: NetworkType.notRequired),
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
void localBackupCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    DartPluginRegistrant.ensureInitialized();

    if (task != LocalBackupScheduler.taskName) return true;

    final scheduler = LocalBackupScheduler.instance;
    AppDatabase? database;
    var succeeded = false;
    var requiresUserAction = false;

    try {
      final settings = await scheduler.getSettings();
      if (!settings.enabled) return true;

      database = AppDatabase();
      final service = LocalBackupService(database);
      await service.createScheduledAutoBackup();
      await scheduler.clearLastError();
      succeeded = true;
    } catch (error, stackTrace) {
      debugPrint('Finance Pulse automatic local backup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      await scheduler.saveLastError(error);
      requiresUserAction = error is StateError;
    } finally {
      await database?.close();
      await scheduler.scheduleNextRun();
    }

    return succeeded || requiresUserAction;
  });
}
