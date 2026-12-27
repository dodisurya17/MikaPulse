import 'package:flutter_test/flutter_test.dart';
import 'package:myfinance/features/mika_corner/domain/mika_corner_content.dart';
import 'package:myfinance/shared/widgets/mika_avatar.dart';

void main() {
  group('MikaCornerContent', () {
    test('returns stable content for the same local calendar date', () {
      final first = MikaCornerContent.forDate(DateTime(2026, 12, 10, 8, 15));
      final second = MikaCornerContent.forDate(DateTime(2026, 12, 10, 23, 45));

      expect(second.greeting, first.greeting);
      expect(second.question, first.question);
      expect(second.funFact, first.funFact);
      expect(second.motivation, first.motivation);
      expect(second.activity, first.activity);
      expect(second.expression, first.expression);
    });

    test('rotates daily content and keeps every field populated', () {
      final entries = List.generate(
        MikaCornerContent.contentCount,
        (index) => MikaCornerContent.forDate(DateTime(2026, 12, 1 + index)),
      );

      expect(
        entries.map((entry) => entry.question).toSet().length,
        MikaCornerContent.contentCount,
      );
      for (final entry in entries) {
        expect(entry.greeting.trim(), isNotEmpty);
        expect(entry.question.trim(), isNotEmpty);
        expect(entry.funFact.trim(), isNotEmpty);
        expect(entry.motivation.trim(), isNotEmpty);
        expect(entry.activity.trim(), isNotEmpty);
      }
    });

    test(
      'cycles through all six Mika expressions and repeats after six days',
      () {
        final start = DateTime(2026, 12, 10);
        final expressions = List.generate(
          MikaExpression.values.length,
          (index) => MikaCornerContent.forDate(
            start.add(Duration(days: index)),
          ).expression,
        );
        final following = MikaCornerContent.forDate(
          start.add(Duration(days: MikaExpression.values.length)),
        ).expression;

        expect(expressions.toSet().length, MikaExpression.values.length);
        expect(following, expressions.first);
      },
    );

    test('uses friendly greeting labels for local time ranges', () {
      expect(MikaCornerContent.greetingForHour(7), 'Selamat pagi!');
      expect(MikaCornerContent.greetingForHour(12), 'Selamat siang!');
      expect(MikaCornerContent.greetingForHour(17), 'Selamat sore!');
      expect(MikaCornerContent.greetingForHour(22), 'Selamat malam!');
    });
  });
}
