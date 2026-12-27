import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pulse_theme_preset.dart';

/// Handles local persistence of the user's selected Mika PULSE theme ID.
class PulseThemeRepository {
  PulseThemeRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String themePreferenceKey = 'pulse_mika_selected_theme_id';

  final SharedPreferencesAsync _preferences;

  Future<PulseThemeId> loadThemeId() async {
    try {
      final raw = await _preferences.getString(themePreferenceKey);
      return PulseThemeId.fromStorageKey(raw);
    } catch (error, stackTrace) {
      debugPrint('Loading PULSE theme preference failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return PulseThemeCatalog.defaultThemeId;
    }
  }

  Future<void> saveThemeId(PulseThemeId themeId) async {
    await _preferences.setString(themePreferenceKey, themeId.storageKey);
  }
}
