import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'package:myfinance/features/mika_corner/domain/mika_corner_notification_plan.dart';
import 'package:myfinance/features/my_bike/application/my_bike_reminder_scheduler.dart';

/// The user's persisted reminder preference and the current Android permission.
class MikaReminderStatus {
  const MikaReminderStatus({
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

class MikaCornerNotificationStatus {
  const MikaCornerNotificationStatus({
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

/// Schedules finance reminders and Mika's Corner notes on Android.
///
/// Finance reminders repeat at 07:00, 15:00 and 23:00. Corner notes are
/// scheduled 3–4 times per day in a 14-day rolling window. Both use inexact
/// alarms so PULSE does not need Android's special exact-alarm permission.
class MikaReminderNotificationService {
  MikaReminderNotificationService._();

  static final MikaReminderNotificationService instance =
      MikaReminderNotificationService._();

  static const String _payload = 'mika_finance_reminder';
  static const String _cornerPayload = 'mika_corner_note';
  static const String _channelId = 'mika_finance_reminders';
  static const String _channelName = 'Pengingat keuangan Mika';
  static const String _channelDescription =
      'Pengingat rutin untuk mencatat pemasukan dan pengeluaran.';
  static const String _enabledPreferenceKey = 'mika_reminders_enabled';
  static const String _cornerEnabledPreferenceKey =
      'mika_corner_notifications_enabled';
  static const List<int> _reminderHours = <int>[7, 15, 23];
  static const String _cornerChannelId = 'mika_corner_notes';
  static const String _cornerChannelName = "Catatan kecil Mika";
  static const String _cornerChannelDescription =
      'Beberapa pesan ringan dari Mika sepanjang hari.';
  static const int _cornerNotificationIdBase = 1000000;
  static const int _cornerNotificationIdRange = 400000;
  static const int _cornerScheduleDays = 14;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();

  VoidCallback? _onReminderTap;
  VoidCallback? _onCornerNotificationTap;
  VoidCallback? _onMyBikeOdometerTap;
  VoidCallback? _onMyBikeMaintenanceTap;
  bool _pendingReminderTap = false;
  bool _pendingCornerNotificationTap = false;
  bool _pendingMyBikeOdometerTap = false;
  bool _pendingMyBikeMaintenanceTap = false;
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
        android: AndroidInitializationSettings('ic_stat_mika'),
      ),
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    _isInitialized = true;

    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    final launchResponse = launchDetails?.notificationResponse;
    if (launchDetails?.didNotificationLaunchApp == true) {
      final launchPayload = launchResponse?.payload;
      if (launchPayload == _payload) {
        _pendingReminderTap = true;
      } else if (launchPayload == _cornerPayload) {
        _pendingCornerNotificationTap = true;
      } else if (launchPayload ==
          AndroidMyBikeReminderScheduler.odometerPayload) {
        _pendingMyBikeOdometerTap = true;
      } else if (launchPayload != null &&
          launchPayload.startsWith(
            AndroidMyBikeReminderScheduler.maintenancePayloadPrefix,
          )) {
        _pendingMyBikeMaintenanceTap = true;
      }
    }

    if (scheduleNotifications) {
      // Keep the original finance-reminder preference and IDs unchanged.
      final financeRemindersEnabled = await _readOrMigrateEnabledPreference();
      // Mika's Corner notes are enabled by default, but can be disabled in Profile.
      final cornerNotificationsEnabled =
          await _readOrInitializeCornerEnabledPreference();
      final notificationsAllowed = await _areNotificationsAllowed();

      if (financeRemindersEnabled && notificationsAllowed) {
        await _scheduleDailyReminders();
      } else {
        await _cancelScheduledReminders();
      }

      if (cornerNotificationsEnabled && notificationsAllowed) {
        await _scheduleCornerNotifications();
      } else {
        await _cancelScheduledCornerNotifications();
      }
    }
  }

  /// Reads the current setting and reconciles pending notifications.
  /// Call this when the Profile page opens and when the app resumes from
  /// Android settings, in case notification access was changed externally.
  Future<MikaReminderStatus> loadStatus() async {
    if (!_isAndroid) {
      return const MikaReminderStatus(
        isSupported: false,
        isReady: false,
        isEnabled: false,
        notificationsAllowed: false,
      );
    }

    if (!_isInitialized) {
      await initialize();
    }
    if (!_isInitialized) {
      return const MikaReminderStatus(
        isSupported: true,
        isReady: false,
        isEnabled: false,
        notificationsAllowed: false,
      );
    }

    final enabled = await _readOrMigrateEnabledPreference();
    final notificationsAllowed = await _areNotificationsAllowed();

    if (enabled && notificationsAllowed) {
      await _scheduleDailyReminders();
    } else {
      await _cancelScheduledReminders();
    }

    return MikaReminderStatus(
      isSupported: true,
      isReady: true,
      isEnabled: enabled,
      notificationsAllowed: notificationsAllowed,
    );
  }

  /// Enables reminders after the user grants notification permission.
  /// Returns false when permission is not granted or the platform is invalid.
  Future<bool> enableReminders() async {
    if (!_isAndroid) return false;
    if (!_isInitialized) await initialize();
    if (!_isInitialized) return false;

    // Persist the user's intent before requesting the system permission. If
    // Android denies it, the Profile page can still show the setting as on and
    // offer a direct link to Android notification settings.
    await _preferences.setBool(_enabledPreferenceKey, true);

    final permissionGranted = await requestPermission();
    if (!permissionGranted) {
      await _cancelScheduledReminders();
      return false;
    }

    try {
      await _scheduleDailyReminders();
      if (await _readOrInitializeCornerEnabledPreference()) {
        await _scheduleCornerNotifications();
      }
    } catch (_) {
      await _preferences.setBool(_enabledPreferenceKey, false);
      await _cancelScheduledReminders();
      rethrow;
    }
    return true;
  }

  /// Disables only Mika's reminders; other app notifications are untouched.
  Future<void> disableReminders() async {
    if (!_isAndroid) return;
    if (!_isInitialized) await initialize();
    if (!_isInitialized) return;

    await _preferences.setBool(_enabledPreferenceKey, false);
    await _cancelScheduledReminders();
  }

  Future<MikaCornerNotificationStatus> loadCornerStatus() async {
    if (!_isAndroid) {
      return const MikaCornerNotificationStatus(
        isSupported: false,
        isReady: false,
        isEnabled: true,
        notificationsAllowed: false,
      );
    }

    if (!_isInitialized) await initialize();
    if (!_isInitialized) {
      return const MikaCornerNotificationStatus(
        isSupported: true,
        isReady: false,
        isEnabled: true,
        notificationsAllowed: false,
      );
    }

    final enabled = await _readOrInitializeCornerEnabledPreference();
    final notificationsAllowed = await _areNotificationsAllowed();
    if (enabled && notificationsAllowed) {
      await _scheduleCornerNotifications();
    }

    return MikaCornerNotificationStatus(
      isSupported: true,
      isReady: true,
      isEnabled: enabled,
      notificationsAllowed: notificationsAllowed,
    );
  }

  Future<bool> enableCornerNotifications() async {
    if (!_isAndroid) return false;
    if (!_isInitialized) await initialize();
    if (!_isInitialized) return false;

    await _preferences.setBool(_cornerEnabledPreferenceKey, true);
    final permissionGranted = await requestPermission();
    if (!permissionGranted) return false;

    await _scheduleCornerNotifications();
    return true;
  }

  Future<void> disableCornerNotifications() async {
    if (!_isAndroid) return;
    if (!_isInitialized) await initialize();
    if (!_isInitialized) return;

    await _preferences.setBool(_cornerEnabledPreferenceKey, false);
    await _cancelScheduledCornerNotifications();
  }

  /// Reconciles both enabled notification schedules after the Android
  /// permission prompt has been accepted on the first app launch.
  Future<void> syncEnabledSchedules() async {
    if (!_isAndroid) return;
    if (!_isInitialized) await initialize();
    if (!_isInitialized) return;
    final notificationsAllowed = await _areNotificationsAllowed();
    if (!notificationsAllowed) return;

    if (await _readOrMigrateEnabledPreference()) {
      await _scheduleDailyReminders();
    } else {
      await _cancelScheduledReminders();
    }

    if (await _readOrInitializeCornerEnabledPreference()) {
      await _scheduleCornerNotifications();
    } else {
      await _cancelScheduledCornerNotifications();
    }
  }

  /// Requests notification permission when needed (Android 13+).
  /// On older Android versions this also checks whether app notifications are
  /// enabled at the system level.
  Future<bool> requestPermission() async {
    if (!_isAndroid) return false;
    if (!_isInitialized) await initialize();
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
      debugPrint('Mika notification permission request failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  /// Opens this app's notification settings in Android Settings.
  Future<void> openNotificationSettings() async {
    if (!_isAndroid || !_isInitialized) return;
    try {
      await _androidPlugin?.openAppNotificationSettings();
    } catch (error, stackTrace) {
      debugPrint('Opening Mika notification settings failed: $error');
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

  void setOnCornerNotificationTap(VoidCallback? callback) {
    _onCornerNotificationTap = callback;

    if (callback != null && _pendingCornerNotificationTap) {
      _pendingCornerNotificationTap = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onCornerNotificationTap?.call();
      });
    }
  }

  void setOnMyBikeOdometerTap(VoidCallback? callback) {
    _onMyBikeOdometerTap = callback;

    if (callback != null && _pendingMyBikeOdometerTap) {
      _pendingMyBikeOdometerTap = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onMyBikeOdometerTap?.call();
      });
    }
  }

  void setOnMyBikeMaintenanceTap(VoidCallback? callback) {
    _onMyBikeMaintenanceTap = callback;

    if (callback != null && _pendingMyBikeMaintenanceTap) {
      _pendingMyBikeMaintenanceTap = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _onMyBikeMaintenanceTap?.call();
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
      debugPrint('Checking Mika notification permission failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  Future<bool> _readOrMigrateEnabledPreference() async {
    final savedValue = await _preferences.getBool(_enabledPreferenceKey);
    if (savedValue != null) return savedValue;

    final pendingRequests = await _plugin.pendingNotificationRequests();
    final wasAlreadyEnabled = pendingRequests.any(
      (request) =>
          _reminderHours.contains(request.id) && request.payload == _payload,
    );
    await _preferences.setBool(_enabledPreferenceKey, wasAlreadyEnabled);
    return wasAlreadyEnabled;
  }

  Future<bool> _readOrInitializeCornerEnabledPreference() async {
    final savedValue = await _preferences.getBool(_cornerEnabledPreferenceKey);
    if (savedValue != null) return savedValue;

    await _preferences.setBool(_cornerEnabledPreferenceKey, true);
    return true;
  }

  Future<void> _cancelScheduledReminders() async {
    for (final hour in _reminderHours) {
      await _plugin.cancel(id: hour);
    }
  }

  Future<void> _cancelScheduledCornerNotifications() async {
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      final id = request.id;
      if (id >= _cornerNotificationIdBase &&
          id < _cornerNotificationIdBase + _cornerNotificationIdRange) {
        await _plugin.cancel(id: id);
      }
    }
  }

  int _cornerNotificationId(DateTime date, int slotIndex) {
    final dayNumber =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    return _cornerNotificationIdBase + (dayNumber % 100000) * 4 + slotIndex;
  }

  Future<void> _scheduleCornerNotifications() async {
    if (!_isAndroid || !_isInitialized) return;

    final now = tz.TZDateTime.now(tz.local);
    final pending = await _plugin.pendingNotificationRequests();
    final pendingIds = pending.map((request) => request.id).toSet();
    final expectedIds = <int>{};

    for (var dayOffset = 0; dayOffset < _cornerScheduleDays; dayOffset++) {
      // Construct calendar dates rather than adding 24-hour durations, so
      // daylight-saving transitions cannot shift the planned local clock time.
      final date = DateTime(now.year, now.month, now.day + dayOffset);
      final plan = MikaCornerNotificationPlan.forDate(date);

      for (var slotIndex = 0; slotIndex < plan.length; slotIndex++) {
        final slot = plan[slotIndex];
        final notificationId = _cornerNotificationId(date, slotIndex);
        expectedIds.add(notificationId);
        final scheduledDate = tz.TZDateTime(
          tz.local,
          date.year,
          date.month,
          date.day,
          slot.hour,
          slot.minute,
        );
        if (!scheduledDate.isAfter(now) ||
            pendingIds.contains(notificationId)) {
          continue;
        }

        await _plugin.zonedSchedule(
          id: notificationId,
          title: slot.title,
          body: slot.body,
          scheduledDate: scheduledDate,
          notificationDetails: const NotificationDetails(
            android: AndroidNotificationDetails(
              _cornerChannelId,
              _cornerChannelName,
              channelDescription: _cornerChannelDescription,
              icon: 'ic_stat_mika',
              largeIcon: DrawableResourceAndroidBitmap('mika_chibi'),
              importance: Importance.defaultImportance,
              priority: Priority.defaultPriority,
              visibility: NotificationVisibility.private,
              playSound: false,
              enableVibration: false,
              autoCancel: true,
            ),
          ),
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          payload: _cornerPayload,
        );
      }
    }

    // Prune expired/out-of-window Corner IDs only. Finance reminder IDs are
    // outside this namespace and are never touched here.
    for (final request in pending) {
      final id = request.id;
      if (id >= _cornerNotificationIdBase &&
          id < _cornerNotificationIdBase + _cornerNotificationIdRange &&
          !expectedIds.contains(id)) {
        await _plugin.cancel(id: id);
      }
    }
  }

  Future<void> _scheduleDailyReminders() async {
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
        title: 'Saatnya catat keuanganmu!',
        body: 'Jangan lupa catat keuanganmu hari ini, ya! — Mika',
        scheduledDate: scheduledDate,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDescription,
            icon: 'ic_stat_mika',
            largeIcon: DrawableResourceAndroidBitmap('mika_chibi'),
            styleInformation: BigPictureStyleInformation(
              DrawableResourceAndroidBitmap('mika_chibi'),
              summaryText: 'Jangan lupa catat keuanganmu hari ini, ya! — Mika',
              hideExpandedLargeIcon: true,
            ),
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
    final payload = response.payload;
    if (payload == AndroidMyBikeReminderScheduler.odometerPayload) {
      final callback = _onMyBikeOdometerTap;
      if (callback == null) {
        _pendingMyBikeOdometerTap = true;
        return;
      }
      callback();
      return;
    }

    if (payload != null &&
        payload.startsWith(
          AndroidMyBikeReminderScheduler.maintenancePayloadPrefix,
        )) {
      final callback = _onMyBikeMaintenanceTap;
      if (callback == null) {
        _pendingMyBikeMaintenanceTap = true;
        return;
      }
      callback();
      return;
    }

    if (payload == _cornerPayload) {
      final callback = _onCornerNotificationTap;
      if (callback == null) {
        _pendingCornerNotificationTap = true;
        return;
      }
      callback();
      return;
    }

    if (payload != _payload) return;

    final callback = _onReminderTap;
    if (callback == null) {
      _pendingReminderTap = true;
      return;
    }

    callback();
  }
}
