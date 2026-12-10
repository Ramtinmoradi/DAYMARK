/// Pure-Dart local calendar date, time, and locale-aware formatting utilities.
/// All dates are normalized to local calendar midnight [DateTime(y, m, d)]
/// to prevent off-by-one UTC timezone shifts.
abstract final class DateTimeUtils {
  static const List<String> _monthsEn = [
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

  static const List<String> _monthsFa = [
    'ژانویه',
    'فوریه',
    'مارس',
    'آوریل',
    'مه',
    'ژوئن',
    'ژوئیه',
    'اوت',
    'سپتامبر',
    'اکتبر',
    'نوامبر',
    'دسامبر',
  ];

  static const List<String> _weekdaysFullEn = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];

  static const List<String> _weekdaysFullFa = [
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنج‌شنبه',
    'جمعه',
    'شنبه',
    'یکشنبه',
  ];

  static const List<String> _weekdaysShortEn = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static const List<String> _weekdaysShortFa = [
    'دوشنبه',
    'سه‌شنبه',
    'چهارشنبه',
    'پنج‌شنبه',
    'جمعه',
    'شنبه',
    'یکشنبه',
  ];

  static const List<String> _persianDigits = [
    '۰',
    '۱',
    '۲',
    '۳',
    '۴',
    '۵',
    '۶',
    '۷',
    '۸',
    '۹',
  ];

  static String localizeDigits(String input, String localeCode) {
    if (localeCode != 'fa') return input;
    final buffer = StringBuffer();
    for (var i = 0; i < input.length; i++) {
      final code = input.codeUnitAt(i);
      if (code >= 48 && code <= 57) {
        buffer.write(_persianDigits[code - 48]);
      } else {
        buffer.writeCharCode(code);
      }
    }
    return buffer.toString();
  }

  static String formatInt(int value, [String localeCode = 'en']) {
    return localizeDigits(value.toString(), localeCode);
  }

  static DateTime dateOnly(DateTime dt) => DateTime(dt.year, dt.month, dt.day);

  static DateTime today() => dateOnly(DateTime.now());

  static DateTime pickerFirstDate(DateTime initial, {DateTime? referenceNow}) {
    final defaultFirst = DateTime(2020);
    final normalized = dateOnly(initial);
    return normalized.isBefore(defaultFirst) ? normalized : defaultFirst;
  }

  static DateTime pickerLastDate(DateTime initial, {DateTime? referenceNow}) {
    final now = referenceNow ?? DateTime.now();
    final defaultLast = DateTime(now.year + 50, 12, 31);
    final normalized = dateOnly(initial);
    return normalized.isAfter(defaultLast) ? normalized : defaultLast;
  }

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

  /// Strictly parses "10:30 AM", "4:00 PM", or "16:00" into 24-hour (hour, minute).
  /// Returns `null` if the string is empty or invalid.
  static ({int hour, int minute})? tryParseTimeOfDay(String? timeStr) {
    if (timeStr == null || timeStr.trim().isEmpty) return null;
    final match = RegExp(
      r'^(\d{1,2}):(\d{2})\s*(AM|PM)?$',
      caseSensitive: false,
    ).firstMatch(timeStr.trim());
    if (match == null) return null;

    var hour = int.tryParse(match.group(1)!);
    final minute = int.tryParse(match.group(2)!);
    if (hour == null || minute == null || minute < 0 || minute > 59) {
      return null;
    }

    final meridian = (match.group(3) ?? '').toUpperCase();
    if (meridian.isEmpty) {
      if (hour < 0 || hour > 23) return null;
      return (hour: hour, minute: minute);
    }

    if (hour < 1 || hour > 12) return null;
    if (meridian == 'PM' && hour < 12) hour += 12;
    if (meridian == 'AM' && hour == 12) hour = 0;
    return (hour: hour, minute: minute);
  }

  /// e.g. "Dec 5" (en) or "۵ دسامبر" (fa)
  static String formatShortDate(DateTime dt, [String localeCode = 'en']) {
    if (localeCode == 'fa') {
      final day = formatInt(dt.day, 'fa');
      final month = _monthsFa[dt.month - 1];
      return '$day $month';
    }
    final month = _monthsEn[dt.month - 1].substring(0, 3);
    return '$month ${dt.day}';
  }

  /// e.g. "Dec 5, 2026" (en) or "۵ دسامبر ۲۰۲۶" (fa)
  static String formatFullDate(DateTime dt, [String localeCode = 'en']) {
    if (localeCode == 'fa') {
      final day = formatInt(dt.day, 'fa');
      final month = _monthsFa[dt.month - 1];
      final year = formatInt(dt.year, 'fa');
      return '$day $month $year';
    }
    final month = _monthsEn[dt.month - 1].substring(0, 3);
    return '$month ${dt.day}, ${dt.year}';
  }

  /// e.g. "Saturday, Dec 5" (en) or "شنبه، ۵ دسامبر" (fa)
  static String formatHeaderDate(DateTime dt, [String localeCode = 'en']) {
    if (localeCode == 'fa') {
      final weekday = _weekdaysFullFa[dt.weekday - 1];
      return '$weekday، ${formatShortDate(dt, 'fa')}';
    }
    final weekday = _weekdaysFullEn[dt.weekday - 1];
    return '$weekday, ${formatShortDate(dt, 'en')}';
  }

  /// e.g. "Mon · Dec 7" (en) or "دوشنبه · ۷ دسامبر" (fa)
  static String formatWeekdayShortDate(
    DateTime dt, [
    String localeCode = 'en',
  ]) {
    if (localeCode == 'fa') {
      final weekday = _weekdaysShortFa[dt.weekday - 1];
      return '$weekday · ${formatShortDate(dt, 'fa')}';
    }
    final weekday = _weekdaysShortEn[dt.weekday - 1];
    return '$weekday · ${formatShortDate(dt, 'en')}';
  }

  /// e.g. "December 2026" (en) or "دسامبر ۲۰۲۶" (fa)
  static String formatMonthYear(
    int year,
    int month, [
    String localeCode = 'en',
  ]) {
    if (localeCode == 'fa') {
      return '${_monthsFa[month - 1]} ${formatInt(year, 'fa')}';
    }
    return '${_monthsEn[month - 1]} $year';
  }

  /// Formats stored 12h time string (e.g. "4:00 PM") for the active locale.
  static String formatDisplayTime(String timeStr, [String localeCode = 'en']) {
    if (localeCode != 'fa') return timeStr;
    final localized = localizeDigits(timeStr, 'fa');
    return localized
        .replaceAll('AM', 'ق.ظ')
        .replaceAll('PM', 'ب.ظ')
        .replaceAll('am', 'ق.ظ')
        .replaceAll('pm', 'ب.ظ');
  }

  /// Converts "4:00 PM" or "16:00" to "16:00" for chronological sorting.
  static String to24Hour(String? timeStr) {
    final parsed = tryParseTimeOfDay(timeStr);
    if (parsed == null) return '23:59';
    return '${parsed.hour.toString().padLeft(2, '0')}:'
        '${parsed.minute.toString().padLeft(2, '0')}';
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
