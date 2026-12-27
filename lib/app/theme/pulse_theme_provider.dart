import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'app_theme.dart';
import 'pulse_theme_repository.dart';

/// Override in [ProviderScope] during app startup with the persisted theme ID
/// so the first rendered frame matches the user's saved theme with zero flash.
final initialPulseThemeIdProvider = Provider<PulseThemeId>(
  (ref) => PulseThemeCatalog.defaultThemeId,
);

final pulseThemeRepositoryProvider = Provider<PulseThemeRepository>(
  (ref) => PulseThemeRepository(),
);

final pulseThemeIdProvider =
    NotifierProvider<PulseThemeController, PulseThemeId>(
      PulseThemeController.new,
    );

/// Cached [ThemeData] for the currently active Mika PULSE theme preset.
final pulseThemeDataProvider = Provider<ThemeData>((ref) {
  final themeId = ref.watch(pulseThemeIdProvider);
  return AppTheme.themeDataFor(themeId);
});

class PulseThemeController extends Notifier<PulseThemeId> {
  int _saveGeneration = 0;

  @override
  PulseThemeId build() {
    return ref.watch(initialPulseThemeIdProvider);
  }

  /// Updates the active theme synchronously on the current frame and persists
  /// only the theme identifier asynchronously without redundant writes.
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
