import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';
import 'pulse_toast.dart';

/// Theme-aware native [RefreshIndicator] wrapper shared by Mika PULSE's
/// data-driven screens.
///
/// Always drops smoothly from the very top edge of the viewport (respecting
/// [edgeOffset] for status-bar insets when placed above `SafeArea`), adapts to
/// all 6 Color Themes and 10 Interface Styles, preserves existing screen data
/// on failure, and surfaces a concise error toast if refresh fails.
class PulseRefreshIndicator extends StatelessWidget {
  const PulseRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
    this.edgeOffset = 0,
    this.displacement = 36,
    this.errorMessage = 'Unable to refresh data. Try again.',
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final double edgeOffset;
  final double displacement;
  final String errorMessage;

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;

    return RefreshIndicator(
      color: tokens.primary,
      backgroundColor: tokens.surface,
      edgeOffset: edgeOffset,
      displacement: displacement,
      strokeWidth: 2.4,
      onRefresh: () async {
        try {
          await onRefresh();
        } catch (error) {
          debugPrint('Pull-to-refresh failed: $error');
          if (!context.mounted) return;
          PulseToast.show(
            context,
            errorMessage,
            isError: true,
            title: 'Refresh failed',
          );
        }
      },
      child: child,
    );
  }
}
