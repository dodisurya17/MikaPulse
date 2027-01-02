import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/pulse_navigator.dart';
import '../../../../app/theme/app_theme.dart';
import '../../data/my_bike_provider.dart';
import '../../domain/my_bike_models.dart';
import '../pages/my_bike_dashboard_page.dart';

/// Compact Dashboard summary entry card for My Bike Ride & Maintenance Tracker.
class MyBikeHomeSummaryCard extends ConsumerWidget {
  const MyBikeHomeSummaryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.pulseTheme;
    final bikeAsync = ref.watch(myBikeDashboardDataProvider);

    return bikeAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (data) {
        final dateFmt = DateFormat('d MMM');
        final subtitle = data == null
            ? 'Set initial odometer baseline & weekly check reminders'
            : '${BikeMetricsFormatter.formatKm(data.profile.currentConfirmedOdometerKm)} confirmed'
                  '${data.profile.nextReminderAt != null && data.profile.reminderEnabled ? ' · Next check ${dateFmt.format(data.profile.nextReminderAt!)}' : ''}';

        return Container(
          decoration: tokens.raisedDecoration(radius: AppTheme.radiusCard),
          child: Material(
            type: MaterialType.transparency,
            borderRadius: BorderRadius.circular(AppTheme.radiusCard),
            child: InkWell(
              key: const ValueKey('home-my-bike-card'),
              borderRadius: BorderRadius.circular(AppTheme.radiusCard),
              onTap: () => unawaited(
                PulseNavigator.push<void>(
                  context,
                  routePath: PulseRoutes.myBike,
                  fallbackBuilder: (_) => const MyBikeDashboardPage(),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: tokens.iconWellDecoration(
                        fill: data?.hasOverdueReminder == true
                            ? tokens.warningSurface
                            : tokens.primarySurface,
                        accentColor: data?.hasOverdueReminder == true
                            ? tokens.warning
                            : tokens.primary,
                        radius: 14,
                      ),
                      child: Icon(
                        Icons.two_wheeler_rounded,
                        color: data?.hasOverdueReminder == true
                            ? tokens.warning
                            : tokens.iconWellForeground(tokens.primaryText),
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                data?.profile.name ?? 'My Bike',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w600,
                                  color: tokens.ink,
                                ),
                              ),
                              if (data?.hasOverdueReminder == true) ...[
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: tokens.warningSurface,
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    'DUE',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.w800,
                                      color: tokens.warning,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                          const SizedBox(height: 3),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: tokens.muted),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(Icons.chevron_right_rounded, color: tokens.muted),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
