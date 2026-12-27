import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/notifications/finance_reminder_notification_service.dart';
import '../../../../shared/widgets/pulse_segmented_control.dart';
import '../../../../shared/widgets/pulse_toast.dart';

/// Language switcher card allowing instant toggle between English and Indonesian.
class LanguagePreferenceCard extends ConsumerWidget {
  const LanguagePreferenceCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentLanguage = ref.watch(appLanguageProvider);
    final strings = ref.watch(appStringsProvider);

    Future<void> onChanged(AppLanguage nextLanguage) async {
      if (nextLanguage == currentLanguage) return;
      await ref.read(appLanguageProvider.notifier).setLanguage(nextLanguage);

      // Keep scheduled reminder notifications synced to the selected language.
      unawaited(
        FinanceReminderNotificationService.instance.syncEnabledSchedules(
          language: nextLanguage,
        ),
      );

      if (!context.mounted) return;
      final updatedStrings = AppStrings(nextLanguage);
      PulseToast.show(
        context,
        updatedStrings.languageChangedMsg(nextLanguage.displayName),
        title: updatedStrings.languageSectionTitle,
      );
    }

    final tokens = context.pulseTheme;
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: tokens.iconWellDecoration(
                  tintColor: tokens.primaryText,
                  softBackground: tokens.primarySurface,
                  radius: 12,
                ),
                child: Icon(
                  Icons.translate_rounded,
                  color: tokens.iconWellForeground(tokens.primaryText),
                  size: 19,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.languageSectionTitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      strings.languageSectionSubtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: tokens.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PulseSegmentedControl<AppLanguage>(
            height: 38,
            value: currentLanguage,
            options: const [
              PulseSegmentOption(value: AppLanguage.en, label: 'English'),
              PulseSegmentOption(
                value: AppLanguage.id,
                label: 'Bahasa Indonesia',
              ),
            ],
            onChanged: (lang) => unawaited(onChanged(lang)),
          ),
        ],
      ),
    );
  }
}
