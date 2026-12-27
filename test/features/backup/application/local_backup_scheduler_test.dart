import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:finance_pulse/features/backup/application/local_backup_scheduler.dart';

void main() {
  group('LocalBackupScheduler.nextOccurrence', () {
    test(
      'schedules later on the same day when target time is in the future',
      () {
        final now = DateTime(2026, 12, 27, 1, 30);
        final next = LocalBackupScheduler.nextOccurrence(
          const TimeOfDay(hour: 2, minute: 0),
          now,
        );
        expect(next, DateTime(2026, 12, 27, 2, 0));
      },
    );

    test('schedules next day when target time has already passed', () {
      final now = DateTime(2026, 12, 27, 14, 0);
      final next = LocalBackupScheduler.nextOccurrence(
        const TimeOfDay(hour: 2, minute: 0),
        now,
      );
      expect(next, DateTime(2026, 12, 28, 2, 0));
    });
  });
}
