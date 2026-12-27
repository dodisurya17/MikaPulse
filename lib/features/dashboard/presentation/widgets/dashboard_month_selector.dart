import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_theme.dart';
import '../../../../core/localization/app_locale_provider.dart';
import '../../data/dashboard_summary_provider.dart';

class DashboardMonthSelector extends ConsumerWidget {
  const DashboardMonthSelector({super.key, required this.selectedMonth});

  final DateTime selectedMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final notifier = ref.read(dashboardSelectedMonthProvider.notifier);

    final now = DateTime.now();
    final currentMonth = DateTime(now.year, now.month);
    final earliestMonth = DateTime(2000, 1);
    final canGoPrevious = selectedMonth.isAfter(earliestMonth);
    final canGoNext = selectedMonth.isBefore(currentMonth);

    Future<void> openMonthPicker() async {
      final selectedDate = await showDatePicker(
        context: context,
        initialDate: selectedMonth,
        firstDate: DateTime(2000),
        lastDate: DateTime(now.year, now.month, now.day),
      );

      if (selectedDate != null && context.mounted) {
        notifier.selectMonth(selectedDate);
      }
    }

    final tokens = context.pulseTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: tokens.styleId == PulseInterfaceStyleId.neumorphism
          ? tokens.insetDecoration(radius: 18)
          : tokens.raisedDecoration(radius: 18, depth: 0.65),
      child: Row(
        children: [
          IconButton(
            onPressed: canGoPrevious ? notifier.previousMonth : null,
            icon: const Icon(Icons.chevron_left_rounded),
            color: tokens.ink,
            disabledColor: tokens.line,
          ),
          Expanded(
            child: InkWell(
              onTap: openMonthPicker,
              borderRadius: BorderRadius.circular(10),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 17,
                      color: tokens.primaryText,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      strings.formatMonthYear(selectedMonth),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: tokens.ink,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: tokens.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: canGoNext ? notifier.nextMonth : null,
            icon: const Icon(Icons.chevron_right_rounded),
            color: tokens.ink,
            disabledColor: tokens.line,
          ),
        ],
      ),
    );
  }
}
