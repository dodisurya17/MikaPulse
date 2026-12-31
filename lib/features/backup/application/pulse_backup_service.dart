import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_platform_interface/google_sign_in_platform_interface.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

final pulseBackupServiceProvider = Provider<PulseBackupService>((ref) {
  return PulseBackupService(ref.watch(appDatabaseProvider));
});

/// Structured error categories for Cloud Backup operations.
enum PulseBackupErrorCode {
  notConnected('not_connected'),
  reconnectionRequired('reconnection_required'),
  networkUnavailable('network_unavailable'),
  drivePermissionDenied('drive_permission_denied'),
  integrityFailed('integrity_failed'),
  uploadFailed('upload_failed'),
  alreadyRunning('already_running'),
  platformUnsupported('platform_unsupported');

  const PulseBackupErrorCode(this.storageKey);

  final String storageKey;

  bool get requiresUserAction => switch (this) {
    PulseBackupErrorCode.notConnected ||
    PulseBackupErrorCode.reconnectionRequired ||
    PulseBackupErrorCode.drivePermissionDenied ||
    PulseBackupErrorCode.platformUnsupported => true,
    _ => false,
  };

  bool get isTransient => switch (this) {
    PulseBackupErrorCode.networkUnavailable ||
    PulseBackupErrorCode.uploadFailed ||
    PulseBackupErrorCode.integrityFailed => true,
    _ => false,
  };

  String get defaultUserMessage => switch (this) {
    PulseBackupErrorCode.notConnected =>
      'Connect Google Drive to enable cloud backup.',
    PulseBackupErrorCode.reconnectionRequired =>
      'Google account needs reconnection.',
    PulseBackupErrorCode.networkUnavailable =>
      'Backup failed. Check your internet connection.',
    PulseBackupErrorCode.drivePermissionDenied =>
      'Google Drive permission is required. Reconnect your account.',
    PulseBackupErrorCode.integrityFailed =>
      'Backup verification failed. Try again.',
    PulseBackupErrorCode.uploadFailed =>
      'Backup could not complete. Try again.',
    PulseBackupErrorCode.alreadyRunning => 'Backup is already in progress.',
    PulseBackupErrorCode.platformUnsupported =>
      'Google Sign-In is not supported on this device.',
  };

  static PulseBackupErrorCode? fromStorageKey(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    for (final value in PulseBackupErrorCode.values) {
      if (value.storageKey == raw) return value;
    }
    return null;
  }
}

/// User-safe exception thrown by [PulseBackupService].
///
/// Never embeds raw OAuth tokens, refresh tokens, or internal stack traces in
/// [userMessage].
class PulseBackupException implements Exception {
  const PulseBackupException(this.code, {String? userMessage, this.httpStatus})
    : _customMessage = userMessage;

  final PulseBackupErrorCode code;
  final String? _customMessage;
  final int? httpStatus;

  String get userMessage => _customMessage ?? code.defaultUserMessage;
  bool get requiresUserAction => code.requiresUserAction;
  bool get isTransient => code.isTransient;

  @override
  String toString() => userMessage;

  static PulseBackupException classify(Object error) {
    if (error is PulseBackupException) return error;

    if (error is SocketException ||
        error is TimeoutException ||
        error is HandshakeException) {
      return const PulseBackupException(
        PulseBackupErrorCode.networkUnavailable,
      );
    }

    if (error is drive.DetailedApiRequestError) {
      final status = error.status ?? 0;
      if (status == 401) {
        return const PulseBackupException(
          PulseBackupErrorCode.reconnectionRequired,
          httpStatus: 401,
        );
      }
      if (status == 403) {
        return const PulseBackupException(
          PulseBackupErrorCode.drivePermissionDenied,
          httpStatus: 403,
        );
      }
      return PulseBackupException(
        PulseBackupErrorCode.uploadFailed,
        httpStatus: status,
      );
    }

    if (error is GoogleSignInException) {
      switch (error.code) {
        case GoogleSignInExceptionCode.canceled:
        case GoogleSignInExceptionCode.interrupted:
          return const PulseBackupException(
            PulseBackupErrorCode.reconnectionRequired,
            userMessage: 'Google sign-in was cancelled.',
          );
        case GoogleSignInExceptionCode.uiUnavailable:
          return const PulseBackupException(
            PulseBackupErrorCode.reconnectionRequired,
          );
        case GoogleSignInExceptionCode.clientConfigurationError:
        case GoogleSignInExceptionCode.providerConfigurationError:
          return const PulseBackupException(
            PulseBackupErrorCode.reconnectionRequired,
            userMessage: 'Google Sign-In configuration needs attention.',
          );
        case GoogleSignInExceptionCode.unknownError:
        default:
          final desc = (error.description ?? '').toLowerCase();
          if (desc.contains('network') ||
              desc.contains('socket') ||
              desc.contains('timeout') ||
              desc.contains('connection')) {
            return const PulseBackupException(
              PulseBackupErrorCode.networkUnavailable,
            );
          }
          return const PulseBackupException(
            PulseBackupErrorCode.reconnectionRequired,
          );
      }
    }

    final lower = error.toString().toLowerCase();
    if (lower.contains('socketexception') ||
        lower.contains('failed host lookup') ||
        lower.contains('network') ||
        lower.contains('timed out') ||
        lower.contains('connection closed') ||
        lower.contains('connection refused') ||
        lower.contains('clientexception')) {
      return const PulseBackupException(
        PulseBackupErrorCode.networkUnavailable,
      );
    }

    if (lower.contains('could not be restored') ||
        lower.contains('reconnect') ||
        lower.contains('invalid_grant') ||
        lower.contains('401') ||
        lower.contains('unauthenticated')) {
      return const PulseBackupException(
        PulseBackupErrorCode.reconnectionRequired,
      );
    }

    if (lower.contains('403') ||
        lower.contains('insufficient permission') ||
        lower.contains('drive access')) {
      return const PulseBackupException(
        PulseBackupErrorCode.drivePermissionDenied,
      );
    }

    return const PulseBackupException(PulseBackupErrorCode.uploadFailed);
  }

