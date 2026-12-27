import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/utils/currency_formatter.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../application/local_backup_scheduler.dart';
import '../../application/local_backup_service.dart';
import '../../domain/backup_crypto.dart';

class LocalBackupCard extends ConsumerStatefulWidget {
  const LocalBackupCard({super.key});

  @override
  ConsumerState<LocalBackupCard> createState() => _LocalBackupCardState();
}

class _LocalBackupCardState extends ConsumerState<LocalBackupCard> {
  bool _isLoading = true;
  bool _isBackingUp = false;
  bool _isRestoring = false;
  bool _autoBackupEnabled = false;
  bool _hasAutoPassphrase = false;
  String? _lastAutoBackupError;
  DateTime? _lastBackupAt;
  String _backupFolderPath = '';
  List<LocalBackupFileInfo> _backupFiles = const [];
  TimeOfDay _backupTime = const TimeOfDay(hour: 2, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadBackupStatus();
  }

  Future<void> _loadBackupStatus() async {
    try {
      final service = ref.read(localBackupServiceProvider);
      final scheduler = LocalBackupScheduler.instance;
      final results = await Future.wait<Object?>([
        service.getLastBackupAt(),
        service.hasAutoBackupPassphrase(),
        service.listBackupFiles(),
        service.resolveBackupDirectory(),
        scheduler.getSettings(),
        scheduler.getLastError(),
      ]);
      if (!mounted) return;

      final schedule = results[4] as LocalBackupScheduleSettings;
      setState(() {
        _lastBackupAt = results[0] as DateTime?;
        _hasAutoPassphrase = results[1] as bool;
        _backupFiles = results[2] as List<LocalBackupFileInfo>;
        _backupFolderPath = (results[3] as dynamic).path as String;
        _autoBackupEnabled = schedule.enabled;
        _backupTime = schedule.time;
        _lastAutoBackupError = results[5] as String?;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Loading Finance Pulse local backup status failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<String?> _promptCreatePassphrase({
    required AppStrings strings,
    required String title,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => _PassphraseDialog(
        title: title,
        description: strings.backupPassphraseDesc,
        confirmMode: true,
        strings: strings,
      ),
    );
  }

  Future<String?> _promptDecryptPassphrase({
    required AppStrings strings,
    required String fileName,
  }) {
    return showDialog<String>(
      context: context,
      builder: (_) => _PassphraseDialog(
        title: strings.enterRestorePassphraseTitle,
        description: strings.enterRestorePassphraseDesc(fileName),
        confirmMode: false,
        strings: strings,
      ),
    );
  }

  Future<void> _createBackup() async {
    final strings = ref.read(appStringsProvider);
    final passphrase = await _promptCreatePassphrase(
      strings: strings,
      title: strings.backupPassphraseTitle,
    );
    if (!mounted || passphrase == null) return;

    setState(() => _isBackingUp = true);

    try {
      final service = ref.read(localBackupServiceProvider);
      final result = await service.createEncryptedBackup(
        passphrase: passphrase,
      );
      if (!mounted) return;

      await LocalBackupScheduler.instance.clearLastError();
      await _loadBackupStatus();
      if (!mounted) return;

      PulseToast.show(
        context,
        strings.backupCompleteMsg(result.fileName, result.recordCount),
        title: strings.backupCompleteTitle,
      );
    } catch (error, stackTrace) {
      debugPrint('Finance Pulse local backup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;

      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: strings.backupFailedTitle,
      );
    } finally {
      if (mounted) setState(() => _isBackingUp = false);
    }
  }

  Future<void> _openRestoreSheet() async {
    final strings = ref.read(appStringsProvider);
    await _loadBackupStatus();
    if (!mounted) return;

    if (_backupFiles.isEmpty) {
      PulseToast.show(
        context,
        strings.noBackupFilesFound,
        isError: true,
        title: strings.restoreBackup,
      );
      return;
    }

    final selected = await showModalBottomSheet<LocalBackupFileInfo>(
      context: context,
      backgroundColor: context.pulseTheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(context.pulseTheme.style.sheetRadius),
        ),
      ),
      builder: (sheetContext) => _BackupFilePickerSheet(
        files: _backupFiles,
        strings: strings,
        onDelete: (fileInfo) async {
          final confirmed = await showDialog<bool>(
            context: sheetContext,
            builder: (dialogContext) => AlertDialog(
              title: Text(strings.deleteBackupQuestion),
              content: Text(strings.deleteBackupConfirm(fileInfo.fileName)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(strings.cancel),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  style: TextButton.styleFrom(
                    foregroundColor: dialogContext.pulseTheme.expense,
                  ),
                  child: Text(strings.delete),
                ),
              ],
            ),
          );
          if (confirmed != true) return false;
          await ref
              .read(localBackupServiceProvider)
              .deleteBackupFile(fileInfo.file);
          await _loadBackupStatus();
          if (mounted) {
            PulseToast.show(
              context,
              strings.backupDeletedMsg,
              title: strings.delete,
            );
          }
          return true;
        },
      ),
    );

    if (!mounted || selected == null) return;

    final passphrase = await _promptDecryptPassphrase(
      strings: strings,
      fileName: selected.fileName,
    );
    if (!mounted || passphrase == null) return;

    setState(() => _isRestoring = true);
    try {
      final result = await ref
          .read(localBackupServiceProvider)
          .restoreFromBackup(file: selected.file, passphrase: passphrase);
      if (!mounted) return;

      PulseToast.show(
        context,
        strings.restoreCompleteMsg(result.recordCount),
        title: strings.restoreCompleteTitle,
      );
    } on BackupInvalidPassphraseException {
      if (!mounted) return;
      PulseToast.show(
        context,
        strings.invalidPassphraseMsg,
        isError: true,
        title: strings.restoreFailedTitle,
      );
    } on BackupCorruptedException {
      if (!mounted) return;
      PulseToast.show(
        context,
        strings.corruptedBackupMsg,
        isError: true,
        title: strings.restoreFailedTitle,
      );
    } catch (error, stackTrace) {
      debugPrint('Finance Pulse restore failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: strings.restoreFailedTitle,
      );
    } finally {
      if (mounted) setState(() => _isRestoring = false);
    }
  }

  Future<void> _configurePassphraseForAutoBackup() async {
    final strings = ref.read(appStringsProvider);
    final passphrase = await _promptCreatePassphrase(
      strings: strings,
      title: strings.setupAutoBackupPassphraseTitle,
    );
    if (!mounted || passphrase == null) return;

    try {
      await ref
          .read(localBackupServiceProvider)
          .configureAutoBackupPassphrase(passphrase);
      if (!mounted) return;
      setState(() => _hasAutoPassphrase = true);
      PulseToast.show(
        context,
        strings.passphraseUpdatedMsg,
        title: strings.passphraseUpdatedTitle,
      );
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: strings.backupFailedTitle,
      );
    }
  }

