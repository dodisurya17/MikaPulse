import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/notifications/mika_reminder_notification_service.dart';
import '../../../../shared/widgets/pulse_toast.dart';

/// Adapter over [MikaReminderNotificationService] to keep notification
/// business logic intact while allowing deterministic widget testing.
class PulseNotificationSettingsAdapter {
  const PulseNotificationSettingsAdapter({
    required this.loadReminderStatus,
    required this.loadCornerStatus,
    required this.enableReminders,
    required this.disableReminders,
    required this.enableCornerNotifications,
    required this.disableCornerNotifications,
    required this.openNotificationSettings,
  });

  factory PulseNotificationSettingsAdapter.live() {
    final service = MikaReminderNotificationService.instance;
    return PulseNotificationSettingsAdapter(
      loadReminderStatus: service.loadStatus,
      loadCornerStatus: service.loadCornerStatus,
      enableReminders: service.enableReminders,
      disableReminders: service.disableReminders,
      enableCornerNotifications: service.enableCornerNotifications,
      disableCornerNotifications: service.disableCornerNotifications,
      openNotificationSettings: service.openNotificationSettings,
    );
  }

  final Future<MikaReminderStatus> Function() loadReminderStatus;
  final Future<MikaCornerNotificationStatus> Function() loadCornerStatus;
  final Future<bool> Function() enableReminders;
  final Future<void> Function() disableReminders;
  final Future<bool> Function() enableCornerNotifications;
  final Future<void> Function() disableCornerNotifications;
  final Future<void> Function() openNotificationSettings;
}

/// Compact unified notification settings card combining the master switch and
/// Mika PULSE's two existing notification categories (Finance reminders and
/// Notifikasi Mika's Corner), accurately reflecting Android OS permission state.
class PulseNotificationSettingsCard extends StatefulWidget {
  const PulseNotificationSettingsCard({super.key, this.adapter});

  final PulseNotificationSettingsAdapter? adapter;

  @override
  State<PulseNotificationSettingsCard> createState() =>
      _PulseNotificationSettingsCardState();
}

