import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../application/pulse_backup_scheduler.dart';
import '../../application/pulse_backup_service.dart';

/// Compact Cloud Backup & Automatic Daily Backup card.
///
/// Reflects the real Google Drive authorization health (rather than assuming
/// health from a cached email address) and displays concise, user-safe errors.
class PulseBackupCard extends ConsumerStatefulWidget {
  const PulseBackupCard({super.key, this.scheduler});

  final PulseBackupScheduler? scheduler;

  @override
  ConsumerState<PulseBackupCard> createState() => _PulseBackupCardState();
}

class _PulseBackupCardState extends ConsumerState<PulseBackupCard>
    with WidgetsBindingObserver {
  bool _isLoading = true;
  bool _isBackingUp = false;
  bool _isChangingAccount = false;
  bool _autoBackupEnabled = false;
  String? _lastAccountEmail;
  String? _lastAutoBackupError;
  PulseCloudBackupStatus _cloudStatus = PulseCloudBackupStatus.disconnected;
  DateTime? _lastBackupAt;
  DateTime? _lastAttemptAt;
  TimeOfDay _backupTime = const TimeOfDay(hour: 2, minute: 0);

  PulseBackupScheduler get _scheduler =>
      widget.scheduler ?? PulseBackupScheduler.instance;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadBackupStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && !_isBackingUp) {
      _loadBackupStatus();
    }
  }

  Future<void> _loadBackupStatus() async {
    try {
      final service = ref.read(pulseBackupServiceProvider);
      final results = await Future.wait<Object?>([
        service.getBackupState(),
        _scheduler.getSettings(),
        _scheduler.getLastError(),
      ]);
      if (!mounted) return;

      final state = results[0] as PulseCloudBackupState;
      final schedule = results[1] as PulseBackupScheduleSettings;
      final schedulerError = results[2] as String?;

      final effectiveError = state.lastErrorMessage ?? schedulerError;
      var status = state.status;
      if (status == PulseCloudBackupStatus.connected &&
          effectiveError != null &&
          effectiveError.isNotEmpty) {
        final classified = PulseBackupException.sanitizeStoredError(
          storedCode: null,
          storedMessage: effectiveError,
        );
        if (classified.code == PulseBackupErrorCode.reconnectionRequired ||
            classified.code == PulseBackupErrorCode.drivePermissionDenied) {
          status = PulseCloudBackupStatus.reconnectionRequired;
        } else if (classified.code == PulseBackupErrorCode.networkUnavailable) {
          status = PulseCloudBackupStatus.waitingForNetwork;
        } else {
          status = PulseCloudBackupStatus.failed;
        }
      }

      setState(() {
        _lastAccountEmail = state.accountEmail;
        _lastBackupAt = state.lastBackupAt;
        _lastAttemptAt = state.lastAttemptAt;
        _autoBackupEnabled = schedule.enabled;
        _backupTime = schedule.time;
        _lastAutoBackupError = effectiveError;
        _cloudStatus = status;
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
        _lastAttemptAt = result.createdAt;
        _lastAutoBackupError = null;
        _cloudStatus = PulseCloudBackupStatus.connected;
      });

      PulseToast.show(
        context,
        '${result.fileName} ${result.updatedExistingFile ? 'updated' : 'created'} '
        '(${result.recordCount} records).',
        title: 'Backup complete',
      );
    } catch (error) {
      final classified = PulseBackupException.classify(error);
      debugPrint('PULSE Google Drive backup failed: ${classified.code}');
      if (!mounted) return;

      PulseToast.show(
        context,
        classified.userMessage,
        isError: true,
        title: 'Backup failed',
      );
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
    } catch (error) {
      final classified = PulseBackupException.classify(error);
      debugPrint('Changing PULSE backup account failed: ${classified.code}');
      if (!mounted) return;

      PulseToast.show(
        context,
        classified.userMessage,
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
    } catch (error) {
      debugPrint(
        'Updating PULSE automatic backup failed: ${error.runtimeType}',
      );
      if (!mounted) return;
      PulseToast.show(
        context,
        error is UnsupportedError
            ? (error.message ?? 'Automatic backup is not supported.')
            : 'Could not update schedule. Try again.',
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
    } catch (error) {
      debugPrint('Updating PULSE backup time failed: ${error.runtimeType}');
      if (!mounted) return;
      PulseToast.show(
        context,
        'Could not update backup time. Try again.',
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
    final hasAccount = _lastAccountEmail != null;
    final isBusy = _isLoading || _isBackingUp || _isChangingAccount;
    final effectiveStatus = _isBackingUp
        ? PulseCloudBackupStatus.backingUp
        : _cloudStatus;
    final needsReconnect =
        effectiveStatus == PulseCloudBackupStatus.reconnectionRequired;
    final isHealthy = effectiveStatus == PulseCloudBackupStatus.connected;
    final canSchedule = !isBusy && hasAccount && supportsAutomaticBackup;

    final Color iconAccent = switch (effectiveStatus) {
      PulseCloudBackupStatus.connected => tokens.income,
      PulseCloudBackupStatus.reconnectionRequired ||
      PulseCloudBackupStatus.waitingForNetwork => tokens.warning,
      PulseCloudBackupStatus.failed => tokens.error,
      PulseCloudBackupStatus.backingUp ||
      PulseCloudBackupStatus.disconnected => tokens.primary,
    };
    final Color iconSurface = switch (effectiveStatus) {
      PulseCloudBackupStatus.connected => tokens.incomeSurface,
      PulseCloudBackupStatus.reconnectionRequired ||
      PulseCloudBackupStatus.waitingForNetwork => tokens.warningSurface,
      PulseCloudBackupStatus.failed => tokens.expenseSurface,
      PulseCloudBackupStatus.backingUp ||
      PulseCloudBackupStatus.disconnected => tokens.primarySurface,
    };
    final IconData statusIcon = switch (effectiveStatus) {
      PulseCloudBackupStatus.connected => Icons.cloud_done_outlined,
      PulseCloudBackupStatus.reconnectionRequired => Icons.sync_problem_rounded,
      PulseCloudBackupStatus.waitingForNetwork => Icons.cloud_queue_rounded,
      PulseCloudBackupStatus.failed => Icons.cloud_off_rounded,
      PulseCloudBackupStatus.backingUp => Icons.cloud_sync_outlined,
      PulseCloudBackupStatus.disconnected => Icons.cloud_off_outlined,
    };

    final String primaryActionLabel = _isBackingUp
        ? 'Backing up...'
        : !hasAccount
        ? 'Connect Google Drive'
        : needsReconnect
        ? 'Reconnect Google Drive'
        : 'Back up now';

    final IconData primaryActionIcon = !hasAccount
        ? Icons.add_to_drive_rounded
        : needsReconnect
        ? Icons.refresh_rounded
        : Icons.cloud_upload_outlined;

    final bool showSeparateAttempt =
        _lastAttemptAt != null &&
        _lastAutoBackupError != null &&
        (_lastBackupAt == null || _lastAttemptAt!.isAfter(_lastBackupAt!));

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusCard,
        emphasize: tokens.style.usesBentoFraming && isHealthy,
        accentEdgeColor: tokens.styleId == PulseInterfaceStyleId.flatDesign
            ? iconAccent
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
                    fill: iconSurface,
                    accentColor: iconAccent,
                    radius: tokens.dynamicControlRadius,
                  ),
                  child: Icon(
                    statusIcon,
                    color: tokens.iconWellForeground(iconAccent),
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
                          _CloudStatusBadge(
                            status: effectiveStatus,
                            tokens: tokens,
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      if (hasAccount)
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
            ] else if (hasAccount) ...[
              const SizedBox(height: 10),
              Text(
                _lastBackupAt == null
                    ? 'No backup yet'
                    : 'Last backup · ${_formatDateTime(_lastBackupAt!)}',
                style: TextStyle(fontSize: 11, color: tokens.muted),
              ),
              if (showSeparateAttempt) ...[
                const SizedBox(height: 2),
                Text(
                  'Last attempt · ${_formatDateTime(_lastAttemptAt!)}',
                  style: TextStyle(fontSize: 10.5, color: tokens.muted),
                ),
              ],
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
                    : Icon(primaryActionIcon, size: 18),
                label: Text(primaryActionLabel),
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
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    needsReconnect
                        ? Icons.warning_amber_rounded
                        : Icons.error_outline_rounded,
                    size: 15,
                    color: needsReconnect ? tokens.warning : tokens.error,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      _lastAutoBackupError!,
                      key: const ValueKey('cloud-backup-error-text'),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                        color: needsReconnect ? tokens.warning : tokens.error,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CloudStatusBadge extends StatelessWidget {
  const _CloudStatusBadge({required this.status, required this.tokens});

  final PulseCloudBackupStatus status;
  final PulseThemeTokens tokens;

  @override
  Widget build(BuildContext context) {
    final (String label, Color bg, Color fg) = switch (status) {
      PulseCloudBackupStatus.connected => (
        'Connected',
        tokens.incomeSurface,
        tokens.income,
      ),
      PulseCloudBackupStatus.backingUp => (
        'Backing up',
        tokens.primarySurface,
        tokens.primaryText,
      ),
      PulseCloudBackupStatus.reconnectionRequired => (
        'Reconnect needed',
        tokens.warningSurface,
        tokens.warning,
      ),
      PulseCloudBackupStatus.waitingForNetwork => (
        'Waiting for network',
        tokens.warningSurface,
        tokens.warning,
      ),
      PulseCloudBackupStatus.failed => (
        'Backup failed',
        tokens.expenseSurface,
        tokens.error,
      ),
      PulseCloudBackupStatus.disconnected => (
        'Offline',
        tokens.neutralSurface,
        tokens.neutral,
      ),
    };

    return Container(
      key: const ValueKey('cloud-backup-status-badge'),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }
}
