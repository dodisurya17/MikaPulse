import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'pulse_theme_repository.dart';

/// Override in [ProviderScope] during app startup with the persisted Color Theme
/// ID so the first rendered frame matches the user's saved palette with zero flash.
final initialPulseThemeIdProvider = Provider<PulseThemeId>(
  (ref) => PulseThemeCatalog.defaultThemeId,
);

/// Override in [ProviderScope] during app startup with the persisted Interface
/// Style ID so the first rendered frame matches the user's saved style.
final initialPulseInterfaceStyleIdProvider = Provider<PulseInterfaceStyleId>(
  (ref) => PulseInterfaceStyleCatalog.defaultStyleId,
);

final pulseThemeRepositoryProvider = Provider<PulseThemeRepository>(
  (ref) => PulseThemeRepository(),
);

final pulseThemeIdProvider =
    NotifierProvider<PulseThemeController, PulseThemeId>(
      PulseThemeController.new,
    );

final pulseInterfaceStyleIdProvider =
    NotifierProvider<PulseInterfaceStyleController, PulseInterfaceStyleId>(
      PulseInterfaceStyleController.new,
    );

/// Cached [ThemeData] composing the active Color Theme and Interface Style.
final pulseThemeDataProvider = Provider<ThemeData>((ref) {
  final themeId = ref.watch(pulseThemeIdProvider);
  final styleId = ref.watch(pulseInterfaceStyleIdProvider);
  return AppTheme.themeDataFor(themeId, styleId: styleId);
});

class PulseThemeController extends Notifier<PulseThemeId> {
  int _saveGeneration = 0;

  @override
  PulseThemeId build() {
    return ref.watch(initialPulseThemeIdProvider);
  }

  /// Updates the active Color Theme synchronously on the current frame and
  /// persists only its identifier asynchronously without redundant writes.
  void selectTheme(PulseThemeId themeId) {
    if (state == themeId) return;
    state = themeId;

    final generation = ++_saveGeneration;
    final repository = ref.read(pulseThemeRepositoryProvider);
    unawaited(
      repository.saveThemeId(themeId).catchError((
        Object error,
        StackTrace stackTrace,
      ) {
        if (generation != _saveGeneration) return;
        debugPrint('Saving PULSE theme preference failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }),
    );
  }
}

class PulseInterfaceStyleController extends Notifier<PulseInterfaceStyleId> {
  int _saveGeneration = 0;

  @override
  PulseInterfaceStyleId build() {
    return ref.watch(initialPulseInterfaceStyleIdProvider);
  }

  /// Updates the active Interface Style synchronously on the current frame and
  /// persists only its identifier asynchronously without redundant writes.
  void selectStyle(PulseInterfaceStyleId styleId) {
    if (state == styleId) return;
    state = styleId;

    final generation = ++_saveGeneration;
    final repository = ref.read(pulseThemeRepositoryProvider);
    unawaited(
      repository.saveInterfaceStyleId(styleId).catchError((
        Object error,
        StackTrace stackTrace,
      ) {
        if (generation != _saveGeneration) return;
        debugPrint('Saving PULSE interface style preference failed: $error');
        debugPrintStack(stackTrace: stackTrace);
      }),
    );
  }
}
