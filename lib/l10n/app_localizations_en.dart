// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'DAYMARK';

  @override
  String get navToday => 'Today';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navProjects => 'Projects';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get welcomeTitle => 'Welcome to DAYMARK';

  @override
  String get welcomeSubtitle => 'What should we call you?';

  @override
  String get yourNameLabel => 'Your name';

  @override
  String get enterYourNameHint => 'Enter your name';

  @override
  String get continueAction => 'Continue';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get profileTitle => 'Profile';

  @override
  String get aboutDaymarkTitle => 'About DAYMARK';

  @override
  String get aboutDaymarkDescription =>
      'A local-first task manager designed to keep your plans private and available offline.';

  @override
  String get displayNameLabel => 'Display Name';

  @override
  String get noNameSet => 'No name set';

  @override
  String get saveAction => 'Save';

  @override
  String get nameSavedToast => 'Name saved';

  @override
  String get languageSectionTitle => 'Language';

  @override
  String get languageEnglish => 'English';

  @override
  String get languagePersian => 'فارسی';

  @override
  String get languageSavedToast => 'Language updated';

  @override
  String get openProfileSemantic => 'Open profile';

  @override
  String get profileSemantic => 'Profile';

  @override
  String get goBackSemantic => 'Go back';

  @override
  String get validationNameRequired => 'Please enter your name.';

  @override
  String greetingMorning(String name) {
    return 'Good morning, $name';
  }

  @override
  String get dailyProductivity => 'Daily Productivity';

  @override
  String tasksDoneSummary(String done, String total) {
    return '$done of $total tasks done';
  }

  @override
  String remainingToday(String count) {
    return '$count remaining today';
  }

  @override
  String nextTaskTime(String time) {
    return 'Next: $time';
  }

  @override
  String get allClear => 'All clear';

  @override
  String get noTasks => 'No tasks';

  @override
  String get allTodayCompleteTitle => 'All today\'s tasks complete';

  @override
  String get allTodayCompleteSubtitle =>
      'You have finished everything scheduled for today.';

  @override
  String get todaysTasks => 'Today\'s Tasks';

  @override
  String get seeAll => 'See all';

  @override
  String get noTasksTodayTitle => 'No tasks scheduled for today';

  @override
  String get noTasksTodayMessage => 'Add a task to plan your daily focus.';

  @override
  String get createTask => 'Create Task';

  @override
  String get upcomingDeadlines => 'Upcoming Deadlines';

  @override
  String get next7Days => 'Next 7 days';

  @override
  String get noUpcomingDeadlines => 'No upcoming deadlines in the next 7 days.';

  @override
  String get notificationsTitle => 'Upcoming Tasks';

  @override
  String get notificationsSemantic => 'Notifications';

  @override
  String get markAllRead => 'Mark reviewed';

  @override
  String get notificationsAllCaughtUp => 'All caught up. No upcoming tasks.';

  @override
  String get quickCreateTaskSemantic => 'Quick create task';

  @override
  String todayWithTime(String time) {
    return 'Today · $time';
  }

  @override
  String get allTasksTitle => 'All Tasks';

  @override
  String get loadingTasks => 'Loading tasks...';

  @override
  String activeCompletedSubtitle(String active, String completed) {
    return '$active active · $completed completed';
  }

  @override
  String get searchTasksHint => 'Search title, project, date, or priority...';

  @override
  String get clearSearchSemantic => 'Clear search';

  @override
  String filterAllCount(String count) {
    return 'All ($count)';
  }

  @override
  String filterUpcomingCount(String count) {
    return 'Upcoming ($count)';
  }

  @override
  String filterCompletedCount(String count) {
    return 'Completed ($count)';
  }

  @override
  String get sortDueDate => 'Due Date';

  @override
  String get sortPriority => 'Priority';

  @override
  String get overdueGroup => 'Overdue';

  @override
  String todayGroup(String date) {
    return 'Today · $date';
  }

  @override
  String tomorrowGroup(String date) {
    return 'Tomorrow · $date';
  }

  @override
  String priorityGroup(String priority) {
    return '$priority Priority';
  }

  @override
  String taskCountLabel(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String noTasksMatchQuery(String query) {
    return 'No tasks match \"$query\"';
  }

  @override
  String get tryAnotherKeyword =>
      'Try another keyword or clear the search bar.';

  @override
  String get noUpcomingTasksTitle => 'No upcoming tasks';

  @override
  String get noUpcomingTasksDesc =>
      'All scheduled tasks are completed or in the past.';

  @override
  String get noCompletedTasksTitle => 'No completed tasks yet';

  @override
  String get noCompletedTasksDesc =>
      'Check off a task to see it archived here.';

  @override
  String get noTasksYetTitle => 'No tasks yet';

  @override
  String get noTasksYetDesc => 'Create your first task to get started.';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get createNewTaskSemantic => 'Create new task';

  @override
  String get taskDetailsTitle => 'Task Details';

  @override
  String get moreOptionsTooltip => 'More task options';

  @override
  String get editTask => 'Edit Task';

  @override
  String get duplicateTask => 'Duplicate Task';

  @override
  String get deleteTask => 'Delete Task';

  @override
  String get taskNotFoundTitle => 'Task Not Found';

  @override
  String get taskNotFoundMessage =>
      'The requested task could not be found or may have been deleted.';

  @override
  String get returnToAllTasks => 'Return to All Tasks';

  @override
  String get noDescriptionProvided => 'No description provided.';

  @override
  String get dueDateLabel => 'Due Date';

  @override
  String get dueTimeLabel => 'Due Time';

  @override
  String get reminderLabel => 'Reminder';

  @override
  String reminderMinutesBefore(String minutes) {
    return '$minutes min before';
  }

  @override
  String get reminderHourBefore => '1 hour before';

  @override
  String get reminderOff => 'Off';

  @override
  String updatedDate(String date) {
    return 'Updated $date';
  }

  @override
  String createdDate(String date) {
    return 'Created $date';
  }

  @override
  String get subtasksTitle => 'Subtasks';

  @override
  String get noSubtasks => 'No subtasks';

  @override
  String subtasksProgress(String done, String total, String pct) {
    return '$done of $total · $pct%';
  }

  @override
  String get noSubtasksMessage =>
      'No subtasks yet. Add one below to break down this task.';

  @override
  String get addSubtaskHint => 'Add a subtask...';

  @override
  String get addSubtaskAction => 'Add Subtask';

  @override
  String get removeSubtaskTooltip => 'Remove subtask';

  @override
  String get markTaskComplete => 'Mark Task Complete';

  @override
  String get restoreCompletedTask => 'Restore Completed Task';

  @override
  String get deleteTaskConfirmTitle => 'Delete this task?';

  @override
  String get deleteTaskConfirmMessage =>
      'This action cannot be undone. All subtasks will also be removed.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get closeEditModalTooltip => 'Close edit modal';

  @override
  String get titleLabel => 'Title';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get projectLabel => 'Project';

  @override
  String get priorityLabel => 'Priority';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get unassignedLabel => 'Unassigned';

  @override
  String get createNewTaskTitle => 'Create New Task';

  @override
  String get cancelAndGoBackSemantic => 'Cancel and go back';

  @override
  String get taskTitleLabel => 'Task title';

  @override
  String get taskTitleHint => 'e.g. Prepare Q1 hiring plan';

  @override
  String get descriptionOptionalLabel => 'Description (optional)';

  @override
  String get descriptionHint => 'Add context, links, or deliverables...';

  @override
  String get reminderPreferenceTitle => 'Reminder Preference';

  @override
  String reminderMinutesBeforeDue(String minutes) {
    return '$minutes min before due time';
  }

  @override
  String get remindersOff => 'Reminders off';

  @override
  String get reminder15Min => '15 min';

  @override
  String get reminder30Min => '30 min';

  @override
  String get reminder1Hour => '1 hour';

  @override
  String get savingTask => 'Saving task...';

  @override
  String get taskSaved => 'Task saved.';

  @override
  String get viewTask => 'View Task';

  @override
  String get discardTaskTitle => 'Discard unsaved task?';

  @override
  String get discardTaskMessage =>
      'Your entered task details have not been saved yet.';

  @override
  String get discardAction => 'Discard';

  @override
  String get keepEditingAction => 'Keep Editing';

  @override
  String get projectsTitle => 'Projects';

  @override
  String activeWorkspaces(String count) {
    return '$count active workspaces';
  }

  @override
  String get createProjectSemantic => 'Create project';

  @override
  String get totalTasksLabel => 'Total Tasks';

  @override
  String get completedLabel => 'Completed';

  @override
  String get progressLabel => 'Progress';

  @override
  String get allLabel => 'All';

  @override
  String get noProjectsYetTitle => 'No projects yet';

  @override
  String get noProjectsCategoryTitle => 'No projects in this category';

  @override
  String get noProjectsMessage =>
      'Create a new project to organize your upcoming tasks.';

  @override
  String get createProjectAction => 'Create Project';

  @override
  String tasksCompletedCount(String done, String total) {
    return '$done / $total tasks completed';
  }

  @override
  String dueDateShort(String date) {
    return 'Due $date';
  }

  @override
  String get dueTbd => 'Due TBD';

  @override
  String get newProjectTitle => 'New Project';

  @override
  String get editProjectTitle => 'Edit Project';

  @override
  String get projectNameLabel => 'Project Name';

  @override
  String get projectNameHint => 'e.g. Q1 Marketing Launch';

  @override
  String get categoryLabel => 'Category';

  @override
  String get targetDateLabel => 'Target Date';

  @override
  String get saveProjectAction => 'Save Project';

  @override
  String get closeModalTooltip => 'Close modal';

  @override
  String get closeProjectDetailsTooltip => 'Close project details';

  @override
  String get noTasksInProject => 'No tasks in this project yet.';

  @override
  String get editProjectAction => 'Edit Project';

  @override
  String get deleteProjectAction => 'Delete Project';

  @override
  String get deleteProjectConfirmTitle => 'Delete this project?';

  @override
  String deleteProjectConfirmWithTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count tasks are assigned to this project. Deleting it will move those tasks to Unassigned.',
      one: '1 task is assigned to this project. Deleting it will move that task to Unassigned.',
    );
    return '$_temp0';
  }

  @override
  String get deleteProjectConfirmEmpty =>
      'No tasks are assigned to this project. This action cannot be undone.';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get todayButton => 'Today';

  @override
  String get previousMonthSemantic => 'Previous month';

  @override
  String get nextMonthSemantic => 'Next month';

  @override
  String scheduledCount(String count) {
    return '$count scheduled';
  }

  @override
  String noTasksScheduledFor(String date) {
    return 'No tasks scheduled for $date';
  }

  @override
  String get noTasksScheduledDesc =>
      'Schedule a task to plan work for this date.';

  @override
  String get scheduleTaskAction => 'Schedule a task';

  @override
  String daySemantic(String day) {
    return 'Day $day';
  }

  @override
  String get weekdaySunShort => 'S';

  @override
  String get weekdayMonShort => 'M';

  @override
  String get weekdayTueShort => 'T';

  @override
  String get weekdayWedShort => 'W';

  @override
  String get weekdayThuShort => 'T';

  @override
  String get weekdayFriShort => 'F';

  @override
  String get weekdaySatShort => 'S';

  @override
  String get priorityHigh => 'High';

  @override
  String get priorityMedium => 'Medium';

  @override
  String get priorityLow => 'Low';

  @override
  String get statusDone => 'Done';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusInProgress => 'In Progress';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusActive => 'Active';

  @override
  String get categoryProduct => 'Product';

  @override
  String get categoryClient => 'Client';

  @override
  String get categoryInternal => 'Internal';

  @override
  String toggleTaskSemantic(String title) {
    return 'Toggle $title';
  }

  @override
  String get taskMarkedComplete => 'Task marked complete';

  @override
  String get taskRestoredActive => 'Task restored to active';

  @override
  String get taskUpdated => 'Task updated';

  @override
  String get taskDuplicated => 'Task duplicated';

  @override
  String get subtaskAdded => 'Subtask added';

  @override
  String get projectCreated => 'Project created';

  @override
  String get projectUpdated => 'Project updated';

  @override
  String get projectDeleted => 'Project deleted. Tasks moved to Unassigned.';

  @override
  String get pageNotFoundTitle => 'Page Not Found';

  @override
  String pageNotFoundMessage(String uri) {
    return 'The requested route \"$uri\" does not exist.';
  }

  @override
  String get goToToday => 'Go to Today';

  @override
  String get storageUnavailableTitle => 'Storage Unavailable';

  @override
  String storageUnavailableMessage(String details) {
    return 'DAYMARK could not initialize local storage. Details: $details';
  }

  @override
  String get reminderAtDueTime => 'At due time';

  @override
  String get reminderAtDueTimeShort => 'At time';

  @override
  String get reminderPermissionDeniedBanner =>
      'Task saved, but notifications are disabled on this device.';

  @override
  String get reminderOpenSettings => 'Open Settings';

  @override
  String get reminderSkippedPastBanner =>
      'Task saved. Reminder was not scheduled because the reminder time is in the past.';

  @override
  String get reminderScheduledLabel => 'Reminder scheduled';

  @override
  String get reminderPermissionTitle => 'Notifications';

  @override
  String get reminderPermissionStatusLoading =>
      'Checking notification permission...';

  @override
  String get reminderPermissionNotRequested =>
      'Notifications have not been enabled.';

  @override
  String get reminderPermissionGranted => 'Notifications are enabled.';

  @override
  String get reminderPermissionDenied => 'Notification access was denied.';

  @override
  String get reminderPermissionPermanentlyDenied =>
      'Notification access is blocked. Open system settings to enable it.';

  @override
  String get reminderPermissionUnsupported =>
      'Notifications are unavailable on this platform.';

  @override
  String get reminderExactAlarmUnavailable =>
      'Exact alarms are unavailable; reminders will use the system fallback.';

  @override
  String get reminderEnableNotifications => 'Enable Notifications';

  @override
  String get reminderPermissionStatusError =>
      'Unable to check notification permission.';

  @override
  String get reminderPermissionActionError =>
      'Unable to update notification permission.';

  @override
  String get reminderSyncError => 'Unable to synchronize local reminders.';

  @override
  String get snoozeDurationLabel => 'Remind me later';

  @override
  String get snoozeDurationDescription =>
      'Choose how long DAYMARK waits before reminding you again.';

  @override
  String get snoozeDuration5Minutes => '5 minutes';

  @override
  String get snoozeDuration10Minutes => '10 minutes';

  @override
  String get snoozeDuration15Minutes => '15 minutes';

  @override
  String get snoozeDuration30Minutes => '30 minutes';

  @override
  String get snoozeDuration60Minutes => '60 minutes';

  @override
  String get snoozeDurationSavedToast => 'Snooze duration saved.';

  @override
  String get snoozeDurationSaveError => 'Unable to save snooze duration.';

  @override
  String get snoozeDurationLoadError => 'Unable to load snooze duration.';

  @override
  String get notificationActionDone => 'Done';

  @override
  String get notificationActionSnooze => 'Remind me later';

  @override
  String get notificationActionError =>
      'Unable to process the notification action.';

  @override
  String get backupRestoreTitle => 'Local Backup & Restore';

  @override
  String get backupRestoreSubtitle =>
      'Export or restore your tasks, projects, and settings offline as JSON.';

  @override
  String get exportBackupAction => 'Save Backup File';

  @override
  String get restoreBackupAction => 'Import Backup File';

  @override
  String get copyBackupAction => 'Copy JSON';

  @override
  String get backupCopiedToast => 'Backup JSON copied to clipboard';

  @override
  String get pasteBackupHint => 'Paste your DAYMARK backup JSON here...';

  @override
  String get restoreConfirmTitle => 'Replace current local data?';

  @override
  String restoreConfirmMessage(String taskCount, String projectCount) {
    return '$taskCount tasks and $projectCount projects from this backup will replace your current local data.';
  }

  @override
  String get restoreConfirmAction => 'Restore Backup';

  @override
  String restoreSuccessToast(String taskCount, String projectCount) {
    return 'Backup restored ($taskCount tasks, $projectCount projects)';
  }

  @override
  String get backupInvalidError => 'Invalid or unsupported backup JSON.';

  @override
  String get backupDuplicateIdError =>
      'Backup contains duplicate task or project IDs.';

  @override
  String get backupEmptyError => 'Please paste backup JSON first.';

  @override
  String get saveBackupFileDialog => 'Save DAYMARK backup';

  @override
  String get backupFileSavedToast => 'Backup file saved.';

  @override
  String get backupFilePickError => 'Unable to select a backup file.';

  @override
  String get backupFileSaveError => 'Unable to save the backup file.';

  @override
  String get validationTaskTitleRequired => 'Please enter a task title.';

  @override
  String get languageSaveError => 'Unable to save language preference.';
}
