import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:finance_pulse/features/dashboard/presentation/widgets/total_balance_card.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  testWidgets('balance is hidden by default and can be revealed', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                child: TotalBalanceCard(totalBalance: 2709272),
              ),
            ),
          ),
        ),
      ),
    );

    expect(find.text('Total balance'), findsOneWidget);
    expect(find.text('Rp ••••••••'), findsOneWidget);
    expect(find.byTooltip('Show balance'), findsOneWidget);
    expect(find.text('Rp 2.709.272'), findsNothing);

    await tester.tap(find.byTooltip('Show balance'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Hide balance'), findsOneWidget);
    expect(find.text('Rp 2.709.272'), findsOneWidget);
    expect(find.text('Rp ••••••••'), findsNothing);
  });
}
