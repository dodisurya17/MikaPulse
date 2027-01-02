import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../shared/widgets/pulse_style_backdrop.dart';
import '../../../../shared/widgets/pulse_toast.dart';
import '../../data/my_bike_provider.dart';
import '../../data/my_bike_repository.dart';
import '../../domain/my_bike_calculator.dart';
import '../../domain/my_bike_models.dart';
import '../widgets/my_bike_initial_setup_view.dart';

/// Dedicated, clean manual odometer update screen.
///
/// Opens directly from the My Bike dashboard or from the weekly local Android
/// reminder notification (`/my-bike/odometer`). Never starts GPS and never
/// requests location permission.
class OdometerInputPage extends ConsumerStatefulWidget {
  const OdometerInputPage({
    super.key,
    this.initialSource = OdometerCheckpointSource.weeklyManual,
  });

  final OdometerCheckpointSource initialSource;

  @override
  ConsumerState<OdometerInputPage> createState() => _OdometerInputPageState();
}

class _OdometerInputPageState extends ConsumerState<OdometerInputPage> {
  final TextEditingController _readingController = TextEditingController();
  final TextEditingController _noteController = TextEditingController();
  late OdometerCheckpointSource _selectedSource;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _selectedSource =
        widget.initialSource == OdometerCheckpointSource.monthEndManual
        ? OdometerCheckpointSource.monthEndManual
        : OdometerCheckpointSource.weeklyManual;
  }

  @override
  void dispose() {
    _readingController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _handleConfirm(MyBikeDashboardData data) async {
    if (_isSaving) return;

    final validation = MyBikeCalculator.validateCheckpointReading(
      rawInput: _readingController.text,
      previousConfirmedKm: data.profile.currentConfirmedOdometerKm,
    );

    if (validation.requiresCorrection) {
      await _openCorrectionDialog(
        data: data,
        attemptedKm: validation.parsedValueKm!,
      );
      return;
    }

    if (!validation.isValid || validation.parsedValueKm == null) {
      PulseToast.show(
        context,
        validation.errorMessage ?? 'Enter a valid odometer reading.',
        isError: true,
        title: 'Invalid odometer reading',
      );
      return;
    }

    final newKm = validation.parsedValueKm!;
    final deltaKm = validation.deltaKm ?? 0.0;
    final now = DateTime.now();
    final nextReminderAt = data.profile.reminderEnabled
        ? MyBikeCalculator.computeNextReminderAt(
            referenceCheckpointAt: now,
            frequencyDays: data.profile.reminderFrequencyDays,
            reminderHour: data.profile.reminderHour,
            reminderMinute: data.profile.reminderMinute,
            now: now,
          )
        : null;

    final confirmed = await _showConfirmationSummaryDialog(
      previousKm: data.profile.currentConfirmedOdometerKm,
      newKm: newKm,
      deltaKm: deltaKm,
      nextReminderAt: nextReminderAt,
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isSaving = true);
    try {
      await ref
          .read(myBikeRepositoryProvider)
          .recordOdometerCheckpoint(
            bikeId: data.profile.id,
            newReadingKm: newKm,
            source: _selectedSource,
            readingAt: now,
            note: _noteController.text,
          );

      if (!mounted) return;
      PulseToast.show(
        context,
        'Odometer updated to ${BikeMetricsFormatter.formatKm(newKm)} '
        '(${BikeMetricsFormatter.formatSignedKm(deltaKm)}).',
        title: 'Checkpoint saved',
      );
      Navigator.of(context).pop(true);
    } on DuplicateOdometerCheckpointException catch (e) {
      if (!mounted) return;
      PulseToast.show(context, e.message, isError: true, title: 'Duplicate');
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Could not save checkpoint',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<bool?> _showConfirmationSummaryDialog({
    required double previousKm,
    required double newKm,
    required double deltaKm,
    required DateTime? nextReminderAt,
  }) {
    final tokens = context.pulseTheme;
    final dateFormat = DateFormat('EEE, d MMM yyyy · HH:mm');
    return showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        key: const ValueKey('odometer-confirm-summary-dialog'),
        backgroundColor: tokens.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(tokens.dynamicCardRadius),
        ),
        title: Text(
          'Confirm Odometer Update',
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: tokens.ink,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _SummaryRow(
              label: 'Previous reading',
              value: BikeMetricsFormatter.formatKm(previousKm),
            ),
            const SizedBox(height: 8),
            _SummaryRow(
              label: 'New confirmed reading',
              value: BikeMetricsFormatter.formatKm(newKm),
              emphasize: true,
            ),
            const SizedBox(height: 8),
            _SummaryRow(
              label: 'Distance since previous',
              value: BikeMetricsFormatter.formatSignedKm(deltaKm),
              accentColor: tokens.income,
            ),
            if (nextReminderAt != null) ...[
              const SizedBox(height: 10),
              Divider(color: tokens.line, height: 1),
              const SizedBox(height: 10),
              Text(
                'Next reminder: ${dateFormat.format(nextReminderAt)}',
                style: TextStyle(fontSize: 12, color: tokens.muted),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              'Maintenance intervals and GPS reconciliation will update using '
              'this confirmed odometer reading.',
              style: TextStyle(fontSize: 11.5, color: tokens.muted),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text('Cancel', style: TextStyle(color: tokens.muted)),
          ),
          FilledButton(
            key: const ValueKey('odometer-summary-save-button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Save Checkpoint'),
          ),
        ],
      ),
    );
  }

  Future<void> _openCorrectionDialog({
    required MyBikeDashboardData data,
    required double attemptedKm,
  }) async {
    final tokens = context.pulseTheme;
    var selectedReason = OdometerCorrectionReason.previousEntryMistake;
    final rolloverMaxController = TextEditingController(text: '99999.9');
    final reasonNoteController = TextEditingController(
      text: _noteController.text,
    );

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              key: const ValueKey('odometer-correction-dialog'),
              backgroundColor: tokens.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(tokens.dynamicCardRadius),
              ),
              title: Text(
                'Odometer Correction Required',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: tokens.ink,
                ),
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Entered reading (${BikeMetricsFormatter.formatKm(attemptedKm)}) '
                      'is lower than the previous confirmed odometer '
                      '(${BikeMetricsFormatter.formatKm(data.profile.currentConfirmedOdometerKm)}). '
                      'Select the reason to record an auditable calibration event '
                      'without deleting checkpoint history.',
                      style: TextStyle(fontSize: 12.5, color: tokens.muted),
                    ),
                    const SizedBox(height: 12),
                    ...OdometerCorrectionReason.values.map((reason) {
                      final isSelected = selectedReason == reason;
                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        dense: true,
                        leading: Icon(
                          isSelected
                              ? Icons.radio_button_checked_rounded
                              : Icons.radio_button_off_rounded,
                          color: isSelected ? tokens.primary : tokens.muted,
                          size: 20,
                        ),
                        title: Text(
                          reason.label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: tokens.ink,
                          ),
                        ),
                        subtitle: Text(
                          reason.description,
                          style: TextStyle(fontSize: 11, color: tokens.muted),
                        ),
                        onTap: () =>
                            setDialogState(() => selectedReason = reason),
                      );
                    }),
                    if (selectedReason ==
                        OdometerCorrectionReason.odometerRollover) ...[
                      const SizedBox(height: 8),
                      TextField(
                        controller: rolloverMaxController,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        decoration: const InputDecoration(
                          labelText: 'Rollover max reading (km)',
                          hintText: 'e.g. 99999.9 or 100000',
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    TextField(
                      controller: reasonNoteController,
                      maxLength: 160,
                      decoration: const InputDecoration(
                        labelText: 'Calibration note (optional)',
                        hintText: 'Describe what changed on the dashboard',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text('Cancel', style: TextStyle(color: tokens.muted)),
                ),
                FilledButton(
                  key: const ValueKey('odometer-correction-confirm-button'),
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text('Record Correction'),
                ),
              ],
            );
          },
        );
      },
    );

    final rolloverMaxText = rolloverMaxController.text;
    final reasonNote = reasonNoteController.text;
    rolloverMaxController.dispose();
    reasonNoteController.dispose();

    if (confirmed != true || !mounted) return;

    double? rolloverMax;
    if (selectedReason == OdometerCorrectionReason.odometerRollover) {
      rolloverMax = MyBikeCalculator.parseOdometerInput(rolloverMaxText);
      if (rolloverMax == null ||
          rolloverMax < data.profile.currentConfirmedOdometerKm) {
        PulseToast.show(
          context,
          'Rollover max value must be greater than or equal to the previous confirmed odometer.',
          isError: true,
          title: 'Invalid rollover maximum',
        );
        return;
      }
    }

    setState(() => _isSaving = true);
    try {
      await ref
          .read(myBikeRepositoryProvider)
          .recordOdometerCorrection(
            bikeId: data.profile.id,
            newReadingKm: attemptedKm,
            reason: selectedReason,
            rolloverMaxKm: rolloverMax,
            note: reasonNote,
          );
      if (!mounted) return;
      PulseToast.show(
        context,
        'Calibration event recorded (${selectedReason.label}).',
        title: 'Odometer corrected',
      );
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      PulseToast.show(
        context,
        error.toString().replaceFirst('Exception: ', ''),
        isError: true,
        title: 'Correction failed',
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final dashboardAsync = ref.watch(myBikeDashboardDataProvider);
    final dateFmt = DateFormat('d MMM yyyy · HH:mm');

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.styleId == PulseInterfaceStyleId.glassmorphism
            ? Colors.transparent
            : tokens.background,
        surfaceTintColor: Colors.transparent,
        title: Text(
          'Update Odometer',
          style: TextStyle(
            fontSize: 19,
            fontWeight: tokens.style.titleFontWeight,
            color: tokens.ink,
          ),
        ),
      ),
      body: PulseStyleBackdrop(
        child: SafeArea(
          child: dashboardAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (error, _) => Center(
              child: Text(
                'Unable to load My Bike odometer data.',
                style: TextStyle(color: tokens.muted),
              ),
            ),
            data: (data) {
              if (data == null) {
                return const MyBikeInitialSetupView();
              }

              final previousKm = data.profile.currentConfirmedOdometerKm;
              final validation = _readingController.text.trim().isEmpty
                  ? null
                  : MyBikeCalculator.validateCheckpointReading(
                      rawInput: _readingController.text,
                      previousConfirmedKm: previousKm,
                    );

              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: tokens.raisedDecoration(
                      radius: AppTheme.radiusCard,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'AUTHORITATIVE BASELINE',
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.7,
                            color: tokens.muted,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _SummaryRow(
                          label: 'Previous confirmed odometer',
                          value: BikeMetricsFormatter.formatKm(previousKm),
                          emphasize: true,
                        ),
                        const SizedBox(height: 6),
                        _SummaryRow(
                          label: 'Previous reading date',
                          value: dateFmt.format(data.profile.lastCheckpointAt),
                        ),
                        if (data.gpsDistanceSinceLastCheckpointKm > 0) ...[
                          const SizedBox(height: 8),
                          Divider(color: tokens.line, height: 1),
                          const SizedBox(height: 8),
                          _SummaryRow(
                            label: 'Current GPS estimate (supplementary)',
                            value: BikeMetricsFormatter.formatKm(
                              data.estimatedOdometerKm,
                            ),
                            accentColor: tokens.info,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Includes ${BikeMetricsFormatter.formatKm(data.gpsDistanceSinceLastCheckpointKm)} '
                            'from GPS sessions since last checkpoint. Never added '
                            'to confirmed odometer.',
                            style: TextStyle(fontSize: 11, color: tokens.muted),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: tokens.raisedDecoration(
                      radius: AppTheme.radiusCard,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Latest Actual Odometer Reading',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: tokens.ink,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Read directly from your motorcycle dashboard. Decimal '
                          'values (e.g. 12780.5) are supported. GPS is not used.',
                          style: TextStyle(fontSize: 11.5, color: tokens.muted),
                        ),
                        const SizedBox(height: 14),
                        TextField(
                          key: const ValueKey('odometer-input-field'),
                          controller: _readingController,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          autofocus: false,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            labelText: 'Actual odometer (km)',
                            hintText:
                                'e.g. ${BikeMetricsFormatter.formatKm(previousKm + 280, includeUnit: false)}',
                            suffixText: 'km',
                          ),
                        ),
                        const SizedBox(height: 12),
                        if (validation != null) ...[
                          if (validation.isValid)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: tokens.incomeSurface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Distance since previous reading',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: tokens.ink,
                                    ),
                                  ),
                                  Text(
                                    BikeMetricsFormatter.formatSignedKm(
                                      validation.deltaKm ?? 0.0,
                                    ),
                                    key: const ValueKey(
                                      'odometer-delta-preview',
                                    ),
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: tokens.income,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else if (validation.requiresCorrection)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: tokens.warningSurface,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Reading lower than last confirmed odometer',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: tokens.warning,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    validation.errorMessage ?? '',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: tokens.ink,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Text(
                              validation.errorMessage ?? '',
                              style: TextStyle(
                                fontSize: 12,
                                color: tokens.error,
                              ),
                            ),
                          const SizedBox(height: 12),
                        ],
                        Wrap(
                          spacing: 8,
                          children: [
                            ChoiceChip(
                              label: const Text('Weekly checkpoint'),
                              selected:
                                  _selectedSource ==
                                  OdometerCheckpointSource.weeklyManual,
                              onSelected: (_) => setState(
                                () => _selectedSource =
                                    OdometerCheckpointSource.weeklyManual,
                              ),
                            ),
                            ChoiceChip(
                              label: const Text('Month-end checkpoint'),
                              selected:
                                  _selectedSource ==
                                  OdometerCheckpointSource.monthEndManual,
                              onSelected: (_) => setState(
                                () => _selectedSource =
                                    OdometerCheckpointSource.monthEndManual,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _noteController,
                          maxLength: 140,
                          decoration: const InputDecoration(
                            labelText: 'Note (optional)',
                            hintText: 'e.g. Sunday evening check',
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      key: const ValueKey('odometer-confirm-button'),
                      onPressed: _isSaving ? null : () => _handleConfirm(data),
                      icon: Icon(
                        validation?.requiresCorrection == true
                            ? Icons.build_circle_outlined
                            : Icons.check_circle_outline_rounded,
                      ),
                      label: Text(
                        _isSaving
                            ? 'Saving...'
                            : validation?.requiresCorrection == true
                            ? 'Open Correction Workflow'
                            : 'Review & Confirm Reading',
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.emphasize = false,
    this.accentColor,
  });

  final String label;
  final String value;
  final bool emphasize;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 12.5, color: tokens.muted),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: TextStyle(
            fontSize: emphasize ? 15 : 13,
            fontWeight: emphasize ? FontWeight.w700 : FontWeight.w600,
            color: accentColor ?? tokens.ink,
          ),
        ),
      ],
    );
  }
}
