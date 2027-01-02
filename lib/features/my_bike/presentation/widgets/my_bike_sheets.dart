import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/database/app_database.dart';
import '../../../../shared/widgets/keyboard_inset_padding.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/my_bike_provider.dart';
import '../../domain/my_bike_calculator.dart';
import '../../domain/my_bike_models.dart';

/// Configures weekly odometer reminder settings and provides safe initial
/// baseline recalibration.
class MyBikeReminderSettingsSheet extends ConsumerStatefulWidget {
  const MyBikeReminderSettingsSheet({super.key, required this.profile});

  final BikeProfileEntry profile;

  @override
  ConsumerState<MyBikeReminderSettingsSheet> createState() =>
      _MyBikeReminderSettingsSheetState();
}

class _MyBikeReminderSettingsSheetState
    extends ConsumerState<MyBikeReminderSettingsSheet> {
  late bool _enabled;
  late TimeOfDay _time;
  late int _frequencyDays;
  late int _snoozeHours;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _enabled = widget.profile.reminderEnabled;
    _time = TimeOfDay(
      hour: widget.profile.reminderHour,
      minute: widget.profile.reminderMinute,
    );
    _frequencyDays = widget.profile.reminderFrequencyDays;
    _snoozeHours = widget.profile.snoozeHours;
  }

  Future<void> _saveSettings() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(myBikeRepositoryProvider)
          .updateReminderSettings(
            bikeId: widget.profile.id,
            reminderEnabled: _enabled,
            reminderHour: _time.hour,
            reminderMinute: _time.minute,
            reminderFrequencyDays: _frequencyDays,
            snoozeHours: _snoozeHours,
          );
      if (!mounted) return;
      PulseToast.show(
        context,
        _enabled
            ? 'Odometer reminder updated (every $_frequencyDays days).'
            : 'Odometer reminders paused.',
        title: 'Reminder settings saved',
      );
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString(),
        isError: true,
        title: 'Unable to save settings',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openRecalibrateDialog() async {
    final tokens = context.pulseTheme;
    final nameCtrl = TextEditingController(text: widget.profile.name);
    final plateCtrl = TextEditingController(
      text: widget.profile.plateNumber ?? '',
    );
    final initialKmCtrl = TextEditingController(
      text: BikeMetricsFormatter.formatKm(
        widget.profile.initialOdometerKm,
        includeUnit: false,
      ).replaceAll(',', ''),
    );
    final noteCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: tokens.surface,
        title: const Text('Recalibrate Initial Baseline'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Safely update your motorcycle name or initial baseline reading. '
                'An auditable calibration entry will be appended to history.',
                style: TextStyle(fontSize: 12, color: tokens.muted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Motorcycle name'),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: plateCtrl,
                decoration: const InputDecoration(
                  labelText: 'License plate (optional)',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: initialKmCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Initial baseline odometer (km)',
                  suffixText: 'km',
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: noteCtrl,
                decoration: const InputDecoration(
                  labelText: 'Calibration note (optional)',
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Recalibrate'),
          ),
        ],
      ),
    );

    final newName = nameCtrl.text;
    final newPlate = plateCtrl.text;
    final kmRaw = initialKmCtrl.text;
    final note = noteCtrl.text;
    nameCtrl.dispose();
    plateCtrl.dispose();
    initialKmCtrl.dispose();
    noteCtrl.dispose();

    if (ok != true || !mounted) return;

    final validation = MyBikeCalculator.validateInitialOdometer(kmRaw);
    if (!validation.isValid || validation.parsedValueKm == null) {
      PulseToast.show(
        context,
        validation.errorMessage ?? 'Invalid baseline odometer.',
        isError: true,
        title: 'Recalibration rejected',
      );
      return;
    }

    await ref
        .read(myBikeRepositoryProvider)
        .recalibrateInitialOdometer(
          bikeId: widget.profile.id,
          newInitialOdometerKm: validation.parsedValueKm!,
          name: newName,
          plateNumber: newPlate,
          note: note,
        );
    if (!mounted) return;
    PulseToast.show(
      context,
      'Initial baseline recalibrated to '
      '${BikeMetricsFormatter.formatKm(validation.parsedValueKm!)}.',
      title: 'Calibration recorded',
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return KeyboardInsetPadding(
      child: Material(
        color: tokens.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tokens.muted.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Odometer Reminder & Baseline',
                  style: tokens.sectionTitleStyle,
                ),
                const SizedBox(height: 10),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _enabled,
                  onChanged: (v) => setState(() => _enabled = v),
                  title: const Text('Enable odometer reminder'),
                  subtitle: const Text(
                    'Schedules a local Android alert without requiring GPS.',
                  ),
                ),
                if (_enabled) ...[
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reminder time'),
                    trailing: TextButton(
                      onPressed: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: _time,
                        );
                        if (picked != null && mounted) {
                          setState(() => _time = picked);
                        }
                      },
                      child: Text(_time.format(context)),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Frequency',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: tokens.muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [7, 14, 30]
                        .map(
                          (days) => ChoiceChip(
                            label: Text(
                              days == 7
                                  ? 'Weekly (7d)'
                                  : days == 14
                                  ? 'Bi-weekly (14d)'
                                  : 'Monthly (30d)',
                            ),
                            selected: _frequencyDays == days,
                            onSelected: (_) =>
                                setState(() => _frequencyDays = days),
                          ),
                        )
                        .toList(growable: false),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Snooze duration',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: tokens.muted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    children: [4, 12, 24, 48]
                        .map(
                          (hours) => ChoiceChip(
                            label: Text('${hours}h'),
                            selected: _snoozeHours == hours,
                            onSelected: (_) =>
                                setState(() => _snoozeHours = hours),
                          ),
                        )
                        .toList(growable: false),
                  ),
                ],
                const SizedBox(height: 16),
                Divider(color: tokens.line, height: 1),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(Icons.tune_rounded, color: tokens.primaryText),
                  title: const Text('Edit / Recalibrate initial baseline'),
                  subtitle: Text(
                    'Current baseline: ${BikeMetricsFormatter.formatKm(widget.profile.initialOdometerKm)}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: _openRecalibrateDialog,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _saveSettings,
                    child: Text(_saving ? 'Saving...' : 'Save Settings'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet to create a kilometer-based, time-based, or combined
/// motorcycle maintenance schedule.
class MyBikeMaintenanceFormSheet extends ConsumerStatefulWidget {
  const MyBikeMaintenanceFormSheet({
    super.key,
    required this.bikeId,
    required this.currentConfirmedOdometerKm,
  });

  final int bikeId;
  final double currentConfirmedOdometerKm;

  @override
  ConsumerState<MyBikeMaintenanceFormSheet> createState() =>
      _MyBikeMaintenanceFormSheetState();
}

class _MyBikeMaintenanceFormSheetState
    extends ConsumerState<MyBikeMaintenanceFormSheet> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _intervalKmController = TextEditingController(
    text: '2000',
  );
  final TextEditingController _intervalDaysController = TextEditingController();
  late final TextEditingController _lastServiceKmController;
  DateTime _lastServiceDate = DateTime.now();
  bool _reminderEnabled = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _lastServiceKmController = TextEditingController(
      text: BikeMetricsFormatter.formatKm(
        widget.currentConfirmedOdometerKm,
        includeUnit: false,
      ).replaceAll(',', ''),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _intervalKmController.dispose();
    _intervalDaysController.dispose();
    _lastServiceKmController.dispose();
    super.dispose();
  }

  void _applyPreset(String title, String km, String days) {
    setState(() {
      _titleController.text = title;
      _intervalKmController.text = km;
      _intervalDaysController.text = days;
    });
  }

  Future<void> _submit() async {
    if (_saving) return;
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      PulseToast.show(
        context,
        'Enter a maintenance item name.',
        isError: true,
        title: 'Title required',
      );
      return;
    }

    final intervalKm = _intervalKmController.text.trim().isEmpty
        ? null
        : MyBikeCalculator.parseOdometerInput(_intervalKmController.text);
    final intervalDays = _intervalDaysController.text.trim().isEmpty
        ? null
        : int.tryParse(_intervalDaysController.text.trim());
    final lastServiceKm = _lastServiceKmController.text.trim().isEmpty
        ? widget.currentConfirmedOdometerKm
        : MyBikeCalculator.parseOdometerInput(_lastServiceKmController.text);

    if ((intervalKm == null || intervalKm <= 0) &&
        (intervalDays == null || intervalDays <= 0)) {
      PulseToast.show(
        context,
        'Provide a kilometer interval, a time interval (days), or both.',
        isError: true,
        title: 'Interval required',
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(myBikeRepositoryProvider)
          .createMaintenanceSchedule(
            bikeId: widget.bikeId,
            title: title,
            intervalKm: intervalKm,
            intervalDays: intervalDays,
            lastServiceOdometerKm: lastServiceKm,
            lastServiceAt: _lastServiceDate,
            reminderEnabled: _reminderEnabled,
          );
      if (!mounted) return;
      PulseToast.show(
        context,
        'Maintenance schedule "$title" added.',
        title: 'Schedule created',
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Could not create schedule',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return KeyboardInsetPadding(
      child: Material(
        color: tokens.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 38,
                    height: 4,
                    decoration: BoxDecoration(
                      color: tokens.muted.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(99),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Add Maintenance Schedule',
                  style: tokens.sectionTitleStyle,
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    ActionChip(
                      label: const Text('Engine Oil (2,000 km)'),
                      onPressed: () => _applyPreset('Engine Oil', '2000', '90'),
                    ),
                    ActionChip(
                      label: const Text('Gear Oil (6,000 km)'),
                      onPressed: () => _applyPreset('Gear Oil', '6000', '180'),
                    ),
                    ActionChip(
                      label: const Text('Brake Pads (8,000 km)'),
                      onPressed: () => _applyPreset('Brake Pads', '8000', ''),
                    ),
                    ActionChip(
                      label: const Text('CVT / Chain (4,000 km)'),
                      onPressed: () =>
                          _applyPreset('CVT / Chain Service', '4000', '120'),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Service item',
                    hintText: 'e.g. Engine Oil',
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _intervalKmController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Distance interval',
                          suffixText: 'km',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _intervalDaysController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Time interval',
                          suffixText: 'days',
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _lastServiceKmController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Last service odometer',
                    suffixText: 'km',
                  ),
                ),
                const SizedBox(height: 6),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Last service date'),
                  trailing: TextButton(
                    onPressed: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _lastServiceDate,
                        firstDate: DateTime(2015),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null && mounted) {
                        setState(() => _lastServiceDate = picked);
                      }
                    },
                    child: Text(
                      DateFormat('d MMM yyyy').format(_lastServiceDate),
                    ),
                  ),
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _reminderEnabled,
                  onChanged: (v) => setState(() => _reminderEnabled = v),
                  title: const Text('Enable maintenance alert'),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : _submit,
                    child: Text(_saving ? 'Saving...' : 'Save Schedule'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bottom sheet to record a completed maintenance service with the actual
/// odometer reading, preserving full maintenance history.
class MyBikeCompleteMaintenanceSheet extends ConsumerStatefulWidget {
  const MyBikeCompleteMaintenanceSheet({
    super.key,
    required this.evaluation,
    required this.currentConfirmedOdometerKm,
  });

  final MaintenanceEvaluation evaluation;
  final double currentConfirmedOdometerKm;

  @override
  ConsumerState<MyBikeCompleteMaintenanceSheet> createState() =>
      _MyBikeCompleteMaintenanceSheetState();
}

class _MyBikeCompleteMaintenanceSheetState
    extends ConsumerState<MyBikeCompleteMaintenanceSheet> {
  late final TextEditingController _odometerController;
  final TextEditingController _noteController = TextEditingController();
  DateTime _serviceDate = DateTime.now();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _odometerController = TextEditingController(
      text: BikeMetricsFormatter.formatKm(
        widget.currentConfirmedOdometerKm,
        includeUnit: false,
      ).replaceAll(',', ''),
    );
  }

  @override
  void dispose() {
    _odometerController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving) return;
    final parsedKm = MyBikeCalculator.parseOdometerInput(
      _odometerController.text,
    );
    if (parsedKm == null || parsedKm < 0) {
      PulseToast.show(
        context,
        'Enter a valid actual odometer reading.',
        isError: true,
        title: 'Invalid reading',
      );
      return;
    }

    setState(() => _saving = true);
    try {
      await ref
          .read(myBikeRepositoryProvider)
          .completeMaintenanceService(
            scheduleId: widget.evaluation.scheduleId,
            serviceOdometerKm: parsedKm,
            serviceDate: _serviceDate,
            note: _noteController.text,
          );
      if (!mounted) return;
      PulseToast.show(
        context,
        '${widget.evaluation.title} logged at ${BikeMetricsFormatter.formatKm(parsedKm)}.',
        title: 'Service recorded',
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString(),
        isError: true,
        title: 'Unable to log service',
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return KeyboardInsetPadding(
      child: Material(
        color: tokens.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 38,
                  height: 4,
                  decoration: BoxDecoration(
                    color: tokens.muted.withValues(alpha: 0.35),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Complete ${widget.evaluation.title}',
                style: tokens.sectionTitleStyle,
              ),
              const SizedBox(height: 6),
              Text(
                'Records actual service odometer and recalculates next due '
                'mileage without altering financial wallets.',
                style: TextStyle(fontSize: 12, color: tokens.muted),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _odometerController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Actual odometer at service',
                  suffixText: 'km',
                ),
              ),
              const SizedBox(height: 8),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Service date'),
                trailing: TextButton(
                  onPressed: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: _serviceDate,
                      firstDate: DateTime(2015),
                      lastDate: DateTime.now(),
                    );
                    if (picked != null && mounted) {
                      setState(() => _serviceDate = picked);
                    }
                  },
                  child: Text(DateFormat('d MMM yyyy').format(_serviceDate)),
                ),
              ),
              TextField(
                controller: _noteController,
                maxLength: 140,
                decoration: const InputDecoration(
                  labelText: 'Service note (optional)',
                  hintText: 'e.g. Yamalube 10W-40, official dealer',
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _submit,
                  icon: const Icon(Icons.check_rounded),
                  label: Text(_saving ? 'Saving...' : 'Mark Service Complete'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
