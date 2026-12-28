import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/refresh/pulse_refresh_coordinator.dart';
import '../../../../shared/widgets/pulse_refresh_indicator.dart';
import '../../data/notification_provider.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final notificationsAsync = ref.watch(notificationsProvider);
    final repository = ref.read(notificationRepositoryProvider);

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Notifications',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: tokens.ink,
          ),
        ),
        actions: [
          notificationsAsync.when(
            data: (items) => TextButton(
              onPressed: items.any((item) => !item.isRead)
                  ? () => repository.markAllAsRead()
                  : null,
              child: const Text('Mark all read'),
            ),
            loading: () => const SizedBox.shrink(),
            error: (error, stackTrace) => const SizedBox.shrink(),
          ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stackTrace) =>
            const Center(child: Text('Unable to load notifications.')),
        data: (items) {
          if (items.isEmpty) {
            return PulseRefreshIndicator(
              onRefresh: () => ref
                  .read(pulseRefreshCoordinatorProvider)
                  .refresh(PulseRefreshScope.notifications),
              child: ListView(
                key: const PageStorageKey<String>('notifications-list'),
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [SizedBox(height: 120), _EmptyNotifications()],
              ),
            );
          }

          return PulseRefreshIndicator(
            onRefresh: () => ref
                .read(pulseRefreshCoordinatorProvider)
                .refresh(PulseRefreshScope.notifications),
            child: ListView.separated(
              key: const PageStorageKey<String>('notifications-list'),
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                final color = _notificationColor(item.type, tokens);

                return Container(
                  decoration: tokens.raisedDecoration(
                    radius: AppTheme.radiusCard,
                    color: item.isRead ? tokens.surface : tokens.primarySurface,
                    depth: 0.65,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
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
                                color: color.withValues(alpha: 0.14),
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
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                            color: tokens.ink,
                                          ),
                                        ),
                                      ),
                                      if (!item.isRead)
                                        Container(
                                          width: 7,
                                          height: 7,
                                          decoration: BoxDecoration(
                                            color: tokens.primaryText,
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 5),
                                  Text(
                                    item.message,
                                    style: TextStyle(
                                      fontSize: 12,
                                      height: 1.4,
                                      color: tokens.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    DateFormat(
                                      'dd/MM/yyyy · HH:mm',
                                    ).format(item.createdAt),
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: tokens.muted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 4),
                            IconButton(
                              tooltip: 'Delete notification',
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  repository.deleteNotification(item.id),
                              icon: Icon(
                                Icons.close_rounded,
                                size: 17,
                                color: tokens.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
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

  static Color _notificationColor(String type, PulseThemeTokens tokens) {
    switch (type) {
      case 'budget':
        return tokens.warning;
      case 'system':
        return tokens.info;
      default:
        return tokens.primaryText;
    }
  }
}

class _EmptyNotifications extends StatelessWidget {
  const _EmptyNotifications();

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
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
                color: tokens.primarySurface,
                borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              ),
              child: Icon(
                Icons.notifications_none_rounded,
                color: tokens.primaryText,
                size: 32,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'No notifications yet',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: tokens.ink,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Financial updates will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: tokens.muted),
            ),
          ],
        ),
      ),
    );
  }
}
