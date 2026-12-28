import 'package:drift/native.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/core/database/database_provider.dart';
import 'package:myfinance/features/backup/presentation/pages/backup_page.dart';
import 'package:myfinance/features/profile/presentation/pages/appearance_page.dart';
import 'package:myfinance/features/profile/presentation/pages/profile_page.dart';

final InMemorySharedPreferencesAsync testPreferences =
    InMemorySharedPreferencesAsync.empty();

void main() {
  late AppDatabase database;

  setUp(() async {
    // Register the in-memory implementation before Mika's service is created.
    SharedPreferencesAsyncPlatform.instance = testPreferences;

    // Reset preferences between tests without replacing the platform instance.
    await testPreferences.clear(
      const ClearPreferencesParameters(filter: PreferencesFilters()),
      const SharedPreferencesOptions(),
    );

    database = AppDatabase.forTesting(NativeDatabase.memory());

    // Initialize the in-memory schema and default profile row.
    await database.select(database.appProfiles).get();
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpProfilePage(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWith((ref) => database)],
        child: MaterialApp(home: ProfilePage(onOpenWallets: () {})),
      ),
    );

    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
  }

  // Profile contains an asynchronously initialized backup card with an
  // indeterminate LinearProgressIndicator. pumpAndSettle would wait forever
  // while that indicator schedules frames, so bottom-sheet route transitions
  // use bounded pumps instead of waiting for the entire screen to become idle.
  Future<void> pumpSheetTransition(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

  // The focused text field can keep cursor/IME frames active after the dialog
  // entrance. Pump only the dialog transition and delayed focus interval.
  Future<void> pumpDialogTransition(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }

  Future<void> openEditDialog(WidgetTester tester) async {
    await tester.tap(find.byTooltip('Edit profile'));
    await pumpSheetTransition(tester);
    await tester.tap(find.text('Edit display name'));
    await pumpDialogTransition(tester);

    expect(find.byType(TextFormField), findsOneWidget);
  }

  Future<void> unmountProfilePage(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('profile editor offers both photo and display name actions', (
    tester,
  ) async {
    await pumpProfilePage(tester);

    await tester.tap(find.byTooltip('Edit profile'));
    await pumpSheetTransition(tester);

    expect(find.text('Change profile photo'), findsOneWidget);
    expect(find.text('Edit display name'), findsOneWidget);

    Navigator.of(tester.element(find.text('Edit profile'))).pop();
    await pumpSheetTransition(tester);
    await unmountProfilePage(tester);
  });

  testWidgets(
    'profile includes Appearance entry showing active theme and style',
    (tester) async {
      await pumpProfilePage(tester);

      final appearanceTile = find.text('Appearance');
      await tester.scrollUntilVisible(
        appearanceTile,
        200,
        scrollable: find.byType(Scrollable).first,
      );

      expect(appearanceTile, findsOneWidget);
      expect(find.text('Ocean Mist · Clean Minimal'), findsOneWidget);

      await tester.tap(appearanceTile);
      await pumpSheetTransition(tester);

      expect(find.text('Color Theme'), findsOneWidget);
      expect(find.text('Midnight'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await unmountProfilePage(tester);
    },
  );

  testWidgets(
    'Appearance menu contains Total Balance background customization and layout preferences',
    (tester) async {
      await pumpProfilePage(tester);

      // Simplified Profile screen no longer shows Total Balance cards inline.
      expect(find.text('Total Balance background'), findsNothing);
      expect(find.text('Total Balance layout'), findsNothing);

      await tester.tap(find.text('Appearance'));
      await pumpSheetTransition(tester);
      expect(find.byType(AppearancePage), findsOneWidget);

      final editor = find.text('Choose & crop photo');
      await tester.scrollUntilVisible(
        editor,
        240,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Total Balance background'), findsOneWidget);
      expect(editor, findsOneWidget);
      expect(find.text('Use Mika default'), findsNothing);

      final centerOption = find.text('Center');
      await tester.scrollUntilVisible(
        centerOption,
        220,
        scrollable: find.byType(Scrollable).first,
      );

      expect(find.text('Total Balance layout'), findsOneWidget);
      expect(find.text('Left'), findsOneWidget);
      expect(centerOption, findsOneWidget);
      expect(find.text('Right'), findsOneWidget);

      await tester.tap(centerOption);
      await tester.pump(const Duration(milliseconds: 180));

      final savedAlignment = await SharedPreferencesAsync().getString(
        'pulse_total_balance_alignment',
      );
      expect(savedAlignment, 'center');

      await unmountProfilePage(tester);
    },
  );

  testWidgets(
    'profile includes Backup entry opening Cloud Backup and Local Backup',
    (tester) async {
      await pumpProfilePage(tester);

      // Simplified Profile screen hides full backup cards behind the Backup menu.
      expect(find.text('Cloud Backup'), findsNothing);
      expect(find.text('Local Backup'), findsNothing);

      final backupTile = find.text('Backup');
      await tester.scrollUntilVisible(
        backupTile,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(backupTile, findsOneWidget);
      expect(find.text('Cloud & local backup'), findsOneWidget);

      await tester.tap(backupTile);
      await pumpSheetTransition(tester);

      expect(find.byType(BackupPage), findsOneWidget);
      expect(find.text('Cloud Backup'), findsOneWidget);
      expect(find.text('Local Backup'), findsOneWidget);

      await unmountProfilePage(tester);
    },
  );

  testWidgets('Profile shows Mika Corner notifications instead of AI setup', (
    tester,
  ) async {
    await pumpProfilePage(tester);

    // Profile uses a lazy ListView. The notification card is below the first
    // viewport, so scroll it into view before asserting that it is rendered.
    final cornerNotifications = find.text("Notifikasi Mika's Corner");
    await tester.scrollUntilVisible(
      cornerNotifications,
      240,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(cornerNotifications, findsOneWidget);
    expect(find.text('Mika AI setup'), findsNothing);

    await unmountProfilePage(tester);
  });

  testWidgets('profile name input requests focus after dialog entrance', (
    tester,
  ) async {
    await pumpProfilePage(tester);

    await tester.tap(find.byTooltip('Edit profile'));
    await pumpSheetTransition(tester);
    await tester.tap(find.text('Edit display name'));
    await tester.pump();

    // material_ui's TextFormField intentionally does not expose its internal
    // FocusNode/autofocus properties. Verify the observable behavior through
    // the test IME instead of inspecting wrapper implementation details.
    expect(tester.testTextInput.isVisible, isFalse);

    await tester.pump(const Duration(milliseconds: 180));
    expect(tester.testTextInput.isVisible, isTrue);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await pumpDialogTransition(tester);

    expect(tester.takeException(), isNull);
    await unmountProfilePage(tester);
  });

  testWidgets(
    'saving profile name does not use a disposed controller during dialog exit',
    (tester) async {
      await pumpProfilePage(tester);
      await openEditDialog(tester);

      await tester.enterText(find.byType(TextFormField), 'Odi');

      await tester.tap(find.widgetWithText(FilledButton, 'Save'));

      await pumpDialogTransition(tester);

      expect(tester.takeException(), isNull);

      final profile = await (database.select(
        database.appProfiles,
      )..where((row) => row.id.equals(1))).getSingleOrNull();

      expect(profile?.displayName, 'Odi');
      expect(find.text('Odi'), findsOneWidget);

      await unmountProfilePage(tester);
    },
  );

  testWidgets(
    'canceling and reopening the profile dialog keeps controller lifecycles isolated',
    (tester) async {
      await pumpProfilePage(tester);

      // Open and cancel the first dialog.
      await openEditDialog(tester);

      await tester.enterText(find.byType(TextFormField), 'Temporary name');

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));

      await pumpDialogTransition(tester);

      expect(tester.takeException(), isNull);

      // Open the dialog again and verify it has a fresh controller.
      await openEditDialog(tester);

      final field = tester.widget<TextFormField>(find.byType(TextFormField));

      expect(field.controller?.text, isEmpty);

      await tester.tap(find.widgetWithText(TextButton, 'Cancel'));

      await pumpDialogTransition(tester);

      expect(tester.takeException(), isNull);

      final profile = await (database.select(
        database.appProfiles,
      )..where((row) => row.id.equals(1))).getSingleOrNull();

      expect(profile?.displayName, isEmpty);

      await unmountProfilePage(tester);
    },
  );

  testWidgets('profile name validation keeps the dialog open for empty input', (
    tester,
  ) async {
    await pumpProfilePage(tester);
    await openEditDialog(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));

    await tester.pump();

    expect(find.text('Name cannot be empty.'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.enterText(find.byType(TextFormField), 'Odi');

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));

    await pumpDialogTransition(tester);

    expect(tester.takeException(), isNull);

    await unmountProfilePage(tester);
  });
}
