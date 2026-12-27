import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:finance_pulse/core/database/app_database.dart';
import 'package:finance_pulse/core/database/database_provider.dart';
import 'package:finance_pulse/features/profile/presentation/pages/profile_page.dart';
import 'package:finance_pulse/shared/widgets/pulse_toast.dart';

final InMemorySharedPreferencesAsync testPreferences =
    InMemorySharedPreferencesAsync.empty();

void main() {
  late AppDatabase database;

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = testPreferences;
    SharedPreferences.setMockInitialValues({});

    await testPreferences.clear(
      const ClearPreferencesParameters(filter: PreferencesFilters()),
      const SharedPreferencesOptions(),
    );

    database = AppDatabase.forTesting(NativeDatabase.memory());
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

  Future<void> pumpSheetTransition(WidgetTester tester) async {
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
  }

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
    PulseToast.dismiss();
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

  testWidgets('Total Balance layout choices are saved in preferences', (
    tester,
  ) async {
    await pumpProfilePage(tester);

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
      'fp_total_balance_alignment',
    );
    expect(savedAlignment, 'center');

    await unmountProfilePage(tester);
  });

  testWidgets(
    'Profile shows Appearance, Local Encrypted Backup, Language toggle, and Odi Surya credit without Mika',
    (tester) async {
      await pumpProfilePage(tester);

      final appearanceMenu = find.byKey(
        const ValueKey('profile-appearance-menu-item'),
      );
      await tester.scrollUntilVisible(
        appearanceMenu,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(appearanceMenu, findsOneWidget);
      expect(find.text('Ocean Mist · Clean Minimal'), findsOneWidget);

      final backupTitle = find.text('Local Encrypted Backup');
      await tester.scrollUntilVisible(
        backupTitle,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(backupTitle, findsOneWidget);

      final indoOption = find.text('Bahasa Indonesia');
      await tester.scrollUntilVisible(
        indoOption,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(indoOption, findsOneWidget);
      expect(find.text("Notifikasi Mika's Corner"), findsNothing);

      final watermark = find.text('Created by Odi Surya');
      await tester.scrollUntilVisible(
        watermark,
        220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(watermark, findsOneWidget);

      await tester.scrollUntilVisible(
        indoOption,
        -220,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(indoOption);
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('Bahasa'), findsAtLeastNWidgets(1));
      expect(
        find.text('Bahasa aplikasi diubah ke Bahasa Indonesia.'),
        findsOneWidget,
      );

      final indoBackupTitle = find.text('Cadangan Lokal Terenkripsi');
      await tester.scrollUntilVisible(
        indoBackupTitle,
        -220,
        scrollable: find.byType(Scrollable).first,
      );
      expect(indoBackupTitle, findsOneWidget);

      await unmountProfilePage(tester);
    },
  );

  testWidgets('saving profile name updates database and displays cleanly', (
    tester,
  ) async {
    await pumpProfilePage(tester);
    await openEditDialog(tester);

    await tester.enterText(find.byType(TextFormField), 'Dodi');
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await pumpDialogTransition(tester);

    expect(tester.takeException(), isNull);

    final profile = await (database.select(
      database.appProfiles,
    )..where((row) => row.id.equals(1))).getSingleOrNull();

    expect(profile?.displayName, 'Dodi');
    expect(find.text('Dodi'), findsOneWidget);

    await unmountProfilePage(tester);
  });

  testWidgets('profile name validation keeps the dialog open for empty input', (
    tester,
  ) async {
    await pumpProfilePage(tester);
    await openEditDialog(tester);

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pump();

    expect(find.text('Name cannot be empty.'), findsOneWidget);
    expect(find.byType(TextFormField), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await pumpDialogTransition(tester);
    expect(tester.takeException(), isNull);

    await unmountProfilePage(tester);
  });
}
