import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_theme.dart';
import '../../data/dashboard_summary_provider.dart';

class DashboardMonthSelector extends ConsumerWidget {
  const DashboardMonthSelector({super.key, required this.selectedMonth});

  final DateTime selectedMonth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedMonth = this.selectedMonth;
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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: AppTheme.raisedDecoration(radius: 18),
      child: Row(
        children: [
          IconButton(
            onPressed: canGoPrevious ? notifier.previousMonth : null,
            icon: const Icon(Icons.chevron_left_rounded),
            color: AppTheme.ink,
            disabledColor: AppTheme.line,
            tooltip: 'Previous month',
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
                    const Icon(
                      Icons.calendar_month_rounded,
                      size: 17,
                      color: AppTheme.primary,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      DateFormat('MMMM yyyy', 'en_US').format(selectedMonth),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.ink,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 18,
                      color: AppTheme.muted,
                    ),
                  ],
                ),
              ),
            ),
          ),

          IconButton(
            onPressed: canGoNext ? notifier.nextMonth : null,
            icon: const Icon(Icons.chevron_right_rounded),
            color: AppTheme.ink,
            disabledColor: AppTheme.line,
            tooltip: 'Next month',
          ),
        ],
      ),
    );
  }
}
