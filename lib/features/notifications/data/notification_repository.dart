import 'package:drift/drift.dart';

import '../../../core/database/app_database.dart';

class NotificationRepository {
  NotificationRepository(this._database);

  final AppDatabase _database;

  Stream<List<AppNotificationEntry>> watchNotifications() {
    final query = _database.select(_database.appNotifications)
      ..orderBy([
        (notification) => OrderingTerm(
          expression: notification.createdAt,
          mode: OrderingMode.desc,
        ),
      ]);

    return query.watch();
  }

  Future<int> addNotification({
    required String title,
    required String message,
    required String type,
    String? deduplicationKey,
  }) {
    return _database
        .into(_database.appNotifications)
        .insert(
          AppNotificationsCompanion.insert(
            title: title,
            message: message,
            type: type,
            deduplicationKey: Value(deduplicationKey),
          ),
        );
  }

  Future<int> markAsRead(int id) {
    return (_database.update(_database.appNotifications)
          ..where((notification) => notification.id.equals(id)))
        .write(const AppNotificationsCompanion(isRead: Value(true)));
  }

  Future<int> markAllAsRead() {
    return (_database.update(_database.appNotifications)
          ..where((notification) => notification.isRead.equals(false)))
        .write(const AppNotificationsCompanion(isRead: Value(true)));
  }

  Future<int> deleteNotification(int id) {
    return (_database.delete(
      _database.appNotifications,
    )..where((notification) => notification.id.equals(id))).go();
  }

  Future<int> clearAll() {
    return _database.delete(_database.appNotifications).go();
  }
}