  Future<void> _setAutomaticBackup(bool enabled) async {
    final strings = ref.read(appStringsProvider);
    if (enabled && !_hasAutoPassphrase) {
      final passphrase = await _promptCreatePassphrase(
        strings: strings,
        title: strings.setupAutoBackupPassphraseTitle,
      );
      if (!mounted || passphrase == null) return;
      await ref
          .read(localBackupServiceProvider)
          .configureAutoBackupPassphrase(passphrase);
      if (!mounted) return;
      setState(() => _hasAutoPassphrase = true);
    }

    try {
      await LocalBackupScheduler.instance.configure(
        enabled: enabled,
        time: _backupTime,
      );
      if (!mounted) return;
      setState(() => _autoBackupEnabled = enabled);
      PulseToast.show(
        context,
        enabled
            ? strings.autoBackupEnabledMsg(_formatTime(_backupTime))
            : strings.autoBackupDisabledMsg,
        title: strings.backupScheduleUpdatedTitle,
      );
    } catch (error, stackTrace) {
      debugPrint('Updating Finance Pulse automatic backup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('UnsupportedError: ', ''),
        isError: true,
        title: strings.scheduleUpdateFailedTitle,
      );
    }
  }

  Future<void> _selectBackupTime() async {
    final strings = ref.read(appStringsProvider);
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: _backupTime,
      helpText: strings.chooseDailyBackupTime,
    );
    if (!mounted || selectedTime == null) return;

