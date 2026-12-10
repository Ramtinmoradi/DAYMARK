import 'package:daymark/features/reminders/data/datasources/local_notification_datasource.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;

void main() {
  test('refreshes the current timezone and applies DST offsets', () async {
    var timezone = 'America/New_York';
    final dataSource = LocalNotificationDataSourceImpl(
      timezoneProvider: () async => TimezoneInfo(identifier: timezone),
    );

    await dataSource.refreshLocalTimezone();
    expect(tz.local.name, 'America/New_York');
    final winter = tz.TZDateTime(tz.local, 2026, 1, 15, 10);
    final summer = tz.TZDateTime(tz.local, 2026, 7, 15, 10);
    expect(winter.timeZoneOffset, const Duration(hours: -5));
    expect(summer.timeZoneOffset, const Duration(hours: -4));

    timezone = 'Europe/Berlin';
    await dataSource.refreshLocalTimezone();
    expect(tz.local.name, 'Europe/Berlin');
    final berlinSummer = tz.TZDateTime(tz.local, 2026, 7, 15, 10);
    expect(berlinSummer.timeZoneOffset, const Duration(hours: 2));
  });
}
