import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../data/notification_provider.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final notificationsAsync = ref.watch(notificationsProvider);
    final repository = ref.read(notificationRepositoryProvider);

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        backgroundColor: AppTheme.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          strings.notificationsTitle,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: AppTheme.ink,
          ),
        ),
        actions: [
          notificationsAsync.when(
            data: (items) => TextButton(
              onPressed: items.any((item) => !item.isRead)
                  ? () => repository.markAllAsRead()
                  : null,
              child: Text(strings.markAllRead),
            ),
            loading: () => const SizedBox.shrink(),
            error: (error, stackTrace) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            Center(child: Text(strings.unableToLoadNotifications)),
        data: (items) {
          if (items.isEmpty) {
            return _EmptyNotifications(
              title: strings.noNotificationsYet,
              subtitle: strings.financialUpdatesAppearHere,
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final item = items[index];
              final color = _notificationColor(item.type);

              return Material(
                color: item.isRead ? AppTheme.surface : AppTheme.primarySurface,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radiusCard),
                  onTap: item.isRead
                      ? null
                      : () => repository.markAsRead(item.id),
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.10),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            _notificationIcon(item.type),
                            color: color,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: AppTheme.ink,
                                      ),
                                    ),
                                  ),
                                  if (!item.isRead)
                                    Container(
                                      width: 7,
                                      height: 7,
                                      decoration: const BoxDecoration(
                                        color: AppTheme.primary,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                item.message,
                                style: const TextStyle(
                                  fontSize: 12,
                                  height: 1.4,
                                  color: AppTheme.muted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                strings.formatDateTime(item.createdAt),
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.muted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          tooltip: strings.deleteNotificationTooltip,
                          visualDensity: VisualDensity.compact,
                          onPressed: () =>
                              repository.deleteNotification(item.id),
                          icon: const Icon(
                            Icons.close_rounded,
                            size: 17,
                            color: AppTheme.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  static IconData _notificationIcon(String type) {
    switch (type) {
      case 'budget':
        return Icons.account_balance_wallet_outlined;
      case 'system':
        return Icons.info_outline_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  static Color _notificationColor(String type) {
    switch (type) {
      case 'budget':
        return AppTheme.primary;
      case 'system':
        return AppTheme.muted;
      default:
        return AppTheme.primary;
    }
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                color: AppTheme.primarySurface,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                color: AppTheme.primary,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: AppTheme.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 12, color: AppTheme.muted),
            ),
          ],
        ),
      ),
    );
  }
}
