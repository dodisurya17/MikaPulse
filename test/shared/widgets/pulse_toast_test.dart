import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finance_pulse/shared/widgets/pulse_toast.dart';

void main() {
  Future<void> showToast(
    WidgetTester tester, {
    required String title,
    required String message,
    bool isError = false,
  }) async {
    late BuildContext toastContext;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            toastContext = context;
            return const Scaffold(body: SizedBox.expand());
          },
        ),
      ),
    );

    PulseToast.show(
      toastContext,
      message,
      title: title,
      isError: isError,
      duration: const Duration(seconds: 2),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 220));
  }

  testWidgets('success toast shows vector icon and dismisses after duration', (
    tester,
  ) async {
    await showToast(
      tester,
      title: 'Transaction saved',
      message: 'Transaction saved successfully.',
    );

    expect(find.text('Transaction saved'), findsOneWidget);
    expect(find.text('Transaction saved successfully.'), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_outline_rounded), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 180));
    expect(find.text('Transaction saved'), findsNothing);
  });

  testWidgets('failure toast uses error icon, title, and message', (
    tester,
  ) async {
    await showToast(
      tester,
      title: 'Action failed',
      message: 'Could not save record.',
      isError: true,
    );

    expect(find.text('Action failed'), findsOneWidget);
    expect(find.text('Could not save record.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline_rounded), findsOneWidget);
  });
}
