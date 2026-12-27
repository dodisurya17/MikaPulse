import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../application/pulse_backup_scheduler.dart';
import '../../application/pulse_backup_service.dart';

/// Compact Cloud Backup & Automatic Daily Backup card.
///
/// Preserves all existing Google Drive linking, overwrite, format, and Android
/// WorkManager scheduling behavior with a simplified UI.
class PulseBackupCard extends ConsumerStatefulWidget {
  const PulseBackupCard({super.key, this.scheduler});

  final PulseBackupScheduler? scheduler;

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

  PulseBackupScheduler get _scheduler =>
      widget.scheduler ?? PulseBackupScheduler.instance;

  @override
  void initState() {
    super.initState();
    _loadBackupStatus();
  }

  Future<void> _loadBackupStatus() async {
    try {
      final service = ref.read(pulseBackupServiceProvider);
      final results = await Future.wait<Object?>([
        service.getLastAccountEmail(),
        service.getLastBackupAt(),
        _scheduler.getSettings(),
        _scheduler.getLastError(),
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

      await _scheduler.clearLastError();
      if (!mounted) return;
      setState(() {
        _lastAccountEmail = result.accountEmail;
        _lastBackupAt = result.createdAt;
        _lastAutoBackupError = null;
      });

      PulseToast.show(
        context,
        '${result.fileName} ${result.updatedExistingFile ? 'updated' : 'created'} '
        '(${result.recordCount} records).',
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
          'Existing backups remain in $currentEmail. Future backups will use the new account.',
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

      await _scheduler.clearLastError();
      await _loadBackupStatus();
      if (!mounted) return;

      PulseToast.show(
        context,
        'Connected to $newEmail.',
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
        title: const Text('Cloud backup'),
        content: const Text(
          'Saved as PULSE_Backup.json in Google Drive / PULSE Backups. '
          'Files are unencrypted JSON—keep your Google account secure.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _setAutomaticBackup(bool enabled) async {
    if (enabled && _lastAccountEmail == null) {
      PulseToast.show(
        context,
        'Connect Google Drive first.',
        isError: true,
        title: 'Google account required',
      );
      return;
    }

    try {
      await _scheduler.configure(enabled: enabled, time: _backupTime);
      if (!mounted) return;
      setState(() => _autoBackupEnabled = enabled);
      PulseToast.show(
        context,
        enabled
            ? 'Daily backup set for ${_formatTime(_backupTime)}.'
            : 'Daily backup turned off.',
        title: 'Schedule updated',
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
      helpText: 'Daily backup time',
    );
    if (!mounted || selectedTime == null) return;

    try {
      await _scheduler.configure(
        enabled: _autoBackupEnabled,
        time: selectedTime,
      );
      if (!mounted) return;
      setState(() => _backupTime = selectedTime);
      PulseToast.show(
        context,
        'Daily backup time set to ${_formatTime(selectedTime)}.',
        title: 'Schedule updated',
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
    final tokens = context.pulseTheme;
    final supportsAutomaticBackup = _scheduler.supportsAutomaticBackup;
    final isConnected = _lastAccountEmail != null;
    final isBusy = _isLoading || _isBackingUp || _isChangingAccount;
    final canSchedule = !isBusy && isConnected && supportsAutomaticBackup;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusCard,
        emphasize: tokens.style.usesBentoFraming && isConnected,
        accentEdgeColor: tokens.styleId == PulseInterfaceStyleId.flatDesign
            ? (isConnected ? tokens.income : tokens.primary)
            : null,
      ),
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
                    fill: isConnected
                        ? tokens.incomeSurface
                        : tokens.primarySurface,
                    accentColor: isConnected ? tokens.income : tokens.primary,
                    radius: tokens.dynamicControlRadius,
                  ),
                  child: Icon(
                    isConnected
                        ? Icons.cloud_done_outlined
                        : Icons.cloud_off_outlined,
                    color: tokens.iconWellForeground(
                      isConnected ? tokens.income : tokens.primaryText,
                    ),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              'Cloud Backup',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: tokens.ink,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          _ConnectionBadge(
                            connected: isConnected,
                            tokens: tokens,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      if (isConnected)
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                _lastAccountEmail!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11,
                                  color: tokens.muted,
                                ),
                              ),
                            ),
                            const SizedBox(width: 4),
                            GestureDetector(
                              onTap: isBusy ? null : _changeAccount,
                              child: Text(
                                _isChangingAccount ? 'Changing...' : 'Change',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: isBusy
                                      ? tokens.muted
                                      : tokens.primaryText,
                                ),
                              ),
                            ),
                          ],
                        )
                      else
                        Text(
                          'Not connected',
                          style: TextStyle(fontSize: 11, color: tokens.muted),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: _showBackupSecurityInfo,
                  tooltip: 'Cloud backup info',
                  visualDensity: VisualDensity.compact,
                  icon: Icon(
                    Icons.info_outline_rounded,
                    color: tokens.muted,
                    size: 18,
                  ),
                ),
              ],
            ),
            if (_isLoading) ...[
              const SizedBox(height: 12),
              const LinearProgressIndicator(minHeight: 2),
            ] else if (isConnected) ...[
              const SizedBox(height: 10),
              Text(
                _lastBackupAt == null
                    ? 'No backup yet'
                    : 'Last backup · ${_formatDateTime(_lastBackupAt!)}',
                style: TextStyle(fontSize: 11, color: tokens.muted),
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('cloud-backup-primary-action'),
                onPressed: isBusy ? null : _createBackup,
                icon: _isBackingUp
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(
                        isConnected
                            ? Icons.cloud_upload_outlined
                            : Icons.add_to_drive_rounded,
                        size: 18,
                      ),
                label: Text(
                  _isBackingUp
                      ? 'Backing up...'
                      : isConnected
                      ? 'Back up now'
                      : 'Connect Google Drive',
                ),
              ),
            ),
            const SizedBox(height: 14),
            Divider(height: 1, color: tokens.line),
            const SizedBox(height: 10),
            Row(
              children: [
                Icon(
                  Icons.schedule_rounded,
                  size: 18,
                  color: canSchedule ? tokens.primaryText : tokens.muted,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Daily backup',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: tokens.ink,
                    ),
                  ),
                ),
                if (_autoBackupEnabled && supportsAutomaticBackup) ...[
                  InkWell(
                    key: const ValueKey('daily-backup-time-chip'),
                    onTap: canSchedule ? _selectBackupTime : null,
                    borderRadius: BorderRadius.circular(8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.primarySurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        _formatTime(_backupTime),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: tokens.primaryText,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                Switch.adaptive(
                  key: const ValueKey('daily-backup-switch'),
                  value: _autoBackupEnabled,
                  onChanged: canSchedule ? _setAutomaticBackup : null,
                ),
              ],
            ),
            if (_lastAutoBackupError != null) ...[
              const SizedBox(height: 6),
              Text(
                _lastAutoBackupError!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 11, color: tokens.error),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ConnectionBadge extends StatelessWidget {
  const _ConnectionBadge({required this.connected, required this.tokens});

  final bool connected;
  final PulseThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    final bg = connected ? tokens.incomeSurface : tokens.neutralSurface;
    final fg = connected ? tokens.income : tokens.neutral;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        connected ? 'Connected' : 'Offline',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
