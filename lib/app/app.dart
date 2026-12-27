// ignore_for_file: deprecated_member_use

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/localization/app_locale_provider.dart';
import 'router/app_router.dart';
import 'theme/pulse_theme_provider.dart';

class PulseApp extends ConsumerWidget {
  const PulseApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(appLanguageProvider);
    final theme = ref.watch(pulseThemeDataProvider);

    return MaterialApp.router(
      locale: language.locale,
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en', 'US'), Locale('id', 'ID')],
      title: 'Finance Pulse',
      debugShowCheckedModeBanner: false,
      theme: theme,
      builder: (context, child) => MaterialUiCompatibilityBridge(child: child!),
      routerConfig: AppRouter.router,
    );
  }
}
