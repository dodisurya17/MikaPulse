import 'package:go_router/go_router.dart';

import 'package:myfinance/app/pulse_shell.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        name: 'home',
        builder: (context, state) => const PulseShell(),
      ),
    ],
  );
}
