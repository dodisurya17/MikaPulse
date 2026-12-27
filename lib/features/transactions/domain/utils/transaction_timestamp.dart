/// Combines a selected calendar date with the current local clock time.
///
/// Date pickers return a DateTime at midnight. For transaction entry, we want
/// to preserve the chosen day while using the actual time at save time.
DateTime combineSelectedDateWithCurrentTime(
  DateTime selectedDate, {
  DateTime? currentTime,
}) {
  final clock = currentTime ?? DateTime.now();

  return DateTime(
    selectedDate.year,
    selectedDate.month,
    selectedDate.day,
    clock.hour,
    clock.minute,
    clock.second,
    clock.millisecond,
    clock.microsecond,
  );
}
