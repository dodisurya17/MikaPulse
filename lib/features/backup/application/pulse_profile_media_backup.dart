import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Optional personalization snapshot embedded inside PULSE backups so
/// profile avatars, Total Balance custom backgrounds, and layout alignment
/// survive cloud/local backup and restore without breaking legacy backups.
class PulseProfileMediaBackupHelper {
  const PulseProfileMediaBackupHelper._();

  static const String _avatarPathKey = 'pulse_profile_avatar_path';
  static const String _balanceBackgroundPathKey =
      'pulse_total_balance_background_path';
  static const String _balanceAlignmentKey = 'pulse_total_balance_alignment';
  static const int _maxEncodedFileBytes = 2 * 1024 * 1024; // 2 MB safety cap

  /// Exports profile personalization preferences and managed image bytes
  /// as base64. Returns `null` when nothing custom is configured or when
  /// platform channels are unavailable (e.g. headless unit tests).
  static Future<Map<String, Object?>?> exportSnapshot() async {
    try {
      final prefs = SharedPreferencesAsync();
      final avatarPath = await prefs.getString(_avatarPathKey);
      final bgPath = await prefs.getString(_balanceBackgroundPathKey);
      final alignment = await prefs.getString(_balanceAlignmentKey);

      final avatarB64 = await _encodeFileIfPresent(avatarPath);
      final bgB64 = await _encodeFileIfPresent(bgPath);

      if (avatarB64 == null && bgB64 == null && alignment == null) {
        return null;
      }

      return <String, Object?>{
        'version': 1,
        'balanceAlignment': alignment,
        'avatarBase64': avatarB64,
        'balanceBackgroundBase64': bgB64,
      };
    } catch (error) {
      // Never block or fail financial database backup if optional media export
      // is unavailable in the current environment.
      debugPrint('Skipping optional profile media export: $error');
      return null;
    }
  }

  /// Restores optional profile personalization snapshot if present in a backup.
  /// Safe no-op for legacy backups without `profileMedia`.
  static Future<void> restoreSnapshot(Object? rawSnapshot) async {
    if (rawSnapshot is! Map<String, dynamic>) return;

    try {
      final prefs = SharedPreferencesAsync();
      final alignment = rawSnapshot['balanceAlignment'];
      if (alignment is String && alignment.isNotEmpty) {
        await prefs.setString(_balanceAlignmentKey, alignment);
      }

      final avatarB64 = rawSnapshot['avatarBase64'];
      if (avatarB64 is String && avatarB64.isNotEmpty) {
        final restoredAvatar = await _writeManagedMediaFile(
          prefix: 'profile-avatar-restored',
          base64Content: avatarB64,
        );
        if (restoredAvatar != null) {
          await prefs.setString(_avatarPathKey, restoredAvatar);
        }
      }

      final bgB64 = rawSnapshot['balanceBackgroundBase64'];
      if (bgB64 is String && bgB64.isNotEmpty) {
        final restoredBg = await _writeManagedMediaFile(
          prefix: 'balance-bg-restored',
          base64Content: bgB64,
        );
        if (restoredBg != null) {
          await prefs.setString(_balanceBackgroundPathKey, restoredBg);
        }
      }
    } catch (error) {
      // Best-effort restore so database restore never fails due to media I/O.
      debugPrint('Skipping optional profile media restore: $error');
    }
  }

  static Future<String?> _encodeFileIfPresent(String? path) async {
    if (path == null || path.isEmpty) return null;
    final file = File(path);
    if (!await file.exists()) return null;
    final length = await file.length();
    if (length <= 0 || length > _maxEncodedFileBytes) return null;
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  static Future<String?> _writeManagedMediaFile({
    required String prefix,
    required String base64Content,
  }) async {
    final bytes = base64Decode(base64Content);
    if (bytes.isEmpty || bytes.length > _maxEncodedFileBytes) return null;

    final documentsDir = await getApplicationDocumentsDirectory();
    final mediaDir = Directory(
      '${documentsDir.path}${Platform.pathSeparator}pulse_profile_media',
    );
    await mediaDir.create(recursive: true);

    final target = File(
      '${mediaDir.path}${Platform.pathSeparator}'
      '$prefix-${DateTime.now().microsecondsSinceEpoch}.jpg',
    );
    await target.writeAsBytes(bytes, flush: true);
    return target.path;
  }
}
