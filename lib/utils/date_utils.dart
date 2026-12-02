/// Lightweight dynamic date formatting utilities so no screens display stale hardcoded dates.
class AppDateUtils {
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static const _weekdays = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun',
  ];

  static String shortMonthDay(DateTime dt) =>
      '${_months[dt.month - 1]} ${dt.day}';

  static String weekdayShort(DateTime dt) => _weekdays[dt.weekday - 1];

  static String todayLabel([DateTime? now]) {
    final dt = now ?? DateTime.now();
    return 'Today · ${shortMonthDay(dt)}';
  }

  static String tomorrowLabel([DateTime? now]) {
    final dt = (now ?? DateTime.now()).add(const Duration(days: 1));
    return '${weekdayShort(dt)} · ${shortMonthDay(dt)}';
  }

  static String fullToday([DateTime? now]) {
    final dt = now ?? DateTime.now();
    return '${_months[dt.month - 1]} ${dt.day}, ${dt.year}';
  }

  static String formatTimeNow([DateTime? now]) {
    final dt = now ?? DateTime.now();
    final hour12 = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
    final min = dt.minute.toString().padLeft(2, '0');
    final period = dt.hour >= 12 ? 'PM' : 'AM';
    return '$hour12:$min $period';
  }
}
