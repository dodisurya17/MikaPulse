import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/core/notifications/mika_reminder_notification_service.dart';
import 'package:myfinance/features/notifications/presentation/widgets/pulse_notification_settings_card.dart';

class _FakeNotificationBackend {
  _FakeNotificationBackend({
    this.remindersEnabled = true,
    this.cornerEnabled = true,
    this.notificationsAllowed = true,
  });

  bool remindersEnabled;
  bool cornerEnabled;
  bool notificationsAllowed;
  int openSettingsCalls = 0;

  PulseNotificationSettingsAdapter toAdapter() {
    return PulseNotificationSettingsAdapter(
      loadReminderStatus: () async => MikaReminderStatus(
        isSupported: true,
        isReady: true,
        isEnabled: remindersEnabled,
        notificationsAllowed: notificationsAllowed,
      ),
      loadCornerStatus: () async => MikaCornerNotificationStatus(
        isSupported: true,
        isReady: true,
        isEnabled: cornerEnabled,
        notificationsAllowed: notificationsAllowed,
      ),
      enableReminders: () async {
        remindersEnabled = true;
        return notificationsAllowed;
      },
      disableReminders: () async {
        remindersEnabled = false;
      },
      enableCornerNotifications: () async {
        cornerEnabled = true;
        return notificationsAllowed;
      },
      disableCornerNotifications: () async {
        cornerEnabled = false;
      },
      openNotificationSettings: () async {
        openSettingsCalls++;
      },
    );
  }
}

void main() {
  group('PulseNotificationSettingsCard', () {
    testWidgets(
      'keeps master and subordinate toggles consistent across interactions',
      (tester) async {
        final backend = _FakeNotificationBackend(
          remindersEnabled: true,
          cornerEnabled: true,
          notificationsAllowed: true,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: PulseNotificationSettingsCard(
                  adapter: backend.toAdapter(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Notifications'), findsOneWidget);
        expect(find.text('Finance reminders'), findsOneWidget);
        expect(find.text("Notifikasi Mika's Corner"), findsOneWidget);

        Switch switchOf(String key) =>
            tester.widget<Switch>(find.byKey(ValueKey(key)));

        expect(switchOf('notifications-master-switch').value, isTrue);
        expect(switchOf('notifications-reminders-switch').value, isTrue);
        expect(switchOf('notifications-mika-corner-switch').value, isTrue);

        // Turning master OFF disables both subordinate preferences.
        await tester.tap(
          find.byKey(const ValueKey('notifications-master-switch')),
        );
        await tester.pumpAndSettle();

        expect(backend.remindersEnabled, isFalse);
        expect(backend.cornerEnabled, isFalse);
        expect(switchOf('notifications-master-switch').value, isFalse);
        expect(switchOf('notifications-reminders-switch').value, isFalse);
        expect(switchOf('notifications-mika-corner-switch').value, isFalse);

        // Turning Finance reminders ON turns master ON too.
        await tester.tap(
          find.byKey(const ValueKey('notifications-reminders-switch')),
        );
        await tester.pumpAndSettle();

        expect(backend.remindersEnabled, isTrue);
        expect(backend.cornerEnabled, isFalse);
        expect(switchOf('notifications-master-switch').value, isTrue);
        expect(switchOf('notifications-reminders-switch').value, isTrue);
        expect(switchOf('notifications-mika-corner-switch').value, isFalse);
      },
    );

    testWidgets(
      'accurately reports Android OS permission denial without pretending toggles are active',
      (tester) async {
        final backend = _FakeNotificationBackend(
          remindersEnabled: true,
          cornerEnabled: true,
          notificationsAllowed: false,
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.themeDataFor(PulseThemeId.midnight),
            home: Scaffold(
              body: Padding(
                padding: const EdgeInsets.all(16),
                child: PulseNotificationSettingsCard(
                  adapter: backend.toAdapter(),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final master = tester.widget<Switch>(
          find.byKey(const ValueKey('notifications-master-switch')),
        );
        final reminders = tester.widget<Switch>(
          find.byKey(const ValueKey('notifications-reminders-switch')),
        );
        final corner = tester.widget<Switch>(
          find.byKey(const ValueKey('notifications-mika-corner-switch')),
        );

        // Must NOT pretend notifications are active when OS blocks them.
        expect(master.value, isFalse);
        expect(reminders.value, isFalse);
        expect(corner.value, isFalse);

        expect(
          find.byKey(const ValueKey('notifications-os-blocked-banner')),
          findsOneWidget,
        );
        expect(find.text('System notifications are off'), findsOneWidget);

        await tester.tap(
          find.byKey(const ValueKey('notifications-open-settings-button')),
        );
        await tester.pump();
        expect(backend.openSettingsCalls, 1);
      },
    );
  });
}
