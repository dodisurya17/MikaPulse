import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'pulse_theme_repository.dart';

final pulseThemeRepositoryProvider = Provider<PulseThemeRepository>(
  (ref) => PulseThemeRepository(),
);

final initialPulseThemeIdProvider = Provider<PulseThemeId>(
  (ref) => PulseThemeCatalog.defaultThemeId,
);

final initialPulseInterfaceStyleIdProvider = Provider<PulseInterfaceStyleId>(
  (ref) => PulseInterfaceStyleCatalog.defaultStyleId,
);

class PulseThemeController extends Notifier<PulseThemeId> {
  @override
  PulseThemeId build() => ref.read(initialPulseThemeIdProvider);

  void selectTheme(PulseThemeId nextThemeId) {
    if (state == nextThemeId) return;
    state = nextThemeId;
    unawaited(ref.read(pulseThemeRepositoryProvider).saveThemeId(nextThemeId));
  }
}

class PulseInterfaceStyleController extends Notifier<PulseInterfaceStyleId> {
  @override
  PulseInterfaceStyleId build() =>
      ref.read(initialPulseInterfaceStyleIdProvider);

  void selectStyle(PulseInterfaceStyleId nextStyleId) {
    if (state == nextStyleId) return;
    state = nextStyleId;
    unawaited(
      ref.read(pulseThemeRepositoryProvider).saveInterfaceStyleId(nextStyleId),
    );
  }
}

final pulseThemeIdProvider =
    NotifierProvider<PulseThemeController, PulseThemeId>(
      PulseThemeController.new,
    );

final pulseInterfaceStyleIdProvider =
    NotifierProvider<PulseInterfaceStyleController, PulseInterfaceStyleId>(
      PulseInterfaceStyleController.new,
    );

final pulseThemeDataProvider = Provider<ThemeData>((ref) {
  final themeId = ref.watch(pulseThemeIdProvider);
  final styleId = ref.watch(pulseInterfaceStyleIdProvider);
  return AppTheme.themeDataFor(themeId, styleId: styleId);
});
