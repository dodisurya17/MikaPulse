import 'dart:math';

import 'mika_corner_content.dart';

class MikaCornerNotificationSlot {
  const MikaCornerNotificationSlot({
    required this.hour,
    required this.minute,
    required this.title,
    required this.body,
  });

  final int hour;
  final int minute;
  final String title;
  final String body;

  int get minutesSinceMidnight => hour * 60 + minute;
}

/// Creates stable-but-random daily notification times and message selection.
/// A date always produces the same plan, so app restarts do not reshuffle it.
class MikaCornerNotificationPlan {
  const MikaCornerNotificationPlan._();

  static const int minimumGapMinutes = 150;
  static const int earliestMinute = 8 * 60;
  static const int latestMinute = 21 * 60;

  static List<MikaCornerNotificationSlot> forDate(DateTime date) {
    final content = MikaCornerContent.forDate(date);
    final daySeed =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final random = Random(daySeed ^ 0x4D1CA);
    final count = 3 + random.nextInt(2);

    final messages = <({String title, String body})>[
      (title: 'Sapaan kecil dari Mika', body: content.greeting),
      (title: 'Mika punya pertanyaan!', body: content.question),
      (title: 'Fakta unik dari Mika', body: content.funFact),
      (title: 'Pesan kecil dari Mika', body: content.motivation),
    ]..shuffle(random);

    // Keep the first and last notes within a broad daytime window, then split
    // the remaining time into random intervals of at least 2.5 hours.
    final firstMinute = earliestMinute + random.nextInt(91); // 08:00–09:30
    final lastMinute = latestMinute - 90 + random.nextInt(91); // 19:30–21:00
    final gapCount = count - 1;
    var extraMinutes = lastMinute - firstMinute - minimumGapMinutes * gapCount;

    final gaps = <int>[];
    for (var index = 0; index < gapCount - 1; index++) {
      final allocated = extraMinutes == 0
          ? 0
          : random.nextInt(extraMinutes + 1);
      gaps.add(minimumGapMinutes + allocated);
      extraMinutes -= allocated;
    }
    gaps.add(minimumGapMinutes + extraMinutes);

    final slots = <MikaCornerNotificationSlot>[];
    var currentMinute = firstMinute;
    for (var index = 0; index < count; index++) {
      final message = messages[index];
      slots.add(
        MikaCornerNotificationSlot(
          hour: currentMinute ~/ 60,
          minute: currentMinute % 60,
          title: message.title,
          body: message.body,
        ),
      );
      if (index < gaps.length) currentMinute += gaps[index];
    }

    return List.unmodifiable(slots);
  }
}
