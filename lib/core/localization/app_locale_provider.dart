import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_strings.dart';

enum AppLanguage {
  en,
  id;

  Locale get locale => switch (this) {
    AppLanguage.en => const Locale('en', 'US'),
    AppLanguage.id => const Locale('id', 'ID'),
  };

  String get intlLocale => switch (this) {
    AppLanguage.en => 'en_US',
    AppLanguage.id => 'id_ID',
  };

  String get displayName => switch (this) {
    AppLanguage.en => 'English',
    AppLanguage.id => 'Bahasa Indonesia',
  };

  String get shortLabel => switch (this) {
    AppLanguage.en => 'English',
    AppLanguage.id => 'Indonesia',
  };

  static AppLanguage fromCode(String? code) {
    return switch (code?.toLowerCase()) {
      'id' => AppLanguage.id,
      _ => AppLanguage.en,
    };
  }
}

const String appLanguagePreferenceKey = 'finance_pulse_language';

final appLanguageProvider = NotifierProvider<AppLanguageNotifier, AppLanguage>(
  AppLanguageNotifier.new,
);

final appStringsProvider = Provider<AppStrings>((ref) {
  final language = ref.watch(appLanguageProvider);
  return AppStrings(language);
});

class AppLanguageNotifier extends Notifier<AppLanguage> {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  bool _disposed = false;
  int _mutationVersion = 0;

  @override
  AppLanguage build() {
    ref.onDispose(() => _disposed = true);
    unawaited(_loadSavedLanguage(_mutationVersion));
    return AppLanguage.en;
  }

  Future<void> _loadSavedLanguage(int loadVersion) async {
    try {
      final saved = await _preferences.getString(appLanguagePreferenceKey);
      if (_disposed || loadVersion != _mutationVersion || saved == null) return;
      state = AppLanguage.fromCode(saved);
    } catch (error, stackTrace) {
      debugPrint('Loading Finance Pulse language preference failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<void> setLanguage(AppLanguage language) async {
    if (state == language) return;
    _mutationVersion++;
    state = language;
    await _preferences.setString(appLanguagePreferenceKey, language.name);
  }
}
