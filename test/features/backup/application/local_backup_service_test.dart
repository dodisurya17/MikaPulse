import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:finance_pulse/core/database/app_database.dart';
import 'package:finance_pulse/features/backup/application/local_backup_service.dart';
import 'package:finance_pulse/features/backup/domain/backup_crypto.dart';

void main() {
  late Directory tempDir;

  setUpAll(() {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDir = await Directory.systemTemp.createTemp('fp_local_backup_test_');
  });

  tearDown(() async {
    if (await tempDir.exists()) {
      await tempDir.delete(recursive: true);
    }
  });

  test(
    'creates encrypted backup on local storage and restores full database atomically',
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
                name: 'BCA',
                type: 'bank',
                initialBalance: const Value(5000000),
              ),
            );

        await sourceDb
            .into(sourceDb.transactions)
            .insert(
              TransactionsCompanion.insert(
                title: 'Food & Drink',
                amount: 65000,
                type: 'expense',
                category: 'Food & Drink',
                transactionDate: DateTime(2026, 12, 10, 12, 30),
                walletId: Value(bankWalletId),
                note: const Value('Lunch'),
              ),
            );

        await sourceDb
            .into(sourceDb.budgets)
            .insert(
              BudgetsCompanion.insert(
                category: 'Food & Drink',
                amount: 1500000,
                budgetMonth: DateTime(2026, 12, 1),
              ),
            );

        await sourceDb
            .into(sourceDb.transfers)
            .insert(
              TransfersCompanion.insert(
                sourceWalletId: bankWalletId,
                destinationWalletId: cashWallet.id,
                amount: 200000,
                transferDate: DateTime(2026, 12, 11, 9, 0),
                note: const Value('ATM'),
              ),
            );

        await (sourceDb.update(sourceDb.appProfiles)
              ..where((p) => p.id.equals(1)))
            .write(const AppProfilesCompanion(displayName: Value('Dodi')));

        final crypto = BackupCrypto(pbkdf2Iterations: 2000);
        final sourceService = LocalBackupService(
          sourceDb,
          crypto: crypto,
          backupDirectoryResolver: () async => tempDir,
        );

        final backupResult = await sourceService.createEncryptedBackup(
          passphrase: 'my-strong-pass',
        );

        expect(await backupResult.file.exists(), isTrue);
        expect(backupResult.fileName, endsWith('.fpbackup'));
        expect(backupResult.recordCount, 6);

        final listed = await sourceService.listBackupFiles();
        expect(listed, hasLength(1));

        // Verify file on disk does not contain plaintext financial strings.
        final rawFileContent = await backupResult.file.readAsString();
        expect(rawFileContent, isNot(contains('Lunch')));
        expect(rawFileContent, isNot(contains('5000000')));

        // Restore into a fresh database.
        final targetService = LocalBackupService(
          targetDb,
          crypto: crypto,
          backupDirectoryResolver: () async => tempDir,
        );

        final restoreResult = await targetService.restoreFromBackup(
          file: backupResult.file,
          passphrase: 'my-strong-pass',
        );
        expect(restoreResult.recordCount, 6);

        final restoredWallets = await targetDb.select(targetDb.wallets).get();
        final restoredTx = await targetDb.select(targetDb.transactions).get();
        final restoredBudgets = await targetDb.select(targetDb.budgets).get();
        final restoredTransfers = await targetDb
            .select(targetDb.transfers)
            .get();
        final restoredProfile =
            (await targetDb.select(targetDb.appProfiles).get()).single;

        expect(restoredWallets, hasLength(2));
        expect(restoredTx.single.amount, 65000);
        expect(restoredTx.single.note, 'Lunch');
        expect(restoredBudgets.single.amount, 1500000);
        expect(restoredTransfers.single.amount, 200000);
        expect(restoredProfile.displayName, 'Dodi');
      } finally {
        await sourceDb.close();
        await targetDb.close();
      }
    },
  );

  test(
    'scheduled auto backup encrypts with derived key and restores with original passphrase',
    () async {
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      try {
        final service = LocalBackupService(
          db,
          crypto: BackupCrypto(pbkdf2Iterations: 2000),
          backupDirectoryResolver: () async => tempDir,
        );

        await service.configureAutoBackupPassphrase('auto-secret-123');
        expect(await service.hasAutoBackupPassphrase(), isTrue);

        final autoResult = await service.createScheduledAutoBackup();
        expect(autoResult.fileName, startsWith('FinancePulse_Auto_'));

        final restoreResult = await service.restoreFromBackup(
          file: autoResult.file,
          passphrase: 'auto-secret-123',
        );
        expect(restoreResult.recordCount, greaterThanOrEqualTo(2));
      } finally {
        await db.close();
      }
    },
  );
}
