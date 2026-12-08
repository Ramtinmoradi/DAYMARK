/// Pure-Dart local calendar date and time utilities.
/// All dates are normalized to local calendar midnight [DateTime(y, m, d)]
/// to prevent off-by-one UTC timezone shifts.
abstract final class DateTimeUtils {
  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  static const List<String> _weekdaysFull = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _weekdaysShort = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static DateTime today() => dateOnly(DateTime.now());

  static bool isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static bool isBeforeDay(DateTime a, DateTime b) =>
      dateOnly(a).isBefore(dateOnly(b));

  static DateTime addDays(DateTime dt, int offset) =>
      DateTime(dt.year, dt.month, dt.day + offset);

  static String toIsoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime parseLocalDate(String iso) {
    final parts = iso.split('-');
    if (parts.length != 3) {
      throw FormatException('Invalid ISO date: $iso');
    }
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }

  static DateTime? tryParseLocalDate(String? iso) {
    if (iso == null || iso.trim().isEmpty) return null;
    try {
      return parseLocalDate(iso.trim());
    } on FormatException {
      return null;
    }
  }

  /// e.g. "Dec 5"
  static String formatShortDate(DateTime dt) {
    final month = _months[dt.month - 1].substring(0, 3);
    return '$month ${dt.day}';
  }

  /// e.g. "Dec 5, 2026"
  static String formatFullDate(DateTime dt) {
    final month = _months[dt.month - 1].substring(0, 3);
    return '$month ${dt.day}, ${dt.year}';
  }

  /// e.g. "Saturday, Dec 5"
  static String formatHeaderDate(DateTime dt) {
    final weekday = _weekdaysFull[dt.weekday - 1];
    return '$weekday, ${formatShortDate(dt)}';
  }

  /// e.g. "Mon · Dec 7"
  static String formatWeekdayShortDate(DateTime dt) {
    final weekday = _weekdaysShort[dt.weekday - 1];
    return '$weekday · ${formatShortDate(dt)}';
  }

  /// e.g. "December 2026"
  static String formatMonthYear(int year, int month) =>
      '${_months[month - 1]} $year';

  /// Converts "4:00 PM" or "16:00" to "16:00" for chronological sorting.
  static String to24Hour(String? timeStr) {
    if (timeStr == null || timeStr.trim().isEmpty) return '23:59';
    final match =
        RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$', caseSensitive: false)
            .firstMatch(timeStr.trim());
    if (match == null) return timeStr.trim();
    var hour = int.parse(match.group(1)!);
    final minute = match.group(2)!;
    final meridian = (match.group(3) ?? '').toUpperCase();
    if (meridian == 'PM' && hour < 12) hour += 12;
    if (meridian == 'AM' && hour == 12) hour = 0;
    return '${hour.toString().padLeft(2, '0')}:$minute';
  }

  /// Converts "16:00" to "4:00 PM".
  static String to12Hour(String time24) {
    final parts = time24.split(':');
    if (parts.length < 2) return time24;
    final hour = int.tryParse(parts[0]) ?? 9;
    final minute = parts[1].padLeft(2, '0');
    final meridian = hour >= 12 ? 'PM' : 'AM';
    final h12 = hour % 12 == 0 ? 12 : hour % 12;
    return '$h12:$minute $meridian';
  }

  static int daysInMonth(int year, int month) =>
      DateTime(year, month + 1, 0).day;
}
