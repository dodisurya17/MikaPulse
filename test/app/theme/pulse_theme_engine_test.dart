import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';
import 'package:shared_preferences_platform_interface/types.dart';

import 'package:finance_pulse/app/theme/app_theme.dart';
import 'package:finance_pulse/app/theme/pulse_theme_provider.dart';
import 'package:finance_pulse/app/theme/pulse_theme_repository.dart';

double _contrastRatio(Color foreground, Color background) {
  final l1 = foreground.computeLuminance();
  final l2 = background.computeLuminance();
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

class _CountingThemeRepository extends PulseThemeRepository {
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

  group('Finance Pulse Color Theme Catalog (Ocean Mist & Midnight)', () {
    test('registers exactly two preset themes with exact hex values', () {
      expect(PulseThemeCatalog.all, hasLength(2));
      expect(PulseThemeId.values, hasLength(2));
      expect(PulseThemeCatalog.defaultThemeId, PulseThemeId.oceanMist);

      final ocean = PulseThemeCatalog.byId(PulseThemeId.oceanMist);
      expect(ocean.name, 'Ocean Mist');
      expect(ocean.brightness, Brightness.light);
      expect(ocean.primary, const Color(0xFF6B9FE8));
      expect(ocean.background, const Color(0xFFF2F7FD));
      expect(ocean.surface, const Color(0xFFFFFFFF));
      expect(ocean.accent, const Color(0xFFB8D5F5));
      expect(ocean.ink, const Color(0xFF1D2939));
      expect(ocean.muted, const Color(0xFF667085));
      expect(ocean.line, const Color(0xFFDCE7F3));

      final midnight = PulseThemeCatalog.byId(PulseThemeId.midnight);
      expect(midnight.name, 'Midnight');
      expect(midnight.brightness, Brightness.dark);
      expect(midnight.primary, const Color(0xFF709BFA));
      expect(midnight.background, const Color(0xFF101827));
      expect(midnight.surface, const Color(0xFF1B2638));
      expect(midnight.accent, const Color(0xFFD8B66A));
      expect(midnight.ink, const Color(0xFFF4F6FA));
      expect(midnight.muted, const Color(0xFFA8B2C2));
      expect(midnight.line, const Color(0xFF344256));

      for (final spec in PulseThemeCatalog.all) {
        expect(
          _contrastRatio(spec.ink, spec.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(spec.primaryText, spec.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(spec.income, spec.surface),
          greaterThanOrEqualTo(4.5),
        );
        expect(
          _contrastRatio(spec.expense, spec.surface),
          greaterThanOrEqualTo(4.5),
        );
      }
    });
  });

  group('Finance Pulse Interface Style Catalog (4 Styles)', () {
    test('registers exactly four unique Interface Styles', () {
      expect(PulseInterfaceStyleCatalog.all, hasLength(4));
      expect(PulseInterfaceStyleId.values, hasLength(4));
      expect(
        PulseInterfaceStyleCatalog.defaultStyleId,
        PulseInterfaceStyleId.cleanMinimal,
      );

      final names = PulseInterfaceStyleCatalog.all.map((s) => s.name).toSet();
      expect(
        names,
        equals(<String>{
          'Clean Minimal',
          'Neumorphism',
          'Flat Design',
          'Bento Cards',
        }),
      );
    });

    test(
      'persists Color Theme & Interface Style independently and falls back safely',
      () async {
        final repo = PulseThemeRepository();
        expect(await repo.loadThemeId(), PulseThemeId.oceanMist);
        expect(
          await repo.loadInterfaceStyleId(),
          PulseInterfaceStyleId.cleanMinimal,
        );

        await repo.saveThemeId(PulseThemeId.midnight);
        await repo.saveInterfaceStyleId(PulseInterfaceStyleId.bentoCards);

        final restarted = PulseThemeRepository();
        expect(await restarted.loadThemeId(), PulseThemeId.midnight);
        expect(
          await restarted.loadInterfaceStyleId(),
          PulseInterfaceStyleId.bentoCards,
        );

        // Excluded / unknown keys fall back safely.
        await SharedPreferencesAsync().setString(
          PulseThemeRepository.themePreferenceKey,
          'sage_garden',
        );
        await SharedPreferencesAsync().setString(
          PulseThemeRepository.interfaceStylePreferenceKey,
          'glassmorphism',
        );
        expect(await restarted.loadThemeId(), PulseThemeId.oceanMist);
        expect(
          await restarted.loadInterfaceStyleId(),
          PulseInterfaceStyleId.cleanMinimal,
        );
      },
    );

    test('composes and caches all 8 combinations cleanly', () {
      var count = 0;
      for (final colorSpec in PulseThemeCatalog.all) {
        for (final styleSpec in PulseInterfaceStyleCatalog.all) {
          count++;
          final a = AppTheme.themeDataFor(colorSpec.id, styleId: styleSpec.id);
          final b = AppTheme.themeDataFor(colorSpec.id, styleId: styleSpec.id);
          expect(identical(a, b), isTrue);
          final tokens = a.extension<PulseThemeTokens>();
          expect(tokens, isNotNull);
          expect(tokens!.id, colorSpec.id);
          expect(tokens.styleId, styleSpec.id);
          expect(tokens.income, colorSpec.income);
          expect(tokens.expense, colorSpec.expense);
        }
      }
      expect(count, 8);
    });

    test('controllers skip redundant disk writes', () async {
      final repo = _CountingThemeRepository();
      final container = ProviderContainer(
        overrides: [
          pulseThemeRepositoryProvider.overrideWithValue(repo),
          initialPulseThemeIdProvider.overrideWithValue(PulseThemeId.oceanMist),
          initialPulseInterfaceStyleIdProvider.overrideWithValue(
            PulseInterfaceStyleId.cleanMinimal,
          ),
        ],
      );
      addTearDown(container.dispose);

      container
          .read(pulseThemeIdProvider.notifier)
          .selectTheme(PulseThemeId.oceanMist);
      container
          .read(pulseInterfaceStyleIdProvider.notifier)
          .selectStyle(PulseInterfaceStyleId.cleanMinimal);
      expect(repo.saveCount, 0);
      expect(repo.styleSaveCount, 0);

      container
          .read(pulseThemeIdProvider.notifier)
          .selectTheme(PulseThemeId.midnight);
      container
          .read(pulseInterfaceStyleIdProvider.notifier)
          .selectStyle(PulseInterfaceStyleId.flatDesign);

      await Future<void>.delayed(Duration.zero);
      expect(repo.saveCount, 1);
      expect(repo.styleSaveCount, 1);
    });
  });
}