    try {
      await LocalBackupScheduler.instance.configure(
        enabled: _autoBackupEnabled,
        time: selectedTime,
      );
      if (!mounted) return;
      setState(() => _backupTime = selectedTime);
      PulseToast.show(
        context,
        strings.backupTimeUpdatedMsg(_formatTime(selectedTime)),
        title: strings.backupTimeUpdatedTitle,
      );
    } catch (error, stackTrace) {
      debugPrint('Updating Finance Pulse backup time failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('UnsupportedError: ', ''),
        isError: true,
        title: strings.scheduleUpdateFailedTitle,
      );
    }
  }

  Future<void> _showSecurityInfo(AppStrings strings) async {
    final folder = _backupFolderPath.isEmpty
        ? 'FinancePulseBackups'
        : _backupFolderPath;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.backupSecurityTitle),
        content: Text(strings.backupSecurityBody(folder)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.gotIt),
          ),
        ],
      ),
    );
  }

  String _formatTime(TimeOfDay value) {
    return '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.pulseTheme;
    final supportsAutomaticBackup =
        LocalBackupScheduler.instance.supportsAutomaticBackup;
    final busy = _isLoading || _isBackingUp || _isRestoring;

    final statusSummary = _lastBackupAt == null
        ? strings.noLocalBackupYet
        : strings.lastBackupLabel(strings.formatDateTime(_lastBackupAt!));

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: tokens.iconWellDecoration(
                    tintColor: tokens.primaryText,
                    softBackground: tokens.primarySurface,
                    radius: 12,
                  ),
                  child: Icon(
                    Icons.enhanced_encryption_outlined,
                    color: tokens.iconWellForeground(tokens.primaryText),
                    size: 19,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.localBackupTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: tokens.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _isLoading ? '…' : statusSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 11, color: tokens.muted),
                      ),
                    ],
                  ),
                ),
                if (!_isLoading && _backupFiles.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: tokens.primarySurface,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      '${_backupFiles.length}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: tokens.primaryText,
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: () => _showSecurityInfo(strings),
                  tooltip: strings.backupSecurityTitle,
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.info_outline_rounded,
                    color: tokens.muted,
                    size: 18,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: busy ? null : _createBackup,
                    icon: _isBackingUp
                        ? const SizedBox(
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.lock_outline_rounded, size: 16),
                    label: Text(
                      _isBackingUp
                          ? strings.creatingBackup
                          : strings.createBackupShort,
                      maxLines: 1,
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
                            width: 15,
                            height: 15,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.restore_rounded, size: 16),
                    label: Text(
                      _isRestoring
                          ? strings.restoringBackup
                          : strings.restoreShort,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Divider(height: 1, color: tokens.line),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                    strings.dailyBackupShort,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: tokens.ink,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (supportsAutomaticBackup && _autoBackupEnabled) ...[
                  InkWell(
                    onTap: busy ? null : _selectBackupTime,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: tokens.insetDecoration(radius: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.schedule_rounded,
                            size: 13,
                            color: tokens.primaryText,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatTime(_backupTime),
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: tokens.ink,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  if (_hasAutoPassphrase)
                    IconButton(
                      onPressed: busy
                          ? null
                          : _configurePassphraseForAutoBackup,
                      tooltip: strings.changePassphrase,
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        Icons.key_rounded,
                        size: 16,
                        color: tokens.muted,
                      ),
                    ),
                  const SizedBox(width: 4),
                ],
                Switch.adaptive(
                  value: _autoBackupEnabled,
                  onChanged: busy || !supportsAutomaticBackup
                      ? null
                      : _setAutomaticBackup,
                ),
              ],
            ),
            if (_lastAutoBackupError != null) ...[
              const SizedBox(height: 6),
              Text(
                strings.lastAutoBackupIssue(_lastAutoBackupError!),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  color: tokens.expense,
                  height: 1.35,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PassphraseDialog extends StatefulWidget {
  const _PassphraseDialog({
    required this.title,
    required this.description,
    required this.confirmMode,
    required this.strings,
  });

  final String title;
  final String description;
  final bool confirmMode;
  final AppStrings strings;

  @override
  State<_PassphraseDialog> createState() => _PassphraseDialogState();
}

class _PassphraseDialogState extends State<_PassphraseDialog> {
  final _formKey = GlobalKey<FormState>();
  final _passphraseController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscure = true;

  @override
  void dispose() {
    _passphraseController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      Navigator.of(context).pop(_passphraseController.text);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final tokens = context.pulseTheme;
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
                style: TextStyle(
                  fontSize: 12,
                  color: tokens.secondary,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _passphraseController,
                obscureText: _obscure,
                decoration: InputDecoration(
                  labelText: s.passphraseLabel,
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
                    return s.passphraseTooShort;
                  }
                  return null;
                },
              ),
              if (widget.confirmMode) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _confirmController,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: s.confirmPassphraseLabel,
                  ),
                  validator: (value) {
                    if (value != _passphraseController.text) {
                      return s.passphraseMismatch;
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
          child: Text(s.cancel),
        ),
        FilledButton(onPressed: _submit, child: Text(s.confirm)),
      ],
    );
  }
}

