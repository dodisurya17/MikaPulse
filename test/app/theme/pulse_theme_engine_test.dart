import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:myfinance/app/theme/app_theme.dart';
import 'package:myfinance/app/theme/pulse_theme_provider.dart';
import 'package:myfinance/app/theme/pulse_theme_repository.dart';

double _contrastRatio(Color foreground, Color background) {
  final l1 = foreground.computeLuminance();
  final l2 = background.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

class _CountingThemeRepository extends PulseThemeRepository {
  _CountingThemeRepository();

  int saveCount = 0;

  @override
  Future<void> saveThemeId(PulseThemeId themeId) async {
    saveCount++;
    await super.saveThemeId(themeId);
  }
}

void main() {
  final inMemoryPrefs = InMemorySharedPreferencesAsync.empty();

  setUp(() async {
    SharedPreferencesAsyncPlatform.instance = inMemoryPrefs;
    await inMemoryPrefs.clear(
      const ClearPreferencesParameters(filter: PreferencesFilters()),
      const SharedPreferencesOptions(),
    );
  });

  group('PulseThemeCatalog', () {
    test('registers exactly six preset themes with unique stable keys', () {
      expect(PulseThemeCatalog.all, hasLength(6));
      expect(PulseThemeId.values, hasLength(6));

      final ids = PulseThemeCatalog.all.map((spec) => spec.id).toSet();
      final storageKeys = PulseThemeCatalog.all
          .map((spec) => spec.id.storageKey)
          .toSet();
      final names = PulseThemeCatalog.all.map((spec) => spec.name).toSet();

      expect(ids, hasLength(6));
      expect(storageKeys, hasLength(6));
      expect(names, hasLength(6));
    });

    test('sets Ocean Mist as default and Midnight as the only dark theme', () {
      expect(PulseThemeCatalog.defaultThemeId, PulseThemeId.oceanMist);
      expect(PulseThemeCatalog.defaultSpec.id, PulseThemeId.oceanMist);

      final darkThemes = PulseThemeCatalog.all
          .where((spec) => spec.brightness == Brightness.dark)
          .toList();
      final lightThemes = PulseThemeCatalog.all
          .where((spec) => spec.brightness == Brightness.light)
          .toList();

      expect(darkThemes, hasLength(1));
      expect(darkThemes.single.id, PulseThemeId.midnight);
      expect(lightThemes, hasLength(5));
    });

    test(
      'matches exact specified primary, background, surface, and accent hex values',
      () {
        final expected =
            <
              PulseThemeId,
              ({
                String name,
                Color primary,
                Color background,
                Color surface,
                Color accent,
              })
            >{
              PulseThemeId.oceanMist: (
                name: 'Ocean Mist',
                primary: const Color(0xFF6B9FE8),
                background: const Color(0xFFF2F7FD),
                surface: const Color(0xFFFFFFFF),
                accent: const Color(0xFFB8D5F5),
              ),
              PulseThemeId.midnight: (
                name: 'Midnight',
                primary: const Color(0xFF709BFA),
                background: const Color(0xFF101827),
                surface: const Color(0xFF1B2638),
                accent: const Color(0xFFD8B66A),
              ),
              PulseThemeId.sageGarden: (
                name: 'Sage Garden',
                primary: const Color(0xFF719B83),
                background: const Color(0xFFF2F6F0),
                surface: const Color(0xFFFFFFFF),
                accent: const Color(0xFFB7CCAD),
              ),
              PulseThemeId.warmSand: (
                name: 'Warm Sand',
                primary: const Color(0xFFB68B64),
                background: const Color(0xFFF8F3EC),
                surface: const Color(0xFFFFFCF7),
                accent: const Color(0xFFD9BFA3),
              ),
              PulseThemeId.lavenderDream: (
                name: 'Lavender Dream',
                primary: const Color(0xFF9B8AD9),
                background: const Color(0xFFF6F3FC),
                surface: const Color(0xFFFFFFFF),
                accent: const Color(0xFFD1C5F2),
              ),
              PulseThemeId.emeraldVault: (
                name: 'Emerald Vault',
                primary: const Color(0xFF32866A),
                background: const Color(0xFFEFF5F1),
                surface: const Color(0xFFFFFFFF),
                accent: const Color(0xFFC5A96B),
              ),
            };

        for (final entry in expected.entries) {
          final spec = PulseThemeCatalog.byId(entry.key);
          expect(spec.name, entry.value.name);
          expect(spec.primary, entry.value.primary);
          expect(spec.background, entry.value.background);
          expect(spec.surface, entry.value.surface);
          expect(spec.accent, entry.value.accent);
        }
      },
    );

    test(
      'preserves consistent financial semantic colors and WCAG AA text contrast',
      () {
        final lightSpecs = PulseThemeCatalog.all
            .where((spec) => !spec.isDark)
            .toList();

        for (final spec in lightSpecs) {
          // Light themes share identical financial semantic tokens regardless of primary.
          expect(spec.income, PulseThemeCatalog.oceanMist.income);
          expect(spec.expense, PulseThemeCatalog.oceanMist.expense);
          expect(spec.warning, PulseThemeCatalog.oceanMist.warning);
          expect(spec.error, PulseThemeCatalog.oceanMist.error);
          expect(spec.info, PulseThemeCatalog.oceanMist.info);
          expect(spec.neutral, PulseThemeCatalog.oceanMist.neutral);
        }

        for (final spec in PulseThemeCatalog.all) {
          // Financial semantic colors are never equal to the theme's primary color.
          expect(spec.income, isNot(spec.primary));
          expect(spec.expense, isNot(spec.primary));

          // WCAG AA (>= 4.5:1) for primary text, body ink, income, and expense on surface.
          expect(
            _contrastRatio(spec.ink, spec.surface),
            greaterThanOrEqualTo(4.5),
            reason: '${spec.name} ink vs surface',
          );
          expect(
            _contrastRatio(spec.primaryText, spec.surface),
            greaterThanOrEqualTo(4.5),
            reason: '${spec.name} primaryText vs surface',
          );
          expect(
            _contrastRatio(spec.income, spec.surface),
            greaterThanOrEqualTo(4.5),
            reason: '${spec.name} income vs surface',
          );
          expect(
            _contrastRatio(spec.expense, spec.surface),
            greaterThanOrEqualTo(4.5),
            reason: '${spec.name} expense vs surface',
          );
        }
      },
    );
  });

  group('AppTheme ThemeData factory', () {
    test(
      'builds complete ThemeData with PulseThemeTokens and caches per preset',
      () {
        for (final spec in PulseThemeCatalog.all) {
          final themeA = AppTheme.themeDataFor(spec.id);
          final themeB = AppTheme.themeDataFor(spec.id);

          expect(identical(themeA, themeB), isTrue);
          expect(themeA.brightness, spec.brightness);
          expect(themeA.scaffoldBackgroundColor, spec.background);

          final tokens = themeA.extension<PulseThemeTokens>();
          expect(tokens, isNotNull);
          expect(tokens!.id, spec.id);
          expect(tokens.primary, spec.primary);
          expect(tokens.background, spec.background);
          expect(tokens.surface, spec.surface);
          expect(tokens.accent, spec.accent);
        }
      },
    );
  });

  group('PulseThemeRepository & Persistence', () {
    test('defaults to Ocean Mist when no preference exists', () async {
      final repo = PulseThemeRepository();
      final loaded = await repo.loadThemeId();
      expect(loaded, PulseThemeId.oceanMist);
    });

    test(
      'persists only theme identifier and restores across simulated restart',
      () async {
        final repoBeforeRestart = PulseThemeRepository();
        await repoBeforeRestart.saveThemeId(PulseThemeId.midnight);

        final rawStored = await SharedPreferencesAsync().getString(
          PulseThemeRepository.themePreferenceKey,
        );
        expect(rawStored, 'midnight');

        final repoAfterRestart = PulseThemeRepository();
        final restored = await repoAfterRestart.loadThemeId();
        expect(restored, PulseThemeId.midnight);
      },
    );

    test(
      'falls back safely to Ocean Mist for invalid stored identifiers',
      () async {
        await SharedPreferencesAsync().setString(
          PulseThemeRepository.themePreferenceKey,
          'non_existent_theme_v99',
        );

        final repo = PulseThemeRepository();
        final loaded = await repo.loadThemeId();
        expect(loaded, PulseThemeId.oceanMist);
      },
    );
  });

  group('PulseThemeController', () {
    test(
      'switches themes synchronously, updates ThemeData, and skips redundant writes',
      () async {
        final countingRepo = _CountingThemeRepository();
        final container = ProviderContainer(
          overrides: [
            initialPulseThemeIdProvider.overrideWithValue(
              PulseThemeId.oceanMist,
            ),
            pulseThemeRepositoryProvider.overrideWithValue(countingRepo),
          ],
        );
        addTearDown(container.dispose);

        expect(container.read(pulseThemeIdProvider), PulseThemeId.oceanMist);
        expect(
          container.read(pulseThemeDataProvider).brightness,
          Brightness.light,
        );

        // Selecting the already-active theme should not write to disk.
        container
            .read(pulseThemeIdProvider.notifier)
            .selectTheme(PulseThemeId.oceanMist);
        expect(countingRepo.saveCount, 0);

        // Switching to Midnight updates state & ThemeData synchronously.
        container
            .read(pulseThemeIdProvider.notifier)
            .selectTheme(PulseThemeId.midnight);
        expect(container.read(pulseThemeIdProvider), PulseThemeId.midnight);
        expect(
          container.read(pulseThemeDataProvider).brightness,
          Brightness.dark,
        );
        expect(
          container.read(pulseThemeDataProvider).scaffoldBackgroundColor,
          const Color(0xFF101827),
        );

        await Future<void>.delayed(Duration.zero);
        expect(countingRepo.saveCount, 1);

        final persisted = await countingRepo.loadThemeId();
        expect(persisted, PulseThemeId.midnight);
      },
    );
  });
}