  /// Sanitizes persisted error strings (including legacy `"Bad state: ..."`
  /// messages from older versions) into concise user-facing text.
  static ({PulseBackupErrorCode? code, String? message}) sanitizeStoredError({
    required String? storedCode,
    required String? storedMessage,
  }) {
    final parsedCode = PulseBackupErrorCode.fromStorageKey(storedCode);
    if (parsedCode != null) {
      return (code: parsedCode, message: parsedCode.defaultUserMessage);
    }
    if (storedMessage == null || storedMessage.trim().isEmpty) {
      return (code: null, message: null);
    }

    final lower = storedMessage.toLowerCase();
    if (lower.contains('bad state:') ||
        lower.contains('exception:') ||
        lower.contains('could not be restored') ||
        lower.contains('reconnect')) {
      final classified = classify(StateError(storedMessage));
      return (code: classified.code, message: classified.userMessage);
    }

    if (lower.contains('network') ||
        lower.contains('socket') ||
        lower.contains('internet')) {
      return (
        code: PulseBackupErrorCode.networkUnavailable,
        message: PulseBackupErrorCode.networkUnavailable.defaultUserMessage,
      );
    }

    return (
      code: PulseBackupErrorCode.uploadFailed,
      message: storedMessage.trim(),
    );
  }
}

/// High-level cloud backup status presented by the Settings UI.
enum PulseCloudBackupStatus {
  disconnected,
  connected,
  backingUp,
  reconnectionRequired,
  failed,
  waitingForNetwork,
}

/// Snapshot of persisted cloud backup metadata and connection health.
@immutable
class PulseCloudBackupState {
  const PulseCloudBackupState({
    required this.accountEmail,
    required this.lastBackupAt,
    required this.lastAttemptAt,
    required this.reconnectionRequired,
    required this.lastErrorCode,
    required this.lastErrorMessage,
    required this.isInProgress,
  });

  final String? accountEmail;
  final DateTime? lastBackupAt;
  final DateTime? lastAttemptAt;
  final bool reconnectionRequired;
  final PulseBackupErrorCode? lastErrorCode;
  final String? lastErrorMessage;
  final bool isInProgress;

  bool get hasLinkedAccount => accountEmail != null && accountEmail!.isNotEmpty;

  PulseCloudBackupStatus get status {
    if (isInProgress) return PulseCloudBackupStatus.backingUp;
    if (!hasLinkedAccount) return PulseCloudBackupStatus.disconnected;
    if (reconnectionRequired ||
        lastErrorCode == PulseBackupErrorCode.reconnectionRequired ||
        lastErrorCode == PulseBackupErrorCode.drivePermissionDenied) {
      return PulseCloudBackupStatus.reconnectionRequired;
    }
    if (lastErrorCode == PulseBackupErrorCode.networkUnavailable) {
      return PulseCloudBackupStatus.waitingForNetwork;
    }
    if (lastErrorCode != null || lastErrorMessage != null) {
      return PulseCloudBackupStatus.failed;
    }
    return PulseCloudBackupStatus.connected;
  }
}

class PulseBackupResult {
  const PulseBackupResult({
    required this.fileName,
    required this.folderId,
    required this.fileId,
    required this.recordCount,
    required this.sizeBytes,
    required this.createdAt,
    required this.accountEmail,
    required this.updatedExistingFile,
  });

  final String fileName;
  final String folderId;
  final String fileId;
  final int recordCount;
  final int sizeBytes;
  final DateTime createdAt;
  final String accountEmail;
  final bool updatedExistingFile;
}

/// Validated serialized database snapshot ready for upload.
@immutable
class PulseBackupPayloadBundle {
  const PulseBackupPayloadBundle({
    required this.payload,
    required this.bytes,
    required this.recordCount,
    required this.exportedAt,
  });

  final Map<String, Object?> payload;
  final List<int> bytes;
  final int recordCount;
  final DateTime exportedAt;
}

/// Authorized Google Drive session obtained via silent or interactive flow.
@immutable
class PulseCloudAuthSession {
  const PulseCloudAuthSession({
    required this.accountEmail,
    required this.accessToken,
  });

  final String accountEmail;
  final String accessToken;

  @override
  String toString() => 'PulseCloudAuthSession(accountEmail: $accountEmail)';
}

/// Metadata returned after a Drive upload or lookup.
@immutable
class PulseDriveRemoteFile {
  const PulseDriveRemoteFile({
    required this.id,
    required this.name,
    this.sizeBytes,
    this.modifiedTime,
  });

  final String id;
  final String name;
  final int? sizeBytes;
  final DateTime? modifiedTime;
}

/// Abstraction over Google Sign-In & Android AuthorizationClient so both
/// background silent token refresh and interactive sign-in are testable.
abstract class PulseCloudAuthGateway {
  Future<void> initialize({required String? serverClientId});

  /// Attempts to obtain a fresh OAuth2 access token for [linkedEmail] and
  /// [scopes] WITHOUT requiring an Android Activity or interactive UI.
  ///
  /// Returns `null` if authorization has expired, been revoked, or requires
  /// user consent.
  Future<PulseCloudAuthSession?> authorizeSilently({
    required String linkedEmail,
    required List<String> scopes,
  });

  /// Clears a rejected/stale access token from local caches so the next
  /// authorization request fetches a fresh token from Google Play Services.
  Future<void> clearAuthorizationToken(String accessToken);

  /// Runs interactive sign-in + Drive scope consent (foreground only).
  Future<PulseCloudAuthSession> authorizeInteractively({
    required String? linkedEmail,
    required List<String> scopes,
    bool forceAccountPicker = false,
  });
}

/// Abstraction over Google Drive file operations for reliable upload testing.
abstract class PulseCloudDriveGateway {
  Future<String> findOrCreateBackupFolder({
    required PulseCloudAuthSession session,
    required List<String> scopes,
    required String folderName,
    String? cachedFolderId,
  });

  Future<PulseDriveRemoteFile?> findExistingBackupFile({
    required PulseCloudAuthSession session,
    required List<String> scopes,
    required String folderId,
    required String fileName,
    String? cachedFileId,
  });

  Future<PulseDriveRemoteFile> uploadBackup({
    required PulseCloudAuthSession session,
    required List<String> scopes,
    required String folderId,
    required String fileName,
    required List<int> bytes,
    String? existingFileId,
  });
}

class _GoogleSignInCloudAuthGateway implements PulseCloudAuthGateway {
  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _initialization;

  @override
  Future<void> initialize({required String? serverClientId}) async {
    final initFuture = _initialization ??= _googleSignIn.initialize(
      serverClientId: (serverClientId == null || serverClientId.isEmpty)
          ? null
          : serverClientId,
    );
    await initFuture;
  }

