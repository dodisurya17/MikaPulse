import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:myfinance/core/database/app_database.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('Mika Conversation Database', () {
    test('creates conversation and stores ordered messages', () async {
      final conversationId = await database
          .into(database.mikaConversations)
          .insert(
            MikaConversationsCompanion.insert(
              title: const Value('Transaksi terakhir'),
            ),
          );

      await database
          .into(database.mikaConversationMessages)
          .insert(
            MikaConversationMessagesCompanion.insert(
              conversationId: conversationId,
              isUser: true,
              content: 'Lihat transaksi terakhirku',
            ),
          );

      await database
          .into(database.mikaConversationMessages)
          .insert(
            MikaConversationMessagesCompanion.insert(
              conversationId: conversationId,
              isUser: false,
              content: 'Berikut transaksi terakhirmu.',
            ),
          );

      final conversation = await (database.select(
        database.mikaConversations,
      )..where((row) => row.id.equals(conversationId))).getSingle();

      final messages =
          await (database.select(database.mikaConversationMessages)
                ..where((row) => row.conversationId.equals(conversationId))
                ..orderBy([(row) => OrderingTerm.asc(row.id)]))
              .get();

      expect(conversation.title, 'Transaksi terakhir');
      expect(messages.length, 2);

      expect(messages[0].isUser, isTrue);
      expect(messages[0].content, 'Lihat transaksi terakhirku');

      expect(messages[1].isUser, isFalse);
      expect(messages[1].content, 'Berikut transaksi terakhirmu.');
    });

    test('deleting conversation also deletes its messages', () async {
      final conversationId = await database
          .into(database.mikaConversations)
          .insert(
            MikaConversationsCompanion.insert(
              title: const Value('Percakapan yang akan dihapus'),
            ),
          );

      await database
          .into(database.mikaConversationMessages)
          .insert(
            MikaConversationMessagesCompanion.insert(
              conversationId: conversationId,
              isUser: true,
              content: 'Test cascade deletion',
            ),
          );

      await (database.delete(
        database.mikaConversations,
      )..where((row) => row.id.equals(conversationId))).go();

      final remainingMessages = await (database.select(
        database.mikaConversationMessages,
      )..where((row) => row.conversationId.equals(conversationId))).get();

      expect(remainingMessages, isEmpty);
    });
  });
}
