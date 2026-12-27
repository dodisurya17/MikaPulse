import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finance_pulse/app/startup/pulse_startup_controller.dart';
import 'package:finance_pulse/app/startup/pulse_startup_screen.dart';
import 'package:finance_pulse/app/theme/app_theme.dart';

void main() {
  group('Finance Pulse Startup Gate & Animation', () {
    testWidgets(
      'shows Finance Pulse animated startup (no Mika) and transitions immediately on completion',
      (tester) async {
        final completer = Completer<void>();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              pulseStartupInitializerProvider.overrideWithValue(
                (_) => completer.future,
              ),
            ],
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.oceanMist),
              home: const PulseStartupGate(
                child: Scaffold(body: Center(child: Text('Home Ready'))),
              ),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('Finance Pulse'), findsOneWidget);
        expect(find.text('Mika PULSE'), findsNothing);
        expect(
          find.byKey(const ValueKey('pulse-startup-animated-visual')),
          findsOneWidget,
        );
        expect(find.text('Home Ready'), findsNothing);

        completer.complete();
        await tester.pumpAndSettle();

        expect(find.text('Home Ready'), findsOneWidget);
        expect(
          find.byKey(const ValueKey('pulse-startup-animated-visual')),
          findsNothing,
        );
      },
    );

    testWidgets('respects reduced motion accessibility setting', (
      tester,
    ) async {
      final completer = Completer<void>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pulseStartupInitializerProvider.overrideWithValue(
              (_) => completer.future,
            ),
          ],
          child: MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: MaterialApp(
              theme: AppTheme.themeDataFor(PulseThemeId.midnight),
              home: const PulseStartupGate(
                child: Scaffold(body: Center(child: Text('Home Ready'))),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(
        find.byKey(const ValueKey('pulse-startup-static-visual')),
        findsOneWidget,
      );
      expect(
        find.byKey(const ValueKey('pulse-startup-animated-visual')),
        findsNothing,
      );

      completer.complete();
      await tester.pumpAndSettle();
      expect(find.text('Home Ready'), findsOneWidget);
    });

    testWidgets('shows concise error and recovers when Retry is tapped', (
      tester,
    ) async {
      var attempts = 0;

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            pulseStartupInitializerProvider.overrideWithValue((_) async {
              attempts++;
              if (attempts == 1) {
                throw StateError('Temporary failure');
              }
            }),
          ],
          child: MaterialApp(
            theme: AppTheme.themeDataFor(
              PulseThemeId.oceanMist,
              styleId: PulseInterfaceStyleId.flatDesign,
            ),
            home: const PulseStartupGate(
              child: Scaffold(body: Center(child: Text('Home Ready'))),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.byKey(const ValueKey('pulse-startup-retry-button')),
        findsOneWidget,
      );

      await tester.tap(
        find.byKey(const ValueKey('pulse-startup-retry-button')),
      );
      await tester.pumpAndSettle();

      expect(attempts, 2);
      expect(find.text('Home Ready'), findsOneWidget);
    });
  });
}