  @override
  Future<PulseCloudAuthSession?> authorizeSilently({
    required String linkedEmail,
    required List<String> scopes,
  }) async {
    // Primary path (works in BOTH foreground AND Android WorkManager background
    // isolates without needing an Activity):
    // GoogleSignInAndroid calls Identity.getAuthorizationClient(applicationContext)
    // with Account(linkedEmail, "com.google") and promptIfUnauthorized = false,
    // which returns a valid / refreshed OAuth2 access token whenever the user
    // has previously granted Drive access.
    try {
      final tokenData = await GoogleSignInPlatform.instance
          .clientAuthorizationTokensForScopes(
            ClientAuthorizationTokensForScopesParameters(
              request: AuthorizationRequestDetails(
                scopes: scopes,
                userId: null,
                email: linkedEmail,
                promptIfUnauthorized: false,
              ),
            ),
          );
      if (tokenData != null && tokenData.accessToken.isNotEmpty) {
        return PulseCloudAuthSession(
          accountEmail: linkedEmail,
          accessToken: tokenData.accessToken,
        );
      }
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.clientConfigurationError ||
          error.code == GoogleSignInExceptionCode.providerConfigurationError) {
        rethrow;
      }
      // Fall through to lightweight auth attempt in foreground contexts.
    }

    // Secondary fallback for foreground contexts where an Activity is attached
    // and platform authorization needs an authenticated CredentialManager session.
    try {
      final attempt = _googleSignIn.attemptLightweightAuthentication();
      if (attempt != null) {
        final account = await attempt;
        if (account != null && account.email == linkedEmail) {
          final authz = await account.authorizationClient
              .authorizationForScopes(scopes);
          if (authz != null && authz.accessToken.isNotEmpty) {
            return PulseCloudAuthSession(
              accountEmail: account.email,
              accessToken: authz.accessToken,
            );
          }
        }
      }
    } catch (_) {
      // Expected in background isolates (NO_ACTIVITY / uiUnavailable).
    }

    return null;
  }

  @override
  Future<void> clearAuthorizationToken(String accessToken) async {
    try {
      await _googleSignIn.authorizationClient.clearAuthorizationToken(
        accessToken: accessToken,
      );
    } catch (_) {
      // Best-effort cache eviction.
    }
  }

  @override
  Future<PulseCloudAuthSession> authorizeInteractively({
    required String? linkedEmail,
    required List<String> scopes,
    bool forceAccountPicker = false,
  }) async {
    if (!_googleSignIn.supportsAuthenticate()) {
      throw const PulseBackupException(
        PulseBackupErrorCode.platformUnsupported,
      );
    }

    GoogleSignInAccount? account;
    if (forceAccountPicker) {
      await _googleSignIn.signOut();
      account = await _googleSignIn.authenticate();
    } else {
      if (linkedEmail != null && linkedEmail.isNotEmpty) {
        try {
          final attempt = _googleSignIn.attemptLightweightAuthentication();
          if (attempt != null) {
            final restored = await attempt;
            if (restored != null && restored.email == linkedEmail) {
              account = restored;
            }
          }
        } catch (_) {
          // Fall through to explicit interactive authentication.
        }
      }
      account ??= await _googleSignIn.authenticate();
    }

    final existingAuth = await account.authorizationClient
        .authorizationForScopes(scopes);
    final authorization =
        existingAuth ??
        await account.authorizationClient.authorizeScopes(scopes);

    if (authorization.accessToken.isEmpty) {
      throw const PulseBackupException(
        PulseBackupErrorCode.drivePermissionDenied,
      );
    }

    return PulseCloudAuthSession(
      accountEmail: account.email,
      accessToken: authorization.accessToken,
    );
  }
}

class _GoogleDriveApiGateway implements PulseCloudDriveGateway {
  static const String _folderMimeType = 'application/vnd.google-apps.folder';
  static const String _backupMimeType = 'application/json';
  static const Duration _requestTimeout = Duration(seconds: 45);

  Future<T> _withDriveApi<T>(
    PulseCloudAuthSession session,
    List<String> scopes,
    Future<T> Function(drive.DriveApi api) action,
  ) async {
    final client = GoogleSignInClientAuthorization(
      accessToken: session.accessToken,
    ).authClient(scopes: scopes);
    try {
      final api = drive.DriveApi(client);
      return await action(api).timeout(_requestTimeout);
    } finally {
      client.close();
    }
  }

  @override
  Future<String> findOrCreateBackupFolder({
    required PulseCloudAuthSession session,
    required List<String> scopes,
    required String folderName,
    String? cachedFolderId,
  }) {
    return _withDriveApi(session, scopes, (api) async {
      if (cachedFolderId != null && cachedFolderId.isNotEmpty) {
        try {
          final storedFolder =
              await api.files.get(
                    cachedFolderId,
                    $fields: 'id,name,mimeType,trashed',
                  )
                  as drive.File;
          if (storedFolder.mimeType == _folderMimeType &&
              storedFolder.trashed != true) {
            return cachedFolderId;
          }
        } on drive.DetailedApiRequestError catch (error) {
          if (error.status == 401 || error.status == 403) rethrow;
          // Cached folder was deleted or moved; fall back to search.
        }
      }

      final escapedName = folderName.replaceAll("'", r"\'");
      final existingFolders = await api.files.list(
        q: "name = '$escapedName' and mimeType = '$_folderMimeType' and 'root' in parents and trashed = false",
        spaces: 'drive',
        pageSize: 100,
        orderBy: 'createdTime',
        $fields: 'files(id,name,createdTime)',
      );

      final validFolders =
          existingFolders.files
              ?.where((folder) => folder.id != null && folder.id!.isNotEmpty)
              .toList(growable: false) ??
          const <drive.File>[];
      if (validFolders.isNotEmpty) {
        return validFolders.first.id!;
      }

      final createdFolder = await api.files.create(
        drive.File(name: folderName, mimeType: _folderMimeType),
        $fields: 'id,name',
      );
      final folderId = createdFolder.id;
      if (folderId == null || folderId.isEmpty) {
        throw const PulseBackupException(PulseBackupErrorCode.uploadFailed);
      }
      return folderId;
    });
  }

