import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myfinance/features/mika_corner/domain/mika_corner_content.dart';
import 'package:myfinance/features/mika_corner/presentation/widgets/mika_corner_card.dart';
import '../../../helper/shared_preferences_test_helper.dart';

void main() {
  setUp(() async {
    await setUpTestPreferences();
  });

  testWidgets('renders Mika Corner content in Indonesian without AI chat', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MikaCornerCard())),
    );
    await tester.pump();

    expect(find.text("Mika's Corner"), findsOneWidget);
    expect(find.text('Pertanyaan iseng hari ini'), findsOneWidget);
    // Assert the actual daily fact content, not an optional section heading.
    // The UI copy can change without invalidating the content contract.
    final expectedFact = MikaCornerContent.forDate(DateTime.now()).funFact;
    expect(find.text(expectedFact), findsOneWidget);
    expect(find.text('Jawab'), findsOneWidget);
    expect(
      find.text('Selamat pagi!').evaluate().isNotEmpty ||
          find.text('Selamat siang!').evaluate().isNotEmpty ||
          find.text('Selamat sore!').evaluate().isNotEmpty ||
          find.text('Selamat malam!').evaluate().isNotEmpty,
      isTrue,
    );
    expect(find.byType(TextField), findsNothing);
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('saves the daily answer inline without opening an overlay', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: MikaCornerCard())),
    );
    await tester.pump();

    await tester.tap(find.text('Jawab'));
    await tester.pump();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);

    await tester.enterText(find.byType(TextField), 'Aku pilih naga mini!');
    await tester.ensureVisible(find.text('Simpan'));
    await tester.tap(find.text('Simpan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Jawabanmu: Aku pilih naga mini!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
