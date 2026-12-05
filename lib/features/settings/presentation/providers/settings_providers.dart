import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:ant_budget/core/providers/database_providers.dart';
import 'package:ant_budget/features/settings/data/repositories/backup_repository_impl.dart';
import 'package:ant_budget/features/settings/data/services/google_drive_backup_service.dart';
import 'package:ant_budget/features/settings/domain/repositories/backup_repository.dart';
import 'package:ant_budget/features/settings/domain/usecases/backup_usecases.dart';

part 'settings_providers.g.dart';

/// GoogleSignIn singleton - initialized lazily on first use.
@riverpod
GoogleSignIn googleSignIn(Ref ref) => GoogleSignIn.instance;

/// Emits the authenticated account, or null after sign-out.
@riverpod
Stream<GoogleSignInAccount?> googleSignInAccount(Ref ref) async* {
  final signIn = ref.watch(googleSignInProvider);
  await GoogleSignInInitializer.future;
  final lightweightAttempt = signIn.attemptLightweightAuthentication();
  if (lightweightAttempt != null) {
    try {
      final account = await lightweightAttempt;
      if (account != null) yield account;
    } on GoogleSignInException {
      yield null;
    }
  }
  await for (final event in signIn.authenticationEvents) {
    yield switch (event) {
      GoogleSignInAuthenticationEventSignIn(:final user) => user,
      GoogleSignInAuthenticationEventSignOut() => null,
    };
  }
}

/// Google Drive backup service.
@riverpod
GoogleDriveBackupService googleDriveBackupService(Ref ref) =>
    GoogleDriveBackupService(
      ref.watch(googleSignInProvider),
      ref.watch(appDatabaseProvider),
    );

/// Backup repository.
@riverpod
BackupRepository backupRepository(Ref ref) =>
    BackupRepositoryImpl(ref.watch(googleDriveBackupServiceProvider));

/// Use cases
@riverpod
CreateBackupUseCase createBackupUseCase(Ref ref) =>
    CreateBackupUseCase(ref.watch(backupRepositoryProvider));

@riverpod
ListBackupsUseCase listBackupsUseCase(Ref ref) =>
    ListBackupsUseCase(ref.watch(backupRepositoryProvider));

@riverpod
RestoreBackupUseCase restoreBackupUseCase(Ref ref) =>
    RestoreBackupUseCase(ref.watch(backupRepositoryProvider));

@riverpod
ConfirmBackupRestoreUseCase confirmBackupRestoreUseCase(Ref ref) =>
    ConfirmBackupRestoreUseCase(ref.watch(backupRepositoryProvider));

@riverpod
DeleteBackupUseCase deleteBackupUseCase(Ref ref) =>
    DeleteBackupUseCase(ref.watch(backupRepositoryProvider));

@riverpod
SignInToGoogleUseCase signInToGoogleUseCase(Ref ref) =>
    SignInToGoogleUseCase(ref.watch(backupRepositoryProvider));

@riverpod
SignOutFromGoogleUseCase signOutFromGoogleUseCase(Ref ref) =>
    SignOutFromGoogleUseCase(ref.watch(backupRepositoryProvider));

@riverpod
CheckGoogleSignInStatusUseCase checkGoogleSignInStatusUseCase(Ref ref) =>
    CheckGoogleSignInStatusUseCase(ref.watch(backupRepositoryProvider));

/// Reopens the database and checks it after a restore attempt.
Future<void> reopenDatabaseAfterRestore(WidgetRef ref) async {
  ref.invalidate(appDatabaseProvider);
  await ref
      .read(appDatabaseProvider)
      .customSelect('PRAGMA integrity_check')
      .get();
}

/// Runs migrations on the restored database, then discards its rollback.
Future<void> finalizeBackupRestore(WidgetRef ref) async {
  await reopenDatabaseAfterRestore(ref);
  await ref.read(confirmBackupRestoreUseCaseProvider)();
}

/// Provider that returns a function to finalize backup restore.
/// This avoids capturing a potentially stale `Ref` by providing a function
/// that can be called with a fresh `Ref` when needed.
/// 
/// Note: The calling code should use `ref.read(finalizeBackupRestoreFnProvider)(ref)`
/// which returns a function that takes a `WidgetRef` and calls `finalizeBackupRestore` with it.
final finalizeBackupRestoreFnProvider = Provider<Future<void> Function(WidgetRef)>((ref) {
  return (WidgetRef newRef) async {
    await finalizeBackupRestore(newRef);
  };
});
