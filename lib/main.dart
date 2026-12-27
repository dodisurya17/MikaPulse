import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app/app.dart';
import 'core/notifications/finance_reminder_notification_service.dart';
import 'features/backup/application/local_backup_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize EN and ID date formatting data up front so switching languages
  // at runtime is instantaneous without locale lookup errors.
  await Future.wait([
    initializeDateFormatting('en_US'),
    initializeDateFormatting('id_ID'),
  ]);

  // Restore local daily backup scheduling without blocking startup on failure.
  try {
    await LocalBackupScheduler.instance.initialize();
    await LocalBackupScheduler.instance.syncScheduleFromSavedSettings();
  } catch (error, stackTrace) {
    debugPrint('Finance Pulse backup scheduler initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  try {
    await FinanceReminderNotificationService.instance.initialize(
      scheduleNotifications: false,
    );
  } catch (error, stackTrace) {
    debugPrint('Finance Pulse notification initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  runApp(const ProviderScope(child: PulseApp()));
}
