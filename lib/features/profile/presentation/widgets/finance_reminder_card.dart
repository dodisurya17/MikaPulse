import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/notifications/finance_reminder_notification_service.dart';
import '../../../../shared/widgets/pulse_toast.dart';

/// Compact, theme-aware Finance Pulse reminder control.
class FinanceReminderCard extends ConsumerStatefulWidget {
  const FinanceReminderCard({super.key});

  @override
  ConsumerState<FinanceReminderCard> createState() =>
      _FinanceReminderCardState();
}

class _FinanceReminderCardState extends ConsumerState<FinanceReminderCard>
    with WidgetsBindingObserver {
  final FinanceReminderNotificationService _service =
      FinanceReminderNotificationService.instance;

  bool _isLoading = true;
  bool _isSaving = false;
  bool _isSupported = true;
  bool _isReady = false;
  bool _isEnabled = false;
  bool _notificationsAllowed = false;
  bool _permissionDenied = false;

  @override
  void initState() {
    super.initState();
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
      final status = await _service.loadStatus();
      if (!mounted) return;
      setState(() {
        _isSupported = status.isSupported;
        _isReady = status.isReady;
        _isEnabled = status.isEnabled;
        _notificationsAllowed = status.notificationsAllowed;
        if (status.notificationsAllowed) {
          _permissionDenied = false;
        } else if (status.isEnabled) {
          _permissionDenied = true;
        }
        _isLoading = false;
      });
    } catch (error, stackTrace) {
      debugPrint('Loading Finance Pulse reminder status failed: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) return;
      setState(() {
        _isReady = false;
        _isLoading = false;
      });
    }
  }

  Future<void> _handleToggle(bool enabled) async {
    final strings = ref.read(appStringsProvider);
    final language = ref.read(appLanguageProvider);
    setState(() => _isSaving = true);

    try {
      if (enabled) {
        final success = await _service.enableReminders(language: language);
        if (!success) {
          _permissionDenied = true;
          if (mounted) {
            PulseToast.show(
              context,
              strings.notifPermissionNeededMsg,
              isError: true,
              title: strings.notifDisabledTitle,
            );
          }
        } else {
          _permissionDenied = false;
        }
      } else {
        await _service.disableReminders();
        _permissionDenied = false;
      }
    } catch (error) {
      _permissionDenied = enabled;
      if (mounted) {
        PulseToast.show(
          context,
          error.toString().replaceFirst('Exception: ', ''),
          isError: true,
          title: strings.reminderUpdateFailedTitle,
        );
      }
    }

    await _loadStatus();
    if (mounted) setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.pulseTheme;
    final switchEnabled = !_isLoading && !_isSaving && _isSupported && _isReady;
    final permissionBlocked =
        _isSupported &&
        (_permissionDenied || (_isEnabled && !_notificationsAllowed));

    final subtitle = !_isSupported
        ? strings.reminderAndroidOnly
        : permissionBlocked
        ? strings.permissionOffShort
        : strings.reminderTimeCompact;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
      decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
      child: Column(
        mainAxisSize: MainAxisSize.min,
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
                  Icons.notifications_active_outlined,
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
                      strings.financeReminders,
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
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: permissionBlocked
                            ? tokens.warning
                            : tokens.muted,
                        fontWeight: permissionBlocked
                            ? FontWeight.w600
                            : FontWeight.w400,
                      ),
                    ),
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
                  value: _isEnabled,
                  onChanged: switchEnabled ? _handleToggle : null,
                ),
            ],
          ),
          if (permissionBlocked) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: _service.openNotificationSettings,
                style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                ),
                icon: const Icon(Icons.settings_outlined, size: 15),
                label: Text(
                  strings.openSettingsShort,
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
