import 'package:drift/drift.dart';

@DataClassName('MikaStoredConversation')
class MikaConversations extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get title => text()
      .withLength(min: 1, max: 120)
      .withDefault(const Constant('Percakapan baru'))();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();

  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}
