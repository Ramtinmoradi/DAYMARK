// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Persian (`fa`).
class AppLocalizationsFa extends AppLocalizations {
  AppLocalizationsFa([String locale = 'fa']) : super(locale);

  @override
  String get appTitle => 'DAYMARK';

  @override
  String get navToday => 'امروز';

  @override
  String get navTasks => 'کارها';

  @override
  String get navProjects => 'پروژه‌ها';

  @override
  String get navCalendar => 'تقویم';

  @override
  String get welcomeTitle => 'به DAYMARK خوش آمدید';

  @override
  String get welcomeSubtitle => 'چه اسمی برای شما ثبت کنیم؟';

  @override
  String get yourNameLabel => 'نام شما';

  @override
  String get enterYourNameHint => 'نام خود را وارد کنید';

  @override
  String get continueAction => 'ادامه';

  @override
  String get skipForNow => 'فعلاً رد شود';

  @override
  String get profileTitle => 'پروفایل';

  @override
  String get aboutDaymarkTitle => 'درباره DAYMARK';

  @override
  String get aboutDaymarkDescription =>
      'مدیر کار آفلاین و محلی برای حفظ حریم خصوصی و دسترسی به برنامه‌ها بدون اینترنت.';

  @override
  String get displayNameLabel => 'نام نمایشی';

  @override
  String get noNameSet => 'نامی ثبت نشده است';

  @override
  String get saveAction => 'ذخیره';

  @override
  String get nameSavedToast => 'نام ذخیره شد';

  @override
  String get languageSectionTitle => 'زبان';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get languageSavedToast => 'زبان به‌روزرسانی شد';

  @override
  String get openProfileSemantic => 'باز کردن پروفایل';

  @override
  String get profileSemantic => 'پروفایل';

  @override
  String get goBackSemantic => 'بازگشت';

  @override
  String get validationNameRequired => 'لطفاً نام خود را وارد کنید.';

  @override
  String greetingMorning(String name) {
    return 'صبح بخیر، $name';
  }

  @override
  String get dailyProductivity => 'بهره‌وری روزانه';

  @override
  String tasksDoneSummary(String done, String total) {
    return '$done از $total کار انجام شده';
  }

  @override
  String remainingToday(String count) {
    return '$count کار باقی‌مانده برای امروز';
  }

  @override
  String nextTaskTime(String time) {
    return 'بعدی: $time';
  }

  @override
  String get allClear => 'همه انجام شد';

  @override
  String get noTasks => 'بدون کار';

  @override
  String get allTodayCompleteTitle => 'همه کارهای امروز انجام شد';

  @override
  String get allTodayCompleteSubtitle =>
      'تمام کارهای برنامه‌ریزی‌شده برای امروز را به پایان رساندید.';

  @override
  String get todaysTasks => 'کارهای امروز';

  @override
  String get seeAll => 'مشاهده همه';

  @override
  String get noTasksTodayTitle => 'کاری برای امروز برنامه‌ریزی نشده است';

  @override
  String get noTasksTodayMessage => 'برای تمرکز روزانه خود یک کار اضافه کنید.';

  @override
  String get createTask => 'ایجاد کار';

  @override
  String get upcomingDeadlines => 'مهلت‌های پیش رو';

  @override
  String get next7Days => '۷ روز آینده';

  @override
  String get noUpcomingDeadlines => 'در ۷ روز آینده مهلت پیش رویی وجود ندارد.';

  @override
  String get notificationsTitle => 'کارهای پیش رو';

  @override
  String get notificationsSemantic => 'اعلان‌ها';

  @override
  String get markAllRead => 'بررسی شد';

  @override
  String get notificationsAllCaughtUp =>
      'همه بررسی شد. کار پیش رویی وجود ندارد.';

  @override
  String get quickCreateTaskSemantic => 'ایجاد سریع کار';

  @override
  String todayWithTime(String time) {
    return 'امروز · $time';
  }

  @override
  String get allTasksTitle => 'همه کارها';

  @override
  String get loadingTasks => 'در حال بارگذاری کارها...';

  @override
  String activeCompletedSubtitle(String active, String completed) {
    return '$active فعال · $completed تکمیل‌شده';
  }

  @override
  String get searchTasksHint => 'جستجوی عنوان، پروژه، تاریخ یا اولویت...';

  @override
  String get clearSearchSemantic => 'پاک کردن جستجو';

  @override
  String filterAllCount(String count) {
    return 'همه ($count)';
  }

