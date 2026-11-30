import 'package:material_ui/material_ui.dart';
import 'package:ant_budget/core/theme/app_palette.dart';
import 'package:ant_budget/features/settings/domain/repositories/backup_repository.dart';
import 'package:ant_budget/l10n/generated/app_localizations.dart';

class BackupFileList extends StatelessWidget {
  const BackupFileList({
    super.key,
    required this.backups,
    required this.failed,
    required this.busy,
    required this.onRestore,
    required this.onDelete,
  });

  final List<BackupFile> backups;
  final bool failed;
  final bool busy;
  final ValueChanged<BackupFile> onRestore;
  final ValueChanged<BackupFile> onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.designPalette;
    if (failed) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.raised,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          l10n.settingsBackupListFailed,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: palette.negative),
        ),
      );
    }
    if (backups.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: palette.raised,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          l10n.settingsBackupNoBackups,
          style: Theme.of(context).textTheme.bodyMedium
              ?.copyWith(color: palette.muted),
        ),
      );
    }

    return Column(
      children: [
        for (final backup in backups)
          _BackupTile(
            backup: backup,
            enabled: !busy,
            onRestore: () => onRestore(backup),
            onDelete: () => onDelete(backup),
          ),
      ],
    );
  }
}

class _BackupTile extends StatelessWidget {
  const _BackupTile({
    required this.backup,
    required this.enabled,
    required this.onRestore,
    required this.onDelete,
  });

  final BackupFile backup;
  final bool enabled;
  final VoidCallback onRestore;
  final VoidCallback onDelete;

  String _formatDate(BuildContext context, DateTime? date) {
    if (date == null) return '';
    final localizations = MaterialLocalizations.of(context);
    final local = date.toLocal();
    return '${localizations.formatCompactDate(local)} '
        '${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(local))}';
  }

  String _formatSize(int? size) {
    if (size == null) return '';
    if (size < 1024) return '$size B';
    if (size < 1024 * 1024) return '${(size / 1024).toStringAsFixed(1)} KB';
    return '${(size / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.designPalette;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: palette.raised,
          child: Icon(Icons.backup_table, color: palette.info, size: 20),
        ),
        title: Text(
          backup.name,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          '${_formatDate(context, backup.createdAt)}  •  ${_formatSize(backup.sizeBytes)}',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(color: palette.muted),
        ),
        // Restoring replaces every row. It stays behind the explicit menu item
        // so a tap on the tile can never trigger a destructive action.
        trailing: PopupMenuButton<String>(
          enabled: enabled,
          onSelected: (value) {
            if (value == 'restore') onRestore();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'restore',
              child: Row(
                children: [
                  Icon(Icons.restore, color: palette.muted),
                  const SizedBox(width: 8),
                  Text(l10n.settingsBackupRestore),
                ],
              ),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: palette.negative),
                  const SizedBox(width: 8),
                  Text(
                    l10n.actionDelete,
                    style: TextStyle(color: palette.negative),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
