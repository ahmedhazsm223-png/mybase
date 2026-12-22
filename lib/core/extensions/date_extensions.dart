extension DateX on DateTime {
  /// The same day at 00:00.
  DateTime get dateOnly => DateTime(year, month, day);

  bool isSameDay(DateTime other) =>
      year == other.year && month == other.month && day == other.day;

  bool get isToday => isSameDay(DateTime.now());
  bool get isTomorrow => isSameDay(DateTime.now().add(const Duration(days: 1)));
  bool get isYesterday =>
      isSameDay(DateTime.now().subtract(const Duration(days: 1)));

  DateTime addDays(int days) => DateTime(year, month, day + days, hour, minute);
}
