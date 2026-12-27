import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../notifications/data/notification_provider.dart';

class DashboardHeader extends ConsumerWidget {
  const DashboardHeader({super.key, this.onOpenNotifications});

  final VoidCallback? onOpenNotifications;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final unreadCount = ref
        .watch(unreadNotificationsCountProvider)
        .when(
          data: (count) => count,
          loading: () => 0,
          error: (error, stackTrace) => 0,
        );
    final now = DateTime.now();

    final isFlat = tokens.styleId == PulseInterfaceStyleId.flatDesign;
    final buttonRadius = tokens.dynamicControlRadius;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        if (isFlat) ...[
          Container(
            width: 5,
            height: 36,
            decoration: BoxDecoration(
              color: tokens.primary,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Your money', style: tokens.pageTitleStyle),
              const SizedBox(height: 5),
              Text(
                DateFormat('EEEE, dd MMMM yyyy', 'en_US').format(now),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isFlat ? FontWeight.w600 : FontWeight.w400,
                  color: tokens.muted,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Container(
          decoration: tokens.raisedDecoration(
            radius: buttonRadius,
            depth: 0.65,
          ),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(buttonRadius),
            child: InkWell(
              onTap: onOpenNotifications,
              borderRadius: BorderRadius.circular(buttonRadius),
              child: SizedBox(
                width: 46,
                height: 46,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    Icon(
                      Icons.notifications_none_rounded,
                      color: tokens.ink,
                      size: 22,
                    ),
                    if (unreadCount > 0)
                      Positioned(
                        top: 7,
                        right: 7,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 8,
                            minHeight: 8,
                          ),
                          padding: unreadCount > 9
                              ? const EdgeInsets.symmetric(
                                  horizontal: 4,
                                  vertical: 2,
                                )
                              : EdgeInsets.zero,
                          decoration: BoxDecoration(
                            color: tokens.expense,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: unreadCount > 9
                              ? Text(
                                  unreadCount > 99 ? '99+' : '$unreadCount',
                                  style: TextStyle(
                                    color: tokens.onPrimary,
                                    fontSize: 8,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              : const SizedBox(width: 8, height: 8),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
