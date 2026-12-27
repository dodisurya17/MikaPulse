import 'package:drift/drift.dart';

import 'mika_conversations.dart';

@DataClassName('MikaStoredMessage')
class MikaConversationMessages extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get conversationId => integer().references(
    MikaConversations,
    #id,
    onDelete: KeyAction.cascade,
  )();

  // true = user, false = Mika.
  BoolColumn get isUser => boolean()();

  // Store visible conversation text only.
  // Do not store internal financial context JSON here.
  TextColumn get content => text()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
}
