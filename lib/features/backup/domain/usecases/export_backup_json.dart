import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../repositories/backup_repository.dart';

class ExportBackupJson implements UseCase<String, NoParams> {
  const ExportBackupJson(this._repository);

  final BackupRepository _repository;

  @override
  Future<Result<String>> call(NoParams params) {
    return _repository.exportBackupJson();
  }
}