  @override
  Future<PulseDriveRemoteFile?> findExistingBackupFile({
    required PulseCloudAuthSession session,
    required List<String> scopes,
    required String folderId,
    required String fileName,
    String? cachedFileId,
  }) {
    return _withDriveApi(session, scopes, (api) async {
      if (cachedFileId != null && cachedFileId.isNotEmpty) {
        try {
          final storedFile =
              await api.files.get(
                    cachedFileId,
                    $fields:
                        'id,name,mimeType,parents,trashed,modifiedTime,size',
                  )
                  as drive.File;
          if (storedFile.name == fileName &&
              storedFile.trashed != true &&
              storedFile.parents?.contains(folderId) == true) {
            return _toRemoteFile(storedFile);
          }
        } on drive.DetailedApiRequestError catch (error) {
          if (error.status == 401 || error.status == 403) rethrow;
          // Cached file ID no longer exists; fall back to folder search.
        }
      }

      final escapedName = fileName.replaceAll("'", r"\'");
      final existingFiles = await api.files.list(
        q: "name = '$escapedName' and '$folderId' in parents and trashed = false",
        spaces: 'drive',
        pageSize: 10,
        orderBy: 'modifiedTime desc',
        $fields: 'files(id,name,mimeType,parents,modifiedTime,size)',
      );

      final validFiles =
          existingFiles.files
              ?.where((file) => file.id != null && file.id!.isNotEmpty)
              .toList(growable: false) ??
          const <drive.File>[];
      if (validFiles.isEmpty) return null;
      return _toRemoteFile(validFiles.first);
    });
  }

  @override
  Future<PulseDriveRemoteFile> uploadBackup({
    required PulseCloudAuthSession session,
    required List<String> scopes,
    required String folderId,
    required String fileName,
    required List<int> bytes,
    String? existingFileId,
  }) {
    return _withDriveApi(session, scopes, (api) async {
      final media = drive.Media(
        Stream<List<int>>.value(bytes),
        bytes.length,
        contentType: _backupMimeType,
      );

      final drive.File uploaded;
      if (existingFileId != null && existingFileId.isNotEmpty) {
        // Atomic in-place content replacement on Google Drive: the previous
        // valid revision remains intact if the upload fails or is interrupted.
        uploaded = await api.files.update(
          drive.File(
            name: fileName,
            description: 'Latest unencrypted PULSE database backup.',
          ),
          existingFileId,
          uploadMedia: media,
          $fields: 'id,name,modifiedTime,size',
        );
      } else {
        uploaded = await api.files.create(
          drive.File(
            name: fileName,
            mimeType: _backupMimeType,
            parents: <String>[folderId],
            description: 'Latest unencrypted PULSE database backup.',
          ),
          uploadMedia: media,
          $fields: 'id,name,createdTime,modifiedTime,size',
        );
      }

      final remote = _toRemoteFile(uploaded);
      if (remote == null) {
        throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
      }
      return remote;
    });
  }

  PulseDriveRemoteFile? _toRemoteFile(drive.File file) {
    final id = file.id;
    if (id == null || id.isEmpty) return null;
    return PulseDriveRemoteFile(
      id: id,
      name: file.name ?? PulseBackupService.backupFileName,
      sizeBytes: file.size == null ? null : int.tryParse(file.size!),
      modifiedTime: file.modifiedTime ?? file.createdTime,
    );
  }
}

/// Unified cloud backup service shared by manual `Back up now`, Android
/// WorkManager daily backup jobs, and overdue startup recovery.
class PulseBackupService {
  PulseBackupService(
    this._database, {
    PulseCloudAuthGateway? authGateway,
    PulseCloudDriveGateway? driveGateway,
    DateTime Function()? clock,
    this.useIsolateEncoding = true,
  }) : _authGateway = authGateway ?? _GoogleSignInCloudAuthGateway(),
       _driveGateway = driveGateway ?? _GoogleDriveApiGateway(),
       _clock = clock ?? DateTime.now;

  final AppDatabase _database;
  final PulseCloudAuthGateway _authGateway;
  final PulseCloudDriveGateway _driveGateway;
  final DateTime Function() _clock;
  final bool useIsolateEncoding;

  static const String _serverClientId = String.fromEnvironment(
    'PULSE_GOOGLE_SERVER_CLIENT_ID',
  );

  static const List<String> _driveScopes = <String>[
    drive.DriveApi.driveFileScope,
  ];

  static const String folderName = 'PULSE Backups';
  static const String backupFileName = 'PULSE_Backup.json';
  static const int backupFormatVersion = 1;

  static const String lastBackupAtKey = 'pulse_backup_last_backup_at';
  static const String lastAttemptAtKey = 'pulse_backup_last_attempt_at';
  static const String lastAccountEmailKey = 'pulse_backup_last_account_email';
  static const String driveFolderIdKey = 'pulse_backup_drive_folder_id';
  static const String driveFileIdKey = 'pulse_backup_drive_file_id';
  static const String reconnectionRequiredKey =
      'pulse_backup_reconnection_required';
  static const String lastErrorKey = 'pulse_backup_auto_last_error';
  static const String lastErrorCodeKey = 'pulse_backup_auto_last_error_code';
  static const String inProgressLockKey = 'pulse_backup_in_progress_at';

  static const Duration _staleLockWindow = Duration(minutes: 10);

  static Future<PulseBackupResult>? _activeInProcessBackup;

  static const List<String> requiredTables = <String>[
    'transactions',
    'budgets',
    'wallets',
    'transfers',
    'mika_memories',
    'mika_conversations',
    'mika_conversation_messages',
    'app_notifications',
    'app_profiles',
    'loans',
    'loan_repayments',
    'savings_goals',
    'savings_movements',
    'savings_income_reminder_events',
    'exp_ledger',
    'monthly_income_exp_buckets',
    'demon_court_badge_unlocks',
    'demon_court_backfill_runs',
    'demon_court_quest_records',
    'demon_court_achievements',
    'demon_court_streak_days',
    'demon_court_streak_state',
    'demon_court_profile_cosmetics',
  ];

  Future<SharedPreferences> _freshPreferences() async {
    final preferences = await SharedPreferences.getInstance();
    try {
      await preferences.reload();
    } catch (_) {
      // Ignore in test environments using in-memory mock SharedPreferences.
    }
    return preferences;
  }

