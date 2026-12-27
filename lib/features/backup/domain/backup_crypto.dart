import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class BackupInvalidPassphraseException implements Exception {
  const BackupInvalidPassphraseException([
    this.message = 'Incorrect passphrase or tampered backup file.',
  ]);

  final String message;

  @override
  String toString() => message;
}

class BackupCorruptedException implements Exception {
  const BackupCorruptedException([
    this.message = 'Backup file format is invalid or corrupted.',
  ]);

  final String message;

  @override
  String toString() => message;
}

class DerivedBackupKey {
  const DerivedBackupKey({
    required this.keyBytes,
    required this.saltBytes,
    required this.iterations,
  });

  final List<int> keyBytes;
  final List<int> saltBytes;
  final int iterations;
}

/// Encrypts and decrypts Finance Pulse backup JSON envelopes using
/// AES-256-GCM with keys derived via PBKDF2-HMAC-SHA256.
class BackupCrypto {
  BackupCrypto({
    this.pbkdf2Iterations = defaultPbkdf2Iterations,
    Random? random,
  }) : _random = random ?? Random.secure();

  static const String envelopeFormat = 'finance_pulse_encrypted_backup';
  static const int envelopeVersion = 1;
  static const int defaultPbkdf2Iterations = 100000;
  static const int _saltLength = 16;
  static const int _nonceLength = 12;
  static const int _keyBits = 256;

  final int pbkdf2Iterations;
  final Random _random;

  final AesGcm _cipher = AesGcm.with256bits();

  List<int> _randomBytes(int length) {
    return List<int>.generate(
      length,
      (_) => _random.nextInt(256),
      growable: false,
    );
  }

  /// Derives a 256-bit key and fresh random salt from [passphrase].
  Future<DerivedBackupKey> deriveKey(
    String passphrase, {
    List<int>? salt,
    int? iterations,
  }) async {
    if (passphrase.isEmpty) {
      throw ArgumentError('Passphrase cannot be empty.');
    }

    final actualSalt = salt ?? _randomBytes(_saltLength);
    final actualIterations = iterations ?? pbkdf2Iterations;
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: actualIterations,
      bits: _keyBits,
    );

    final secretKey = await pbkdf2.deriveKeyFromPassword(
      password: passphrase,
      nonce: actualSalt,
    );
    final keyBytes = await secretKey.extractBytes();

    return DerivedBackupKey(
      keyBytes: keyBytes,
      saltBytes: actualSalt,
      iterations: actualIterations,
    );
  }

  /// Encrypts [plaintext] using a freshly derived key and random salt/nonce.
  Future<String> encryptWithPassphrase(
    String plaintext,
    String passphrase,
  ) async {
    final derived = await deriveKey(passphrase);
    return encryptWithDerivedKey(plaintext, derived);
  }

  /// Encrypts [plaintext] with an already derived key and a fresh 96-bit nonce.
  ///
  /// The resulting envelope contains the salt and iteration count so any device
  /// can later decrypt it using only the original passphrase.
  Future<String> encryptWithDerivedKey(
    String plaintext,
    DerivedBackupKey derivedKey,
  ) async {
    final nonce = _randomBytes(_nonceLength);
    final secretKey = SecretKey(derivedKey.keyBytes);
    final secretBox = await _cipher.encrypt(
      utf8.encode(plaintext),
      secretKey: secretKey,
      nonce: nonce,
    );

    final envelope = <String, Object>{
      'format': envelopeFormat,
      'version': envelopeVersion,
      'cipher': 'AES-256-GCM',
      'kdf': 'PBKDF2-HMAC-SHA256',
      'iterations': derivedKey.iterations,
      'salt': base64Encode(derivedKey.saltBytes),
      'nonce': base64Encode(secretBox.nonce),
      'mac': base64Encode(secretBox.mac.bytes),
      'ciphertext': base64Encode(secretBox.cipherText),
    };

    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  /// Decrypts an encrypted backup envelope using [passphrase].
  Future<String> decryptWithPassphrase(
    String envelopeJson,
    String passphrase,
  ) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(envelopeJson);
    } catch (_) {
      throw const BackupCorruptedException();
    }

    if (decoded is! Map<String, dynamic>) {
      throw const BackupCorruptedException();
    }

    if (decoded['format'] != envelopeFormat ||
        decoded['version'] != envelopeVersion) {
      throw const BackupCorruptedException();
    }

    final iterations = decoded['iterations'];
    final saltB64 = decoded['salt'];
    final nonceB64 = decoded['nonce'];
    final macB64 = decoded['mac'];
    final ciphertextB64 = decoded['ciphertext'];

    if (iterations is! int ||
        iterations < 1000 ||
        saltB64 is! String ||
        nonceB64 is! String ||
        macB64 is! String ||
        ciphertextB64 is! String) {
      throw const BackupCorruptedException();
    }

    late final List<int> salt;
    late final List<int> nonce;
    late final List<int> macBytes;
    late final List<int> cipherText;
    try {
      salt = base64Decode(saltB64);
      nonce = base64Decode(nonceB64);
      macBytes = base64Decode(macB64);
      cipherText = base64Decode(ciphertextB64);
    } catch (_) {
      throw const BackupCorruptedException();
    }

    final derived = await deriveKey(
      passphrase,
      salt: salt,
      iterations: iterations,
    );

    final secretBox = SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes));

    try {
      final clearBytes = await _cipher.decrypt(
        secretBox,
        secretKey: SecretKey(derived.keyBytes),
      );
      return utf8.decode(clearBytes);
    } on SecretBoxAuthenticationError {
      throw const BackupInvalidPassphraseException();
    } catch (_) {
      throw const BackupCorruptedException();
    }
  }
}
