import 'dart:async';
import 'dart:io';

import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:ant_budget/core/config/app_config.dart';
import 'package:ant_budget/core/data/database/app_database.dart';
import 'package:ant_budget/core/error/failure.dart';
import 'package:ant_budget/core/error/failure_mapper.dart';
import 'package:ant_budget/features/settings/domain/repositories/backup_repository.dart';

/// Initializes the singleton Google Sign-In instance exactly once.
///
/// google_sign_in 7 requires [GoogleSignIn.initialize] to finish before any
/// other method on [GoogleSignIn.instance] is called.
class GoogleSignInInitializer {
  GoogleSignInInitializer._();

  static Future<void>? _future;

  static Future<void> get future => _future ??= _initialize();

  static Future<void> _initialize() async {
    try {
      await GoogleSignIn.instance.initialize(
        serverClientId: AppConfig.googleServerClientId.isEmpty
            ? null
            : AppConfig.googleServerClientId,
      );
    } catch (_) {
      // A failed initialization must not be cached: the next retry has to call
      // initialize again instead of reusing the failed future forever.
      _future = null;
      rethrow;
    }
  }
}

/// Service for backing up and restoring the app database to/from Google Drive.
class GoogleDriveBackupService {
  static const _appFolderName = 'AntBudgetBackups';
  static const _backupPrefix = 'ant_budget_backup_';
  static const _backupExtension = '.sqlite';
  static const _driveScopes = [drive.DriveApi.driveAppdataScope];

