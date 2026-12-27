import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pulse_interface_style.dart';
import 'pulse_theme_preset.dart';

/// Handles local persistence of Mika PULSE's independent Color Theme and
/// Interface Style identifiers.
class PulseThemeRepository {
  PulseThemeRepository({SharedPreferencesAsync? preferences})
    : _preferences = preferences ?? SharedPreferencesAsync();

  static const String themePreferenceKey = 'pulse_mika_selected_theme_id';
  static const String interfaceStylePreferenceKey =
      'pulse_mika_selected_interface_style_id';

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

  Future<PulseInterfaceStyleId> loadInterfaceStyleId() async {
    try {
      final raw = await _preferences.getString(interfaceStylePreferenceKey);
      return PulseInterfaceStyleId.fromStorageKey(raw);
    } catch (error, stackTrace) {
      debugPrint('Loading PULSE interface style preference failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      return PulseInterfaceStyleCatalog.defaultStyleId;
    }
  }

  Future<void> saveInterfaceStyleId(PulseInterfaceStyleId styleId) async {
    await _preferences.setString(
      interfaceStylePreferenceKey,
      styleId.storageKey,
    );
  }
}