  /// Creates or updates `PULSE_Backup.json` in Google Drive.
  ///
  /// Both manual foreground backups (`allowInteractiveAuthentication: true`)
  /// and background/recovery backups (`allowInteractiveAuthentication: false`)
  /// execute this exact pipeline so authentication, snapshot integrity, safe
  /// overwrite, metadata persistence, and failure reporting stay consistent.
  Future<PulseBackupResult> createBackup({
    bool allowInteractiveAuthentication = true,
  }) async {
    // Prevent duplicate concurrent uploads in the same isolate.
    final ongoing = _activeInProcessBackup;
    if (ongoing != null) {
      throw const PulseBackupException(PulseBackupErrorCode.alreadyRunning);
    }

    final completer = Completer<PulseBackupResult>();
    _activeInProcessBackup = completer.future;

    try {
      final result = await _runBackupProtected(
        allowInteractiveAuthentication: allowInteractiveAuthentication,
      );
      completer.complete(result);
      return result;
    } catch (error, stackTrace) {
      completer.completeError(error, stackTrace);
      // Prevent unhandled async error when no other caller awaits completer.
      unawaited(completer.future.catchError((_) => _dummyResult));
      rethrow;
    } finally {
      if (identical(_activeInProcessBackup, completer.future)) {
        _activeInProcessBackup = null;
      }
    }
  }

  static final PulseBackupResult _dummyResult = PulseBackupResult(
    fileName: backupFileName,
    folderId: '',
    fileId: '',
    recordCount: 0,
    sizeBytes: 0,
    createdAt: DateTime.fromMillisecondsSinceEpoch(0),
    accountEmail: '',
    updatedExistingFile: false,
  );

  Future<PulseBackupResult> _runBackupProtected({
    required bool allowInteractiveAuthentication,
  }) async {
    final preferences = await _freshPreferences();
    final attemptTime = _clock();

    // Cross-isolate lock (protects against WorkManager & foreground colliding).
    final existingLockRaw = preferences.getString(inProgressLockKey);
    if (existingLockRaw != null) {
      final lockTime = DateTime.tryParse(existingLockRaw);
      if (lockTime != null &&
          attemptTime.difference(lockTime).abs() < _staleLockWindow) {
        throw const PulseBackupException(PulseBackupErrorCode.alreadyRunning);
      }
    }

    await preferences.setString(
      inProgressLockKey,
      attemptTime.toIso8601String(),
    );
    await preferences.setString(
      lastAttemptAtKey,
      attemptTime.toIso8601String(),
    );

    try {
      await _authGateway.initialize(
        serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
      );

      final linkedEmail = preferences.getString(lastAccountEmailKey);
      var session = await _obtainSession(
        linkedEmail: linkedEmail,
        allowInteractiveAuthentication: allowInteractiveAuthentication,
      );

      // Persist newly linked account right away (without touching lastBackupAt).
      if (linkedEmail != session.accountEmail) {
        await preferences.remove(driveFolderIdKey);
        await preferences.remove(driveFileIdKey);
        await preferences.setString(lastAccountEmailKey, session.accountEmail);
      }

      // Create & validate a consistent database snapshot before touching Drive.
      final bundle = await buildValidatedSnapshot();

      // Upload with single silent token refresh retry on HTTP 401.
      late final ({
        String folderId,
        PulseDriveRemoteFile remoteFile,
        bool updatedExistingFile,
      })
      uploadOutcome;

      try {
        uploadOutcome = await _uploadBundleToDrive(
          session: session,
          preferences: preferences,
          bundle: bundle,
        );
      } on drive.DetailedApiRequestError catch (apiError) {
        if (apiError.status == 401) {
          await _authGateway.clearAuthorizationToken(session.accessToken);
          final refreshed = await _authGateway.authorizeSilently(
            linkedEmail: session.accountEmail,
            scopes: _driveScopes,
          );
          if (refreshed == null) {
            throw const PulseBackupException(
              PulseBackupErrorCode.reconnectionRequired,
              httpStatus: 401,
            );
          }
          session = refreshed;
          uploadOutcome = await _uploadBundleToDrive(
            session: session,
            preferences: preferences,
            bundle: bundle,
          );
        } else {
          rethrow;
        }
      }

      // Validate remote file metadata before marking backup as successful.
      _validateRemoteUpload(
        remoteFile: uploadOutcome.remoteFile,
        expectedSizeBytes: bundle.bytes.length,
      );

      final completedAt = _clock();
      await _saveSuccessfulBackupStatus(
        preferences: preferences,
        accountEmail: session.accountEmail,
        folderId: uploadOutcome.folderId,
        fileId: uploadOutcome.remoteFile.id,
        completedAt: completedAt,
      );

      return PulseBackupResult(
        fileName: uploadOutcome.remoteFile.name,
        folderId: uploadOutcome.folderId,
        fileId: uploadOutcome.remoteFile.id,
        recordCount: bundle.recordCount,
        sizeBytes: bundle.bytes.length,
        createdAt: completedAt,
        accountEmail: session.accountEmail,
        updatedExistingFile: uploadOutcome.updatedExistingFile,
      );
    } catch (error) {
      final classified = PulseBackupException.classify(error);
      await _recordFailureState(
        preferences: preferences,
        exception: classified,
      );
      throw classified;
    } finally {
      await preferences.remove(inProgressLockKey);
    }
  }

  Future<PulseCloudAuthSession> _obtainSession({
    required String? linkedEmail,
    required bool allowInteractiveAuthentication,
  }) async {
    if (linkedEmail != null && linkedEmail.isNotEmpty) {
      final silentSession = await _authGateway.authorizeSilently(
        linkedEmail: linkedEmail,
        scopes: _driveScopes,
      );
      if (silentSession != null) {
        return silentSession;
      }
    }

    if (!allowInteractiveAuthentication) {
      throw PulseBackupException(
        linkedEmail == null || linkedEmail.isEmpty
            ? PulseBackupErrorCode.notConnected
            : PulseBackupErrorCode.reconnectionRequired,
      );
    }

    return _authGateway.authorizeInteractively(
      linkedEmail: linkedEmail,
      scopes: _driveScopes,
    );
  }

