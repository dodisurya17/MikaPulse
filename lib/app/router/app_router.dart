import 'package:go_router/go_router.dart';

import 'package:myfinance/app/pulse_shell.dart';
import 'package:myfinance/app/router/pulse_navigator.dart';
import 'package:myfinance/app/startup/pulse_startup_screen.dart';
import 'package:myfinance/features/backup/presentation/pages/backup_page.dart';
import 'package:myfinance/features/my_bike/presentation/pages/my_bike_dashboard_page.dart';
import 'package:myfinance/features/my_bike/presentation/pages/odometer_input_page.dart';
import 'package:myfinance/features/notifications/presentation/pages/notifications_page.dart';
import 'package:myfinance/features/profile/presentation/pages/appearance_page.dart';
import 'package:myfinance/features/wallets/presentation/pages/wallets_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: PulseRoutes.home,
    routes: [
      GoRoute(
        path: PulseRoutes.home,
        name: 'home',
        builder: (context, state) =>
            const PulseStartupGate(child: PulseShell()),
      ),
      GoRoute(
        path: PulseRoutes.wallets,
        name: 'wallets',
        builder: (context, state) => const WalletsPage(),
      ),
      GoRoute(
        path: PulseRoutes.notifications,
        name: 'notifications',
        builder: (context, state) => const NotificationsPage(),
      ),
      GoRoute(
        path: PulseRoutes.appearance,
        name: 'appearance',
        builder: (context, state) => const AppearancePage(),
      ),
      GoRoute(
        path: PulseRoutes.backup,
        name: 'backup',
        builder: (context, state) => const BackupPage(),
      ),
      GoRoute(
        path: PulseRoutes.myBike,
        name: 'my-bike',
        builder: (context, state) => const MyBikeDashboardPage(),
      ),
      GoRoute(
        path: PulseRoutes.myBikeOdometer,
        name: 'my-bike-odometer',
        builder: (context, state) => const OdometerInputPage(),
      ),
    ],
  );
}
