// ignore_for_file: deprecated_member_use

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'router/app_router.dart';
import 'theme/pulse_theme_provider.dart';

class PulseApp extends ConsumerWidget {
  const PulseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activeTheme = ref.watch(pulseThemeDataProvider);

    return MaterialApp.router(
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en', 'US'), Locale('id', 'ID')],
      title: 'Mika Pulse',
      debugShowCheckedModeBanner: false,
      theme: activeTheme,
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
      routerConfig: AppRouter.router,
    );
  }
}
