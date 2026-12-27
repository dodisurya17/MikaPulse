import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';
import 'app/theme/pulse_theme_provider.dart';
import 'app/theme/pulse_theme_repository.dart';
import 'core/notifications/mika_reminder_notification_service.dart';
import 'features/backup/application/pulse_backup_scheduler.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restore saved theme before first frame so Midnight and preset themes apply
  // with zero startup flash.
  final themeRepository = PulseThemeRepository();
  final initialThemeId = await themeRepository.loadThemeId();

  // Restore background backup scheduling without blocking app startup on a
  // non-critical failure. No local AI runtime/model is initialized anymore.
  try {
    await PulseBackupScheduler.instance.initialize();
    await PulseBackupScheduler.instance.syncScheduleFromSavedSettings();
  } catch (error, stackTrace) {
    debugPrint('PULSE backup scheduler initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  // Finance reminders and Mika's Corner notifications share one plugin
  // instance, but keep independent channels, preferences, and notification IDs.
  try {
    await MikaReminderNotificationService.instance.initialize(
      scheduleNotifications: false,
    );
  } catch (error, stackTrace) {
    debugPrint('Mika notification initialization failed: $error');
    debugPrintStack(stackTrace: stackTrace);
  }

  runApp(
    ProviderScope(
      overrides: [
        pulseThemeRepositoryProvider.overrideWithValue(themeRepository),
        initialPulseThemeIdProvider.overrideWithValue(initialThemeId),
      ],
      child: const PulseApp(),
    ),
  );
}
