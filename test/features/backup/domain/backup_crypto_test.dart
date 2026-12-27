import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import 'package:finance_pulse/features/backup/domain/backup_crypto.dart';

void main() {
  // Lower iterations keep unit tests fast while testing the full PBKDF2 + AES-GCM path.
  final crypto = BackupCrypto(pbkdf2Iterations: 2000);

  group('BackupCrypto (AES-256-GCM + PBKDF2-HMAC-SHA256)', () {
    test('encrypts and decrypts payload with matching passphrase', () async {
      const plaintext = '{"balance": 1250000, "note": "Gaji & tabungan"}';
      const passphrase = 'super-secret-passphrase';

      final encrypted = await crypto.encryptWithPassphrase(
        plaintext,
        passphrase,
      );
      expect(encrypted, isNot(contains('1250000')));
      expect(encrypted, contains('AES-256-GCM'));

      final decrypted = await crypto.decryptWithPassphrase(
        encrypted,
        passphrase,
      );
      expect(decrypted, plaintext);
    });

    test(
      'fails with BackupInvalidPassphraseException on wrong passphrase',
      () async {
        final encrypted = await crypto.encryptWithPassphrase(
          '{"secret": true}',
          'correct-pass',
        );

        expect(
          () => crypto.decryptWithPassphrase(encrypted, 'wrong-pass'),
          throwsA(isA<BackupInvalidPassphraseException>()),
        );
      },
    );

    test('fails when ciphertext is tampered', () async {
      final encrypted = await crypto.encryptWithPassphrase(
        '{"secret": true}',
        'correct-pass',
      );
      final map = jsonDecode(encrypted) as Map<String, dynamic>;
      final bytes = base64Decode(map['ciphertext'] as String);
      bytes[0] = bytes[0] ^ 0xFF;
      map['ciphertext'] = base64Encode(bytes);

      expect(
        () => crypto.decryptWithPassphrase(jsonEncode(map), 'correct-pass'),
        throwsA(isA<BackupInvalidPassphraseException>()),
      );
    });

    test('fails with BackupCorruptedException on invalid envelope', () async {
      expect(
        () => crypto.decryptWithPassphrase('not json', 'passphrase'),
        throwsA(isA<BackupCorruptedException>()),
      );
      expect(
        () => crypto.decryptWithPassphrase('{"format":"other"}', 'passphrase'),
        throwsA(isA<BackupCorruptedException>()),
      );
    });

    test(
      'derived-key auto backup is decryptable with original passphrase',
      () async {
        const passphrase = 'daily-auto-passphrase';
        final derived = await crypto.deriveKey(passphrase);

        final encrypted = await crypto.encryptWithDerivedKey(
          '{"auto": "ok"}',
          derived,
        );

        final decrypted = await crypto.decryptWithPassphrase(
          encrypted,
          passphrase,
        );
        expect(decrypted, '{"auto": "ok"}');
      },
    );
  });
}
