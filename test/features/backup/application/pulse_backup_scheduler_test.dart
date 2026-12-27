import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:myfinance/features/backup/application/pulse_backup_scheduler.dart';

void main() {
  group('PulseBackupScheduler.nextOccurrence', () {
    test('uses today when the selected time is still ahead', () {
      final now = DateTime(2026, 12, 7, 1, 30);

      final result = PulseBackupScheduler.nextOccurrence(
        const TimeOfDay(hour: 2, minute: 0),
        now,
      );

      expect(result, DateTime(2026, 12, 7, 2, 0));
    });

    test('uses tomorrow when the selected time has passed', () {
      final now = DateTime(2026, 12, 7, 2, 0);

      final result = PulseBackupScheduler.nextOccurrence(
        const TimeOfDay(hour: 2, minute: 0),
        now,
      );

      expect(result, DateTime(2026, 12, 8, 2, 0));
    });

    test('rolls over month and year boundaries', () {
      final now = DateTime(2026, 12, 31, 23, 59);

      final result = PulseBackupScheduler.nextOccurrence(
        const TimeOfDay(hour: 0, minute: 15),
        now,
      );

      expect(result, DateTime(2027, 1, 1, 0, 15));
    });
  });
}
