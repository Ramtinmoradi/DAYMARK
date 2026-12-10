import 'dart:async';

import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../models/task_model.dart';
import 'task_local_datasource.dart';

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  const TaskLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  @override
  Stream<List<TaskModel>> watchAllTasks() {
    late final StreamController<List<TaskModel>> controller;
    StreamSubscription<void>? storageSubscription;
    Timer? debounceTimer;
    var revision = 0;

    Future<void> emitSnapshot() async {
      final currentRevision = ++revision;
      debounceTimer?.cancel();
      debounceTimer = Timer(const Duration(milliseconds: 10), () async {
        if (currentRevision != revision || controller.isClosed) return;
        try {
          final snapshot = await getAllTasks();
          if (currentRevision == revision && !controller.isClosed) {
            controller.add(snapshot);
          }
        } catch (error) {
          if (!controller.isClosed) {
            controller.addError(error);
          }
        }
      });
    }

    controller = StreamController<List<TaskModel>>(
      onListen: () {
        emitSnapshot();
        storageSubscription = _storage
            .watchBoxChanges(StorageKeys.tasksBox)
            .listen(
              (_) => emitSnapshot(),
              onError: (Object error, StackTrace stackTrace) {
                if (!controller.isClosed) {
                  controller.addError(error, stackTrace);
                }
              },
            );
      },
      onCancel: () async {
        debounceTimer?.cancel();
        await storageSubscription?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }

  @override
  Future<List<TaskModel>> getAllTasks() async {
    final records = await _storage.readAllRecords(StorageKeys.tasksBox);
    try {
      return records.map(TaskModel.fromJson).toList();
    } catch (e) {
      throw CorruptedDataException('Failed to parse stored tasks: $e');
    }
  }

  @override
  Future<TaskModel> getTaskById(String id) async {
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
  Future<List<String>> moveProjectTasksToUnassigned(String projectId) async {
    final tasks = await getAllTasks();
    final todayIso = DateTimeUtils.toIsoDate(DateTimeUtils.today());
    final updates = <String, Map<String, dynamic>>{};
    final movedIds = <String>[];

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
        movedIds.add(updated.id);
      }
    }

    if (updates.isNotEmpty) {
      await _storage.writeAllRecords(StorageKeys.tasksBox, updates);
    }
    return movedIds;
  }

  @override
  Future<void> restoreTasksProject(
    List<String> taskIds,
    String projectId,
  ) async {
    if (taskIds.isEmpty) return;
    final idSet = taskIds.toSet();
    final tasks = await getAllTasks();
    final updates = <String, Map<String, dynamic>>{};

    for (final task in tasks) {
      if (idSet.contains(task.id)) {
        final restored = TaskModel(
          id: task.id,
          title: task.title,
          description: task.description,
          projectId: projectId,
          priority: task.priority,
          status: task.status,
          dueDate: task.dueDate,
          dueTime: task.dueTime,
          reminderEnabled: task.reminderEnabled,
          reminderOffsetMinutes: task.reminderOffsetMinutes,
          createdAt: task.createdAt,
          updatedAt: task.updatedAt,
          subtasks: task.subtasks,
        );
        updates[restored.id] = restored.toJson();
      }
    }

    if (updates.isNotEmpty) {
      await _storage.writeAllRecords(StorageKeys.tasksBox, updates);
    }
  }
}
