import 'package:daymark/core/utils/date_time_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DateTimeUtils.tryParseTimeOfDay', () {
    test('parses 12-hour AM/PM and 24-hour times', () {
      expect(DateTimeUtils.tryParseTimeOfDay('10:30 AM'), (
        hour: 10,
        minute: 30,
      ));
      expect(DateTimeUtils.tryParseTimeOfDay('12:00 AM'), (hour: 0, minute: 0));
      expect(DateTimeUtils.tryParseTimeOfDay('12:00 PM'), (
        hour: 12,
        minute: 0,
      ));
      expect(DateTimeUtils.tryParseTimeOfDay('4:05 PM'), (hour: 16, minute: 5));
      expect(DateTimeUtils.tryParseTimeOfDay('23:59'), (hour: 23, minute: 59));
    });

    test('returns null for invalid or empty time strings', () {
      expect(DateTimeUtils.tryParseTimeOfDay(null), isNull);
      expect(DateTimeUtils.tryParseTimeOfDay(''), isNull);
      expect(DateTimeUtils.tryParseTimeOfDay('invalid'), isNull);
      expect(DateTimeUtils.tryParseTimeOfDay('13:00 PM'), isNull);
      expect(DateTimeUtils.tryParseTimeOfDay('0:30 AM'), isNull);
      expect(DateTimeUtils.tryParseTimeOfDay('10:60 AM'), isNull);
      expect(DateTimeUtils.tryParseTimeOfDay('24:00'), isNull);
    });
  });

  group('DateTimeUtils date picker bounds', () {
    test(
      'allows dates beyond 2035 and adjusts for out-of-range initialDate',
      () {
        final ref = DateTime(2026, 12, 10);
        final normal = DateTime(2040, 5, 1);
        expect(
          DateTimeUtils.pickerLastDate(normal, referenceNow: ref).year,
          greaterThanOrEqualTo(2076),
        );

        final farFuture = DateTime(2100, 1, 1);
        expect(
          DateTimeUtils.pickerLastDate(farFuture, referenceNow: ref),
          DateTime(2100, 1, 1),
        );

        final pastInitial = DateTime(2018, 3, 15);
        expect(
          DateTimeUtils.pickerFirstDate(pastInitial, referenceNow: ref),
          DateTime(2018, 3, 15),
        );
      },
    );
  });

  group('DateTimeUtils Persian localization', () {
    test('localizes digits and AM/PM markers for fa', () {
      expect(DateTimeUtils.formatInt(15, 'fa'), '۱۵');
      expect(DateTimeUtils.formatDisplayTime('10:30 AM', 'fa'), '۱۰:۳۰ ق.ظ');
      expect(DateTimeUtils.formatDisplayTime('4:00 PM', 'fa'), '۴:۰۰ ب.ظ');
    });
  });
}
