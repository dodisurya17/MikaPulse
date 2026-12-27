import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Contextual expressions for the same Mika character.
/// Keep her design, outfit and proportions consistent across the app.
enum MikaExpression {
  cheerful('mika_chibi_cheerful.png', 'Mika smiling and waving'),
  focused('mika_chibi_focused.png', 'Mika taking notes'),
  thinking('mika_chibi_thinking.png', 'Mika thinking'),
  relaxed('mika_chibi_relaxed.png', 'Mika smiling calmly'),
  confident('mika_chibi_confident.png', 'Mika giving a thumbs up'),
  explaining('mika_chibi_explaining.png', 'Mika explaining something');

  const MikaExpression(this.fileName, this.semanticLabel);

  final String fileName;
  final String semanticLabel;

  String get assetPath => 'assets/images/mika/$fileName';
}

/// Renders Mika in the expression that fits the current product context.
/// The source image is transparent so it can sit naturally on cards and buttons.
class MikaAvatar extends StatelessWidget {
  const MikaAvatar({
    super.key,
    required this.expression,
    required this.width,
    required this.height,
    this.fit = BoxFit.contain,
  });

  final MikaExpression expression;
  final double width;
  final double height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    final decodeSize = (width > height ? width : height) * devicePixelRatio;

    return Semantics(
      image: true,
      label: expression.semanticLabel,
      child: Image.asset(
        expression.assetPath,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: decodeSize.round(),
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
        errorBuilder: (context, error, stackTrace) {
          return SizedBox(
            width: width,
            height: height,
            child: Icon(
              Icons.face_retouching_natural_outlined,
              color: context.pulseTheme.muted,
            ),
          );
        },
      ),
    );
  }
}
