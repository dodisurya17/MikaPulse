import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../../../core/finance/pulse_financial_math.dart';
import '../domain/loan_models.dart';

/// Abstraction for scheduling and cancelling individual local loan reminders.
abstract class LoanReminderScheduler {
  Future<bool> scheduleForLoan(LoanDetails details, {DateTime? now});

  Future<void> cancelForLoan(int loanId);

  Future<void> resyncAll(List<LoanDetails> loans, {DateTime? now});
}

/// Computes the next valid local trigger time for a loan reminder.
DateTime? computeNextLoanReminderTime({
  required DateTime configuredDateTime,
  required LoanReminderRecurrence recurrence,
  DateTime? now,
}) {
  final current = PulseFinancialMath.toLocalTimestamp(now ?? DateTime.now());
  final target = PulseFinancialMath.toLocalTimestamp(configuredDateTime);

  switch (recurrence) {
    case LoanReminderRecurrence.once:
      return target.isAfter(current) ? target : null;

    case LoanReminderRecurrence.daily:
      var candidate = DateTime(
        target.year,
        target.month,
        target.day,
        target.hour,
        target.minute,
      );
      if (!candidate.isAfter(current)) {
        candidate = DateTime(
          current.year,
          current.month,
          current.day,
          target.hour,
          target.minute,
        );
        if (!candidate.isAfter(current)) {
          candidate = DateTime(
            current.year,
            current.month,
            current.day + 1,
            target.hour,
            target.minute,
          );
        }
      }
      return candidate;

    case LoanReminderRecurrence.weekly:
      var candidate = DateTime(
        target.year,
        target.month,
        target.day,
        target.hour,
        target.minute,
      );
      if (!candidate.isAfter(current)) {
        final daysDiff = (target.weekday - current.weekday) % 7;
        candidate = DateTime(
          current.year,
          current.month,
          current.day + daysDiff,
          target.hour,
          target.minute,
        );
        if (!candidate.isAfter(current)) {
          candidate = DateTime(
            candidate.year,
            candidate.month,
            candidate.day + 7,
            target.hour,
            target.minute,
          );
        }
      }
      return candidate;

    case LoanReminderRecurrence.monthly:
      var year = target.year;
      var month = target.month;
      DateTime buildFor(int y, int m) {
        final maxDay = DateTime(y, m + 1, 0).day;
        final day = target.day <= maxDay ? target.day : maxDay;
        return DateTime(y, m, day, target.hour, target.minute);
      }

      var candidate = buildFor(year, month);
      if (!candidate.isAfter(current)) {
        year = current.year;
        month = current.month;
        candidate = buildFor(year, month);
        if (!candidate.isAfter(current)) {
          candidate = buildFor(year, month + 1);
        }
      }
      return candidate;
  }
}

/// Android local notification scheduler for individual loans.
///
/// Uses dedicated notification ID space `2_000_000 + loanId` and dedicated
/// channel `mika_loan_reminders` so daily finance reminders (`0..2`) and
/// Mika's Corner schedules (`1_000_000..1_400_000`) are never affected.
class AndroidLoanReminderScheduler implements LoanReminderScheduler {
  AndroidLoanReminderScheduler._();

  static final AndroidLoanReminderScheduler instance =
      AndroidLoanReminderScheduler._();

  static const String channelId = 'mika_loan_reminders';
  static const String channelName = 'Pengingat Pinjaman';
  static const String channelDescription =
      'Pengingat khusus untuk menindaklanjuti pinjaman yang belum lunas.';
  static const int notificationIdBase = 2000000;

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  bool get _isAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  static int notificationIdForLoan(int loanId) => notificationIdBase + loanId;

  static String buildNotificationTitle() => 'Loan Reminder';

  static String buildNotificationBody(String borrowerName) =>
      'Remember to follow up with ${borrowerName.trim()} about the outstanding loan.';

  Future<void> _ensureInitialized() async {
    if (!_isAndroid || _initialized) return;
    tz_data.initializeTimeZones();
    try {
      final localTimezone = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(localTimezone.identifier));
    } catch (_) {
      // Keep default local location if timezone lookup fails.
    }
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_mika'),
      ),
    );
    _initialized = true;
  }

  Future<bool> _areNotificationsAllowed() async {
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final enabled = await androidPlugin?.areNotificationsEnabled();
    return enabled ?? true;
  }

  Future<bool> requestPermissionIfNeeded() async {
    if (!_isAndroid) return false;
    await _ensureInitialized();
    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >();
    final alreadyAllowed = await androidPlugin?.areNotificationsEnabled();
    if (alreadyAllowed == true) return true;
    final granted = await androidPlugin?.requestNotificationsPermission();
    return granted ?? false;
  }

  @override
  Future<bool> scheduleForLoan(LoanDetails details, {DateTime? now}) async {
    final loan = details.loan;
    // Always cancel first to prevent duplicate or stale reminders.
    await cancelForLoan(loan.id);

    if (details.isSettled ||
        details.isVoided ||
        !loan.reminderEnabled ||
        loan.reminderDateTime == null) {
      return false;
    }

    if (!_isAndroid) return false;
    await _ensureInitialized();

    final allowed = await _areNotificationsAllowed();
    if (!allowed) return false;

    final nextLocal = computeNextLoanReminderTime(
      configuredDateTime: loan.reminderDateTime!,
      recurrence: details.reminderRecurrence,
      now: now,
    );
    if (nextLocal == null) return false;

    final scheduledTz = tz.TZDateTime(
      tz.local,
      nextLocal.year,
      nextLocal.month,
      nextLocal.day,
      nextLocal.hour,
      nextLocal.minute,
    );

    final matchDateTimeComponents = switch (details.reminderRecurrence) {
      LoanReminderRecurrence.once => null,
      LoanReminderRecurrence.daily => DateTimeComponents.time,
      LoanReminderRecurrence.weekly => DateTimeComponents.dayOfWeekAndTime,
      LoanReminderRecurrence.monthly => DateTimeComponents.dayOfMonthAndTime,
    };

    await _plugin.zonedSchedule(
      id: notificationIdForLoan(loan.id),
      title: buildNotificationTitle(),
      body: buildNotificationBody(loan.borrowerName),
      scheduledDate: scheduledTz,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          channelId,
          channelName,
          channelDescription: channelDescription,
          icon: 'ic_stat_mika',
          importance: Importance.defaultImportance,
          priority: Priority.defaultPriority,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: matchDateTimeComponents,
      payload: 'loan_reminder:${loan.id}',
    );
    return true;
  }

  @override
  Future<void> cancelForLoan(int loanId) async {
    if (!_isAndroid) return;
    await _ensureInitialized();
    await _plugin.cancel(id: notificationIdForLoan(loanId));
  }

  @override
  Future<void> resyncAll(List<LoanDetails> loans, {DateTime? now}) async {
    if (!_isAndroid) return;
    await _ensureInitialized();
    for (final item in loans) {
      if (item.isSettled ||
          item.isVoided ||
          !item.loan.reminderEnabled ||
          item.loan.reminderDateTime == null) {
        await cancelForLoan(item.loan.id);
      } else {
        await scheduleForLoan(item, now: now);
      }
    }
  }
}
