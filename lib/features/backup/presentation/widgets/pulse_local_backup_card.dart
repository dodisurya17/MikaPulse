import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../application/pulse_local_backup_service.dart';
import '../../domain/pulse_backup_crypto.dart';

/// Card for AES-256-GCM encrypted backup & atomic restore on internal device
/// storage, alongside Google Drive cloud backup.
class PulseLocalBackupCard extends ConsumerStatefulWidget {
  const PulseLocalBackupCard({super.key});

  @override
  ConsumerState<PulseLocalBackupCard> createState() =>
      _PulseLocalBackupCardState();
}

class _PulseLocalBackupCardState extends ConsumerState<PulseLocalBackupCard> {
  bool _isLoading = true;
  bool _isBackingUp = false;
  bool _isRestoring = false;
  DateTime? _lastBackupAt;
  String _folderPath = '';
  List<PulseLocalBackupFileInfo> _files = const [];

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    try {
      final service = ref.read(pulseLocalBackupServiceProvider);
      final results = await Future.wait<Object?>([
        service.getLastBackupAt(),
        service.listBackupFiles(),
        service.resolveBackupDirectory(),
      ]);
      if (!mounted) return;
      setState(() {
        _lastBackupAt = results[0] as DateTime?;
        _files = results[1] as List<PulseLocalBackupFileInfo>;
        _folderPath = (results[2] as dynamic).path as String;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Loading PULSE local backup status failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<String?> _promptPassphrase({
    required String title,
    required String description,
    required bool confirmMode,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => _LocalPassphraseDialog(
        title: title,
        description: description,
        confirmMode: confirmMode,
      ),
    );
  }

  Future<void> _createLocalBackup() async {
    final passphrase = await _promptPassphrase(
      title: 'Encrypt local backup',
      description:
          'Enter a passphrase (min. 6 characters) to encrypt your backup file '
          'with AES-256-GCM on internal storage.',
      confirmMode: true,
    );
    if (!mounted || passphrase == null) return;

    setState(() => _isBackingUp = true);
    try {
      final result = await ref
          .read(pulseLocalBackupServiceProvider)
          .createEncryptedBackup(passphrase: passphrase);
      if (!mounted) return;
      await _loadStatus();
      if (!mounted) return;
      PulseToast.show(
        context,
        '${result.fileName} saved to internal storage (${result.recordCount} records).',
        title: 'Local backup complete',
      );
    } catch (error, stackTrace) {
      debugPrint('PULSE local backup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Local backup failed',
      );
    } finally {
      if (mounted) setState(() => _isBackingUp = false);
    }
  }

  Future<void> _openRestoreSheet() async {
    await _loadStatus();
    if (!mounted) return;

    if (_files.isEmpty) {
      PulseToast.show(
        context,
        'No local backup files found in internal storage yet.',
        isError: true,
        title: 'Restore backup',
      );
      return;
    }

    final selected = await showModalBottomSheet<PulseLocalBackupFileInfo>(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => _LocalBackupPickerSheet(
        files: _files,
        onDelete: (info) async {
          final confirmed = await showDialog<bool>(
            context: sheetContext,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Delete backup file?'),
              content: Text('Delete "${info.fileName}" from internal storage?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.expense,
                  ),
                  child: const Text('Delete'),
                ),
              ],
            ),
          );
          if (confirmed != true) return false;
          await ref
              .read(pulseLocalBackupServiceProvider)
              .deleteBackupFile(info.file);
          await _loadStatus();
          if (mounted) {
            PulseToast.show(
              context,
              'Backup file deleted.',
              title: 'Backup deleted',
            );
          }
          return true;
        },
      ),
    );

    if (!mounted || selected == null) return;

    String? passphrase;
    if (selected.isEncrypted) {
      passphrase = await _promptPassphrase(
        title: 'Decrypt & Restore',
        description:
            'Enter the passphrase for "${selected.fileName}". All current '
            'data on this device will be replaced with the backup contents.',
        confirmMode: false,
      );
      if (!mounted || passphrase == null) return;
    } else {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Restore JSON backup?'),
          content: Text(
            'Restore "${selected.fileName}"? All current data on this device '
            'will be replaced with the backup contents.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Restore'),
            ),
          ],
        ),
      );
      if (!mounted || confirmed != true) return;
    }

    setState(() => _isRestoring = true);
    try {
      final result = await ref
          .read(pulseLocalBackupServiceProvider)
          .restoreFromBackup(file: selected.file, passphrase: passphrase);
      if (!mounted) return;
      PulseToast.show(
        context,
        'Restored ${result.recordCount} records from ${result.fileName}.',
        title: 'Backup restored',
      );
    } on PulseBackupInvalidPassphraseException {
      if (!mounted) return;
      PulseToast.show(
        context,
        'Incorrect passphrase or tampered backup file.',
        isError: true,
        title: 'Restore failed',
      );
    } on PulseBackupCorruptedException {
      if (!mounted) return;
      PulseToast.show(
        context,
        'Backup file format is invalid or corrupted.',
        isError: true,
        title: 'Restore failed',
      );
    } catch (error, stackTrace) {
      debugPrint('PULSE local restore failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Restore failed',
      );
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  Future<void> _showInfo() async {
    final folder = _folderPath.isEmpty ? 'PULSE_LocalBackups' : _folderPath;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Local storage backup'),
        content: Text(
          'Local backups are encrypted with AES-256-GCM (PBKDF2-HMAC-SHA256) '
          'and saved directly to internal storage at:\n\n$folder\n\n'
          'You can also place a plain PULSE_Backup.json file from Google Drive '
          'in that folder to restore it locally. Keep your passphrase safe; '
          'encrypted backups cannot be decrypted without it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  String _formatDateTime(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    final busy = _isLoading || _isBackingUp || _isRestoring;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppTheme.primarySurface,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: const Icon(
                    Icons.sd_storage_outlined,
                    color: AppTheme.primary,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 13),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'PULSE Local Backup & Restore',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.ink,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Internal storage · AES-256-GCM encrypted',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10, color: AppTheme.muted),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _showInfo,
                  tooltip: 'Local backup storage info',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(
                    Icons.info_outline_rounded,
                    color: AppTheme.muted,
                    size: 19,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (_isLoading)
              const LinearProgressIndicator(minHeight: 2)
            else ...[
              Text(
                _lastBackupAt == null
                    ? 'No local backup created on this device yet.'
                    : 'Last local backup: ${_formatDateTime(_lastBackupAt!)}',
                style: const TextStyle(fontSize: 11, color: AppTheme.muted),
              ),
              if (_files.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  '${_files.length} backup ${_files.length == 1 ? 'file' : 'files'} stored on device',
                  style: const TextStyle(
                    fontSize: 10,
                    color: AppTheme.primary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: busy ? null : _createLocalBackup,
                    icon: _isBackingUp
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.lock_outline_rounded, size: 17),
                    label: Text(
                      _isBackingUp ? 'Encrypting...' : 'Save Local',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: busy ? null : _openRestoreSheet,
                    icon: _isRestoring
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.restore_rounded, size: 17),
                    label: Text(
                      _isRestoring ? 'Restoring...' : 'Restore',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _LocalPassphraseDialog extends StatefulWidget {
  const _LocalPassphraseDialog({
    required this.title,
    required this.description,
    required this.confirmMode,
  });

  final String title;
  final String description;
  final bool confirmMode;

  @override
  State<_LocalPassphraseDialog> createState() => _LocalPassphraseDialogState();
}

class _LocalPassphraseDialogState extends State<_LocalPassphraseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_passController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.description,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.secondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: 'Passphrase',
                  suffixIcon: IconButton(
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_off_rounded
                          : Icons.visibility_rounded,
                    ),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().length < 6) {
                    return 'Passphrase must be at least 6 characters.';
                  }
                  return null;
                },
              ),
              if (widget.confirmMode) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirmController,
                  obscureText: _obscure,
                  decoration: const InputDecoration(
                    labelText: 'Confirm passphrase',
                  ),
                  validator: (value) {
                    if (value != _passController.text) {
                      return 'Passphrases do not match.';
                    }
                    return null;
                  },
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Confirm')),
      ],
    );
  }
}

