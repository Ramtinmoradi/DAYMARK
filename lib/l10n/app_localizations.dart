import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'DAYMARK'**
  String get appTitle;

  /// No description provided for @navToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get navToday;

  /// No description provided for @navTasks.
  ///
  /// In en, this message translates to:
  /// **'Tasks'**
  String get navTasks;

  /// No description provided for @navProjects.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get navProjects;

  /// No description provided for @navCalendar.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get navCalendar;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to DAYMARK'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'What should we call you?'**
  String get welcomeSubtitle;

  /// No description provided for @yourNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Your name'**
  String get yourNameLabel;

  /// No description provided for @enterYourNameHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get enterYourNameHint;

  /// No description provided for @continueAction.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueAction;

  /// No description provided for @skipForNow.
  ///
  /// In en, this message translates to:
  /// **'Skip for now'**
  String get skipForNow;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @aboutDaymarkTitle.
  ///
  /// In en, this message translates to:
  /// **'About DAYMARK'**
  String get aboutDaymarkTitle;

  /// No description provided for @aboutDaymarkDescription.
  ///
  /// In en, this message translates to:
  /// **'A local-first task manager designed to keep your plans private and available offline.'**
  String get aboutDaymarkDescription;

  /// No description provided for @displayNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Display Name'**
  String get displayNameLabel;

  /// No description provided for @noNameSet.
  ///
  /// In en, this message translates to:
  /// **'No name set'**
  String get noNameSet;

  /// No description provided for @saveAction.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveAction;

  /// No description provided for @nameSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Name saved'**
  String get nameSavedToast;

  /// No description provided for @languageSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSectionTitle;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languagePersian.
  ///
  /// In en, this message translates to:
  /// **'فارسی'**
  String get languagePersian;

  /// No description provided for @languageSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Language updated'**
  String get languageSavedToast;

  /// No description provided for @openProfileSemantic.
  ///
  /// In en, this message translates to:
  /// **'Open profile'**
  String get openProfileSemantic;

  /// No description provided for @profileSemantic.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileSemantic;

  /// No description provided for @goBackSemantic.
  ///
  /// In en, this message translates to:
  /// **'Go back'**
  String get goBackSemantic;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name.'**
  String get validationNameRequired;

  /// No description provided for @greetingMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning, {name}'**
  String greetingMorning(String name);

  /// No description provided for @dailyProductivity.
  ///
  /// In en, this message translates to:
  /// **'Daily Productivity'**
  String get dailyProductivity;

  /// No description provided for @tasksDoneSummary.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} tasks done'**
  String tasksDoneSummary(String done, String total);

  /// No description provided for @remainingToday.
  ///
  /// In en, this message translates to:
  /// **'{count} remaining today'**
  String remainingToday(String count);

  /// No description provided for @nextTaskTime.
  ///
  /// In en, this message translates to:
  /// **'Next: {time}'**
  String nextTaskTime(String time);

  /// No description provided for @allClear.
  ///
  /// In en, this message translates to:
  /// **'All clear'**
  String get allClear;

  /// No description provided for @noTasks.
  ///
  /// In en, this message translates to:
  /// **'No tasks'**
  String get noTasks;

  /// No description provided for @allTodayCompleteTitle.
  ///
  /// In en, this message translates to:
  /// **'All today\'s tasks complete'**
  String get allTodayCompleteTitle;

  /// No description provided for @allTodayCompleteSubtitle.
  ///
  /// In en, this message translates to:
  /// **'You have finished everything scheduled for today.'**
  String get allTodayCompleteSubtitle;

  /// No description provided for @todaysTasks.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Tasks'**
  String get todaysTasks;

  /// No description provided for @seeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get seeAll;

  /// No description provided for @noTasksTodayTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks scheduled for today'**
  String get noTasksTodayTitle;

  /// No description provided for @noTasksTodayMessage.
  ///
  /// In en, this message translates to:
  /// **'Add a task to plan your daily focus.'**
  String get noTasksTodayMessage;

  /// No description provided for @createTask.
  ///
  /// In en, this message translates to:
  /// **'Create Task'**
  String get createTask;

  /// No description provided for @upcomingDeadlines.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Deadlines'**
  String get upcomingDeadlines;

  /// No description provided for @next7Days.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get next7Days;

  /// No description provided for @noUpcomingDeadlines.
  ///
  /// In en, this message translates to:
  /// **'No upcoming deadlines in the next 7 days.'**
  String get noUpcomingDeadlines;

  /// No description provided for @notificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Upcoming Tasks'**
  String get notificationsTitle;

  /// No description provided for @notificationsSemantic.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsSemantic;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get markAllRead;

  /// No description provided for @notificationsAllCaughtUp.
  ///
  /// In en, this message translates to:
  /// **'All caught up. No upcoming tasks.'**
  String get notificationsAllCaughtUp;

  /// No description provided for @quickCreateTaskSemantic.
  ///
  /// In en, this message translates to:
  /// **'Quick create task'**
  String get quickCreateTaskSemantic;

  /// No description provided for @todayWithTime.
  ///
  /// In en, this message translates to:
  /// **'Today · {time}'**
  String todayWithTime(String time);

  /// No description provided for @allTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'All Tasks'**
  String get allTasksTitle;

  /// No description provided for @loadingTasks.
  ///
  /// In en, this message translates to:
  /// **'Loading tasks...'**
  String get loadingTasks;

  /// No description provided for @activeCompletedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'{active} active · {completed} completed'**
  String activeCompletedSubtitle(String active, String completed);

  /// No description provided for @searchTasksHint.
  ///
  /// In en, this message translates to:
  /// **'Search title, project, date, or priority...'**
  String get searchTasksHint;

  /// No description provided for @clearSearchSemantic.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearchSemantic;

  /// No description provided for @filterAllCount.
  ///
  /// In en, this message translates to:
  /// **'All ({count})'**
  String filterAllCount(String count);

  /// No description provided for @filterUpcomingCount.
  ///
  /// In en, this message translates to:
  /// **'Upcoming ({count})'**
  String filterUpcomingCount(String count);

  /// No description provided for @filterCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'Completed ({count})'**
  String filterCompletedCount(String count);

  /// No description provided for @sortDueDate.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get sortDueDate;

  /// No description provided for @sortPriority.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get sortPriority;

  /// No description provided for @overdueGroup.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueGroup;

  /// No description provided for @todayGroup.
  ///
  /// In en, this message translates to:
  /// **'Today · {date}'**
  String todayGroup(String date);

  /// No description provided for @tomorrowGroup.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow · {date}'**
  String tomorrowGroup(String date);

  /// No description provided for @priorityGroup.
  ///
  /// In en, this message translates to:
  /// **'{priority} Priority'**
  String priorityGroup(String priority);

  /// No description provided for @taskCountLabel.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String taskCountLabel(int count);

  /// No description provided for @noTasksMatchQuery.
  ///
  /// In en, this message translates to:
  /// **'No tasks match \"{query}\"'**
  String noTasksMatchQuery(String query);

  /// No description provided for @tryAnotherKeyword.
  ///
  /// In en, this message translates to:
  /// **'Try another keyword or clear the search bar.'**
  String get tryAnotherKeyword;

  /// No description provided for @noUpcomingTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'No upcoming tasks'**
  String get noUpcomingTasksTitle;

  /// No description provided for @noUpcomingTasksDesc.
  ///
  /// In en, this message translates to:
  /// **'All scheduled tasks are completed or in the past.'**
  String get noUpcomingTasksDesc;

  /// No description provided for @noCompletedTasksTitle.
  ///
  /// In en, this message translates to:
  /// **'No completed tasks yet'**
  String get noCompletedTasksTitle;

  /// No description provided for @noCompletedTasksDesc.
  ///
  /// In en, this message translates to:
  /// **'Check off a task to see it archived here.'**
  String get noCompletedTasksDesc;

  /// No description provided for @noTasksYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No tasks yet'**
  String get noTasksYetTitle;

  /// No description provided for @noTasksYetDesc.
  ///
  /// In en, this message translates to:
  /// **'Create your first task to get started.'**
  String get noTasksYetDesc;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @createNewTaskSemantic.
  ///
  /// In en, this message translates to:
  /// **'Create new task'**
  String get createNewTaskSemantic;

  /// No description provided for @taskDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Details'**
  String get taskDetailsTitle;

  /// No description provided for @moreOptionsTooltip.
  ///
  /// In en, this message translates to:
  /// **'More task options'**
  String get moreOptionsTooltip;

  /// No description provided for @editTask.
  ///
  /// In en, this message translates to:
  /// **'Edit Task'**
  String get editTask;

  /// No description provided for @duplicateTask.
  ///
  /// In en, this message translates to:
  /// **'Duplicate Task'**
  String get duplicateTask;

  /// No description provided for @deleteTask.
  ///
  /// In en, this message translates to:
  /// **'Delete Task'**
  String get deleteTask;

  /// No description provided for @taskNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Task Not Found'**
  String get taskNotFoundTitle;

  /// No description provided for @taskNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The requested task could not be found or may have been deleted.'**
  String get taskNotFoundMessage;

  /// No description provided for @returnToAllTasks.
  ///
  /// In en, this message translates to:
  /// **'Return to All Tasks'**
  String get returnToAllTasks;

  /// No description provided for @noDescriptionProvided.
  ///
  /// In en, this message translates to:
  /// **'No description provided.'**
  String get noDescriptionProvided;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Date'**
  String get dueDateLabel;

  /// No description provided for @dueTimeLabel.
  ///
  /// In en, this message translates to:
  /// **'Due Time'**
  String get dueTimeLabel;

  /// No description provided for @reminderLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminderLabel;

  /// No description provided for @reminderMinutesBefore.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before'**
  String reminderMinutesBefore(String minutes);

  /// No description provided for @reminderHourBefore.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get reminderHourBefore;

  /// No description provided for @reminderOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reminderOff;

  /// No description provided for @updatedDate.
  ///
  /// In en, this message translates to:
  /// **'Updated {date}'**
  String updatedDate(String date);

  /// No description provided for @createdDate.
  ///
  /// In en, this message translates to:
  /// **'Created {date}'**
  String createdDate(String date);

  /// No description provided for @subtasksTitle.
  ///
  /// In en, this message translates to:
  /// **'Subtasks'**
  String get subtasksTitle;

  /// No description provided for @noSubtasks.
  ///
  /// In en, this message translates to:
  /// **'No subtasks'**
  String get noSubtasks;

  /// No description provided for @subtasksProgress.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} · {pct}%'**
  String subtasksProgress(String done, String total, String pct);

  /// No description provided for @noSubtasksMessage.
  ///
  /// In en, this message translates to:
  /// **'No subtasks yet. Add one below to break down this task.'**
  String get noSubtasksMessage;

  /// No description provided for @addSubtaskHint.
  ///
  /// In en, this message translates to:
  /// **'Add a subtask...'**
  String get addSubtaskHint;

  /// No description provided for @addSubtaskAction.
  ///
  /// In en, this message translates to:
  /// **'Add Subtask'**
  String get addSubtaskAction;

  /// No description provided for @removeSubtaskTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove subtask'**
  String get removeSubtaskTooltip;

  /// No description provided for @markTaskComplete.
  ///
  /// In en, this message translates to:
  /// **'Mark Task Complete'**
  String get markTaskComplete;

  /// No description provided for @restoreCompletedTask.
  ///
  /// In en, this message translates to:
  /// **'Restore Completed Task'**
  String get restoreCompletedTask;

  /// No description provided for @deleteTaskConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this task?'**
  String get deleteTaskConfirmTitle;

  /// No description provided for @deleteTaskConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone. All subtasks will also be removed.'**
  String get deleteTaskConfirmMessage;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @closeEditModalTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close edit modal'**
  String get closeEditModalTooltip;

  /// No description provided for @titleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get titleLabel;

  /// No description provided for @descriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get descriptionLabel;

  /// No description provided for @projectLabel.
  ///
  /// In en, this message translates to:
  /// **'Project'**
  String get projectLabel;

  /// No description provided for @priorityLabel.
  ///
  /// In en, this message translates to:
  /// **'Priority'**
  String get priorityLabel;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @unassignedLabel.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassignedLabel;

  /// No description provided for @createNewTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Create New Task'**
  String get createNewTaskTitle;

  /// No description provided for @cancelAndGoBackSemantic.
  ///
  /// In en, this message translates to:
  /// **'Cancel and go back'**
  String get cancelAndGoBackSemantic;

  /// No description provided for @taskTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Task title'**
  String get taskTitleLabel;

  /// No description provided for @taskTitleHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Prepare Q1 hiring plan'**
  String get taskTitleHint;

  /// No description provided for @descriptionOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get descriptionOptionalLabel;

  /// No description provided for @descriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Add context, links, or deliverables...'**
  String get descriptionHint;

  /// No description provided for @reminderPreferenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Reminder Preference'**
  String get reminderPreferenceTitle;

  /// No description provided for @reminderMinutesBeforeDue.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min before due time'**
  String reminderMinutesBeforeDue(String minutes);

  /// No description provided for @remindersOff.
  ///
  /// In en, this message translates to:
  /// **'Reminders off'**
  String get remindersOff;

  /// No description provided for @reminder15Min.
  ///
  /// In en, this message translates to:
  /// **'15 min'**
  String get reminder15Min;

  /// No description provided for @reminder30Min.
  ///
  /// In en, this message translates to:
  /// **'30 min'**
  String get reminder30Min;

  /// No description provided for @reminder1Hour.
  ///
  /// In en, this message translates to:
  /// **'1 hour'**
  String get reminder1Hour;

  /// No description provided for @savingTask.
  ///
  /// In en, this message translates to:
  /// **'Saving task...'**
  String get savingTask;

  /// No description provided for @taskSaved.
  ///
  /// In en, this message translates to:
  /// **'Task saved.'**
  String get taskSaved;

  /// No description provided for @viewTask.
  ///
  /// In en, this message translates to:
  /// **'View Task'**
  String get viewTask;

  /// No description provided for @discardTaskTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsaved task?'**
  String get discardTaskTitle;

  /// No description provided for @discardTaskMessage.
  ///
  /// In en, this message translates to:
  /// **'Your entered task details have not been saved yet.'**
  String get discardTaskMessage;

  /// No description provided for @discardAction.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discardAction;

  /// No description provided for @keepEditingAction.
  ///
  /// In en, this message translates to:
  /// **'Keep Editing'**
  String get keepEditingAction;

  /// No description provided for @projectsTitle.
  ///
  /// In en, this message translates to:
  /// **'Projects'**
  String get projectsTitle;

  /// No description provided for @activeWorkspaces.
  ///
  /// In en, this message translates to:
  /// **'{count} active workspaces'**
  String activeWorkspaces(String count);

  /// No description provided for @createProjectSemantic.
  ///
  /// In en, this message translates to:
  /// **'Create project'**
  String get createProjectSemantic;

  /// No description provided for @totalTasksLabel.
  ///
  /// In en, this message translates to:
  /// **'Total Tasks'**
  String get totalTasksLabel;

  /// No description provided for @completedLabel.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completedLabel;

  /// No description provided for @progressLabel.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressLabel;

  /// No description provided for @allLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allLabel;

  /// No description provided for @noProjectsYetTitle.
  ///
  /// In en, this message translates to:
  /// **'No projects yet'**
  String get noProjectsYetTitle;

  /// No description provided for @noProjectsCategoryTitle.
  ///
  /// In en, this message translates to:
  /// **'No projects in this category'**
  String get noProjectsCategoryTitle;

  /// No description provided for @noProjectsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create a new project to organize your upcoming tasks.'**
  String get noProjectsMessage;

  /// No description provided for @createProjectAction.
  ///
  /// In en, this message translates to:
  /// **'Create Project'**
  String get createProjectAction;

  /// No description provided for @tasksCompletedCount.
  ///
  /// In en, this message translates to:
  /// **'{done} / {total} tasks completed'**
  String tasksCompletedCount(String done, String total);

  /// No description provided for @dueDateShort.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String dueDateShort(String date);

  /// No description provided for @dueTbd.
  ///
  /// In en, this message translates to:
  /// **'Due TBD'**
  String get dueTbd;

  /// No description provided for @newProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'New Project'**
  String get newProjectTitle;

  /// No description provided for @editProjectTitle.
  ///
  /// In en, this message translates to:
  /// **'Edit Project'**
  String get editProjectTitle;

  /// No description provided for @projectNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Project Name'**
  String get projectNameLabel;

  /// No description provided for @projectNameHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Q1 Marketing Launch'**
  String get projectNameHint;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get categoryLabel;

  /// No description provided for @targetDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Target Date'**
  String get targetDateLabel;

  /// No description provided for @saveProjectAction.
  ///
  /// In en, this message translates to:
  /// **'Save Project'**
  String get saveProjectAction;

  /// No description provided for @closeModalTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close modal'**
  String get closeModalTooltip;

  /// No description provided for @closeProjectDetailsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Close project details'**
  String get closeProjectDetailsTooltip;

  /// No description provided for @noTasksInProject.
  ///
  /// In en, this message translates to:
  /// **'No tasks in this project yet.'**
  String get noTasksInProject;

  /// No description provided for @editProjectAction.
  ///
  /// In en, this message translates to:
  /// **'Edit Project'**
  String get editProjectAction;

  /// No description provided for @deleteProjectAction.
  ///
  /// In en, this message translates to:
  /// **'Delete Project'**
  String get deleteProjectAction;

  /// No description provided for @deleteProjectConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this project?'**
  String get deleteProjectConfirmTitle;

  /// No description provided for @deleteProjectConfirmWithTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task is assigned to this project. Deleting it will move that task to Unassigned.} other{{count} tasks are assigned to this project. Deleting it will move those tasks to Unassigned.}}'**
  String deleteProjectConfirmWithTasks(int count);

  /// No description provided for @deleteProjectConfirmEmpty.
  ///
  /// In en, this message translates to:
  /// **'No tasks are assigned to this project. This action cannot be undone.'**
  String get deleteProjectConfirmEmpty;

  /// No description provided for @calendarTitle.
  ///
  /// In en, this message translates to:
  /// **'Calendar'**
  String get calendarTitle;

  /// No description provided for @todayButton.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get todayButton;

  /// No description provided for @previousMonthSemantic.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonthSemantic;

  /// No description provided for @nextMonthSemantic.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonthSemantic;

  /// No description provided for @scheduledCount.
  ///
  /// In en, this message translates to:
  /// **'{count} scheduled'**
  String scheduledCount(String count);

  /// No description provided for @noTasksScheduledFor.
  ///
  /// In en, this message translates to:
  /// **'No tasks scheduled for {date}'**
  String noTasksScheduledFor(String date);

  /// No description provided for @noTasksScheduledDesc.
  ///
  /// In en, this message translates to:
  /// **'Schedule a task to plan work for this date.'**
  String get noTasksScheduledDesc;

  /// No description provided for @scheduleTaskAction.
  ///
  /// In en, this message translates to:
  /// **'Schedule a task'**
  String get scheduleTaskAction;

  /// No description provided for @daySemantic.
  ///
  /// In en, this message translates to:
  /// **'Day {day}'**
  String daySemantic(String day);

  /// No description provided for @weekdaySunShort.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdaySunShort;

  /// No description provided for @weekdayMonShort.
  ///
  /// In en, this message translates to:
  /// **'M'**
  String get weekdayMonShort;

  /// No description provided for @weekdayTueShort.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayTueShort;

  /// No description provided for @weekdayWedShort.
  ///
  /// In en, this message translates to:
  /// **'W'**
  String get weekdayWedShort;

  /// No description provided for @weekdayThuShort.
  ///
  /// In en, this message translates to:
  /// **'T'**
  String get weekdayThuShort;

  /// No description provided for @weekdayFriShort.
  ///
  /// In en, this message translates to:
  /// **'F'**
  String get weekdayFriShort;

  /// No description provided for @weekdaySatShort.
  ///
  /// In en, this message translates to:
  /// **'S'**
  String get weekdaySatShort;

  /// No description provided for @priorityHigh.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get priorityHigh;

  /// No description provided for @priorityMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get priorityMedium;

  /// No description provided for @priorityLow.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get priorityLow;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get statusDone;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get statusOverdue;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get statusActive;

  /// No description provided for @categoryProduct.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get categoryProduct;

  /// No description provided for @categoryClient.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get categoryClient;

  /// No description provided for @categoryInternal.
  ///
  /// In en, this message translates to:
  /// **'Internal'**
  String get categoryInternal;

  /// No description provided for @toggleTaskSemantic.
  ///
  /// In en, this message translates to:
  /// **'Toggle {title}'**
  String toggleTaskSemantic(String title);

  /// No description provided for @taskMarkedComplete.
  ///
  /// In en, this message translates to:
  /// **'Task marked complete'**
  String get taskMarkedComplete;

  /// No description provided for @taskRestoredActive.
  ///
  /// In en, this message translates to:
  /// **'Task restored to active'**
  String get taskRestoredActive;

  /// No description provided for @taskUpdated.
  ///
  /// In en, this message translates to:
  /// **'Task updated'**
  String get taskUpdated;

  /// No description provided for @taskDuplicated.
  ///
  /// In en, this message translates to:
  /// **'Task duplicated'**
  String get taskDuplicated;

  /// No description provided for @subtaskAdded.
  ///
  /// In en, this message translates to:
  /// **'Subtask added'**
  String get subtaskAdded;

  /// No description provided for @projectCreated.
  ///
  /// In en, this message translates to:
  /// **'Project created'**
  String get projectCreated;

  /// No description provided for @projectUpdated.
  ///
  /// In en, this message translates to:
  /// **'Project updated'**
  String get projectUpdated;

  /// No description provided for @projectDeleted.
  ///
  /// In en, this message translates to:
  /// **'Project deleted. Tasks moved to Unassigned.'**
  String get projectDeleted;

  /// No description provided for @pageNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Page Not Found'**
  String get pageNotFoundTitle;

  /// No description provided for @pageNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'The requested route \"{uri}\" does not exist.'**
  String pageNotFoundMessage(String uri);

  /// No description provided for @goToToday.
  ///
  /// In en, this message translates to:
  /// **'Go to Today'**
  String get goToToday;

  /// No description provided for @storageUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Storage Unavailable'**
  String get storageUnavailableTitle;

  /// No description provided for @storageUnavailableMessage.
  ///
  /// In en, this message translates to:
  /// **'DAYMARK could not initialize local storage. Details: {details}'**
  String storageUnavailableMessage(String details);

  /// No description provided for @reminderAtDueTime.
  ///
  /// In en, this message translates to:
  /// **'At due time'**
  String get reminderAtDueTime;

  /// No description provided for @reminderAtDueTimeShort.
  ///
  /// In en, this message translates to:
  /// **'At time'**
  String get reminderAtDueTimeShort;

  /// No description provided for @reminderPermissionDeniedBanner.
  ///
  /// In en, this message translates to:
  /// **'Task saved, but notifications are disabled on this device.'**
  String get reminderPermissionDeniedBanner;

  /// No description provided for @reminderOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get reminderOpenSettings;

  /// No description provided for @reminderSkippedPastBanner.
  ///
  /// In en, this message translates to:
  /// **'Task saved. Reminder was not scheduled because the reminder time is in the past.'**
  String get reminderSkippedPastBanner;

  /// No description provided for @reminderScheduledLabel.
  ///
  /// In en, this message translates to:
  /// **'Reminder scheduled'**
  String get reminderScheduledLabel;

  /// No description provided for @reminderPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get reminderPermissionTitle;

  /// No description provided for @reminderPermissionStatusLoading.
  ///
  /// In en, this message translates to:
  /// **'Checking notification permission...'**
  String get reminderPermissionStatusLoading;

  /// No description provided for @reminderPermissionNotRequested.
  ///
  /// In en, this message translates to:
  /// **'Notifications have not been enabled.'**
  String get reminderPermissionNotRequested;

  /// No description provided for @reminderPermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Notifications are enabled.'**
  String get reminderPermissionGranted;

  /// No description provided for @reminderPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification access was denied.'**
  String get reminderPermissionDenied;

  /// No description provided for @reminderPermissionPermanentlyDenied.
  ///
  /// In en, this message translates to:
  /// **'Notification access is blocked. Open system settings to enable it.'**
  String get reminderPermissionPermanentlyDenied;

  /// No description provided for @reminderPermissionUnsupported.
  ///
  /// In en, this message translates to:
  /// **'Notifications are unavailable on this platform.'**
  String get reminderPermissionUnsupported;

  /// No description provided for @reminderExactAlarmUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Exact alarms are unavailable; reminders will use the system fallback.'**
  String get reminderExactAlarmUnavailable;

  /// No description provided for @reminderEnableNotifications.
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get reminderEnableNotifications;

  /// No description provided for @reminderPermissionStatusError.
  ///
  /// In en, this message translates to:
  /// **'Unable to check notification permission.'**
  String get reminderPermissionStatusError;

  /// No description provided for @reminderPermissionActionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to update notification permission.'**
  String get reminderPermissionActionError;

  /// No description provided for @reminderSyncError.
  ///
  /// In en, this message translates to:
  /// **'Unable to synchronize local reminders.'**
  String get reminderSyncError;

  /// No description provided for @snoozeDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Remind me later'**
  String get snoozeDurationLabel;

  /// No description provided for @snoozeDurationDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how long DAYMARK waits before reminding you again.'**
  String get snoozeDurationDescription;

  /// No description provided for @snoozeDuration5Minutes.
  ///
  /// In en, this message translates to:
  /// **'5 minutes'**
  String get snoozeDuration5Minutes;

  /// No description provided for @snoozeDuration10Minutes.
  ///
  /// In en, this message translates to:
  /// **'10 minutes'**
  String get snoozeDuration10Minutes;

  /// No description provided for @snoozeDuration15Minutes.
  ///
  /// In en, this message translates to:
  /// **'15 minutes'**
  String get snoozeDuration15Minutes;

  /// No description provided for @snoozeDuration30Minutes.
  ///
  /// In en, this message translates to:
  /// **'30 minutes'**
  String get snoozeDuration30Minutes;

  /// No description provided for @snoozeDuration60Minutes.
  ///
  /// In en, this message translates to:
  /// **'60 minutes'**
  String get snoozeDuration60Minutes;

  /// No description provided for @snoozeDurationSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Snooze duration saved.'**
  String get snoozeDurationSavedToast;

  /// No description provided for @snoozeDurationSaveError.
  ///
  /// In en, this message translates to:
  /// **'Unable to save snooze duration.'**
  String get snoozeDurationSaveError;

  /// No description provided for @snoozeDurationLoadError.
  ///
  /// In en, this message translates to:
  /// **'Unable to load snooze duration.'**
  String get snoozeDurationLoadError;

  /// No description provided for @notificationActionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get notificationActionDone;

  /// No description provided for @notificationActionSnooze.
  ///
  /// In en, this message translates to:
  /// **'Remind me later'**
  String get notificationActionSnooze;

  /// No description provided for @notificationActionError.
  ///
  /// In en, this message translates to:
  /// **'Unable to process the notification action.'**
  String get notificationActionError;

  /// No description provided for @backupRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Local Backup & Restore'**
  String get backupRestoreTitle;

  /// No description provided for @backupRestoreSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Export or restore your tasks, projects, and settings offline as JSON.'**
  String get backupRestoreSubtitle;

  /// No description provided for @exportBackupAction.
  ///
  /// In en, this message translates to:
  /// **'Save Backup File'**
  String get exportBackupAction;

  /// No description provided for @restoreBackupAction.
  ///
  /// In en, this message translates to:
  /// **'Import Backup File'**
  String get restoreBackupAction;

  /// No description provided for @copyBackupAction.
  ///
  /// In en, this message translates to:
  /// **'Copy JSON'**
  String get copyBackupAction;

  /// No description provided for @backupCopiedToast.
  ///
  /// In en, this message translates to:
  /// **'Backup JSON copied to clipboard'**
  String get backupCopiedToast;

  /// No description provided for @pasteBackupHint.
  ///
  /// In en, this message translates to:
  /// **'Paste your DAYMARK backup JSON here...'**
  String get pasteBackupHint;

  /// No description provided for @restoreConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace current local data?'**
  String get restoreConfirmTitle;

  /// No description provided for @restoreConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'{taskCount} tasks and {projectCount} projects from this backup will replace your current local data.'**
  String restoreConfirmMessage(String taskCount, String projectCount);

  /// No description provided for @restoreConfirmAction.
  ///
  /// In en, this message translates to:
  /// **'Restore Backup'**
  String get restoreConfirmAction;

  /// No description provided for @restoreSuccessToast.
  ///
  /// In en, this message translates to:
  /// **'Backup restored ({taskCount} tasks, {projectCount} projects)'**
  String restoreSuccessToast(String taskCount, String projectCount);

  /// No description provided for @backupInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Invalid or unsupported backup JSON.'**
  String get backupInvalidError;

  /// No description provided for @backupDuplicateIdError.
  ///
  /// In en, this message translates to:
  /// **'Backup contains duplicate task or project IDs.'**
  String get backupDuplicateIdError;

  /// No description provided for @backupEmptyError.
  ///
  /// In en, this message translates to:
  /// **'Please paste backup JSON first.'**
  String get backupEmptyError;

  /// No description provided for @saveBackupFileDialog.
  ///
  /// In en, this message translates to:
  /// **'Save DAYMARK backup'**
  String get saveBackupFileDialog;

  /// No description provided for @backupFileSavedToast.
  ///
  /// In en, this message translates to:
  /// **'Backup file saved.'**
  String get backupFileSavedToast;

  /// No description provided for @backupFilePickError.
  ///
  /// In en, this message translates to:
  /// **'Unable to select a backup file.'**
  String get backupFilePickError;

  /// No description provided for @backupFileSaveError.
  ///
  /// In en, this message translates to:
  /// **'Unable to save the backup file.'**
  String get backupFileSaveError;

  /// No description provided for @validationTaskTitleRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter a task title.'**
  String get validationTaskTitleRequired;

  /// No description provided for @languageSaveError.
  ///
  /// In en, this message translates to:
  /// **'Unable to save language preference.'**
  String get languageSaveError;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
