import 'package:daymark/l10n/app_localizations_en.dart';
import 'package:daymark/l10n/app_localizations_fa.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'AppLocalizationsEn and AppLocalizationsFa provide complete V1 keys',
    () {
      final en = AppLocalizationsEn();
      final fa = AppLocalizationsFa();

      expect(en.notificationsTitle, 'Upcoming Tasks');
      expect(fa.notificationsTitle, 'کارهای پیش رو');

      expect(en.markAllRead, 'Mark reviewed');
      expect(fa.markAllRead, 'بررسی شد');

      expect(en.reminderAtDueTime, 'At due time');
      expect(fa.reminderAtDueTime, 'در زمان سررسید');

      expect(en.backupRestoreTitle, 'Local Backup & Restore');
      expect(fa.backupRestoreTitle, 'پشتیبان‌گیری و بازیابی محلی');

      expect(en.aboutDaymarkTitle, 'About DAYMARK');
      expect(fa.aboutDaymarkTitle, 'درباره DAYMARK');

      expect(en.restoreSuccessToast('3', '2'), isNotEmpty);
      expect(fa.restoreSuccessToast('3', '2'), isNotEmpty);
    },
  );
}