class _LocalBackupPickerSheet extends StatefulWidget {
  const _LocalBackupPickerSheet({required this.files, required this.onDelete});

  final List<PulseLocalBackupFileInfo> files;
  final Future<bool> Function(PulseLocalBackupFileInfo) onDelete;

  @override
  State<_LocalBackupPickerSheet> createState() =>
      _LocalBackupPickerSheetState();
}

class _LocalBackupPickerSheetState extends State<_LocalBackupPickerSheet> {
  late List<PulseLocalBackupFileInfo> _files;

  @override
  void initState() {
    super.initState();
    _files = List<PulseLocalBackupFileInfo>.of(widget.files);
  }

  String _formatDateTime(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(value.day)}/${two(value.month)}/${value.year} '
        '${two(value.hour)}:${two(value.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select a local backup',
              style: AppTheme.sectionTitleStyle,
            ),
            const SizedBox(height: 12),
            if (_files.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    'No local backup files found.',
                    style: TextStyle(color: AppTheme.muted),
                  ),
                ),
              )
            else
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _files.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final item = _files[index];
                    return Material(
                      color: AppTheme.surfaceBright,
                      borderRadius: BorderRadius.circular(14),
                      child: ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        leading: Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.primarySurface,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(
                            item.isEncrypted
                                ? Icons.lock_outline_rounded
                                : Icons.description_outlined,
                            color: AppTheme.primary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          item.fileName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.ink,
                          ),
                        ),
                        subtitle: Text(
                          '${_formatDateTime(item.modifiedAt)} · ${PulseFormatter.compactBytes(item.sizeBytes)}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.muted,
                          ),
                        ),
                        trailing: IconButton(
                          tooltip: 'Delete backup',
                          onPressed: () async {
                            final deleted = await widget.onDelete(item);
                            if (deleted && mounted) {
                              setState(() {
                                _files.removeWhere(
                                  (f) => f.file.path == item.file.path,
                                );
                              });
                            }
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            size: 19,
                            color: AppTheme.expense,
                          ),
                        ),
                        onTap: () => Navigator.of(context).pop(item),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
