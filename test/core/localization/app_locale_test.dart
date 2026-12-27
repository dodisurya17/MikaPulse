import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'package:finance_pulse/core/localization/app_locale_provider.dart';
import 'package:finance_pulse/core/localization/app_strings.dart';

void main() {
  setUp(() {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
  });

  test(
    'toggles between English and Indonesian and persists preference',
    () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(appLanguageProvider), AppLanguage.en);
      expect(container.read(appStringsProvider).navHome, 'Home');
      expect(
        container.read(appStringsProvider).categoryLabel('Food & Drink'),
        'Food & Drink',
      );

      await container
          .read(appLanguageProvider.notifier)
          .setLanguage(AppLanguage.id);

      expect(container.read(appLanguageProvider), AppLanguage.id);
      expect(container.read(appStringsProvider).navHome, 'Beranda');
      expect(
        container.read(appStringsProvider).categoryLabel('Food & Drink'),
        'Makanan & Minuman',
      );
      expect(const AppStrings(AppLanguage.id).appName, 'Finance Pulse');
    },
  );
}
