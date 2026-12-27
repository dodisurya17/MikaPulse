import 'package:drift/drift.dart';

@DataClassName('AppNotificationEntry')
@TableIndex(name: 'idx_notifications_created', columns: {#createdAt})
@TableIndex(name: 'idx_notifications_dedup', columns: {#deduplicationKey})
class AppNotifications extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get title => text().withLength(min: 1, max: 120)();
  TextColumn get message => text().withLength(min: 1, max: 500)();
  // transaction, budget, or system.
  TextColumn get type => text().withLength(min: 1, max: 24)();
  // Used to prevent repeated budget threshold alerts for the same period.
  TextColumn get deduplicationKey => text().nullable()();
  BoolColumn get isRead => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
