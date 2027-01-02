import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/my_bike_provider.dart';
import '../../domain/my_bike_calculator.dart';
import '../../domain/my_bike_models.dart';

/// Mandatory first-time setup view requiring an explicit initial motorcycle
/// odometer reading (never assuming 0 km) and scheduling the first weekly
/// odometer reminder 7 days later.
class MyBikeInitialSetupView extends ConsumerStatefulWidget {
  const MyBikeInitialSetupView({super.key});

  @override
  ConsumerState<MyBikeInitialSetupView> createState() =>
      _MyBikeInitialSetupViewState();
}

class _MyBikeInitialSetupViewState
    extends ConsumerState<MyBikeInitialSetupView> {
  final TextEditingController _nameController = TextEditingController(
    text: 'My Bike',
  );
  final TextEditingController _plateController = TextEditingController();
  final TextEditingController _odometerController = TextEditingController();
  bool _reminderEnabled = true;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 9, minute: 0);
  bool _isSaving = false;
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _plateController.dispose();
    _odometerController.dispose();
    super.dispose();
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null && mounted) {
      setState(() => _reminderTime = picked);
    }
  }

  Future<void> _submit() async {
    if (_isSaving) return;

    final validation = MyBikeCalculator.validateInitialOdometer(
      _odometerController.text,
    );
    if (!validation.isValid || validation.parsedValueKm == null) {
      setState(() => _errorText = validation.errorMessage);
      return;
    }

    setState(() {
      _errorText = null;
      _isSaving = true;
    });

    try {
      await ref
          .read(myBikeRepositoryProvider)
          .setupInitialOdometer(
            name: _nameController.text,
            plateNumber: _plateController.text,
            initialOdometerKm: validation.parsedValueKm!,
            reminderEnabled: _reminderEnabled,
            reminderHour: _reminderTime.hour,
            reminderMinute: _reminderTime.minute,
          );
      if (!mounted) return;
      PulseToast.show(
        context,
        'Baseline set to ${BikeMetricsFormatter.formatKm(validation.parsedValueKm!)}. '
        '${_reminderEnabled ? 'First weekly check scheduled in 7 days.' : ''}',
        title: 'My Bike ready',
      );
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Setup failed',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final formattedTime = _reminderTime.format(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
      children: [
        Container(
          decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: tokens.iconWellDecoration(
                          fill: tokens.primarySurface,
                          accentColor: tokens.primary,
                          radius: 14,
                        ),
                        child: Icon(
                          Icons.two_wheeler_rounded,
                          color: tokens.iconWellForeground(tokens.primaryText),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Set Initial Odometer Baseline',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: tokens.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Manual odometer readings are the authoritative source '
                              'for total mileage and maintenance.',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: tokens.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _nameController,
                    maxLength: 80,
                    decoration: const InputDecoration(
                      labelText: 'Motorcycle name',
                      hintText: 'e.g. Honda Vario 160',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _plateController,
                    maxLength: 24,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'License plate (optional)',
                      hintText: 'e.g. B 1234 ABC',
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    key: const ValueKey('my-bike-initial-odometer-field'),
                    controller: _odometerController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) {
                      if (_errorText != null) setState(() => _errorText = null);
                    },
                    decoration: InputDecoration(
                      labelText: 'Current actual odometer (required)',
                      hintText: 'e.g. 12500',
                      suffixText: 'km',
                      errorText: _errorText,
                      helperText:
                          'Enter what your motorcycle dashboard shows right now. '
                          'Can be recalibrated safely later.',
                      helperMaxLines: 2,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    value: _reminderEnabled,
                    onChanged: (value) =>
                        setState(() => _reminderEnabled = value),
                    title: Text(
                      'Weekly odometer reminder',
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        color: tokens.ink,
                      ),
                    ),
                    subtitle: Text(
                      'First reminder 7 days after baseline setup.',
                      style: TextStyle(fontSize: 11.5, color: tokens.muted),
                    ),
                  ),
                  if (_reminderEnabled)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        Icons.schedule_rounded,
                        color: tokens.primaryText,
                      ),
                      title: const Text('Reminder time'),
                      trailing: TextButton(
                        onPressed: _pickReminderTime,
                        child: Text(formattedTime),
                      ),
                    ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('my-bike-setup-submit-button'),
                      onPressed: _isSaving ? null : _submit,
                      icon: const Icon(Icons.check_rounded),
                      label: Text(
                        _isSaving
                            ? 'Saving baseline...'
                            : 'Save Initial Odometer',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
