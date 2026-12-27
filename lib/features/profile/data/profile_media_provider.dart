import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _avatarPathPreferenceKey = 'fp_profile_avatar_path';
const String _balanceBackgroundPathPreferenceKey =
    'fp_total_balance_background_path';
const String _balanceAlignmentPreferenceKey = 'fp_total_balance_alignment';

enum TotalBalanceContentAlignment { left, center, right }

class ProfileMediaState {
  const ProfileMediaState({
    this.avatarPath,
    this.balanceBackgroundPath,
    this.balanceAlignment = TotalBalanceContentAlignment.left,
  });

  final String? avatarPath;
  final String? balanceBackgroundPath;
  final TotalBalanceContentAlignment balanceAlignment;

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is ProfileMediaState &&
            other.avatarPath == avatarPath &&
            other.balanceBackgroundPath == balanceBackgroundPath &&
            other.balanceAlignment == balanceAlignment);
  }

  @override
  int get hashCode =>
      Object.hash(avatarPath, balanceBackgroundPath, balanceAlignment);
}

final profileMediaProvider =
    NotifierProvider<ProfileMediaNotifier, ProfileMediaState>(
      ProfileMediaNotifier.new,
    );

class ProfileMediaNotifier extends Notifier<ProfileMediaState> {
  final SharedPreferencesAsync _preferences = SharedPreferencesAsync();
  bool _disposed = false;
  int _mutationVersion = 0;
  int _alignmentMutationVersion = 0;

  @override
  ProfileMediaState build() {
    ref.onDispose(() => _disposed = true);
    unawaited(_loadSavedPaths(_mutationVersion));
    return const ProfileMediaState();
  }

  Future<void> _loadSavedPaths(int loadVersion) async {
    final alignmentLoadVersion = _alignmentMutationVersion;
    try {
      final avatarPath = await _readExistingPath(_avatarPathPreferenceKey);
      final backgroundPath = await _readExistingPath(
        _balanceBackgroundPathPreferenceKey,
      );
      final storedAlignment = await _preferences.getString(
        _balanceAlignmentPreferenceKey,
      );
      final balanceAlignment = TotalBalanceContentAlignment.values.firstWhere(
        (value) => value.name == storedAlignment,
        orElse: () => TotalBalanceContentAlignment.left,
      );

      if (_disposed || loadVersion != _mutationVersion) return;
      state = ProfileMediaState(
        avatarPath: avatarPath,
        balanceBackgroundPath: backgroundPath,
        balanceAlignment: alignmentLoadVersion == _alignmentMutationVersion
            ? balanceAlignment
            : state.balanceAlignment,
      );
    } catch (error, stackTrace) {
      debugPrint('Loading Finance Pulse profile media failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  Future<String?> _readExistingPath(String key) async {
    final path = await _preferences.getString(key);
    if (path == null || path.isEmpty) return null;

    if (await File(path).exists()) return path;

    await _preferences.remove(key);
    return null;
  }

  Future<void> setAvatarPath(String? path) async {
    _mutationVersion++;
    await _writePath(_avatarPathPreferenceKey, path);
    if (_disposed) return;
    state = ProfileMediaState(
      avatarPath: path,
      balanceBackgroundPath: state.balanceBackgroundPath,
      balanceAlignment: state.balanceAlignment,
    );
  }

  Future<void> setBalanceBackgroundPath(String? path) async {
    _mutationVersion++;
    await _writePath(_balanceBackgroundPathPreferenceKey, path);
    if (_disposed) return;
    state = ProfileMediaState(
      avatarPath: state.avatarPath,
      balanceBackgroundPath: path,
      balanceAlignment: state.balanceAlignment,
    );
  }

  Future<void> setBalanceAlignment(
    TotalBalanceContentAlignment alignment,
  ) async {
    final mutationVersion = ++_alignmentMutationVersion;
    await _preferences.setString(
      _balanceAlignmentPreferenceKey,
      alignment.name,
    );
    if (_disposed || mutationVersion != _alignmentMutationVersion) return;
    state = ProfileMediaState(
      avatarPath: state.avatarPath,
      balanceBackgroundPath: state.balanceBackgroundPath,
      balanceAlignment: alignment,
    );
  }

  Future<void> _writePath(String key, String? path) async {
    if (path == null || path.isEmpty) {
      await _preferences.remove(key);
    } else {
      await _preferences.setString(key, path);
    }
  }
}
