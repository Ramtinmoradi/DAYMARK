import '../entities/task.dart';
import '../repositories/task_repository.dart';

class WatchAllTasks {
  const WatchAllTasks(this._repository);

  final TaskRepository _repository;

  Stream<List<TaskEntity>> call() => _repository.watchAllTasks();
}
