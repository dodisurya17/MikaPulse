import 'dart:convert';

import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';

final pulseBackupServiceProvider = Provider<PulseBackupService>((ref) {
  return PulseBackupService(ref.watch(appDatabaseProvider));
});

class PulseBackupResult {
  const PulseBackupResult({
    required this.fileName,
    required this.folderId,
    required this.fileId,
    required this.recordCount,
    required this.createdAt,
    required this.accountEmail,
    required this.updatedExistingFile,
  });

  final String fileName;
  final String folderId;
  final String fileId;
  final int recordCount;
  final DateTime createdAt;
  final String accountEmail;
  final bool updatedExistingFile;
}

/// Exports the local PULSE database as plain JSON and keeps one cloud file.
///
/// Google Sign-In restores the linked account silently whenever possible.
/// Interactive sign-in and Drive scope authorization are only requested
/// from a foreground user action.
class PulseBackupService {
  PulseBackupService(this._database);

  final AppDatabase _database;

  static const String _serverClientId = String.fromEnvironment(
    'PULSE_GOOGLE_SERVER_CLIENT_ID',
  );

  static const List<String> _driveScopes = <String>[
    drive.DriveApi.driveFileScope,
  ];

  static const String _folderName = 'PULSE Backups';
  static const String _folderMimeType = 'application/vnd.google-apps.folder';
  static const String _backupFileName = 'PULSE_Backup.json';
  static const String _backupMimeType = 'application/json';
  static const int _backupFormatVersion = 1;

  static const String _lastBackupAtKey = 'pulse_backup_last_backup_at';
  static const String _lastAccountEmailKey = 'pulse_backup_last_account_email';
  static const String _driveFolderIdKey = 'pulse_backup_drive_folder_id';
  static const String _driveFileIdKey = 'pulse_backup_drive_file_id';

  static final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  static Future<void>? _initialization;

  Future<void> _ensureGoogleSignInInitialized() async {
    final initialization = _initialization ??= _googleSignIn.initialize(
      serverClientId: _serverClientId.isEmpty ? null : _serverClientId,
    );
    await initialization;
  }

  /// Creates or updates the single JSON backup in Google Drive.
  ///
  /// [allowInteractiveAuthentication] must remain false for background jobs.
  Future<PulseBackupResult> createBackup({
    bool allowInteractiveAuthentication = true,
  }) async {
    await _ensureGoogleSignInInitialized();

    final preferences = await SharedPreferences.getInstance();
    final linkedEmail = preferences.getString(_lastAccountEmailKey);
    final account = await _resolveAccount(
      linkedEmail: linkedEmail,
      allowInteractiveAuthentication: allowInteractiveAuthentication,
    );

    final authorization = await account.authorizationClient
        .authorizationForScopes(_driveScopes);
    final driveAuthorization =
        authorization ??
        (allowInteractiveAuthentication
            ? await account.authorizationClient.authorizeScopes(_driveScopes)
            : throw StateError(
                'PULSE needs Google Drive access again. Open PULSE and run '
                'Back Up Now to reconnect the account.',
              ));

    final authenticatedClient = driveAuthorization.authClient(
      scopes: _driveScopes,
    );

    try {
      // Persist the account as soon as sign-in and Drive authorization succeed.
      // A temporary upload/network failure should not force account selection
      // again on the next foreground backup attempt.
      if (linkedEmail != account.email) {
        await preferences.remove(_driveFolderIdKey);
        await preferences.remove(_driveFileIdKey);
        await preferences.setString(_lastAccountEmailKey, account.email);
      }

      final driveApi = drive.DriveApi(authenticatedClient);
      final folderId = await _findOrCreateBackupFolder(driveApi, preferences);

      // Read all tables inside one Drift transaction for a consistent snapshot.
      final backupPayload = await _buildBackupPayload();
      final bytes = utf8.encode(
        const JsonEncoder.withIndent('  ').convert(backupPayload),
      );

      final createdAt = DateTime.now();
      final existingFile = await _findExistingBackupFile(
        api: driveApi,
        preferences: preferences,
        folderId: folderId,
      );

      late final drive.File uploadedFile;
      final existingFileId = existingFile?.id;
      final updatedExistingFile =
          existingFileId != null && existingFileId.isNotEmpty;

      if (existingFileId != null && existingFileId.isNotEmpty) {
        // Do not create a second file if an update fails: propagate the error.
        uploadedFile = await driveApi.files.update(
          drive.File(
            name: _backupFileName,
            description: 'Latest unencrypted PULSE database backup.',
          ),
          existingFileId,
          uploadMedia: drive.Media(
            Stream<List<int>>.value(bytes),
            bytes.length,
            contentType: _backupMimeType,
          ),
          $fields: 'id,name,modifiedTime,size',
        );
      } else {
        uploadedFile = await driveApi.files.create(
          drive.File(
            name: _backupFileName,
            mimeType: _backupMimeType,
            parents: <String>[folderId],
            description: 'Latest unencrypted PULSE database backup.',
          ),
          uploadMedia: drive.Media(
            Stream<List<int>>.value(bytes),
            bytes.length,
            contentType: _backupMimeType,
          ),
          $fields: 'id,name,createdTime,size',
        );
      }

      final fileId = uploadedFile.id;
      if (fileId == null || fileId.isEmpty) {
        throw StateError(
          'Google Drive did not return an ID for the backup file.',
        );
      }

      await _saveBackupStatus(
        preferences: preferences,
        accountEmail: account.email,
        folderId: folderId,
        fileId: fileId,
        createdAt: createdAt,
      );

      final recordCounts =
          backupPayload['recordCounts'] as Map<String, dynamic>;
      final recordCount = recordCounts.values.fold<int>(
        0,
        (total, value) => total + (value as int),
      );

      return PulseBackupResult(
        fileName: uploadedFile.name ?? _backupFileName,
        folderId: folderId,
        fileId: fileId,
        recordCount: recordCount,
        createdAt: createdAt,
        accountEmail: account.email,
        updatedExistingFile: updatedExistingFile,
      );
    } finally {
      authenticatedClient.close();
    }
  }

