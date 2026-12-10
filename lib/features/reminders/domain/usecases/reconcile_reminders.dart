import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../profile/domain/repositories/profile_repository.dart';
import '../../../tasks/domain/repositories/task_repository.dart';
import '../repositories/reminder_repository.dart';

class ReconcileRemindersParams extends Equatable {
  const ReconcileRemindersParams({this.localeCode});

  final String? localeCode;

  @override
  List<Object?> get props => [localeCode];
}

/// Idempotently reconciles OS scheduled notifications against local Hive tasks.
/// Never prompts for OS permissions automatically.
class ReconcileReminders implements UseCase<int, ReconcileRemindersParams> {
  const ReconcileReminders(
    this._taskRepository,
    this._profileRepository,
    this._reminderRepository,
  );

  final TaskRepository _taskRepository;
  final ProfileRepository _profileRepository;
  final ReminderRepository _reminderRepository;

  @override
  Future<Result<int>> call(ReconcileRemindersParams params) async {
    final tasksResult = await _taskRepository.getAllTasks();
    if (tasksResult.isFailure) {
      return ResultFailure(tasksResult.failureOrNull!);
    }

    var locale = params.localeCode;
    if (locale == null || locale.isEmpty) {
      final profileResult = await _profileRepository.getProfile();
      locale = profileResult.valueOrNull?.languageCode ?? 'en';
    }

    return _reminderRepository.reconcileAllReminders(
      tasksResult.valueOrNull ?? const [],
      localeCode: locale,
    );
  }
}
