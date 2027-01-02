import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/finance/pulse_financial_math.dart';
import '../domain/my_bike_models.dart';

/// Abstraction for scheduling local My Bike odometer and maintenance reminders.
///
/// Reuses the app's existing local notification plugin without creating any
/// extra background services and without ever requesting location permissions.
abstract class MyBikeReminderScheduler {
  Future<bool> scheduleOdometerReminder({
    required DateTime scheduledAt,
    DateTime? now,
  });

  Future<void> cancelOdometerReminder();

  Future<bool> scheduleMaintenanceReminder({
    required MaintenanceEvaluation evaluation,
    DateTime? now,
  });

  Future<void> cancelMaintenanceReminder(int scheduleId);
}

/// Android local notification implementation for My Bike.
///
/// Uses dedicated channel `mika_my_bike_reminders` and notification ID space:
/// - `3_000_001`: Weekly manual odometer checkpoint reminder
/// - `3_100_000 + scheduleId`: Individual maintenance schedule alerts
///
/// Never overlaps with Finance reminders (`7, 15, 23`), Mika's Corner
/// (`1_000_000..1_399_999`), or Loan reminders (`2_000_000+`).
class AndroidMyBikeReminderScheduler implements MyBikeReminderScheduler {
  AndroidMyBikeReminderScheduler._();

  static final AndroidMyBikeReminderScheduler instance =
      AndroidMyBikeReminderScheduler._();

  static const String channelId = 'mika_my_bike_reminders';
  static const String channelName = 'My Bike Reminders';
  static const String channelDescription =
      'Weekly motorcycle odometer checkpoints and maintenance alerts.';

  static const int odometerNotificationId = 3000001;
  static const int maintenanceNotificationIdBase = 3100000;

  static const String odometerPayload = 'my_bike_odometer_reminder';
  static const String maintenancePayloadPrefix =
      'my_bike_maintenance_reminder:';

  static const String odometerNotificationTitle = 'My Bike — Odometer Check';
  static const String odometerNotificationBody =
      "Time to update your motorcycle's odometer reading. Enter the latest "
      'kilometer value to keep maintenance tracking accurate.';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static int maintenanceNotificationId(int scheduleId) =>
      maintenanceNotificationIdBase + scheduleId;

  Future<void> _ensureInitialized() async {
    if (!_isAndroid || _initialized) return;
    tz_data.initializeTimeZones();
    try {
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
    } catch (_) {
      // Keep default local timezone fallback if lookup fails.
    }
    _initialized = true;
  }

  Future<bool> _areNotificationsAllowed() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    if (androidPlugin == null) return false;
    try {
      return await androidPlugin.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<bool> scheduleOdometerReminder({
    required DateTime scheduledAt,
    DateTime? now,
  }) async {
    if (!_isAndroid) return false;
    await _ensureInitialized();
    if (!await _areNotificationsAllowed()) return false;

    final localNow = PulseFinancialMath.toLocalTimestamp(now ?? DateTime.now());
    var localTarget = PulseFinancialMath.toLocalTimestamp(scheduledAt);
    if (!localTarget.isAfter(localNow)) {
      localTarget = localNow.add(const Duration(minutes: 1));
    }

    // Cancel prior odometer reminder first so repeated notifications never pile up.
    await _plugin.cancel(id: odometerNotificationId);

    final tzScheduled = tz.TZDateTime(
      tz.local,
      localTarget.year,
      localTarget.month,
      localTarget.day,
      localTarget.hour,
      localTarget.minute,
    );

    try {
      await _plugin.zonedSchedule(
        id: odometerNotificationId,
        title: odometerNotificationTitle,
        body: odometerNotificationBody,
        scheduledDate: tzScheduled,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            icon: 'ic_stat_mika',
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.private,
            autoCancel: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        payload: odometerPayload,
      );
      return true;
    } catch (error, stackTrace) {
      debugPrint('My Bike odometer reminder scheduling failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  @override
  Future<void> cancelOdometerReminder() async {
    if (!_isAndroid) return;
    try {
      await _plugin.cancel(id: odometerNotificationId);
    } catch (error) {
      debugPrint('My Bike odometer reminder cancel failed: $error');
    }
  }

  @override
  Future<bool> scheduleMaintenanceReminder({
    required MaintenanceEvaluation evaluation,
    DateTime? now,
  }) async {
    if (!_isAndroid) return false;
    await _ensureInitialized();
    if (!evaluation.reminderEnabled || !evaluation.status.needsAttention) {
      await cancelMaintenanceReminder(evaluation.scheduleId);
      return false;
    }
    if (!await _areNotificationsAllowed()) return false;

    final notifId = maintenanceNotificationId(evaluation.scheduleId);
    final title = 'My Bike — ${evaluation.title} (${evaluation.status.label})';
    final body = _buildMaintenanceBody(evaluation);

    try {
      await _plugin.show(
        id: notifId,
        title: title,
        body: body,
        notificationDetails: const NotificationDetails(
          android: AndroidNotificationDetails(
            channelId,
            channelName,
            channelDescription: channelDescription,
            icon: 'ic_stat_mika',
            importance: Importance.high,
            priority: Priority.high,
            category: AndroidNotificationCategory.reminder,
            visibility: NotificationVisibility.private,
            autoCancel: true,
          ),
        ),
        payload: '$maintenancePayloadPrefix${evaluation.scheduleId}',
      );
      return true;
    } catch (error, stackTrace) {
      debugPrint('My Bike maintenance notification failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return false;
    }
  }

  @override
  Future<void> cancelMaintenanceReminder(int scheduleId) async {
    if (!_isAndroid) return;
    try {
      await _plugin.cancel(id: maintenanceNotificationId(scheduleId));
    } catch (error) {
      debugPrint('My Bike maintenance reminder cancel failed: $error');
    }
  }

  static String _buildMaintenanceBody(MaintenanceEvaluation eval) {
    final parts = <String>[];
    if (eval.remainingKm != null) {
      if (eval.remainingKm! < 0) {
        parts.add(
          '${BikeMetricsFormatter.formatKm(eval.remainingKm!.abs())} overdue',
        );
      } else if (eval.remainingKm! <= 0.005) {
        parts.add('distance interval reached');
      } else {
        parts.add(
          '${BikeMetricsFormatter.formatKm(eval.remainingKm!)} remaining',
        );
      }
    }
    if (eval.remainingDays != null) {
      if (eval.remainingDays! < 0) {
        parts.add('${eval.remainingDays!.abs()} days overdue');
      } else if (eval.remainingDays! == 0) {
        parts.add('due today');
      } else {
        parts.add('${eval.remainingDays!} days remaining');
      }
    }
    final detail = parts.isEmpty
        ? 'Service check recommended.'
        : parts.join(' · ');
    return '${eval.title} is ${eval.status.label.toLowerCase()} ($detail).';
  }
}