class _BackupFilePickerSheet extends StatefulWidget {
  const _BackupFilePickerSheet({
    required this.files,
    required this.strings,
    required this.onDelete,
  });

  final List<LocalBackupFileInfo> files;
  final AppStrings strings;
  final Future<bool> Function(LocalBackupFileInfo) onDelete;

  @override
  State<_BackupFilePickerSheet> createState() => _BackupFilePickerSheetState();
}

class _BackupFilePickerSheetState extends State<_BackupFilePickerSheet> {
  late List<LocalBackupFileInfo> _files;

  @override
  void initState() {
    super.initState();
    _files = List<LocalBackupFileInfo>.of(widget.files);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.strings;
    final tokens = context.pulseTheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.selectBackupToRestore, style: tokens.sectionTitleStyle),
            const SizedBox(height: 12),
            if (_files.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Center(
                  child: Text(
                    s.noBackupFilesFound,
                    style: TextStyle(color: tokens.muted),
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
                    return Container(
                      decoration: tokens.insetDecoration(radius: 14),
                      child: Material(
                        type: MaterialType.transparency,
                        borderRadius: BorderRadius.circular(14),
                        child: ListTile(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          leading: Container(
                            width: 40,
                            height: 40,
                            decoration: tokens.iconWellDecoration(
                              tintColor: tokens.primaryText,
                              softBackground: tokens.primarySurface,
                              radius: 12,
                            ),
                            child: Icon(
                              Icons.lock_outline_rounded,
                              color: tokens.iconWellForeground(
                                tokens.primaryText,
                              ),
                              size: 20,
                            ),
                          ),
                          title: Text(
                            item.fileName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: tokens.ink,
                            ),
                          ),
                          subtitle: Text(
                            '${s.formatDateTime(item.modifiedAt)} · ${FinanceFormatter.compactBytes(item.sizeBytes)}',
                            style: TextStyle(fontSize: 11, color: tokens.muted),
                          ),
                          trailing: IconButton(
                            tooltip: s.delete,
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
                            icon: Icon(
                              Icons.delete_outline_rounded,
                              size: 19,
                              color: tokens.expense,
                            ),
                          ),
                          onTap: () => Navigator.of(context).pop(item),
                        ),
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
