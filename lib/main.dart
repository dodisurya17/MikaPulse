import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/startup/pulse_startup_controller.dart';
import 'app/theme/app_theme.dart';
import 'app/theme/pulse_theme_provider.dart';
import 'app/theme/pulse_theme_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Restore Color Theme & Interface Style before first frame so Midnight and
  // style presets apply immediately with zero flash.
  final themeRepository = PulseThemeRepository();
  final initialAppearance = await Future.wait<Object>([
    themeRepository.loadThemeId(),
    themeRepository.loadInterfaceStyleId(),
  ]);
  final initialThemeId = initialAppearance[0] as PulseThemeId;
  final initialStyleId = initialAppearance[1] as PulseInterfaceStyleId;

  runApp(
    ProviderScope(
      overrides: [
        pulseThemeRepositoryProvider.overrideWithValue(themeRepository),
        initialPulseThemeIdProvider.overrideWithValue(initialThemeId),
        initialPulseInterfaceStyleIdProvider.overrideWithValue(initialStyleId),
        pulseStartupInitializerProvider.overrideWithValue(
          runFinancePulseStartup,
        ),
      ],
      child: const PulseApp(),
    ),
  );
}