  /// Signs out the current app session and interactively selects an account.
  ///
  /// Existing backup files are never deleted. Cached Drive IDs and the
  /// previous last-backup timestamp are cleared only after a different account
  /// has successfully authorized the Google Drive scope.
  Future<String> changeAccount() async {
    await _ensureGoogleSignInInitialized();

    if (!_googleSignIn.supportsAuthenticate()) {
      throw StateError(
        'Interactive Google Sign-In is not supported on this platform.',
      );
    }

    final preferences = await SharedPreferences.getInstance();
    final previousEmail = preferences.getString(_lastAccountEmailKey);

    // Sign out locally, then start an explicit interactive account-selection
    // flow. Unlike disconnect(), this does not revoke the old account's grant.
    await _googleSignIn.signOut();
    final account = await _googleSignIn.authenticate();
    final existingAuthorization = await account.authorizationClient
        .authorizationForScopes(_driveScopes);

    if (existingAuthorization == null) {
      await account.authorizationClient.authorizeScopes(_driveScopes);
    }

    if (previousEmail != account.email) {
      await preferences.remove(_driveFolderIdKey);
      await preferences.remove(_driveFileIdKey);
      await preferences.remove(_lastBackupAtKey);
    }

    await preferences.setString(_lastAccountEmailKey, account.email);
    return account.email;
  }

  Future<GoogleSignInAccount> _resolveAccount({
    required String? linkedEmail,
    required bool allowInteractiveAuthentication,
  }) async {
    if (linkedEmail != null && linkedEmail.isNotEmpty) {
      try {
        final lightweightAttempt = _googleSignIn
            .attemptLightweightAuthentication();
        if (lightweightAttempt != null) {
          final restoredAccount = await lightweightAttempt;
          if (restoredAccount != null && restoredAccount.email == linkedEmail) {
            return restoredAccount;
          }
        }
      } catch (_) {
        // A foreground backup can recover through interactive sign-in below.
        // Background jobs must never open an account picker.
      }
    }

    if (!allowInteractiveAuthentication) {
      throw StateError(
        linkedEmail == null
            ? 'No Google account is linked. Open PULSE and run Back Up Now first.'
            : 'The linked Google account could not be restored. Open PULSE and '
                  'run Back Up Now to reconnect it.',
      );
    }

    if (!_googleSignIn.supportsAuthenticate()) {
      throw StateError(
        'Interactive Google Sign-In is not supported on this platform.',
      );
    }

    // This is the only point that opens account selection, and it only runs
    // after a foreground tap when no linked account can be restored.
    return _googleSignIn.authenticate();
  }

