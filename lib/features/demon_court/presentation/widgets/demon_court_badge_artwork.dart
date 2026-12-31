import 'package:material_ui/material_ui.dart';

import '../../domain/demon_court_models.dart';

/// Displays an official Demon Court badge illustration sized appropriately for
/// its display context (`128`, `256`, or `512` px).
///
/// Locked badges preserve the original silhouette in a muted presentation
/// rather than replacing supplied artwork with generic icons.
class DemonCourtBadgeArtwork extends StatelessWidget {
  const DemonCourtBadgeArtwork({
    super.key,
    required this.rank,
    required this.assetSize,
    required this.dimension,
    this.unlocked = true,
  });

  final DemonCourtRank rank;
  final DemonCourtBadgeSize assetSize;
  final double dimension;
  final bool unlocked;

  static const ColorFilter _lockedColorFilter = ColorFilter.matrix(<double>[
    0.2126,
    0.7152,
    0.0722,
    0,
    -28,
    0.2126,
    0.7152,
    0.0722,
    0,
    -28,
    0.2126,
    0.7152,
    0.0722,
    0,
    -28,
    0,
    0,
    0,
    0.48,
    0,
  ]);

  int get _cachePixels => switch (assetSize) {
    DemonCourtBadgeSize.s128 => 128,
    DemonCourtBadgeSize.s256 => 256,
    DemonCourtBadgeSize.s512 => 512,
  };

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      rank.assetPath(assetSize),
      width: dimension,
      height: dimension,
      fit: BoxFit.contain,
      cacheWidth: _cachePixels,
      cacheHeight: _cachePixels,
      filterQuality: FilterQuality.medium,
      semanticLabel: '${rank.name} badge',
    );

    if (unlocked) return image;
    return ColorFiltered(colorFilter: _lockedColorFilter, child: image);
  }
}
