import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pulse_interface_style.dart';
import 'pulse_theme_preset.dart';

/// Persists Finance Pulse's Color Theme and Interface Style independently.
class PulseThemeRepository {
  PulseThemeRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String themePreferenceKey = 'fp_appearance_theme_id';
  static const String interfaceStylePreferenceKey =
      'fp_appearance_interface_style_id';

  final SharedPreferencesAsync _preferences;

  Future<PulseThemeId> loadThemeId() async {
    try {
      final raw = await _preferences.getString(themePreferenceKey);
      return PulseThemeId.fromStorageKey(raw);
    } catch (error) {
      debugPrint('Loading Finance Pulse theme preference failed: $error');
      return PulseThemeCatalog.defaultThemeId;
    }
  }

  Future<void> saveThemeId(PulseThemeId themeId) async {
    try {
      await _preferences.setString(themePreferenceKey, themeId.storageKey);
    } catch (error) {
      debugPrint('Saving Finance Pulse theme preference failed: $error');
    }
  }

  Future<PulseInterfaceStyleId> loadInterfaceStyleId() async {
    try {
      final raw = await _preferences.getString(interfaceStylePreferenceKey);
      return PulseInterfaceStyleId.fromStorageKey(raw);
    } catch (error) {
      debugPrint('Loading Finance Pulse interface style failed: $error');
      return PulseInterfaceStyleCatalog.defaultStyleId;
    }
  }

  Future<void> saveInterfaceStyleId(PulseInterfaceStyleId styleId) async {
    try {
      await _preferences.setString(
        interfaceStylePreferenceKey,
        styleId.storageKey,
      );
    } catch (error) {
      debugPrint('Saving Finance Pulse interface style failed: $error');
    }
  }
}