  Future<drive.File?> _findExistingBackupFile({
    required drive.DriveApi api,
    required SharedPreferences preferences,
    required String folderId,
  }) async {
    // Prefer the saved Drive file ID so each later backup updates the exact
    // same file rather than relying only on a name search.
    final storedFileId = preferences.getString(_driveFileIdKey);
    if (storedFileId != null && storedFileId.isNotEmpty) {
      try {
        final storedFile =
            await api.files.get(
                  storedFileId,
                  $fields: 'id,name,mimeType,parents,trashed,modifiedTime',
                )
                as drive.File;
        if (storedFile.name == _backupFileName &&
            storedFile.trashed != true &&
            storedFile.parents?.contains(folderId) == true) {
          return storedFile;
        }
      } catch (_) {
        // Fall back to a folder-scoped search if the cached ID is stale.
      }
    }

    final existingFiles = await api.files.list(
      q: "name = '$_backupFileName' and '$folderId' in parents and trashed = false",
      spaces: 'drive',
      pageSize: 10,
      orderBy: 'modifiedTime desc',
      $fields: 'files(id,name,mimeType,parents,modifiedTime)',
    );

    final validExistingFiles =
        existingFiles.files
            ?.where((file) => file.id != null && file.id!.isNotEmpty)
            .toList(growable: false) ??
        const <drive.File>[];
    if (validExistingFiles.isEmpty) return null;

    final existingFile = validExistingFiles.first;
    await preferences.setString(_driveFileIdKey, existingFile.id!);
    return existingFile;
  }

  Future<String> _findOrCreateBackupFolder(
    drive.DriveApi api,
    SharedPreferences preferences,
  ) async {
    final storedFolderId = preferences.getString(_driveFolderIdKey);
    if (storedFolderId != null && storedFolderId.isNotEmpty) {
      try {
        final storedFolder =
            await api.files.get(
                  storedFolderId,
                  $fields: 'id,name,mimeType,trashed',
                )
                as drive.File;
        if (storedFolder.mimeType == _folderMimeType &&
            storedFolder.trashed != true) {
          return storedFolderId;
        }
      } catch (_) {
        // The folder may have been deleted or the user may have changed account.
      }
    }

    final escapedFolderName = _folderName.replaceAll("'", r"\'");
    final existingFolders = await api.files.list(
      q: "name = '$escapedFolderName' and mimeType = '$_folderMimeType' and 'root' in parents and trashed = false",
      spaces: 'drive',
      pageSize: 100,
      orderBy: 'createdTime',
      $fields: 'files(id,name,createdTime)',
    );

    final validExistingFolders =
        existingFolders.files
            ?.where((folder) => folder.id != null && folder.id!.isNotEmpty)
            .toList(growable: false) ??
        const <drive.File>[];
    final existingFolder = validExistingFolders.isEmpty
        ? null
        : validExistingFolders.first;
    final existingFolderId = existingFolder?.id;
    if (existingFolderId != null && existingFolderId.isNotEmpty) {
      await preferences.setString(_driveFolderIdKey, existingFolderId);
      return existingFolderId;
    }

    final createdFolder = await api.files.create(
      drive.File(name: _folderName, mimeType: _folderMimeType),
      $fields: 'id,name',
    );

    final folderId = createdFolder.id;
    if (folderId == null || folderId.isEmpty) {
      throw StateError(
        'Google Drive could not create the PULSE Backups folder.',
      );
    }

    await preferences.setString(_driveFolderIdKey, folderId);
    return folderId;
  }

  Future<Map<String, Object?>> _buildBackupPayload() async {
    final exportedAt = DateTime.now().toUtc();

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
      };

      final recordCounts = <String, int>{
        for (final entry in data.entries)
          entry.key: (entry.value as List).length,
      };

      return <String, Object?>{
        'format': 'pulse_database_backup',
        'backupFormatVersion': _backupFormatVersion,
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

  Future<void> _saveBackupStatus({
    required SharedPreferences preferences,
    required String accountEmail,
    required String folderId,
    required String fileId,
    required DateTime createdAt,
  }) async {
    try {
      await preferences.setString(_lastAccountEmailKey, accountEmail);
      await preferences.setString(_driveFolderIdKey, folderId);
      await preferences.setString(_driveFileIdKey, fileId);
      await preferences.setString(
        _lastBackupAtKey,
        createdAt.toIso8601String(),
      );
    } catch (error, stackTrace) {
      // Upload success must not be reported as a failed backup just because
      // local UI status could not be cached.
      // ignore: avoid_print
      print('Could not save PULSE backup status: $error\n$stackTrace');
    }
  }

  Future<DateTime?> getLastBackupAt() async {
    final preferences = await SharedPreferences.getInstance();
    final value = preferences.getString(_lastBackupAtKey);
    return value == null ? null : DateTime.tryParse(value);
  }

  Future<String?> getLastAccountEmail() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_lastAccountEmailKey);
  }
}
