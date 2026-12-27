import 'dart:convert';
import 'dart:math';

import 'package:cryptography/cryptography.dart';

class PulseBackupInvalidPassphraseException implements Exception {
  const PulseBackupInvalidPassphraseException([
    this.message = 'Incorrect passphrase or tampered backup file.',
  ]);

  final String message;

  @override
  String toString() => message;
}

class PulseBackupCorruptedException implements Exception {
  const PulseBackupCorruptedException([
    this.message = 'Backup file format is invalid or corrupted.',
  ]);

  final String message;

  @override
  String toString() => message;
}

/// Encrypts and decrypts PULSE local backup files using AES-256-GCM with
/// PBKDF2-HMAC-SHA256 key derivation.
class PulseBackupCrypto {
  PulseBackupCrypto({
    this.pbkdf2Iterations = defaultPbkdf2Iterations,
    Random? random,
  }) : _random = random ?? Random.secure();

  static const String envelopeFormat = 'pulse_encrypted_backup';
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

  Future<SecretKey> _deriveSecretKey(
    String passphrase, {
    required List<int> salt,
    required int iterations,
  }) async {
    if (passphrase.isEmpty) {
      throw ArgumentError('Passphrase cannot be empty.');
    }

    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: _keyBits,
    );

    return pbkdf2.deriveKeyFromPassword(password: passphrase, nonce: salt);
  }

  Future<String> encryptWithPassphrase(
    String plaintext,
    String passphrase,
  ) async {
    final salt = _randomBytes(_saltLength);
    final nonce = _randomBytes(_nonceLength);
    final secretKey = await _deriveSecretKey(
      passphrase,
      salt: salt,
      iterations: pbkdf2Iterations,
    );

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
      'iterations': pbkdf2Iterations,
      'salt': base64Encode(salt),
      'nonce': base64Encode(secretBox.nonce),
      'mac': base64Encode(secretBox.mac.bytes),
      'ciphertext': base64Encode(secretBox.cipherText),
    };

    return const JsonEncoder.withIndent('  ').convert(envelope);
  }

  Future<String> decryptWithPassphrase(
    String envelopeJson,
    String passphrase,
  ) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(envelopeJson);
    } catch (_) {
      throw const PulseBackupCorruptedException();
    }

    if (decoded is! Map<String, dynamic> ||
        decoded['format'] != envelopeFormat ||
        decoded['version'] != envelopeVersion) {
      throw const PulseBackupCorruptedException();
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
      throw const PulseBackupCorruptedException();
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
      throw const PulseBackupCorruptedException();
    }

    final secretKey = await _deriveSecretKey(
      passphrase,
      salt: salt,
      iterations: iterations,
    );

    final secretBox = SecretBox(cipherText, nonce: nonce, mac: Mac(macBytes));

    try {
      final clearBytes = await _cipher.decrypt(secretBox, secretKey: secretKey);
      return utf8.decode(clearBytes);
    } on SecretBoxAuthenticationError {
      throw const PulseBackupInvalidPassphraseException();
    } catch (_) {
      throw const PulseBackupCorruptedException();
    }
  }
}
