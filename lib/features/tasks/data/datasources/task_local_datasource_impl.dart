import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../models/subtask_model.dart';
import '../models/task_model.dart';
import 'task_local_datasource.dart';

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  TaskLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  Future<void> _seedInitialTasksIfNeeded() async {
    final alreadySeeded =
        await _storage.readBool(StorageKeys.settingsBox, StorageKeys.seededKey);
    if (alreadySeeded == true) return;

    final existing = await _storage.readAllRecords(StorageKeys.tasksBox);
    if (existing.isNotEmpty) {
      await _storage.writeBool(
        StorageKeys.settingsBox,
        StorageKeys.seededKey,
        true,
      );
      return;
    }

    final seedTasks = _buildDefaultTasks();
    final entries = <String, Map<String, dynamic>>{
      for (final task in seedTasks) task.id: task.toJson(),
    };
    await _storage.writeAllRecords(StorageKeys.tasksBox, entries);
    await _storage.writeBool(
      StorageKeys.settingsBox,
      StorageKeys.seededKey,
      true,
    );
  }

  @override
  Future<List<TaskModel>> getAllTasks() async {
    await _seedInitialTasksIfNeeded();
    final records = await _storage.readAllRecords(StorageKeys.tasksBox);
    try {
      return records.map(TaskModel.fromJson).toList();
    } catch (e) {
      throw CorruptedDataException('Failed to parse stored tasks: $e');
    }
  }

  @override
  Future<TaskModel> getTaskById(String id) async {
    await _seedInitialTasksIfNeeded();
    final record = await _storage.readRecord(StorageKeys.tasksBox, id);
    if (record == null) {
      throw NotFoundException('Task "$id" not found.');
    }
    try {
      return TaskModel.fromJson(record);
    } catch (e) {
      throw CorruptedDataException('Failed to parse task "$id": $e');
    }
  }

  @override
  Future<TaskModel> createTask(TaskModel task) async {
    await _storage.writeRecord(StorageKeys.tasksBox, task.id, task.toJson());
    return task;
  }

  @override
  Future<TaskModel> updateTask(TaskModel task) async {
    final existing = await _storage.readRecord(StorageKeys.tasksBox, task.id);
    if (existing == null) {
      throw NotFoundException('Task "${task.id}" not found.');
    }
    await _storage.writeRecord(StorageKeys.tasksBox, task.id, task.toJson());
    return task;
  }

  @override
  Future<void> deleteTask(String id) async {
    final existing = await _storage.readRecord(StorageKeys.tasksBox, id);
    if (existing == null) {
      throw NotFoundException('Task "$id" not found.');
    }
    await _storage.deleteRecord(StorageKeys.tasksBox, id);
  }

  @override
  Future<void> moveProjectTasksToUnassigned(String projectId) async {
    final tasks = await getAllTasks();
    final todayIso = DateTimeUtils.toIsoDate(DateTimeUtils.today());
    final updates = <String, Map<String, dynamic>>{};

    for (final task in tasks) {
      if (task.projectId == projectId) {
        final updated = TaskModel(
          id: task.id,
          title: task.title,
          description: task.description,
          projectId: null,
          priority: task.priority,
          status: task.status,
          dueDate: task.dueDate,
          dueTime: task.dueTime,
          reminderEnabled: task.reminderEnabled,
          reminderOffsetMinutes: task.reminderOffsetMinutes,
          createdAt: task.createdAt,
          updatedAt: todayIso,
          subtasks: task.subtasks,
        );
        updates[updated.id] = updated.toJson();
      }
    }

    if (updates.isNotEmpty) {
      await _storage.writeAllRecords(StorageKeys.tasksBox, updates);
    }
  }

  List<TaskModel> _buildDefaultTasks() {
    final today = DateTimeUtils.today();
    final d0 = DateTimeUtils.toIsoDate(today);
    final dMinus4 = DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, -4));
    final dMinus3 = DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, -3));
    final dMinus2 = DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, -2));
    final dMinus1 = DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, -1));
    final d2 = DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, 2));
    final d3 = DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, 3));
    final d4 = DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, 4));
    final d5 = DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, 5));

    return [
      TaskModel(
        id: 't1',
        title: 'Finalize Q4 Roadmap Deck',
        description:
            'Consolidate engineering capacity estimates, update retention metrics for the board appendix, and share the final PDF with leadership.',
        projectId: 'p1',
        priority: 'High',
        status: 'Active',
        dueDate: d0,
        dueTime: '4:00 PM',
        reminderEnabled: true,
        reminderOffsetMinutes: 30,
        createdAt: dMinus4,
        updatedAt: d0,
        subtasks: const [
          SubtaskModel(
            id: 's1',
            title: 'Draft executive summary slide',
            isDone: true,
          ),
          SubtaskModel(
            id: 's2',
            title: 'Confirm Q4 engineering headcount',
            isDone: true,
          ),
          SubtaskModel(
            id: 's3',
            title: 'Verify cohort retention chart numbers',
            isDone: false,
          ),
          SubtaskModel(
            id: 's4',
            title: 'Export final PDF and share link',
            isDone: false,
          ),
        ],
      ),
      TaskModel(
        id: 't2',
        title: 'Review API Auth Spec',
        description:
            'Validate OAuth2 PKCE token refresh flow and rate-limit headers with platform engineering.',
        projectId: 'p2',
        priority: 'Medium',
        status: 'Active',
        dueDate: d0,
        dueTime: '2:30 PM',
        reminderEnabled: true,
        reminderOffsetMinutes: 15,
        createdAt: dMinus3,
        updatedAt: d0,
        subtasks: const [
          SubtaskModel(
            id: 's5',
            title: 'Check token expiry policy',
            isDone: true,
          ),
          SubtaskModel(
            id: 's6',
            title: 'Approve error code schema',
            isDone: false,
          ),
        ],
      ),
      TaskModel(
        id: 't3',
        title: 'Audit Typography Tokens',
        description:
            'Confirm Mulish, Instrument Sans, and Source Code Pro scale tokens across mobile views.',
        projectId: 'p3',
        priority: 'Low',
        status: 'Completed',
        dueDate: d0,
        dueTime: '11:30 AM',
        reminderEnabled: false,
        reminderOffsetMinutes: 30,
        createdAt: dMinus4,
        updatedAt: d0,
        subtasks: const [
          SubtaskModel(id: 's7', title: 'Verify headline scale', isDone: true),
          SubtaskModel(id: 's8', title: 'Verify tabular numerals', isDone: true),
        ],
      ),
      TaskModel(
        id: 't4',
        title: 'Sync Q4 Budget Forecast',
        description:
            'Align Q4 infrastructure spend with finance projections.',
        projectId: 'p1',
        priority: 'Low',
        status: 'Completed',
        dueDate: d0,
        dueTime: '9:00 AM',
        reminderEnabled: false,
        reminderOffsetMinutes: 30,
        createdAt: dMinus4,
        updatedAt: d0,
        subtasks: const [
          SubtaskModel(id: 's9', title: 'Export cloud usage CSV', isDone: true),
          SubtaskModel(id: 's10', title: 'Confirm variance notes', isDone: true),
        ],
      ),
      TaskModel(
        id: 't5',
        title: 'Approve Security Review',
        description:
            'Complete sign-off on vendor security questionnaire before audit freeze.',
        projectId: 'p4',
        priority: 'High',
        status: 'Active',
        dueDate: d2,
        dueTime: '10:00 AM',
        reminderEnabled: true,
        reminderOffsetMinutes: 60,
        createdAt: dMinus2,
        updatedAt: d0,
        subtasks: const [
          SubtaskModel(
            id: 's11',
            title: 'Review encryption controls',
            isDone: false,
          ),
        ],
      ),
      TaskModel(
        id: 't6',
        title: 'Draft Kickoff Agenda',
        description:
            'Prepare stakeholder agenda and milestones for enterprise kickoff.',
        projectId: 'p2',
        priority: 'Low',
        status: 'Active',
        dueDate: d3,
        dueTime: '9:30 AM',
        reminderEnabled: false,
        reminderOffsetMinutes: 30,
        createdAt: dMinus2,
        updatedAt: dMinus1,
        subtasks: const [],
      ),
      TaskModel(
        id: 't7',
        title: 'Publish iOS Token Kit',
        description:
            'Export Flutter and iOS color/type constants to shared package.',
        projectId: 'p3',
        priority: 'Medium',
        status: 'Active',
        dueDate: d4,
        dueTime: '3:00 PM',
        reminderEnabled: true,
        reminderOffsetMinutes: 30,
        createdAt: dMinus1,
        updatedAt: d0,
        subtasks: const [],
      ),
      TaskModel(
        id: 't8',
        title: 'Finalize SOC2 Evidence',
        description:
            'Archive Q4 access control logs for external auditors.',
        projectId: 'p4',
        priority: 'High',
        status: 'Completed',
        dueDate: d5,
        dueTime: '11:00 AM',
        reminderEnabled: false,
        reminderOffsetMinutes: 30,
        createdAt: dMinus3,
        updatedAt: d0,
        subtasks: const [],
      ),
    ];
  }
}