  Future<
    ({
      String folderId,
      PulseDriveRemoteFile remoteFile,
      bool updatedExistingFile,
    })
  >
  _uploadBundleToDrive({
    required PulseCloudAuthSession session,
    required SharedPreferences preferences,
    required PulseBackupPayloadBundle bundle,
  }) async {
    final folderId = await _driveGateway.findOrCreateBackupFolder(
      session: session,
      scopes: _driveScopes,
      folderName: folderName,
      cachedFolderId: preferences.getString(driveFolderIdKey),
    );
    await preferences.setString(driveFolderIdKey, folderId);

    final existingFile = await _driveGateway.findExistingBackupFile(
      session: session,
      scopes: _driveScopes,
      folderId: folderId,
      fileName: backupFileName,
      cachedFileId: preferences.getString(driveFileIdKey),
    );

    if (existingFile != null) {
      await preferences.setString(driveFileIdKey, existingFile.id);
      try {
        final updated = await _driveGateway.uploadBackup(
          session: session,
          scopes: _driveScopes,
          folderId: folderId,
          fileName: backupFileName,
          bytes: bundle.bytes,
          existingFileId: existingFile.id,
        );
        return (
          folderId: folderId,
          remoteFile: updated,
          updatedExistingFile: true,
        );
      } on drive.DetailedApiRequestError catch (apiError) {
        // Only recover from 404 if the cached file was deleted remotely right
        // before update; re-query first so we never create duplicate files.
        if (apiError.status != 404) rethrow;
        await preferences.remove(driveFileIdKey);
        final refreshedExisting = await _driveGateway.findExistingBackupFile(
          session: session,
          scopes: _driveScopes,
          folderId: folderId,
          fileName: backupFileName,
          cachedFileId: null,
        );
        final uploaded = await _driveGateway.uploadBackup(
          session: session,
          scopes: _driveScopes,
          folderId: folderId,
          fileName: backupFileName,
          bytes: bundle.bytes,
          existingFileId: refreshedExisting?.id,
        );
        return (
          folderId: folderId,
          remoteFile: uploaded,
          updatedExistingFile: refreshedExisting != null,
        );
      }
    }

    final created = await _driveGateway.uploadBackup(
      session: session,
      scopes: _driveScopes,
      folderId: folderId,
      fileName: backupFileName,
      bytes: bundle.bytes,
      existingFileId: null,
    );
    return (
      folderId: folderId,
      remoteFile: created,
      updatedExistingFile: false,
    );
  }

  void _validateRemoteUpload({
    required PulseDriveRemoteFile remoteFile,
    required int expectedSizeBytes,
  }) {
    if (remoteFile.id.isEmpty) {
      throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
    }
    if (remoteFile.name != backupFileName) {
      throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
    }
    final remoteSize = remoteFile.sizeBytes;
    if (remoteSize != null && remoteSize <= 0) {
      throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
    }
    if (remoteSize != null &&
        expectedSizeBytes > 0 &&
        remoteSize != expectedSizeBytes) {
      throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
    }
  }

  /// Signs out the current app session and interactively selects an account.
  ///
  /// Existing backup files are never deleted. Cached Drive IDs and the
  /// previous last-backup timestamp are cleared only after a different account
  /// has successfully authorized the Google Drive scope.
  Future<String> changeAccount() async {
    await _authGateway.initialize(
      serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
    );

    final preferences = await _freshPreferences();
    final previousEmail = preferences.getString(lastAccountEmailKey);

    try {
      final session = await _authGateway.authorizeInteractively(
        linkedEmail: null,
        scopes: _driveScopes,
        forceAccountPicker: true,
      );

      if (previousEmail != session.accountEmail) {
        await preferences.remove(driveFolderIdKey);
        await preferences.remove(driveFileIdKey);
        await preferences.remove(lastBackupAtKey);
      }

      await preferences.setString(lastAccountEmailKey, session.accountEmail);
      await preferences.setBool(reconnectionRequiredKey, false);
      await preferences.remove(lastErrorKey);
      await preferences.remove(lastErrorCodeKey);
      return session.accountEmail;
    } catch (error) {
      throw PulseBackupException.classify(error);
    }
  }

  /// Reads all 11 Drift tables inside one atomic read transaction, encodes
  /// JSON off the UI isolate, and verifies structural integrity.
  Future<PulseBackupPayloadBundle> buildValidatedSnapshot() async {
    final exportedAt = _clock().toUtc();
    final payload = await _buildBackupPayload(exportedAt);
    final bytes = useIsolateEncoding
        ? await Isolate.run<List<int>>(() => _encodeBackupPayload(payload))
        : _encodeBackupPayload(payload);

    validateBackupBundle(payload: payload, bytes: bytes);

    final recordCounts = payload['recordCounts'] as Map<String, dynamic>;
    final recordCount = recordCounts.values.fold<int>(
      0,
      (total, value) => total + (value as int),
    );

    return PulseBackupPayloadBundle(
      payload: payload,
      bytes: bytes,
      recordCount: recordCount,
      exportedAt: exportedAt,
    );
  }

  static List<int> _encodeBackupPayload(Map<String, Object?> payload) {
    final jsonString = const JsonEncoder.withIndent('  ').convert(payload);
    return utf8.encode(jsonString);
  }

