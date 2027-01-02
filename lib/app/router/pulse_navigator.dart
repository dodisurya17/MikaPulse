import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Centralized named route paths for Mika PULSE.
abstract final class PulseRoutes {
  static const String home = '/';
  static const String wallets = '/wallets';
  static const String notifications = '/notifications';
  static const String appearance = '/appearance';
  static const String backup = '/backup';
  static const String myBike = '/my-bike';
  static const String myBikeOdometer = '/my-bike/odometer';
}

/// GoRouter-first navigation helper with safe fallback to [Navigator.push]
/// when a screen is mounted directly inside a standalone [MaterialApp]
/// (for example in isolated widget tests).
abstract final class PulseNavigator {
  static Future<T?> push<T extends Object?>(
    BuildContext context, {
    required String routePath,
    required WidgetBuilder fallbackBuilder,
  }) {
    final router = GoRouter.maybeOf(context);
    if (router != null) {
      return router.push<T>(routePath);
    }
    return Navigator.of(
      context,
    ).push<T>(MaterialPageRoute<T>(builder: fallbackBuilder));
  }
}
