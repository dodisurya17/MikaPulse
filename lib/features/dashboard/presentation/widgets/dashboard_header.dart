import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../notifications/data/notification_provider.dart';

class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({super.key, this.onOpenNotifications});

  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final unreadCount = ref
        .watch(unreadNotificationsCountProvider)
        .when(
          data: (count) => count,
          loading: () => 0,
          error: (error, stackTrace) => 0,
        );
    final now = DateTime.now();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.dashboardTitle, style: AppTheme.pageTitleStyle),
              const SizedBox(height: 6),
              Text(
                strings.formatFullDate(now),
                style: const TextStyle(fontSize: 13, color: AppTheme.muted),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Material(
          color: AppTheme.surface,
          elevation: 4,
          shadowColor: AppTheme.shadowDark.withValues(alpha: 0.42),
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: onOpenNotifications,
            borderRadius: BorderRadius.circular(16),
            child: SizedBox(
              width: 46,
              height: 46,
              child: Stack(
                alignment: Alignment.center,
                clipBehavior: Clip.none,
                children: [
                  const Icon(
                    Icons.notifications_none_rounded,
                    color: AppTheme.ink,
                    size: 22,
                  ),
                  if (unreadCount > 0)
                    Positioned(
                      top: 7,
                      right: 7,
                      child: Container(
                        constraints: const BoxConstraints(
                          minWidth: 8,
                          minHeight: 8,
                        ),
                        padding: unreadCount > 9
                            ? const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 2,
                              )
                            : EdgeInsets.zero,
                        decoration: BoxDecoration(
                          color: AppTheme.expense,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: unreadCount > 9
                            ? Text(
                                unreadCount > 99 ? '99+' : '$unreadCount',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w500,
                                ),
                              )
                            : const SizedBox(width: 8, height: 8),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