  /// Validates that [payload] and serialized [bytes] form a complete, valid
  /// `pulse_database_backup` snapshot compatible with restore.
  static void validateBackupBundle({
    required Map<String, Object?> payload,
    required List<int> bytes,
  }) {
    if (bytes.length < 32) {
      throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
    }
    if (payload['format'] != 'pulse_database_backup' ||
        payload['backupFormatVersion'] != backupFormatVersion) {
      throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
    }
    final data = payload['data'];
    final recordCounts = payload['recordCounts'];
    if (data is! Map<String, Object?> || recordCounts is! Map<String, int>) {
      throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
    }
    for (final table in requiredTables) {
      final rows = data[table];
      final count = recordCounts[table];
      if (rows is! List || count == null || rows.length != count) {
        throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
      }
    }
    // Verify serialized UTF-8 payload decodes cleanly back to a JSON map.
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic> ||
          decoded['format'] != 'pulse_database_backup' ||
          decoded['data'] is! Map<String, dynamic>) {
        throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
      }
    } on PulseBackupException {
      rethrow;
    } catch (_) {
      throw const PulseBackupException(PulseBackupErrorCode.integrityFailed);
    }
  }

  Future<Map<String, Object?>> _buildBackupPayload(DateTime exportedAt) async {
    return _database.transaction(() async {
      final transactionRows = await _database
          .select(_database.transactions)
          .get();
      final budgetRows = await _database.select(_database.budgets).get();
      final walletRows = await _database.select(_database.wallets).get();
      final transferRows = await _database.select(_database.transfers).get();
      final memoryRows = await _database.select(_database.mikaMemories).get();
      final conversationRows = await _database
          .select(_database.mikaConversations)
          .get();
      final messageRows = await _database
          .select(_database.mikaConversationMessages)
          .get();
      final notificationRows = await _database
          .select(_database.appNotifications)
          .get();
      final profileRows = await _database.select(_database.appProfiles).get();
      final loanRows = await _database.select(_database.loans).get();
      final loanRepaymentRows = await _database
          .select(_database.loanRepayments)
          .get();
      final savingsGoalRows = await _database
          .select(_database.savingsGoals)
          .get();
      final savingsMovementRows = await _database
          .select(_database.savingsMovements)
          .get();
      final savingsReminderEventRows = await _database
          .select(_database.savingsIncomeReminderEvents)
          .get();
      final expLedgerRows = await _database.select(_database.expLedger).get();
      final monthlyIncomeBucketRows = await _database
          .select(_database.monthlyIncomeExpBuckets)
          .get();
      final badgeUnlockRows = await _database
          .select(_database.demonCourtBadgeUnlocks)
          .get();
      final backfillRunRows = await _database
          .select(_database.demonCourtBackfillRuns)
          .get();
      final questRecordRows = await _database
          .select(_database.demonCourtQuestRecords)
          .get();
      final achievementRows = await _database
          .select(_database.demonCourtAchievements)
          .get();
      final streakDayRows = await _database
          .select(_database.demonCourtStreakDays)
          .get();
      final streakStateRows = await _database
          .select(_database.demonCourtStreakState)
          .get();
      final profileCosmeticRows = await _database
          .select(_database.demonCourtProfileCosmetics)
          .get();

      final data = <String, Object?>{
        'transactions': transactionRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'title': row.title,
                'amount': row.amount,
                'type': row.type,
                'category': row.category,
                'transactionDate': row.transactionDate.toIso8601String(),
                'note': row.note,
                'walletId': row.walletId,
                'createdAt': row.createdAt.toIso8601String(),
                'rewardMonth': row.rewardMonth,
              },
            )
            .toList(growable: false),
        'budgets': budgetRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'category': row.category,
                'amount': row.amount,
                'budgetMonth': row.budgetMonth.toIso8601String(),
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'wallets': walletRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'name': row.name,
                'type': row.type,
                'initialBalance': row.initialBalance,
                'isArchived': row.isArchived,
                'isSavingsWallet': row.isSavingsWallet,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'transfers': transferRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'sourceWalletId': row.sourceWalletId,
                'destinationWalletId': row.destinationWalletId,
                'amount': row.amount,
                'transferDate': row.transferDate.toIso8601String(),
                'note': row.note,
                'kind': row.kind,
                'savingsGoalId': row.savingsGoalId,
                'linkedIncomeTransactionId': row.linkedIncomeTransactionId,
                'isVoided': row.isVoided,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'mika_memories': memoryRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'memoryKey': row.memoryKey,
                'content': row.content,
                'category': row.category,
                'sensitivity': row.sensitivity,
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'mika_conversations': conversationRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'title': row.title,
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'mika_conversation_messages': messageRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'conversationId': row.conversationId,
                'isUser': row.isUser,
                'content': row.content,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'app_notifications': notificationRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'title': row.title,
                'message': row.message,
                'type': row.type,
                'deduplicationKey': row.deduplicationKey,
                'isRead': row.isRead,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'app_profiles': profileRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'displayName': row.displayName,
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'loans': loanRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'borrowerName': row.borrowerName,
                'amount': row.amount,
                'sourceWalletId': row.sourceWalletId,
                'loanDate': row.loanDate.toIso8601String(),
                'dueDate': row.dueDate?.toIso8601String(),
                'note': row.note,
                'isVoided': row.isVoided,
                'reminderEnabled': row.reminderEnabled,
                'reminderDateTime': row.reminderDateTime?.toIso8601String(),
                'reminderRecurrence': row.reminderRecurrence,
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'loan_repayments': loanRepaymentRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'loanId': row.loanId,
                'destinationWalletId': row.destinationWalletId,
                'amount': row.amount,
                'repaymentDate': row.repaymentDate.toIso8601String(),
                'note': row.note,
                'isVoided': row.isVoided,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'savings_goals': savingsGoalRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'name': row.name,
                'targetAmount': row.targetAmount,
                'fundingWalletId': row.fundingWalletId,
                'targetDate': row.targetDate?.toIso8601String(),
                'description': row.description,
                'reminderEnabled': row.reminderEnabled,
                'contributionPercentage': row.contributionPercentage,
                'isArchived': row.isArchived,
                'isDeleted': row.isDeleted,
                'deletedAt': row.deletedAt?.toIso8601String(),
                'createdAt': row.createdAt.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'savings_movements': savingsMovementRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'goalId': row.goalId,
                'walletId': row.walletId,
                'type': row.type,
                'amount': row.amount,
                'movementDate': row.movementDate.toIso8601String(),
                'transferId': row.transferId,
                'isLegacyVirtual': row.isLegacyVirtual,
                'linkedIncomeTransactionId': row.linkedIncomeTransactionId,
                'note': row.note,
                'isVoided': row.isVoided,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'savings_income_reminder_events': savingsReminderEventRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'incomeTransactionId': row.incomeTransactionId,
                'outcome': row.outcome,
                'savingsMovementId': row.savingsMovementId,
                'handledAt': row.handledAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'exp_ledger': expLedgerRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'eventKey': row.eventKey,
                'sourceEventType': row.sourceEventType,
                'sourceRecordId': row.sourceRecordId,
                'expAmount': row.expAmount,
                'rewardCategory': row.rewardCategory,
                'rewardMonth': row.rewardMonth,
                'createdAt': row.createdAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'monthly_income_exp_buckets': monthlyIncomeBucketRows
            .map(
              (row) => <String, Object?>{
                'rewardMonth': row.rewardMonth,
                'eligibleIncomeTotal': row.eligibleIncomeTotal,
                'grantedExp': row.grantedExp,
                'adjustmentSeq': row.adjustmentSeq,
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_badge_unlocks': badgeUnlockRows
            .map(
              (row) => <String, Object?>{
                'rankLevel': row.rankLevel,
                'rankSlug': row.rankSlug,
                'unlockedAt': row.unlockedAt.toIso8601String(),
                'unlockedAtExp': row.unlockedAtExp,
                'popupShownAt': row.popupShownAt?.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_backfill_runs': backfillRunRows
            .map(
              (row) => <String, Object?>{
                'backfillVersion': row.backfillVersion,
                'status': row.status,
                'historicalExpEarned': row.historicalExpEarned,
                'fixedExpEarned': row.fixedExpEarned,
                'incomeExpEarned': row.incomeExpEarned,
                'previousLifetimeExp': row.previousLifetimeExp,
                'finalLifetimeExp': row.finalLifetimeExp,
                'previousRankLevel': row.previousRankLevel,
                'newRankLevel': row.newRankLevel,
                'newlyUnlockedLevelsCsv': row.newlyUnlockedLevelsCsv,
                'processedEligibleCount': row.processedEligibleCount,
                'completedAt': row.completedAt.toIso8601String(),
                'acknowledgedAt': row.acknowledgedAt?.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_quest_records': questRecordRows
            .map(
              (row) => <String, Object?>{
                'instanceKey': row.instanceKey,
                'questId': row.questId,
                'periodType': row.periodType,
                'periodKey': row.periodKey,
                'progress': row.progress,
                'target': row.target,
                'rewardExp': row.rewardExp,
                'completedAt': row.completedAt?.toIso8601String(),
                'claimedAt': row.claimedAt?.toIso8601String(),
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_achievements': achievementRows
            .map(
              (row) => <String, Object?>{
                'achievementId': row.achievementId,
                'category': row.category,
                'rewardExp': row.rewardExp,
                'progressValue': row.progressValue,
                'unlockedAt': row.unlockedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_streak_days': streakDayRows
            .map(
              (row) => <String, Object?>{
                'dateKey': row.dateKey,
                'triggerSource': row.triggerSource,
                'qualifiedAt': row.qualifiedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_streak_state': streakStateRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'currentStreak': row.currentStreak,
                'bestStreak': row.bestStreak,
                'lastQualifyingDate': row.lastQualifyingDate,
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
        'demon_court_profile_cosmetics': profileCosmeticRows
            .map(
              (row) => <String, Object?>{
                'id': row.id,
                'equippedTitleId': row.equippedTitleId,
                'featuredAchievementId': row.featuredAchievementId,
                'selectedFrameId': row.selectedFrameId,
                'updatedAt': row.updatedAt.toIso8601String(),
              },
            )
            .toList(growable: false),
      };

      final recordCounts = <String, int>{
        for (final entry in data.entries)
          entry.key: (entry.value as List).length,
      };

      return <String, Object?>{
        'format': 'pulse_database_backup',
        'backupFormatVersion': backupFormatVersion,
        'application': <String, Object?>{'name': 'PULSE', 'version': '1.0.2'},
        'database': <String, Object?>{
          'name': 'pulse_database',
          'schemaVersion': _database.schemaVersion,
        },
        'exportedAt': exportedAt.toIso8601String(),
        'recordCounts': recordCounts,
        'data': data,
      };
    });
  }

  Future<void> _saveSuccessfulBackupStatus({
    required SharedPreferences preferences,
    required String accountEmail,
    required String folderId,
    required String fileId,
    required DateTime completedAt,
  }) async {
    try {
      await preferences.setString(lastAccountEmailKey, accountEmail);
      await preferences.setString(driveFolderIdKey, folderId);
      await preferences.setString(driveFileIdKey, fileId);
      await preferences.setString(
        lastBackupAtKey,
        completedAt.toIso8601String(),
      );
      await preferences.setBool(reconnectionRequiredKey, false);
      await preferences.remove(lastErrorKey);
      await preferences.remove(lastErrorCodeKey);
    } catch (error) {
      // Never fail a completed Drive upload solely due to status cache write.
      debugPrint('Could not cache PULSE backup metadata: ${error.runtimeType}');
    }
  }

  Future<void> _recordFailureState({
    required SharedPreferences preferences,
    required PulseBackupException exception,
  }) async {
    // Do not overwrite lastBackupAt or clear linkedEmail on failure.
    if (exception.code == PulseBackupErrorCode.alreadyRunning) return;
    try {
      await preferences.setString(lastErrorCodeKey, exception.code.storageKey);
      await preferences.setString(lastErrorKey, exception.userMessage);
      if (exception.code == PulseBackupErrorCode.reconnectionRequired ||
          exception.code == PulseBackupErrorCode.drivePermissionDenied) {
        await preferences.setBool(reconnectionRequiredKey, true);
      }
    } catch (_) {
      // Best-effort status recording.
    }
  }

  Future<PulseCloudBackupState> getBackupState() async {
    final preferences = await _freshPreferences();
    final email = preferences.getString(lastAccountEmailKey);
    final lastBackupRaw = preferences.getString(lastBackupAtKey);
    final lastAttemptRaw = preferences.getString(lastAttemptAtKey);
    final sanitized = PulseBackupException.sanitizeStoredError(
      storedCode: preferences.getString(lastErrorCodeKey),
      storedMessage: preferences.getString(lastErrorKey),
    );
    final reconnectionFlag =
        preferences.getBool(reconnectionRequiredKey) ??
        (sanitized.code == PulseBackupErrorCode.reconnectionRequired ||
            sanitized.code == PulseBackupErrorCode.drivePermissionDenied);

    final lockRaw = preferences.getString(inProgressLockKey);
    final lockTime = lockRaw == null ? null : DateTime.tryParse(lockRaw);
    final isLocked =
        _activeInProcessBackup != null ||
        (lockTime != null &&
            _clock().difference(lockTime).abs() < _staleLockWindow);

    return PulseCloudBackupState(
      accountEmail: email,
      lastBackupAt: lastBackupRaw == null
          ? null
          : DateTime.tryParse(lastBackupRaw),
      lastAttemptAt: lastAttemptRaw == null
          ? null
          : DateTime.tryParse(lastAttemptRaw),
      reconnectionRequired: email != null && reconnectionFlag,
      lastErrorCode: sanitized.code,
      lastErrorMessage: sanitized.message,
      isInProgress: isLocked,
    );
  }

  Future<DateTime?> getLastBackupAt() async {
    final preferences = await _freshPreferences();
    final value = preferences.getString(lastBackupAtKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  Future<String?> getLastAccountEmail() async {
    final preferences = await _freshPreferences();
    return preferences.getString(lastAccountEmailKey);
  }
}
