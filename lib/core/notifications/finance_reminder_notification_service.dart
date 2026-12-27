import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../localization/app_locale_provider.dart';
import '../localization/app_strings.dart';

/// Persisted reminder preference and current Android notification permission.
class FinanceReminderStatus {
  const FinanceReminderStatus({
    required this.isSupported,
    required this.isReady,
    required this.isEnabled,
    required this.notificationsAllowed,
  });

  final bool isSupported;
  final bool isReady;
  final bool isEnabled;
  final bool notificationsAllowed;
}

/// Schedules daily finance recording reminders on Android (07:00, 15:00, 23:00)
/// using inexact alarms so Finance Pulse never needs exact-alarm permissions.
class FinanceReminderNotificationService {
  FinanceReminderNotificationService._();

  static final FinanceReminderNotificationService instance =
      FinanceReminderNotificationService._();

  static const String _payload = 'finance_pulse_reminder';
  static const String _channelId = 'finance_pulse_reminders';
  static const String _enabledPreferenceKey = 'finance_pulse_reminders_enabled';
  static const List<int> _reminderHours = <int>[7, 15, 23];

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  VoidCallback? _onReminderTap;
  bool _pendingReminderTap = false;
  bool _isInitialized = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> initialize({bool scheduleNotifications = true}) async {
    if (!_isAndroid || _isInitialized) return;

    tz_data.initializeTimeZones();
    final localTimezone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(localTimezone.identifier));

    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_finance_pulse'),
      ),
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    _isInitialized = true;

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    final launchResponse = launchDetails?.notificationResponse;
    if (launchDetails?.didNotificationLaunchApp == true &&
        launchResponse?.payload == _payload) {
      _pendingReminderTap = true;
    }

    if (scheduleNotifications) {
      await syncEnabledSchedules();
    }
  }

  Future<FinanceReminderStatus> loadStatus() async {
    if (!_isAndroid) {
      return const FinanceReminderStatus(
        isSupported: false,
        isReady: false,
        isEnabled: false,
        notificationsAllowed: false,
      );
    }

    if (!_isInitialized) {
      await initialize(scheduleNotifications: false);
    }
    if (!_isInitialized) {
      return const FinanceReminderStatus(
        isSupported: true,
        isReady: false,
        isEnabled: false,
        notificationsAllowed: false,
      );
    }

    final enabled = await _readEnabledPreference();
    final notificationsAllowed = await _areNotificationsAllowed();

    if (enabled && notificationsAllowed) {
      await _scheduleDailyReminders();
    } else {
      await _cancelScheduledReminders();
    }

    return FinanceReminderStatus(
      isSupported: true,
      isReady: true,
      isEnabled: enabled,
      notificationsAllowed: notificationsAllowed,
    );
  }

  Future<bool> enableReminders({AppLanguage? language}) async {
    if (!_isAndroid) return false;
    if (!_isInitialized) await initialize(scheduleNotifications: false);
    if (!_isInitialized) return false;

    await _preferences.setBool(_enabledPreferenceKey, true);

    final permissionGranted = await requestPermission();
    if (!permissionGranted) {
      await _cancelScheduledReminders();
      return false;
    }

    try {
      await _scheduleDailyReminders(language: language);
    } catch (_) {
      await _preferences.setBool(_enabledPreferenceKey, false);
      await _cancelScheduledReminders();
      rethrow;
    }
    return true;
  }

  Future<void> disableReminders() async {
    if (!_isAndroid) return;
    if (!_isInitialized) await initialize(scheduleNotifications: false);
    if (!_isInitialized) return;

    await _preferences.setBool(_enabledPreferenceKey, false);
    await _cancelScheduledReminders();
  }

  Future<void> syncEnabledSchedules({AppLanguage? language}) async {
    if (!_isAndroid) return;
    if (!_isInitialized) await initialize(scheduleNotifications: false);
    if (!_isInitialized) return;

    final notificationsAllowed = await _areNotificationsAllowed();
    if (!notificationsAllowed) {
      await _cancelScheduledReminders();
      return;
    }

    if (await _readEnabledPreference()) {
      await _scheduleDailyReminders(language: language);
    } else {
      await _cancelScheduledReminders();
    }
  }

  Future<bool> requestPermission() async {
    if (!_isAndroid) return false;
    if (!_isInitialized) await initialize(scheduleNotifications: false);
    if (!_isInitialized) return false;

    final androidPlugin = _androidPlugin;
    if (androidPlugin == null) return false;

    try {
      if (await androidPlugin.areNotificationsEnabled() == true) {
        return true;
      }

      final requested = await androidPlugin.requestNotificationsPermission();
      if (requested == true) return true;
      return await androidPlugin.areNotificationsEnabled() ?? false;
    } catch (error, stackTrace) {
      debugPrint('Finance Pulse notification permission failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  Future<void> openNotificationSettings() async {
    if (!_isAndroid || !_isInitialized) return;
    try {
      await _androidPlugin?.openAppNotificationSettings();
    } catch (error, stackTrace) {
      debugPrint('Opening notification settings failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  void setOnReminderTap(VoidCallback? callback) {
    _onReminderTap = callback;

    if (callback != null && _pendingReminderTap) {
      _pendingReminderTap = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onReminderTap?.call();
      });
    }
  }

  AndroidFlutterLocalNotificationsPlugin? get _androidPlugin => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<bool> _areNotificationsAllowed() async {
    try {
      return await _androidPlugin?.areNotificationsEnabled() ?? false;
    } catch (error, stackTrace) {
      debugPrint('Checking notification permission failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  Future<bool> _readEnabledPreference() async {
    return (await _preferences.getBool(_enabledPreferenceKey)) ?? false;
  }

  Future<AppStrings> _resolveStrings(AppLanguage? override) async {
    if (override != null) return AppStrings(override);
    final saved = await _preferences.getString(appLanguagePreferenceKey);
    return AppStrings(AppLanguage.fromCode(saved));
  }

  Future<void> _cancelScheduledReminders() async {
    for (final hour in _reminderHours) {
      await _plugin.cancel(id: hour);
    }
  }

  Future<void> _scheduleDailyReminders({AppLanguage? language}) async {
    final strings = await _resolveStrings(language);
    final now = tz.TZDateTime.now(tz.local);

    for (final hour in _reminderHours) {
      var scheduledDate = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day,
        hour,
      );

      if (!scheduledDate.isAfter(now)) {
        scheduledDate = tz.TZDateTime(
          tz.local,
          now.year,
          now.month,
          now.day + 1,
          hour,
        );
      }

      await _plugin.zonedSchedule(
        id: hour,
        title: strings.reminderNotifTitle,
        body: strings.reminderNotifBody,
        scheduledDate: scheduledDate,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            strings.reminderChannelName,
            channelDescription: strings.reminderChannelDescription,
            icon: 'ic_stat_finance_pulse',
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.private,
            autoCancel: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.time,
        payload: _payload,
      );
    }
  }

  void _onNotificationResponse(NotificationResponse response) {
    if (response.payload != _payload) return;

    final callback = _onReminderTap;
    if (callback == null) {
      _pendingReminderTap = true;
      return;
    }
    callback();
  }
}
