import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_theme.dart';

/// Global, replace-in-place feedback toast using clean vector icons matching
/// Finance Pulse's neumorphic pastel theme.
class PulseToast {
  PulseToast._();

  static OverlayEntry? _entry;

  static void show(
    BuildContext context,
    String message, {
    bool isError = false,
    String? title,
    Duration duration = const Duration(seconds: 2),
  }) {
    if (!context.mounted) return;

    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;

    _entry?.remove();
    _entry = null;

    late final OverlayEntry entry;
    entry = OverlayEntry(
      builder: (_) => _PulseToastOverlay(
        title: title ?? (isError ? 'Action failed' : 'Success!'),
        message: message,
        isError: isError,
        duration: duration,
        onDismiss: () {
          if (identical(_entry, entry)) {
            _entry = null;
          }
          entry.remove();
        },
      ),
    );

    _entry = entry;
    overlay.insert(entry);
  }

  /// Removes the currently displayed toast, if any.
  static void dismiss() {
    _entry?.remove();
    _entry = null;
  }
}

class _PulseToastOverlay extends StatefulWidget {
  const _PulseToastOverlay({
    required this.title,
    required this.message,
    required this.isError,
    required this.duration,
    required this.onDismiss,
  });

  final String title;
  final String message;
  final bool isError;
  final Duration duration;
  final VoidCallback onDismiss;

  @override
  State<_PulseToastOverlay> createState() => _PulseToastOverlayState();
}

class _PulseToastOverlayState extends State<_PulseToastOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slide;
  Timer? _dismissTimer;
  bool _isDismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 190),
      reverseDuration: const Duration(milliseconds: 150),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, -0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));
    _controller.forward();
    _dismissTimer = Timer(widget.duration, _dismiss);
  }

  Future<void> _dismiss() async {
    if (_isDismissing || !mounted) return;
    _isDismissing = true;
    await _controller.reverse();
    if (mounted) widget.onDismiss();
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.pulseTheme;
    final isError = widget.isError;
    final accent = isError ? tokens.expense : tokens.income;
    final softSurface = isError ? tokens.expenseSurface : tokens.incomeSurface;

    return Positioned(
      top: MediaQuery.paddingOf(context).top + 12,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SlideTransition(
              position: _slide,
              child: FadeTransition(
                opacity: _controller,
                child: Material(
                  color: tokens.surface,
                  elevation: 5,
                  shadowColor: tokens.ink.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(
                    tokens.dynamicPanelRadius,
                  ),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 16, 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(
                        tokens.dynamicPanelRadius,
                      ),
                      border: Border.all(color: tokens.line, width: 0.9),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: tokens.iconWellDecoration(
                            tintColor: accent,
                            softBackground: softSurface,
                            radius: 13,
                          ),
                          child: Icon(
                            isError
                                ? Icons.error_outline_rounded
                                : Icons.check_circle_outline_rounded,
                            color: tokens.iconWellForeground(accent),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: tokens.ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  height: 1.2,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.message,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: tokens.secondary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                  height: 1.35,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
