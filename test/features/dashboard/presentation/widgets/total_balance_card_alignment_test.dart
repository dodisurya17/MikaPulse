import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:finance_pulse/features/dashboard/presentation/widgets/total_balance_card.dart';
import 'package:finance_pulse/features/profile/data/profile_media_provider.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  final cases =
      <
        ({
          TotalBalanceContentAlignment alignment,
          TextAlign textAlign,
          MainAxisAlignment footerAlignment,
        })
      >[
        (
          alignment: TotalBalanceContentAlignment.left,
          textAlign: TextAlign.left,
          footerAlignment: MainAxisAlignment.start,
        ),
        (
          alignment: TotalBalanceContentAlignment.center,
          textAlign: TextAlign.center,
          footerAlignment: MainAxisAlignment.center,
        ),
        (
          alignment: TotalBalanceContentAlignment.right,
          textAlign: TextAlign.right,
          footerAlignment: MainAxisAlignment.end,
        ),
      ];

  for (final testCase in cases) {
    testWidgets(
      'Total Balance ${testCase.alignment.name} alignment uses the full card width',
      (tester) async {
        await tester.pumpWidget(
          ProviderScope(
            child: MaterialApp(
              home: Scaffold(
                body: Center(
                  child: SizedBox(
                    width: 360,
                    child: TotalBalanceCard(
                      totalBalance: 2709272,
                      contentAlignment: testCase.alignment,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );

        final cardRect = tester.getRect(find.byType(TotalBalanceCard));
        final contentRect = tester.getRect(
          find.byKey(const ValueKey('total-balance-full-card-content-region')),
        );

        expect(contentRect.left, closeTo(cardRect.left + 18, 0.1));
        expect(contentRect.right, closeTo(cardRect.right - 18, 0.1));
        expect(contentRect.width, closeTo(cardRect.width - 36, 0.1));

        final title = tester.widget<Text>(find.text('Total balance'));
        expect(title.textAlign, testCase.textAlign);

        final footer = tester.widget<Row>(
          find
              .ancestor(
                of: find.text('Across wallets'),
                matching: find.byType(Row),
              )
              .first,
        );
        expect(footer.mainAxisAlignment, testCase.footerAlignment);
        expect(find.byTooltip('Show balance'), findsOneWidget);
        final eyeRect = tester.getRect(find.byTooltip('Show balance'));
        expect(eyeRect.right, closeTo(contentRect.right, 0.1));
      },
    );
  }
}
