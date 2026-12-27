import 'package:flutter_test/flutter_test.dart';
import 'package:myfinance/features/mika_corner/domain/mika_corner_notification_plan.dart';

void main() {
  group('MikaCornerNotificationPlan', () {
    test(
      'creates three or four notes within the configured daytime window',
      () {
        for (var day = 1; day <= 90; day++) {
          final plan = MikaCornerNotificationPlan.forDate(
            DateTime(2027, 1, 1 + day),
          );
          expect(plan.length, anyOf(3, 4));
          for (final slot in plan) {
            expect(
              slot.minutesSinceMidnight,
              greaterThanOrEqualTo(MikaCornerNotificationPlan.earliestMinute),
            );
            expect(
              slot.minutesSinceMidnight,
              lessThanOrEqualTo(MikaCornerNotificationPlan.latestMinute),
            );
          }
        }
      },
    );

    test('keeps at least 2.5 hours between every scheduled note', () {
      for (var day = 1; day <= 90; day++) {
        final plan = MikaCornerNotificationPlan.forDate(
          DateTime(2027, 2, 1 + day),
        );
        for (var index = 1; index < plan.length; index++) {
          final gap =
              plan[index].minutesSinceMidnight -
              plan[index - 1].minutesSinceMidnight;
          expect(
            gap,
            greaterThanOrEqualTo(MikaCornerNotificationPlan.minimumGapMinutes),
          );
        }
      }
    });

    test('uses Indonesian notification titles and message content', () {
      final plan = MikaCornerNotificationPlan.forDate(DateTime(2026, 12, 10));
      final allowedTitles = <String>{
        'Sapaan kecil dari Mika',
        'Mika punya pertanyaan!',
        'Fakta unik dari Mika',
        'Pesan kecil dari Mika',
      };

      expect(plan.every((slot) => allowedTitles.contains(slot.title)), isTrue);
      expect(plan.every((slot) => slot.body.trim().isNotEmpty), isTrue);
    });

    test('keeps a deterministic plan for the same date', () {
      final date = DateTime(2027, 4, 5);
      final first = MikaCornerNotificationPlan.forDate(date);
      final second = MikaCornerNotificationPlan.forDate(date);
      expect(
        first.map((slot) => slot.minutesSinceMidnight).toList(),
        second.map((slot) => slot.minutesSinceMidnight).toList(),
      );
    });
  });
}
