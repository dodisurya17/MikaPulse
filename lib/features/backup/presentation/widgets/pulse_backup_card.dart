import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../application/pulse_backup_scheduler.dart';
import '../../application/pulse_backup_service.dart';

class PulseBackupCard extends ConsumerStatefulWidget {
  const PulseBackupCard({super.key});

  @override
  ConsumerState<PulseBackupCard> createState() => _PulseBackupCardState();
}

class _PulseBackupCardState extends ConsumerState<PulseBackupCard> {
  bool _isLoading = true;
  bool _isBackingUp = false;
  bool _isChangingAccount = false;
  bool _autoBackupEnabled = false;
  String? _lastAccountEmail;
  String? _lastAutoBackupError;
  DateTime? _lastBackupAt;
  TimeOfDay _backupTime = const TimeOfDay(hour: 2, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadBackupStatus();
  }

  Future<void> _loadBackupStatus() async {
    try {
      final service = ref.read(pulseBackupServiceProvider);
      final scheduler = PulseBackupScheduler.instance;
      final results = await Future.wait<Object?>([
        service.getLastAccountEmail(),
        service.getLastBackupAt(),
        scheduler.getSettings(),
        scheduler.getLastError(),
      ]);
      if (!mounted) return;

      final schedule = results[2] as PulseBackupScheduleSettings;
      setState(() {
        _lastAccountEmail = results[0] as String?;
        _lastBackupAt = results[1] as DateTime?;
        _autoBackupEnabled = schedule.enabled;
        _backupTime = schedule.time;
        _lastAutoBackupError = results[3] as String?;
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Loading PULSE backup status failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  Future<void> _createBackup() async {
    setState(() => _isBackingUp = true);

    try {
      final result = await ref.read(pulseBackupServiceProvider).createBackup();
      if (!mounted) return;

      await PulseBackupScheduler.instance.clearLastError();
      if (!mounted) return;
      setState(() {
        _lastAccountEmail = result.accountEmail;
        _lastBackupAt = result.createdAt;
        _lastAutoBackupError = null;
      });

      PulseToast.show(
        context,
        '${result.fileName} ${result.updatedExistingFile ? 'was updated' : 'was created'} '
        'in My Drive / PULSE Backups. ${result.recordCount} records included.',
        title: 'Backup complete',
      );
    } catch (error, stackTrace) {
      debugPrint('PULSE Google Drive backup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;

      final message = error
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('Bad state: ', '');
      PulseToast.show(context, message, isError: true, title: 'Backup failed');
      await _loadBackupStatus();
    } finally {
      if (mounted) setState(() => _isBackingUp = false);
    }
  }

  Future<void> _changeAccount() async {
    final currentEmail = _lastAccountEmail;
    if (currentEmail == null || _isChangingAccount || _isBackingUp) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Change Google account?'),
        content: Text(
          'PULSE will connect a different Google account. Your existing '
          'backup in $currentEmail will remain in that account. The next '
          'backup will be created or updated in the new account.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Continue'),
          ),
        ],
      ),
    );

    if (!mounted || confirmed != true) return;
    setState(() => _isChangingAccount = true);

    try {
      final newEmail = await ref
          .read(pulseBackupServiceProvider)
          .changeAccount();
      if (!mounted) return;

      await PulseBackupScheduler.instance.clearLastError();
      await _loadBackupStatus();
      if (!mounted) return;

      PulseToast.show(
        context,
        'PULSE is now linked to $newEmail. Your previous backup remains in the old Google account.',
        title: 'Google account changed',
      );
    } catch (error, stackTrace) {
      debugPrint('Changing PULSE backup account failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;

      final message = error
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('Bad state: ', '');
      PulseToast.show(
        context,
        message,
        isError: true,
        title: 'Account change failed',
      );
      await _loadBackupStatus();
    } finally {
      if (mounted) setState(() => _isChangingAccount = false);
    }
  }

  Future<void> _showBackupSecurityInfo() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Backup security'),
        content: const Text(
          'PULSE backups are stored as unencrypted JSON. Anyone who can access '
          'the backup file in Google Drive may be able to read its contents. '
          'Keep your Google account secure.',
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

  Future<void> _setAutomaticBackup(bool enabled) async {
    if (enabled && _lastAccountEmail == null) {
      PulseToast.show(
        context,
        'Create your first backup and link a Google account before enabling automatic backup.',
        isError: true,
        title: 'Link Google account first',
      );
      return;
    }

    try {
      await PulseBackupScheduler.instance.configure(
        enabled: enabled,
        time: _backupTime,
      );
      if (!mounted) return;
      setState(() => _autoBackupEnabled = enabled);
      PulseToast.show(
        context,
        enabled
            ? 'Automatic backup is scheduled daily at ${_formatTime(_backupTime)}.'
            : 'Automatic backup has been turned off.',
        title: 'Backup schedule updated',
      );
    } catch (error, stackTrace) {
      debugPrint('Updating PULSE automatic backup failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('UnsupportedError: ', ''),
        isError: true,
        title: 'Schedule update failed',
      );
    }
  }

  Future<void> _selectBackupTime() async {
    final selectedTime = await showTimePicker(
      context: context,
      initialTime: _backupTime,
      helpText: 'Choose daily backup time',
    );
    if (!mounted || selectedTime == null) return;

    try {
      await PulseBackupScheduler.instance.configure(
        enabled: _autoBackupEnabled,
        time: selectedTime,
      );
      if (!mounted) return;
      setState(() => _backupTime = selectedTime);
      PulseToast.show(
        context,
        'Daily backup time set to ${_formatTime(selectedTime)}.',
        title: 'Backup time updated',
      );
    } catch (error, stackTrace) {
      debugPrint('Updating PULSE backup time failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('UnsupportedError: ', ''),
        isError: true,
        title: 'Schedule update failed',
      );
    }
  }

  String _formatDateTime(DateTime value) {
    String twoDigits(int number) => number.toString().padLeft(2, '0');
    return '${twoDigits(value.day)}/${twoDigits(value.month)}/${value.year} '
        '${twoDigits(value.hour)}:${twoDigits(value.minute)}';
  }

  String _formatTime(TimeOfDay value) {
    return '${value.hour.toString().padLeft(2, '0')}:'
        '${value.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final supportsAutomaticBackup =
        PulseBackupScheduler.instance.supportsAutomaticBackup;
    final accountSubtitle = _lastAccountEmail == null
        ? 'Google Drive · Account not linked'
        : 'Linked account: $_lastAccountEmail';
    final automaticBackupSubtitle = !supportsAutomaticBackup
        ? 'Automatic scheduling is available on Android only.'
        : _lastAccountEmail == null
        ? 'Link a Google account with your first backup.'
        : _autoBackupEnabled
        ? 'Runs every day around ${_formatTime(_backupTime)}.'
        : 'Automatically back up your data once a day.';

    return Material(
      type: MaterialType.transparency,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: AppTheme.raisedDecoration(radius: AppTheme.radiusCard),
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
                    Icons.cloud_upload_outlined,
                    color: AppTheme.primary,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'PULSE Cloud Backup',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        accountSubtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 10,
                          color: AppTheme.muted,
                        ),
                      ),
                      if (_lastAccountEmail != null) ...[
                        const SizedBox(height: 2),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed:
                                _isLoading || _isBackingUp || _isChangingAccount
                                ? null
                                : _changeAccount,
                            style: TextButton.styleFrom(
                              minimumSize: const Size(0, 28),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              visualDensity: VisualDensity.compact,
                            ),
                            icon: _isChangingAccount
                                ? const SizedBox(
                                    width: 13,
                                    height: 13,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 1.8,
                                    ),
                                  )
                                : const Icon(
                                    Icons.swap_horiz_rounded,
                                    size: 15,
                                  ),
                            label: Text(
                              _isChangingAccount
                                  ? 'Changing account...'
                                  : 'Change account',
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _showBackupSecurityInfo,
                  tooltip: 'Backup security information',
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
            else if (_lastBackupAt == null)
              const Text(
                'No backup has been created from this device yet.',
                style: TextStyle(fontSize: 11, color: AppTheme.muted),
              )
            else
              Text(
                'Last backup: ${_formatDateTime(_lastBackupAt!)}',
                style: const TextStyle(fontSize: 11, color: AppTheme.muted),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isBackingUp || _isChangingAccount || _isLoading
                    ? null
                    : _createBackup,
                icon: _isBackingUp
                    ? const SizedBox(
                        width: 17,
                        height: 17,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.cloud_upload_outlined, size: 18),
                label: Text(
                  _isBackingUp ? 'Creating backup...' : 'Back Up Now',
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 8),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: const Text(
                'Automatic daily backup',
                style: TextStyle(
                  color: AppTheme.ink,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                automaticBackupSubtitle,
                style: const TextStyle(
                  color: AppTheme.muted,
                  fontSize: 10,
                  height: 1.35,
                ),
              ),
              value: _autoBackupEnabled,
              onChanged:
                  _isLoading ||
                      _isBackingUp ||
                      _isChangingAccount ||
                      _lastAccountEmail == null ||
                      !supportsAutomaticBackup
                  ? null
                  : _setAutomaticBackup,
            ),
            Padding(
              padding: const EdgeInsets.only(top: 2, bottom: 8),
              child: OutlinedButton.icon(
                onPressed:
                    _isLoading ||
                        _isBackingUp ||
                        _isChangingAccount ||
                        _lastAccountEmail == null ||
                        !supportsAutomaticBackup
                    ? null
                    : _selectBackupTime,
                icon: const Icon(Icons.schedule_rounded, size: 17),
                label: Text('Daily backup time · ${_formatTime(_backupTime)}'),
              ),
            ),
            if (_lastAutoBackupError != null) ...[
              const SizedBox(height: 8),
              Text(
                'Last automatic backup issue: $_lastAutoBackupError',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.redAccent,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
