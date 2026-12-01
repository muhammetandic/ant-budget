import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:ant_budget/core/presentation/failure_message.dart';
import 'package:ant_budget/core/presentation/panel_card.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/l10n/generated/app_localizations.dart';
import 'package:ant_budget/features/settings/domain/repositories/backup_repository.dart';
import 'package:ant_budget/features/settings/presentation/providers/settings_providers.dart';
import 'package:ant_budget/features/settings/presentation/widgets/backup_file_list.dart';

/// Backup section with create, list, and restore functionality.
class BackupSection extends ConsumerStatefulWidget {
  const BackupSection({super.key});

  @override
  ConsumerState<BackupSection> createState() => _BackupSectionState();
}

class _BackupSectionState extends ConsumerState<BackupSection> {
  List<BackupFile> _backups = [];
  bool _loadingBackups = false;
  bool _busy = false;
  bool _backupListFailed = false;
  String? _accountId;

  @override
  void initState() {
    super.initState();
    ref.listenManual(googleSignInAccountProvider, (_, state) {
      state.whenData(_onAccountChanged);
    }, fireImmediately: true);
  }

  void _onAccountChanged(GoogleSignInAccount? account) {
    final accountId = account?.id;
    if (accountId == _accountId) return;
    _accountId = accountId;
    if (accountId == null) {
      setState(() {
        _backups = [];
        _loadingBackups = false;
        _backupListFailed = false;
      });
      return;
    }
    _loadBackups(accountId);
  }

  Future<void> _loadBackups(String accountId) async {
    setState(() => _loadingBackups = true);
    try {
      final backups = await ref.read(listBackupsUseCaseProvider)();
      if (mounted && _accountId == accountId) {
        setState(() {
          _backups = backups;
          _backupListFailed = false;
        });
      }
    } catch (_) {
      if (mounted && _accountId == accountId) {
        setState(() => _backupListFailed = true);
      }
    } finally {
      if (mounted && _accountId == accountId) {
        setState(() => _loadingBackups = false);
      }
    }
  }

  Future<void> _createBackup() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final result = await ref.read(createBackupUseCaseProvider)();
      if (mounted) {
        switch (result) {
          case BackupSuccess():
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  AppLocalizations.of(context)
                      .settingsBackupCreated(result.fileName),
                ),
              ),
            );
            final accountId = _accountId;
            if (accountId != null) _loadBackups(accountId);
          case BackupFailure(:final failure):
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(failureMessageOf(context, failure)),
                backgroundColor: Colors.red,
              ),
            );
        }
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).settingsBackupCreateFailed,
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _restoreBackup(BackupFile backup) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    try {
      final confirm = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(l10n.settingsBackupRestoreConfirmTitle),
          content: Text(l10n.settingsBackupRestoreConfirmMessage(backup.name)),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              style: FilledButton.styleFrom(backgroundColor: Colors.orange),
              child: Text(l10n.settingsBackupRestore),
            ),
          ],
        ),
      );

      if (confirm != true || !mounted) return;

      final result = await ref.read(restoreBackupUseCaseProvider)(backup);
      if (!mounted) {
        // Widget unmounted but restore may have swapped the DB file.
        // Trigger finalization via provider so it runs to completion.
        unawaited(ref.read(finalizeBackupRestoreFnProvider)());
        return;
      }
      switch (result) {
        case RestoreSuccess():
          // Use provider-based finalizer that completes even if widget unmounts.
          try {
            await ref.read(finalizeBackupRestoreFnProvider)();
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.settingsBackupRestored),
                backgroundColor: Colors.green,
              ),
            );
          } catch (_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.settingsBackupRestoreFinalizeFailed),
                backgroundColor: Colors.orange,
              ),
            );
          }
        case RestoreFailure(:final failure):
          try {
            // Restore closes the active connection before swapping files. Even
            // a failed swap must reopen the original database after rollback.
            await reopenDatabaseAfterRestore(ref as Ref);
          } catch (_) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(l10n.settingsBackupRestoreFinalizeFailed),
                backgroundColor: Colors.orange,
              ),
            );
            return;
          }
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failureMessageOf(context, failure)),
              backgroundColor: Colors.red,
            ),
          );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.settingsBackupRestoreFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _deleteBackup(BackupFile backup) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.settingsBackupDeleteConfirmTitle),
        content: Text(l10n.settingsBackupDeleteConfirmMessage(backup.name)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: Text(l10n.actionDelete),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    setState(() => _busy = true);
    try {
      final success = await ref.read(deleteBackupUseCaseProvider)(backup.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            success
                ? l10n.settingsBackupDeleted
                : l10n.settingsBackupDeleteFailed,
          ),
          backgroundColor: success ? Colors.green : Colors.red,
        ),
      );
      final accountId = _accountId;
      if (success && accountId != null) _loadBackups(accountId);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(l10n.settingsBackupDeleteFailed),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.designPalette;
    final isSignedIn = ref.watch(googleSignInAccountProvider).value != null;

    return PanelCard(
      title: l10n.settingsBackupSection,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!isSignedIn) ...[
            Text(
              l10n.settingsBackupSignInRequired,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: palette.muted),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () async {
                final messenger = ScaffoldMessenger.of(context);
                try {
                  final success = await ref.read(
                    signInToGoogleUseCaseProvider,
                  )();
                  if (!mounted) return;
                  if (!success) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(l10n.settingsBackupSignInFailed),
                        backgroundColor: palette.negative,
                      ),
                    );
                  }
                } catch (_) {
                  if (mounted) {
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(l10n.settingsBackupSignInFailed),
                        backgroundColor: palette.negative,
                      ),
                    );
                  }
                }
              },
              icon: const Icon(Icons.cloud_upload),
              label: Text(l10n.settingsBackupSignInToBackup),
            ),
          ] else ...[
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _createBackup,
                    icon: _busy
                        ? SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: palette.accentInk,
                            ),
                          )
                        : const Icon(Icons.backup),
                    label: Text(
                      _busy
                          ? l10n.settingsBackupCreating
                          : l10n.settingsBackupCreate,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                if (_loadingBackups)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            BackupFileList(
              backups: _backups,
              failed: _backupListFailed,
              busy: _busy,
              onRestore: _restoreBackup,
              onDelete: _deleteBackup,
            ),
          ],
        ],
      ),
    );
  }
}
