import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import 'notification_repository.dart';

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepository(ref.watch(appDatabaseProvider));
});

final notificationsProvider = StreamProvider<List<AppNotificationEntry>>((ref) {
  return ref.watch(notificationRepositoryProvider).watchNotifications();
});

final unreadNotificationsCountProvider = Provider<AsyncValue<int>>((ref) {
  return ref
      .watch(notificationsProvider)
      .whenData(
        (notifications) => notifications.where((item) => !item.isRead).length,
      );
});
