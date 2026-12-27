import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../../../core/notifications/finance_reminder_notification_service.dart';
import '../../../../shared/widgets/pulse_toast.dart';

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
    final switchEnabled = !_isLoading && !_isSaving && _isSupported && _isReady;
    final showSettingsButton =
        _isSupported &&
        (_permissionDenied || (_isEnabled && !_notificationsAllowed));

    final description = !_isSupported
        ? strings.reminderAndroidOnly
        : !_isReady
        ? strings.reminderServiceUnavailable
        : _isEnabled && !_notificationsAllowed
        ? strings.reminderBlockedByAndroid
        : _isEnabled
        ? strings.reminderEnabledDesc
        : strings.reminderDisabledDesc;

    return Container(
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
                  Icons.notifications_active_outlined,
                  color: AppTheme.primary,
                  size: 21,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.financeReminders,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      strings.dailyFinanceReminders,
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppTheme.muted,
                      ),
                    ),
                  ],
                ),
              ),
              if (_isLoading || _isSaving)
                const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else
                Switch.adaptive(
                  value: _isEnabled,
                  onChanged: switchEnabled ? _handleToggle : null,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            description,
            style: const TextStyle(fontSize: 11, color: AppTheme.muted),
          ),
          if (_isSupported && _isReady) ...[
            const SizedBox(height: 5),
            Text(
              strings.reminderScheduleHint,
              style: const TextStyle(
                fontSize: 10,
                color: AppTheme.primary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          if (showSettingsButton) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _service.openNotificationSettings,
                icon: const Icon(Icons.settings_outlined, size: 16),
                label: Text(strings.openNotificationSettings),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
