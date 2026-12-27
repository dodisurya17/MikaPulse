import 'package:flutter_test/flutter_test.dart';
import 'package:myfinance/shared/widgets/mika_avatar.dart';

void main() {
  test('Mika expressions resolve to six distinct app assets', () {
    final paths = MikaExpression.values.map((item) => item.assetPath).toSet();

    expect(paths, hasLength(MikaExpression.values.length));
    expect(
      paths.every((path) => path.startsWith('assets/images/mika/')),
      isTrue,
    );
  });

  test('each expression has a meaningful accessibility label', () {
    for (final expression in MikaExpression.values) {
      expect(expression.semanticLabel.trim(), isNotEmpty);
    }
  });
}