class _PulseNotificationSettingsCardState
    extends State<PulseNotificationSettingsCard>
    with WidgetsBindingObserver {
  late final PulseNotificationSettingsAdapter _adapter;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isSupported = true;
  bool _isReady = false;
  bool _remindersEnabled = false;
  bool _cornerEnabled = true;
  bool _notificationsAllowed = false;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
    _adapter = widget.adapter ?? PulseNotificationSettingsAdapter.live();
    WidgetsBinding.instance.addObserver(this);
    _loadStatus();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadStatus();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _loadStatus() async {
    try {
      final results = await Future.wait<Object>([
        _adapter.loadReminderStatus(),
        _adapter.loadCornerStatus(),
      ]);
      if (!mounted) return;

      final reminder = results[0] as MikaReminderStatus;
      final corner = results[1] as MikaCornerNotificationStatus;
      final allowed =
          reminder.notificationsAllowed && corner.notificationsAllowed;

      setState(() {
        _isSupported = reminder.isSupported || corner.isSupported;
        _isReady = reminder.isReady && corner.isReady;
        _remindersEnabled = reminder.isEnabled;
        _cornerEnabled = corner.isEnabled;
        _notificationsAllowed = allowed;
        if (allowed) {
          _permissionDenied = false;
        } else if (reminder.isEnabled || corner.isEnabled) {
          _permissionDenied = true;
        }
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Loading PULSE notification status failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _isReady = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleMasterToggle(bool enabled) async {
    setState(() => _isSaving = true);
    try {
      if (enabled) {
        final reminderOk = await _adapter.enableReminders();
        final cornerOk = await _adapter.enableCornerNotifications();
        if ((!reminderOk || !cornerOk) && mounted) {
          _permissionDenied = true;
          PulseToast.show(
            context,
            'Allow notifications in Android settings.',
            isError: true,
            title: 'Notifications blocked',
          );
        } else {
          _permissionDenied = false;
        }
      } else {
        await _adapter.disableReminders();
        await _adapter.disableCornerNotifications();
        _permissionDenied = false;
      }
    } catch (error) {
      if (mounted) {
        PulseToast.show(
          context,
          error.toString().replaceFirst('Exception: ', ''),
          isError: true,
          title: 'Notification update failed',
        );
      }
    }
    await _loadStatus();
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _handleRemindersToggle(bool enabled) async {
    setState(() => _isSaving = true);
    try {
      if (enabled) {
        final ok = await _adapter.enableReminders();
        if (!ok && mounted) {
          _permissionDenied = true;
          PulseToast.show(
            context,
            'Allow notifications in Android settings.',
            isError: true,
            title: 'Notifications blocked',
          );
        }
      } else {
        await _adapter.disableReminders();
      }
    } catch (error) {
      if (mounted) {
        PulseToast.show(
          context,
          error.toString().replaceFirst('Exception: ', ''),
          isError: true,
          title: 'Notification update failed',
        );
      }
    }
    await _loadStatus();
    if (mounted) setState(() => _isSaving = false);
  }

  Future<void> _handleCornerToggle(bool enabled) async {
    setState(() => _isSaving = true);
    try {
      if (enabled) {
        final ok = await _adapter.enableCornerNotifications();
        if (!ok && mounted) {
          _permissionDenied = true;
          PulseToast.show(
            context,
            'Allow notifications in Android settings.',
            isError: true,
            title: 'Notifications blocked',
          );
        }
      } else {
        await _adapter.disableCornerNotifications();
      }
    } catch (error) {
      if (mounted) {
        PulseToast.show(
          context,
          error.toString().replaceFirst('Exception: ', ''),
          isError: true,
          title: 'Notification update failed',
        );
      }
    }
    await _loadStatus();
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final canToggle = !_isLoading && !_isSaving && _isSupported && _isReady;
    final anyLocalEnabled = _remindersEnabled || _cornerEnabled;
    final osBlocked =
        _isSupported &&
        _isReady &&
        !_notificationsAllowed &&
        (anyLocalEnabled || _permissionDenied);
    final masterActive = _notificationsAllowed && anyLocalEnabled;

    final String? statusLine = !_isSupported
        ? 'Android only'
        : !_isReady && !_isLoading
        ? 'Restart app to enable'
        : osBlocked
        ? 'Blocked in system settings'
        : null;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: tokens.raisedDecoration(
        radius: AppTheme.radiusCard,
        accentEdgeColor: tokens.styleId == PulseInterfaceStyleId.flatDesign
            ? (osBlocked ? tokens.warning : tokens.primary)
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
                    fill: osBlocked
                        ? tokens.warningSurface
                        : tokens.primarySurface,
                    accentColor: osBlocked ? tokens.warning : tokens.primary,
                    radius: tokens.dynamicControlRadius,
                  ),
                  child: Icon(
                    osBlocked
                        ? Icons.notifications_off_outlined
                        : Icons.notifications_outlined,
                    color: tokens.iconWellForeground(
                      osBlocked ? tokens.warning : tokens.primaryText,
                    ),
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Notifications',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: tokens.ink,
                        ),
                      ),
                      if (statusLine != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          statusLine,
                          style: TextStyle(
                            fontSize: 11,
                            color: osBlocked ? tokens.warning : tokens.muted,
                            fontWeight: osBlocked
                                ? FontWeight.w500
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                if (_isLoading || _isSaving)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Switch.adaptive(
                    key: const ValueKey('notifications-master-switch'),
                    value: masterActive,
                    onChanged: canToggle ? _handleMasterToggle : null,
                  ),
              ],
            ),
            if (osBlocked) ...[
              const SizedBox(height: 10),
              Container(
                key: const ValueKey('notifications-os-blocked-banner'),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: tokens.warningSurface,
                  borderRadius: BorderRadius.circular(
                    tokens.dynamicControlRadius,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 17,
                      color: tokens.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'System notifications are off',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                          color: tokens.warning,
                        ),
                      ),
                    ),
                    TextButton(
                      key: const ValueKey('notifications-open-settings-button'),
                      onPressed: _adapter.openNotificationSettings,
                      style: TextButton.styleFrom(
                        minimumSize: const Size(0, 28),
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        visualDensity: VisualDensity.compact,
                      ),
                      child: const Text('Settings'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Divider(height: 1, color: tokens.line),
            const SizedBox(height: 6),
            _NotificationRow(
              switchKey: const ValueKey('notifications-reminders-switch'),
              icon: Icons.notifications_active_outlined,
              label: 'Finance reminders',
              meta: '07:00 · 15:00 · 23:00',
              value: _remindersEnabled && _notificationsAllowed,
              enabled: canToggle,
              onChanged: _handleRemindersToggle,
            ),
            _NotificationRow(
              switchKey: const ValueKey('notifications-mika-corner-switch'),
              icon: Icons.auto_awesome_rounded,
              label: "Notifikasi Mika's Corner",
              meta: '08:00–21:00',
              value: _cornerEnabled && _notificationsAllowed,
              enabled: canToggle,
              onChanged: _handleCornerToggle,
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.switchKey,
    required this.icon,
    required this.label,
    required this.meta,
    required this.value,
    required this.enabled,
    required this.onChanged,
  });

  final Key switchKey;
  final IconData icon;
  final String label;
  final String meta;
  final bool value;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            icon,
            size: 18,
            color: value ? tokens.primaryText : tokens.muted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: tokens.ink,
                  ),
                ),
                Text(
                  meta,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 10, color: tokens.muted),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            key: switchKey,
            value: value,
            onChanged: enabled ? onChanged : null,
          ),
        ],
      ),
    );
  }
}
