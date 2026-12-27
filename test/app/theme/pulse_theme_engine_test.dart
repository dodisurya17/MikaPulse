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
  int styleSaveCount = 0;

  @override
  Future<void> saveThemeId(PulseThemeId themeId) async {
    saveCount++;
    await super.saveThemeId(themeId);
  }

  @override
  Future<void> saveInterfaceStyleId(PulseInterfaceStyleId styleId) async {
    styleSaveCount++;
    await super.saveInterfaceStyleId(styleId);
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
      'matches exact specified primary, background, surface, accent, text, secondary text, and border hex values',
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
                Color ink,
                Color muted,
                Color line,
              })
            >{
              PulseThemeId.oceanMist: (
                name: 'Ocean Mist',
                primary: const Color(0xFF6B9FE8),
                background: const Color(0xFFF2F7FD),
                surface: const Color(0xFFFFFFFF),
                accent: const Color(0xFFB8D5F5),
                ink: const Color(0xFF1D2939),
                muted: const Color(0xFF667085),
                line: const Color(0xFFDCE7F3),
              ),
              PulseThemeId.midnight: (
                name: 'Midnight',
                primary: const Color(0xFF709BFA),
                background: const Color(0xFF101827),
                surface: const Color(0xFF1B2638),
                accent: const Color(0xFFD8B66A),
                ink: const Color(0xFFF4F6FA),
                muted: const Color(0xFFA8B2C2),
                line: const Color(0xFF344256),
              ),
              PulseThemeId.sageGarden: (
                name: 'Sage Garden',
                primary: const Color(0xFF719B83),
                background: const Color(0xFFF2F6F0),
                surface: const Color(0xFFFFFFFF),
                accent: const Color(0xFFB7CCAD),
                ink: const Color(0xFF23332A),
                muted: const Color(0xFF66776C),
                line: const Color(0xFFDCE6DA),
              ),
              PulseThemeId.warmSand: (
                name: 'Warm Sand',
                primary: const Color(0xFFB68B64),
                background: const Color(0xFFF8F3EC),
                surface: const Color(0xFFFFFCF7),
                accent: const Color(0xFFD9BFA3),
                ink: const Color(0xFF352B23),
                muted: const Color(0xFF76685C),
                line: const Color(0xFFE8DDD0),
              ),
              PulseThemeId.lavenderDream: (
                name: 'Lavender Dream',
                primary: const Color(0xFF9B8AD9),
                background: const Color(0xFFF6F3FC),
                surface: const Color(0xFFFFFFFF),
                accent: const Color(0xFFD1C5F2),
                ink: const Color(0xFF302B40),
                muted: const Color(0xFF716A85),
                line: const Color(0xFFE7E0F4),
              ),
              PulseThemeId.emeraldVault: (
                name: 'Emerald Vault',
                primary: const Color(0xFF32866A),
                background: const Color(0xFFEFF5F1),
                surface: const Color(0xFFFFFFFF),
                accent: const Color(0xFFC5A96B),
                ink: const Color(0xFF20382F),
                muted: const Color(0xFF65796E),
                line: const Color(0xFFDBE8DF),
              ),
            };

        for (final entry in expected.entries) {
          final spec = PulseThemeCatalog.byId(entry.key);
          expect(spec.name, entry.value.name);
          expect(spec.primary, entry.value.primary);
          expect(spec.background, entry.value.background);
          expect(spec.surface, entry.value.surface);
          expect(spec.accent, entry.value.accent);
          expect(spec.ink, entry.value.ink);
          expect(spec.muted, entry.value.muted);
          expect(spec.line, entry.value.line);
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

  group('PulseInterfaceStyleCatalog & Independent Persistence', () {
    test(
      'registers exactly ten unique Interface Styles with Clean Minimal default and no Material 3',
      () {
        expect(PulseInterfaceStyleCatalog.all, hasLength(10));
        expect(PulseInterfaceStyleId.values, hasLength(10));
        expect(
          PulseInterfaceStyleCatalog.defaultStyleId,
          PulseInterfaceStyleId.cleanMinimal,
        );

        final keys = PulseInterfaceStyleCatalog.all
            .map((style) => style.id.storageKey)
            .toSet();
        final names = PulseInterfaceStyleCatalog.all
            .map((style) => style.name)
            .toSet();
        expect(keys, hasLength(10));
        expect(names, hasLength(10));
        expect(names, isNot(contains('Material 3')));
        expect(
          names,
          containsAll(<String>[
            'Clean Minimal',
            'Neumorphism',
            'Glassmorphism',
            'Neo-Brutalism',
            'Flat Design',
            'Bento Cards',
            'Skeuomorphism',
            'Retro Terminal',
            'Cyberpunk HUD',
            'Claymorphism',
          ]),
        );
      },
    );

    test(
      'persists Interface Style independently from Color Theme and falls back safely',
      () async {
        final repo = PulseThemeRepository();
        expect(
          await repo.loadInterfaceStyleId(),
          PulseInterfaceStyleId.cleanMinimal,
        );

        await repo.saveThemeId(PulseThemeId.midnight);
        await repo.saveInterfaceStyleId(PulseInterfaceStyleId.glassmorphism);

        // Simulate restart with a fresh repository instance.
        final restartedRepo = PulseThemeRepository();
        expect(await restartedRepo.loadThemeId(), PulseThemeId.midnight);
        expect(
          await restartedRepo.loadInterfaceStyleId(),
          PulseInterfaceStyleId.glassmorphism,
        );

        // Updating Interface Style must not disturb saved Color Theme.
        await restartedRepo.saveInterfaceStyleId(
          PulseInterfaceStyleId.cyberpunkHud,
        );
        expect(await restartedRepo.loadThemeId(), PulseThemeId.midnight);
        expect(
          await restartedRepo.loadInterfaceStyleId(),
          PulseInterfaceStyleId.cyberpunkHud,
        );

        // Legacy removed 'material_3' or unknown style IDs fall back safely to Clean Minimal.
        for (final legacyKey in const ['material_3', 'invalid_style_xyz']) {
          await SharedPreferencesAsync().setString(
            PulseThemeRepository.interfaceStylePreferenceKey,
            legacyKey,
          );
          expect(
            await restartedRepo.loadInterfaceStyleId(),
            PulseInterfaceStyleId.cleanMinimal,
          );
        }
      },
    );

    test(
      'composes and caches all 60 Color Theme x Interface Style combinations cleanly',
      () {
        var combinationCount = 0;
        for (final colorSpec in PulseThemeCatalog.all) {
          for (final styleSpec in PulseInterfaceStyleCatalog.all) {
            combinationCount++;
            final themeA = AppTheme.themeDataFor(
              colorSpec.id,
              styleId: styleSpec.id,
            );
            final themeB = AppTheme.themeDataFor(
              colorSpec.id,
              styleId: styleSpec.id,
            );

            expect(identical(themeA, themeB), isTrue);
            expect(themeA.brightness, colorSpec.brightness);
            expect(themeA.scaffoldBackgroundColor, colorSpec.background);

            final tokens = themeA.extension<PulseThemeTokens>();
            expect(tokens, isNotNull);
            expect(tokens!.id, colorSpec.id);
            expect(tokens.styleId, styleSpec.id);
            // Financial semantics remain unchanged by Interface Style.
            expect(tokens.income, colorSpec.income);
            expect(tokens.expense, colorSpec.expense);
            expect(tokens.warning, colorSpec.warning);
            expect(tokens.error, colorSpec.error);
            expect(tokens.info, colorSpec.info);
            expect(tokens.neutral, colorSpec.neutral);
          }
        }
        expect(combinationCount, 60);
      },
    );

    test(
      'PulseInterfaceStyleController updates synchronously and skips redundant writes',
      () async {
        final countingRepo = _CountingThemeRepository();
        final container = ProviderContainer(
          overrides: [
            initialPulseThemeIdProvider.overrideWithValue(
              PulseThemeId.sageGarden,
            ),
            initialPulseInterfaceStyleIdProvider.overrideWithValue(
              PulseInterfaceStyleId.cleanMinimal,
            ),
            pulseThemeRepositoryProvider.overrideWithValue(countingRepo),
          ],
        );
        addTearDown(container.dispose);

        container
            .read(pulseInterfaceStyleIdProvider.notifier)
            .selectStyle(PulseInterfaceStyleId.cleanMinimal);
        expect(countingRepo.styleSaveCount, 0);

        container
            .read(pulseInterfaceStyleIdProvider.notifier)
            .selectStyle(PulseInterfaceStyleId.flatDesign);

        expect(
          container.read(pulseInterfaceStyleIdProvider),
          PulseInterfaceStyleId.flatDesign,
        );
        expect(container.read(pulseThemeIdProvider), PulseThemeId.sageGarden);

        final tokens = container
            .read(pulseThemeDataProvider)
            .extension<PulseThemeTokens>();
        expect(tokens?.id, PulseThemeId.sageGarden);
        expect(tokens?.styleId, PulseInterfaceStyleId.flatDesign);

        await Future<void>.delayed(Duration.zero);
        expect(countingRepo.styleSaveCount, 1);
      },
    );
  });
}