  /// Escapes a value embedded in a Drive `q` string.
  static String escapeDriveQuery(String value) =>
      value.replaceAll(r'\', r'\\').replaceAll("'", r"\'");

  /// Maps a remote file name to a safe local file name.
  static String safeBackupFileName(String name) {
    final base = name.split(RegExp(r'[\\/]')).last;
    final cleaned = base.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
    if (cleaned.isEmpty || cleaned == '.' || cleaned == '..') {
      return 'ant_budget_backup_restore.sqlite';
    }
    return cleaned;
  }

  final GoogleSignIn _googleSignIn;
  final AppDatabase _database;

  GoogleSignInAccount? _account;
  // Kept alive for app lifetime to sync _account with auth events.
  // ignore: unused_field
  StreamSubscription<GoogleSignInAuthenticationEvent>? _authSub;

  GoogleDriveBackupService(this._googleSignIn, this._database) {
    _syncAccount();
    _listenToAuthEvents();
  }

  /// Syncs internal account state with GoogleSignIn current user.
  Future<void> _syncAccount() async {
    await GoogleSignInInitializer.future;
    try {
      final lightweightAttempt = _googleSignIn.attemptLightweightAuthentication();
      if (lightweightAttempt != null) {
        _account = await lightweightAttempt;
      } else {
        _account = null;
      }
    } catch (_) {
      _account = null;
    }
  }

  /// Listens to GoogleSignIn authentication events to keep _account in sync.
  void _listenToAuthEvents() {
    _authSub = _googleSignIn.authenticationEvents.listen((event) {
      switch (event) {
        case GoogleSignInAuthenticationEventSignIn(:final user):
          _account = user;
        case GoogleSignInAuthenticationEventSignOut():
          _account = null;
      }
    }, onError: (_) => _account = null);
  }

  /// Gets an authenticated HTTP client for Google APIs.
  Future<http.Client?> _getAuthClient({bool promptIfNecessary = false}) async {
    await GoogleSignInInitializer.future;
    final headers = await _googleSignIn.authorizationClient
        .authorizationHeaders(
          _driveScopes,
          promptIfNecessary: promptIfNecessary,
        );
    final authHeader = headers?['Authorization'];
    if (authHeader == null) return null;

    final token = authHeader.split(' ').last;
    return _AuthenticatedClient(token);
  }

  /// Checks if user is signed in.
  bool get isSignedIn => _account != null;

  /// Gets or creates the app-specific folder in Google Drive.
  Future<String?> _getOrCreateAppFolder(drive.DriveApi driveApi) async {
    final fileList = await driveApi.files.list(
      q: "name='$_appFolderName' and mimeType='application/vnd.google-apps.folder' and trashed=false",
      spaces: 'appDataFolder',
      $fields: 'files(id, name)',
    );

    if (fileList.files != null && fileList.files!.isNotEmpty) {
      return fileList.files!.first.id;
    }

    final folder = drive.File()
      ..name = _appFolderName
      ..mimeType = 'application/vnd.google-apps.folder'
      ..parents = ['appDataFolder'];

    final created = await driveApi.files.create(folder, uploadMedia: null);
    return created.id;
  }

  /// Generates a backup file name with timestamp.
  String _generateBackupFileName() {
    final now = DateTime.now();
    final timestamp =
        '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}_'
        '${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
    return '$_backupPrefix$timestamp$_backupExtension';
  }

  /// Gets the database file path.
  static Future<String> databaseFilePath() async {
    final docsDir = await getApplicationDocumentsDirectory();
    return '${docsDir.path}/${AppConfig.databaseName}.sqlite';
  }

  Future<String> _getDatabasePath() => databaseFilePath();

  /// Exports the current database to a file.
  Future<File> _exportDatabase(String fileName) async {
    final directory = await getApplicationDocumentsDirectory();
    final backupFile = File('${directory.path}/$fileName');
    if (await backupFile.exists()) await backupFile.delete();
    await _database.customStatement('VACUUM INTO ?', [backupFile.path]);
    return backupFile;
  }

  /// Validates a backup or a restored database.
  ///
  /// [requireCurrentSchema] is used after restore: a rollback copy is only safe
  /// to discard once migrations have brought the file to the current schema.
  static Future<void> validateDatabase(
    File file, {
    bool requireCurrentSchema = false,
  }) async {
    final candidate = sqlite.sqlite3.open(
      file.path,
      mode: sqlite.OpenMode.readOnly,
    );
    try {
      final integrity = candidate
          .select('PRAGMA integrity_check')
          .first['integrity_check'];
      if (integrity != 'ok') {
        throw const FormatException('Backup database is corrupt.');
      }
      final version = candidate.userVersion;
      if (version < 1) {
        throw const FormatException('Backup database schema is unsupported.');
      }
      // Reject backups from newer app versions unless explicitly allowed.
      // Forward compatibility requires rollback preservation, which is not safe
      // when requireCurrentSchema=false (restore path before confirmRestore).
      if (!requireCurrentSchema &&
          version > AppDatabase.currentSchemaVersion) {
        throw const FormatException(
          'Backup database is from a newer app version. '
          'Please update the app to restore this backup.',
        );
      }
      if (requireCurrentSchema &&
          version != AppDatabase.currentSchemaVersion) {
        throw const FormatException('Backup database has not been migrated.');
      }
      final tables = candidate
          .select("SELECT name FROM sqlite_master WHERE type = 'table'")
          .map((row) => row['name'] as String)
          .toSet();
      final requiredTables = {
        'budgets',
        'categories',
        'transactions',
        if (version >= AppDatabase.categoryBudgetSchemaVersion)
          'category_budgets',
        if (version >= AppDatabase.debtSchemaVersion) 'debts',
      };
      if (!tables.containsAll(requiredTables)) {
        throw const FormatException(
          'Backup database is missing required tables.',
        );
      }
      if (version >= AppDatabase.categoryKindSchemaVersion) {
        final categoryColumns = candidate
            .select('PRAGMA table_info(categories)')
            .map((row) => row['name'] as String)
            .toSet();
        if (!categoryColumns.contains('kind')) {
          throw const FormatException(
            'Backup database is missing required category fields.',
          );
        }
      }
    } finally {
      candidate.close();
    }
  }

  Future<void> _validateDatabase(File file) => validateDatabase(file);

  /// Discards a rollback copy left behind by a restore that never reached the
  /// confirmation step. It runs on startup and keeps the copy unless the live
  /// database is fully migrated and passes integrity checks.
  static Future<void> discardVerifiedRollback() async {
    try {
      final dbFile = File(await databaseFilePath());
      final previousFile = File('${dbFile.path}.restore_previous');
      if (!await previousFile.exists()) return;
      await validateDatabase(dbFile, requireCurrentSchema: true);
      await previousFile.delete();
      // Also clean up rollback sidecars.
      for (final suffix in ['-wal', '-shm']) {
        final prevSidecar = File('${previousFile.path}$suffix');
        if (await prevSidecar.exists()) await prevSidecar.delete();
      }
    } catch (_) {
      // Keep the rollback file: it is the only copy of the pre-restore data.
    }
  }

  Future<void> _replaceDatabase(File stagedFile) async {
    final dbFile = File(await _getDatabasePath());
    final previousFile = File('${dbFile.path}.restore_previous');
    await _database.close();

    // Collect sidecar files to rename alongside the database.
    final sidecarSuffixes = ['-wal', '-shm'];
    final previousSidecars = <String, String>{};
    for (final suffix in sidecarSuffixes) {
      final sidecar = File('${dbFile.path}$suffix');
      if (await sidecar.exists()) {
        previousSidecars[suffix] = '${previousFile.path}$suffix';
      }
    }

    try {
      if (await previousFile.exists()) {
        await previousFile.delete();
        for (final suffix in sidecarSuffixes) {
          final prevSidecar = File('${previousFile.path}$suffix');
          if (await prevSidecar.exists()) await prevSidecar.delete();
        }
      }
      if (await dbFile.exists()) {
        await dbFile.rename(previousFile.path);
        for (final entry in previousSidecars.entries) {
          final sidecar = File('${dbFile.path}${entry.key}');
          final dest = File(entry.value);
          if (await sidecar.exists()) await sidecar.rename(dest.path);
        }
      }
      await stagedFile.rename(dbFile.path);
      // Validate the new database (without requireCurrentSchema).
      // Rollback copy is KEPT until confirmRestore() runs after reopen+migrations.
      await _validateDatabase(dbFile);
    } catch (_) {
      // Validation failed or rename failed: restore original DB and its sidecars.
      if (await previousFile.exists()) {
        if (await dbFile.exists()) await dbFile.delete();
        await previousFile.rename(dbFile.path);
        for (final entry in previousSidecars.entries) {
          final sidecar = File(entry.value);
          final dest = File('${dbFile.path}${entry.key}');
          if (await sidecar.exists()) await sidecar.rename(dest.path);
        }
      }
      rethrow;
    }
  }

  /// Discards the rollback copy once the restored database reopens cleanly.
  ///
  /// Called by the UI after it invalidates `appDatabaseProvider` so migrations
  /// and `beforeOpen` have run on the replacement file.
  Future<void> confirmRestore() async {
    final dbFile = File(await _getDatabasePath());
    final previousFile = File('${dbFile.path}.restore_previous');
    await validateDatabase(dbFile, requireCurrentSchema: true);
    if (await previousFile.exists()) await previousFile.delete();
    for (final suffix in ['-wal', '-shm']) {
      final prevSidecar = File('${previousFile.path}$suffix');
      if (await prevSidecar.exists()) await prevSidecar.delete();
    }
  }

  /// Failure used when Google Drive did not grant access to the app folder.
  static const Failure _authorizationFailure = UnexpectedFailure(
    message: 'Google Drive authorization was not available.',
    code: UnexpectedFailureCode.platform,
  );

  /// Turns a thrown adapter error into a modelled failure with its cause.
  Failure _mapError(Object error, StackTrace stackTrace) =>
      FailureMapper.map(error, stackTrace);

  /// Runs an authorization call without letting adapter exceptions escape.
  ///
  /// Google Sign-In throws `GoogleSignInException` from `authorizationHeaders`
  /// when the user cancels or a scope is rejected. Every public operation has
  /// a result-shaped contract, so the exception becomes a [Failure] here.
  Future<({http.Client? client, Failure? failure})> _authorizedClient({
    bool promptIfNecessary = false,
  }) async {
    try {
      final client = await _getAuthClient(
        promptIfNecessary: promptIfNecessary,
      );
      return (client: client, failure: null);
    } catch (error, stackTrace) {
      return (client: null, failure: _mapError(error, stackTrace));
    }
  }

  /// Backs up the database to Google Drive.
  Future<BackupResult> backup() async {
    final auth = await _authorizedClient(promptIfNecessary: true);
    if (auth.failure != null) {
      return BackupFailure(failure: auth.failure!);
    }
    final client = auth.client;
    if (client == null) {
      return const BackupFailure(failure: _authorizationFailure);
    }

    try {
      final driveApi = drive.DriveApi(client);
      final folderId = await _getOrCreateAppFolder(driveApi);
      if (folderId == null) {
        return const BackupFailure(failure: _authorizationFailure);
      }

      final fileName = _generateBackupFileName();
      late final File backupFile;
      try {
        backupFile = await _exportDatabase(fileName);
      } catch (error, stackTrace) {
        return BackupFailure(failure: _mapError(error, stackTrace));
      }

      try {
        final media = drive.Media(
          backupFile.openRead(),
          await backupFile.length(),
        );
        final file = drive.File()
          ..name = fileName
          ..parents = [folderId];

        await driveApi.files.create(file, uploadMedia: media);
        final size = await backupFile.length();
        await backupFile.delete();

        return BackupSuccess(
          fileName: fileName,
          timestamp: DateTime.now(),
          sizeBytes: size,
        );
      } catch (error, stackTrace) {
        if (await backupFile.exists()) await backupFile.delete();
        return BackupFailure(failure: _mapError(error, stackTrace));
      }
    } finally {
      client.close();
    }
  }

  /// Lists available backups in Google Drive.
  Future<List<BackupFile>> listBackups() async {
    final auth = await _authorizedClient(promptIfNecessary: true);
    final client = auth.client;
    if (auth.failure != null || client == null) {
      throw auth.failure ?? const UnexpectedFailure(
        message: 'Google Drive authorization was not available.',
        code: UnexpectedFailureCode.platform,
      );
    }

    try {
      final driveApi = drive.DriveApi(client);
      final folderId = await _getOrCreateAppFolder(driveApi);
      if (folderId == null) return [];

      final fileList = await driveApi.files.list(
        q:
            "parents in '${escapeDriveQuery(folderId)}' and "
            "name contains '${escapeDriveQuery(_backupPrefix)}' and "
            'trashed=false',
        orderBy: 'createdTime desc',
        spaces: 'appDataFolder',
        $fields: 'files(id, name, size, createdTime)',
      );

      return [
        for (final file in fileList.files ?? const <drive.File>[])
          if (file.id != null && file.name != null)
            BackupFile(
              id: file.id!,
              name: file.name!,
              createdAt: file.createdTime,
              sizeBytes: int.tryParse(file.size ?? ''),
            ),
      ];
    } finally {
      client.close();
    }
  }

  /// Restores the database from a Google Drive backup.
  Future<RestoreResult> restore(BackupFile backupFile) async {
    final auth = await _authorizedClient(promptIfNecessary: true);
    if (auth.failure != null) {
      return RestoreFailure(failure: auth.failure!);
    }
    final client = auth.client;
    if (client == null) {
      return const RestoreFailure(failure: _authorizationFailure);
    }

    try {
      final driveApi = drive.DriveApi(client);
      final directory = await getApplicationDocumentsDirectory();
      final localFile = File(
        '${directory.path}/${safeBackupFileName(backupFile.name)}.download',
      );

      try {
        final media = await driveApi.files.get(
          backupFile.id,
          downloadOptions: drive.DownloadOptions.fullMedia,
        ) as drive.Media;
        final sink = localFile.openWrite();
        try {
          await media.stream.forEach(sink.add);
          await sink.flush();
        } finally {
          await sink.close();
        }

        await _validateDatabase(localFile);
        await _replaceDatabase(localFile);

        return const RestoreSuccess();
      } catch (error, stackTrace) {
        if (await localFile.exists()) await localFile.delete();
        return RestoreFailure(failure: _mapError(error, stackTrace));
      }
    } finally {
      client.close();
    }
  }

  /// Deletes a backup from Google Drive.
  Future<bool> deleteBackup(String fileId) async {
    final auth = await _authorizedClient(promptIfNecessary: true);
    final client = auth.client;
    if (auth.failure != null || client == null) return false;

    try {
      await drive.DriveApi(client).files.delete(fileId);
      return true;
    } catch (_) {
      return false;
    } finally {
      client.close();
    }
  }

  /// Signs in to Google.
  Future<bool> signIn() async {
    await GoogleSignInInitializer.future;
    try {
      await _googleSignIn.authenticate(scopeHint: _driveScopes);
      await _googleSignIn.authorizationClient.authorizeScopes(_driveScopes);
      return true;
    } on GoogleSignInException {
      return false;
    }
  }

  /// Signs out from Google.
  Future<void> signOut() async {
    await GoogleSignInInitializer.future;
    await _googleSignIn.signOut();
  }
}

/// Simple authenticated HTTP client for Google APIs.
class _AuthenticatedClient extends http.BaseClient {
  final String _token;
  final http.Client _client = http.Client();

  _AuthenticatedClient(this._token);

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) {
    request.headers['Authorization'] = 'Bearer $_token';
    return _client.send(request);
  }

  @override
  void close() {
    _client.close();
  }
}
