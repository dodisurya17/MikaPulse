import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';

class DashboardCategoryStyle {
  const DashboardCategoryStyle._();

  static IconData icon(String category) {
    switch (category) {
      case 'Food & Drink':
        return Icons.restaurant_rounded;
      case 'Transport':
        return Icons.directions_car_rounded;
      case 'Shopping':
        return Icons.shopping_bag_rounded;
      case 'Bills':
        return Icons.receipt_long_rounded;
      case 'Entertainment':
        return Icons.movie_rounded;
      case 'Health':
        return Icons.health_and_safety_rounded;
      case 'Education':
        return Icons.school_rounded;
      case 'Salary':
        return Icons.account_balance_wallet_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  static Color color(String category, {PulseThemeTokens? tokens}) =>
      (tokens ?? PulseThemeTokens.defaultTokens).categoryIconColor(category);

  static Color background(String category, {PulseThemeTokens? tokens}) =>
      (tokens ?? PulseThemeTokens.defaultTokens).categoryIconSurface(category);
}
