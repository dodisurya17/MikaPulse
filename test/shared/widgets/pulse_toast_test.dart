import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myfinance/shared/widgets/pulse_toast.dart';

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

  testWidgets('success toast shows Mika and dismisses after its duration', (
    tester,
  ) async {
    await showToast(
      tester,
      title: 'Transaction successful',
      message: 'Transaksi berhasil disimpan.',
    );

    expect(find.text('Transaction successful'), findsOneWidget);
    expect(find.text('Transaksi berhasil disimpan.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pump(const Duration(milliseconds: 180));
    expect(find.text('Transaction successful'), findsNothing);
  });

  testWidgets('failure toast uses the failure title and message', (
    tester,
  ) async {
    await showToast(
      tester,
      title: 'Transaction failed',
      message: 'Transaksi gagal disimpan.',
      isError: true,
    );

    expect(find.text('Transaction failed'), findsOneWidget);
    expect(find.text('Transaksi gagal disimpan.'), findsOneWidget);
  });
}
