import 'package:flutter_test/flutter_test.dart';
import 'package:finance_pulse/features/transactions/domain/utils/transaction_timestamp.dart';

void main() {
  group('combineSelectedDateWithCurrentTime', () {
    test('keeps selected date and applies current local clock time', () {
      final selectedDate = DateTime(2026, 11, 29);
      final currentTime = DateTime(2026, 11, 30, 15, 50, 42, 123, 456);

      final result = combineSelectedDateWithCurrentTime(
        selectedDate,
        currentTime: currentTime,
      );

      expect(result.year, 2026);
      expect(result.month, 11);
      expect(result.day, 29);
      expect(result.hour, 15);
      expect(result.minute, 50);
      expect(result.second, 42);
      expect(result.millisecond, 123);
      expect(result.microsecond, 456);
      expect(result.isUtc, isFalse);
    });

    test('does not force a selected date to midnight', () {
      final result = combineSelectedDateWithCurrentTime(
        DateTime(2026, 11, 28),
        currentTime: DateTime(2026, 11, 30, 19, 54),
      );

      expect(result, DateTime(2026, 11, 28, 19, 54));
    });
  });
}