  @override
  String filterUpcomingCount(String count) {
    return 'پیش رو ($count)';
  }

  @override
  String filterCompletedCount(String count) {
    return 'تکمیل‌شده ($count)';
  }

  @override
  String get sortDueDate => 'تاریخ سررسید';

  @override
  String get sortPriority => 'اولویت';

  @override
  String get overdueGroup => 'عقب‌افتاده';

  @override
  String todayGroup(String date) {
    return 'امروز · $date';
  }

  @override
  String tomorrowGroup(String date) {
    return 'فردا · $date';
  }

  @override
  String priorityGroup(String priority) {
    return 'اولویت $priority';
  }

  @override
  String taskCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count کار',
      one: '۱ کار',
    );
    return '$_temp0';
  }

  @override
  String noTasksMatchQuery(String query) {
    return 'کاری مطابق «$query» یافت نشد';
  }

  @override
  String get tryAnotherKeyword =>
      'کلیدواژه دیگری امتحان کنید یا جستجو را پاک کنید.';

  @override
  String get noUpcomingTasksTitle => 'کار پیش رویی وجود ندارد';

  @override
  String get noUpcomingTasksDesc =>
      'همه کارهای زمان‌بندی‌شده تکمیل شده یا در گذشته هستند.';

  @override
  String get noCompletedTasksTitle => 'هنوز کار تکمیل‌شده‌ای وجود ندارد';

  @override
  String get noCompletedTasksDesc =>
      'برای مشاهده در این بخش، یک کار را تیک بزنید.';

  @override
  String get noTasksYetTitle => 'هنوز کاری ثبت نشده است';

  @override
  String get noTasksYetDesc => 'برای شروع، اولین کار خود را ایجاد کنید.';

  @override
  String get clearFilters => 'پاک کردن فیلترها';

  @override
  String get createNewTaskSemantic => 'ایجاد کار جدید';

  @override
  String get taskDetailsTitle => 'جزئیات کار';

  @override
  String get moreOptionsTooltip => 'گزینه‌های بیشتر کار';

  @override
  String get editTask => 'ویرایش کار';

  @override
  String get duplicateTask => 'تکثیر کار';

  @override
  String get deleteTask => 'حذف کار';

  @override
  String get taskNotFoundTitle => 'کار یافت نشد';

  @override
  String get taskNotFoundMessage =>
      'کار درخواستی یافت نشد یا ممکن است حذف شده باشد.';

  @override
  String get returnToAllTasks => 'بازگشت به همه کارها';

  @override
  String get noDescriptionProvided => 'توضیحی ثبت نشده است.';

  @override
  String get dueDateLabel => 'تاریخ سررسید';

  @override
  String get dueTimeLabel => 'ساعت سررسید';

  @override
  String get reminderLabel => 'یادآور';

  @override
  String reminderMinutesBefore(String minutes) {
    return '$minutes دقیقه قبل';
  }

  @override
  String get reminderHourBefore => '۱ ساعت قبل';

  @override
  String get reminderOff => 'خاموش';

  @override
  String updatedDate(String date) {
    return 'به‌روزرسانی $date';
  }

  @override
  String createdDate(String date) {
    return 'ایجادشده در $date';
  }

  @override
  String get subtasksTitle => 'زیرکارها';

  @override
  String get noSubtasks => 'بدون زیرکار';

  @override
  String subtasksProgress(String done, String total, String pct) {
    return '$done از $total · $pct٪';
  }

  @override
  String get noSubtasksMessage =>
      'هنوز زیرکاری وجود ندارد. برای خرد کردن این کار، موردی اضافه کنید.';

  @override
  String get addSubtaskHint => 'افزودن زیرکار...';

  @override
  String get addSubtaskAction => 'افزودن زیرکار';

  @override
  String get removeSubtaskTooltip => 'حذف زیرکار';

  @override
  String get markTaskComplete => 'علامت‌گذاری به‌عنوان تکمیل‌شده';

  @override
  String get restoreCompletedTask => 'بازگردانی کار تکمیل‌شده';

  @override
  String get deleteTaskConfirmTitle => 'این کار حذف شود؟';

  @override
  String get deleteTaskConfirmMessage =>
      'این عملیات قابل بازگشت نیست. همه زیرکارها نیز حذف خواهند شد.';

  @override
  String get cancelAction => 'انصراف';

  @override
  String get closeEditModalTooltip => 'بستن پنجره ویرایش';

  @override
  String get titleLabel => 'عنوان';

  @override
  String get descriptionLabel => 'توضیحات';

  @override
  String get projectLabel => 'پروژه';

  @override
  String get priorityLabel => 'اولویت';

  @override
  String get saveChanges => 'ذخیره تغییرات';

  @override
  String get unassignedLabel => 'بدون پروژه';

  @override
  String get createNewTaskTitle => 'ایجاد کار جدید';

  @override
  String get cancelAndGoBackSemantic => 'لغو و بازگشت';

  @override
  String get taskTitleLabel => 'عنوان کار';

  @override
  String get taskTitleHint => 'مثلاً: آماده‌سازی برنامه استخدام سه‌ماهه اول';

  @override
  String get descriptionOptionalLabel => 'توضیحات (اختیاری)';

  @override
  String get descriptionHint => 'جزئیات، لینک‌ها یا خروجی‌ها را اضافه کنید...';

  @override
  String get reminderPreferenceTitle => 'تنظیم یادآور';

  @override
  String reminderMinutesBeforeDue(String minutes) {
    return '$minutes دقیقه قبل از موعد';
  }

  @override
  String get remindersOff => 'یادآورها خاموش است';

  @override
  String get reminder15Min => '۱۵ دقیقه';

  @override
  String get reminder30Min => '۳۰ دقیقه';

  @override
  String get reminder1Hour => '۱ ساعت';

  @override
  String get savingTask => 'در حال ذخیره کار...';

  @override
  String get taskSaved => 'کار ذخیره شد.';

  @override
  String get viewTask => 'مشاهده کار';

  @override
  String get discardTaskTitle => 'کار ذخیره‌نشده نادیده گرفته شود؟';

  @override
  String get discardTaskMessage => 'جزئیات واردشده هنوز ذخیره نشده‌اند.';

  @override
  String get discardAction => 'نادیده گرفتن';

  @override
  String get keepEditingAction => 'ادامه ویرایش';

  @override
  String get projectsTitle => 'پروژه‌ها';

  @override
  String activeWorkspaces(String count) {
    return '$count فضای کاری فعال';
  }

  @override
  String get createProjectSemantic => 'ایجاد پروژه';

  @override
  String get totalTasksLabel => 'کل کارها';

  @override
  String get completedLabel => 'تکمیل‌شده';

  @override
  String get progressLabel => 'پیشرفت';

  @override
  String get allLabel => 'همه';

  @override
  String get noProjectsYetTitle => 'هنوز پروژه‌ای وجود ندارد';

  @override
  String get noProjectsCategoryTitle => 'پروژه‌ای در این دسته‌بندی وجود ندارد';

  @override
  String get noProjectsMessage =>
      'برای سازمان‌دهی کارهای پیش رو یک پروژه جدید ایجاد کنید.';

  @override
  String get createProjectAction => 'ایجاد پروژه';

  @override
  String tasksCompletedCount(String done, String total) {
    return '$done از $total کار تکمیل شده';
  }

  @override
  String dueDateShort(String date) {
    return 'موعد $date';
  }

  @override
  String get dueTbd => 'موعد نامشخص';

  @override
  String get newProjectTitle => 'پروژه جدید';

  @override
  String get editProjectTitle => 'ویرایش پروژه';

  @override
  String get projectNameLabel => 'نام پروژه';

  @override
  String get projectNameHint => 'مثلاً: راه‌اندازی کمپین بازاریابی';

  @override
  String get categoryLabel => 'دسته‌بندی';

  @override
  String get targetDateLabel => 'تاریخ هدف';

  @override
  String get saveProjectAction => 'ذخیره پروژه';

  @override
  String get closeModalTooltip => 'بستن پنجره';

  @override
  String get closeProjectDetailsTooltip => 'بستن جزئیات پروژه';

  @override
  String get noTasksInProject => 'هنوز کاری در این پروژه وجود ندارد.';

  @override
  String get editProjectAction => 'ویرایش پروژه';

  @override
  String get deleteProjectAction => 'حذف پروژه';

  @override
  String get deleteProjectConfirmTitle => 'این پروژه حذف شود؟';

  @override
  String deleteProjectConfirmWithTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count کار به این پروژه اختصاص داده شده است. با حذف آن، این کارها به بخش بدون پروژه منتقل می‌شوند.',
      one: '۱ کار به این پروژه اختصاص داده شده است. با حذف آن، این کار به بخش بدون پروژه منتقل می‌شود.',
    );
    return '$_temp0';
  }

  @override
  String get deleteProjectConfirmEmpty =>
      'هیچ کاری به این پروژه اختصاص داده نشده است. این عملیات قابل بازگشت نیست.';

  @override
  String get calendarTitle => 'تقویم';

  @override
  String get todayButton => 'امروز';

  @override
  String get previousMonthSemantic => 'ماه قبل';

  @override
  String get nextMonthSemantic => 'ماه بعد';

  @override
  String scheduledCount(String count) {
    return '$count زمان‌بندی‌شده';
  }

  @override
  String noTasksScheduledFor(String date) {
    return 'کاری برای $date زمان‌بندی نشده است';
  }

  @override
  String get noTasksScheduledDesc =>
      'برای برنامه‌ریزی این تاریخ یک کار زمان‌بندی کنید.';

  @override
  String get scheduleTaskAction => 'زمان‌بندی یک کار';

  @override
  String daySemantic(String day) {
    return 'روز $day';
  }

  @override
  String get weekdaySunShort => 'ی';

  @override
  String get weekdayMonShort => 'د';

  @override
  String get weekdayTueShort => 'س';

  @override
  String get weekdayWedShort => 'چ';

  @override
  String get weekdayThuShort => 'پ';

  @override
  String get weekdayFriShort => 'ج';

  @override
  String get weekdaySatShort => 'ش';

  @override
  String get priorityHigh => 'بالا';

  @override
  String get priorityMedium => 'متوسط';

  @override
  String get priorityLow => 'پایین';

  @override
  String get statusDone => 'انجام شد';

  @override
  String get statusCompleted => 'تکمیل‌شده';

  @override
  String get statusInProgress => 'در حال انجام';

  @override
  String get statusOverdue => 'عقب‌افتاده';

  @override
  String get statusActive => 'فعال';

  @override
  String get categoryProduct => 'محصول';

  @override
  String get categoryClient => 'مشتری';

  @override
  String get categoryInternal => 'داخلی';

  @override
  String toggleTaskSemantic(String title) {
    return 'تغییر وضعیت $title';
  }

  @override
  String get taskMarkedComplete => 'کار به‌عنوان تکمیل‌شده علامت خورد';

  @override
  String get taskRestoredActive => 'کار به حالت فعال بازگردانی شد';

  @override
  String get taskUpdated => 'کار به‌روزرسانی شد';

  @override
  String get taskDuplicated => 'کار تکثیر شد';

  @override
  String get subtaskAdded => 'زیرکار اضافه شد';

  @override
  String get projectCreated => 'پروژه ایجاد شد';

  @override
  String get projectUpdated => 'پروژه به‌روزرسانی شد';

  @override
  String get projectDeleted =>
      'پروژه حذف شد. کارها به بخش بدون پروژه منتقل شدند.';

  @override
  String get pageNotFoundTitle => 'صفحه یافت نشد';

  @override
  String pageNotFoundMessage(String uri) {
    return 'مسیر درخواستی «$uri» وجود ندارد.';
  }

  @override
  String get goToToday => 'رفتن به امروز';

  @override
  String get storageUnavailableTitle => 'حافظه در دسترس نیست';

  @override
  String storageUnavailableMessage(String details) {
    return 'DAYMARK نتوانست حافظه محلی را راه‌اندازی کند. جزئیات: $details';
  }

  @override
  String get reminderAtDueTime => 'در زمان سررسید';

  @override
  String get reminderAtDueTimeShort => 'به‌موقع';

  @override
  String get reminderPermissionDeniedBanner =>
      'کار ذخیره شد، اما اعلان‌ها در این دستگاه غیرفعال هستند.';

  @override
  String get reminderOpenSettings => 'باز کردن تنظیمات';

  @override
  String get reminderSkippedPastBanner =>
      'کار ذخیره شد. یادآور زمان‌بندی نشد زیرا زمان آن گذشته است.';

  @override
  String get reminderScheduledLabel => 'یادآور زمان‌بندی شد';

  @override
  String get reminderPermissionTitle => 'اعلان‌ها';

  @override
  String get reminderPermissionStatusLoading => 'در حال بررسی مجوز اعلان‌ها...';

  @override
  String get reminderPermissionNotRequested => 'اعلان‌ها فعال نشده‌اند.';

  @override
  String get reminderPermissionGranted => 'اعلان‌ها فعال هستند.';

  @override
  String get reminderPermissionDenied => 'دسترسی به اعلان‌ها رد شده است.';

  @override
  String get reminderPermissionPermanentlyDenied =>
      'دسترسی به اعلان‌ها مسدود است. برای فعال‌سازی به تنظیمات دستگاه بروید.';

  @override
  String get reminderPermissionUnsupported =>
      'اعلان‌ها در این پلتفرم در دسترس نیستند.';

  @override
  String get reminderExactAlarmUnavailable =>
      'هشدار دقیق در دسترس نیست؛ یادآورها با روش جایگزین سیستم زمان‌بندی می‌شوند.';

  @override
  String get reminderEnableNotifications => 'فعال‌سازی اعلان‌ها';

  @override
  String get reminderPermissionStatusError =>
      'بررسی مجوز اعلان‌ها امکان‌پذیر نشد.';

  @override
  String get reminderPermissionActionError =>
      'به‌روزرسانی مجوز اعلان‌ها امکان‌پذیر نشد.';

  @override
  String get reminderSyncError => 'همگام‌سازی یادآورها امکان‌پذیر نشد.';

  @override
  String get snoozeDurationLabel => 'یادآوری بعدی';

  @override
  String get snoozeDurationDescription =>
      'انتخاب کنید DAYMARK چند دقیقه بعد دوباره یادآوری کند.';

  @override
  String get snoozeDuration5Minutes => '۵ دقیقه';

  @override
  String get snoozeDuration10Minutes => '۱۰ دقیقه';

  @override
  String get snoozeDuration15Minutes => '۱۵ دقیقه';

  @override
  String get snoozeDuration30Minutes => '۳۰ دقیقه';

  @override
  String get snoozeDuration60Minutes => '۶۰ دقیقه';

  @override
  String get snoozeDurationSavedToast => 'مدت یادآوری بعدی ذخیره شد.';

  @override
  String get snoozeDurationSaveError =>
      'ذخیره مدت یادآوری بعدی امکان‌پذیر نشد.';

  @override
  String get snoozeDurationLoadError =>
      'بارگذاری مدت یادآوری بعدی امکان‌پذیر نشد.';

  @override
  String get notificationActionDone => 'انجام شد';

  @override
  String get notificationActionSnooze => 'بعداً یادآوری کن';

  @override
  String get notificationActionError => 'پردازش اقدام اعلان امکان‌پذیر نشد.';

  @override
  String get backupRestoreTitle => 'پشتیبان‌گیری و بازیابی محلی';

  @override
  String get backupRestoreSubtitle =>
      'خروجی یا بازیابی آفلاین کارها، پروژه‌ها و تنظیمات در قالب JSON.';

  @override
  String get exportBackupAction => 'ذخیره فایل پشتیبان';

  @override
  String get restoreBackupAction => 'ورود فایل پشتیبان';

  @override
  String get copyBackupAction => 'کپی JSON';

  @override
  String get backupCopiedToast => 'JSON پشتیبان در حافظه کپی شد';

  @override
  String get pasteBackupHint =>
      'متن JSON پشتیبان DAYMARK را اینجا جای‌گذاری کنید...';

  @override
  String get restoreConfirmTitle => 'جایگزینی داده‌های فعلی؟';

  @override
  String restoreConfirmMessage(String taskCount, String projectCount) {
    return '$taskCount کار و $projectCount پروژه از این پشتیبان جایگزین داده‌های فعلی شما خواهد شد.';
  }

  @override
  String get restoreConfirmAction => 'بازیابی پشتیبان';

  @override
  String restoreSuccessToast(String taskCount, String projectCount) {
    return 'پشتیبان بازیابی شد ($taskCount کار، $projectCount پروژه)';
  }

  @override
  String get backupInvalidError =>
      'فایل پشتیبان JSON نامعتبر یا پشتیبانی‌نشده است.';

  @override
  String get backupDuplicateIdError =>
      'پشتیبانی دارای شناسه‌های تکراری کار یا پروژه است.';

  @override
  String get backupEmptyError => 'لطفاً ابتدا متن JSON پشتیبان را وارد کنید.';

  @override
  String get saveBackupFileDialog => 'ذخیره پشتیبان DAYMARK';

  @override
  String get backupFileSavedToast => 'فایل پشتیبان ذخیره شد.';

  @override
  String get backupFilePickError => 'انتخاب فایل پشتیبان امکان‌پذیر نشد.';

  @override
  String get backupFileSaveError => 'ذخیره فایل پشتیبان امکان‌پذیر نشد.';

  @override
  String get validationTaskTitleRequired => 'لطفاً عنوان کار را وارد کنید.';

  @override
  String get languageSaveError => 'ذخیره تنظیم زبان امکان‌پذیر نشد.';
}
