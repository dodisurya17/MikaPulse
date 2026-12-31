import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:myfinance/core/database/app_database.dart';
import 'package:myfinance/features/backup/application/pulse_local_backup_service.dart';
import 'package:myfinance/features/backup/domain/pulse_backup_crypto.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('pulse_local_backup_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'encrypts all 9 Mika Pulse tables locally and restores them atomically',
    () async {
      final sourceDb = AppDatabase.forTesting(NativeDatabase.memory());
      final targetDb = AppDatabase.forTesting(NativeDatabase.memory());

      try {
        final cashWallet =
            (await sourceDb.select(sourceDb.wallets).get()).single;
        final bankWalletId = await sourceDb
            .into(sourceDb.wallets)
            .insert(
              WalletsCompanion.insert(
                name: 'Mandiri',
                type: 'bank',
                initialBalance: const Value(3500000),
              ),
            );

        await sourceDb
            .into(sourceDb.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Food & Drink',
                amount: 45000,
                type: 'expense',
                category: 'Food & Drink',
                transactionDate: DateTime(2026, 12, 20, 12, 0),
                walletId: Value(bankWalletId),
                note: const Value('Nasi padang'),
              ),
            );

        await sourceDb
            .into(sourceDb.budgets)
            .insert(
              BudgetsCompanion.insert(
                category: 'Food & Drink',
                amount: 1200000,
                budgetMonth: DateTime(2026, 12, 1),
              ),
            );

        await sourceDb
            .into(sourceDb.transfers)
            .insert(
              TransfersCompanion.insert(
                sourceWalletId: bankWalletId,
                destinationWalletId: cashWallet.id,
                amount: 150000,
                transferDate: DateTime(2026, 12, 21, 9, 0),
              ),
            );

        await sourceDb
            .into(sourceDb.mikaMemories)
            .insert(
              MikaMemoriesCompanion.insert(
                memoryKey: 'nickname',
                content: 'Odi',
                category: 'profile',
              ),
            );

        final convoId = await sourceDb
            .into(sourceDb.mikaConversations)
            .insert(
              MikaConversationsCompanion.insert(
                title: const Value('First chat'),
              ),
            );

        await sourceDb
            .into(sourceDb.mikaConversationMessages)
            .insert(
              MikaConversationMessagesCompanion.insert(
                conversationId: convoId,
                isUser: true,
                content: 'Halo Mika',
              ),
            );

        final crypto = PulseBackupCrypto(pbkdf2Iterations: 2000);
        final sourceService = PulseLocalBackupService(
          sourceDb,
          crypto: crypto,
          backupDirectoryResolver: () async => tempDir,
        );

        final backup = await sourceService.createEncryptedBackup(
          passphrase: 'mika-secret-99',
        );
        expect(backup.fileName, endsWith('.pulsebackup'));
        // 9 seeded financial/Mika rows + 1 initial Demon Court Imp unlock row.
        expect(backup.recordCount, 10);

        final rawDiskText = await backup.file.readAsString();
        expect(rawDiskText, isNot(contains('Nasi padang')));
        expect(rawDiskText, isNot(contains('Halo Mika')));

        final targetService = PulseLocalBackupService(
          targetDb,
          crypto: crypto,
          backupDirectoryResolver: () async => tempDir,
        );

        // Wrong passphrase must fail without modifying target database.
        await expectLater(
          () => targetService.restoreFromBackup(
            file: backup.file,
            passphrase: 'wrong-passphrase',
          ),
          throwsA(isA<PulseBackupInvalidPassphraseException>()),
        );

        final restored = await targetService.restoreFromBackup(
          file: backup.file,
          passphrase: 'mika-secret-99',
        );
        expect(restored.recordCount, 10);

        expect(await targetDb.select(targetDb.wallets).get(), hasLength(2));
        expect(
          (await targetDb.select(targetDb.transactions).get()).single.note,
          'Nasi padang',
        );
        expect(
          (await targetDb.select(targetDb.mikaMemories).get()).single.content,
          'Odi',
        );
        expect(
          (await targetDb.select(targetDb.mikaConversationMessages).get())
              .single
              .content,
          'Halo Mika',
        );
      } finally {
        await sourceDb.close();
        await targetDb.close();
      }
    },
  );

  test(
    'restores legacy plain PULSE_Backup.json file placed in local backup folder',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        final legacyJsonFile = File(
          '${tempDir.path}${Platform.pathSeparator}PULSE_Backup.json',
        );
        final nowIso = DateTime(2026, 12, 1, 10, 0).toIso8601String();
        await legacyJsonFile.writeAsString(
          jsonEncode({
            'format': 'pulse_database_backup',
            'backupFormatVersion': 1,
            'data': {
              'wallets': [
                {
                  'id': 1,
                  'name': 'Cash',
                  'type': 'cash',
                  'initialBalance': 250000,
                  'isArchived': false,
                  'createdAt': nowIso,
                },
              ],
              'transactions': [
                {
                  'id': 1,
                  'title': 'Salary',
                  'amount': 4000000,
                  'type': 'income',
                  'category': 'Salary',
                  'transactionDate': nowIso,
                  'note': 'Gaji Desember',
                  'walletId': 1,
                  'createdAt': nowIso,
                },
              ],
              'budgets': [],
              'transfers': [],
              'mika_memories': [],
              'mika_conversations': [],
              'mika_conversation_messages': [],
              'app_notifications': [],
              'app_profiles': [
                {'id': 1, 'displayName': 'Dodi', 'updatedAt': nowIso},
              ],
            },
          }),
        );

        final service = PulseLocalBackupService(
          db,
          crypto: PulseBackupCrypto(pbkdf2Iterations: 2000),
          backupDirectoryResolver: () async => tempDir,
        );

        final files = await service.listBackupFiles();
        expect(files, hasLength(1));
        expect(files.single.isEncrypted, isFalse);

        final result = await service.restoreFromBackup(file: legacyJsonFile);
        expect(result.recordCount, 3);
        expect(
          (await db.select(db.transactions).get()).single.note,
          'Gaji Desember',
        );
        expect(
          (await db.select(db.appProfiles).get()).single.displayName,
          'Dodi',
        );
      } finally {
        await db.close();
      }
    },
  );
}
