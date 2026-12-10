import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../services/backup_file_service.dart';

class PickBackupFile implements UseCase<String?, NoParams> {
  const PickBackupFile(this._service);

  final BackupFileService _service;

  @override
  Future<Result<String?>> call(NoParams params) async {
    try {
      return Success(await _service.pickJsonBackup());
    } catch (error) {
      return ResultFailure(
        BackupFileFailure(
          ErrorMapper.mapExceptionToFailure(error).message,
          code: 'pick',
        ),
      );
    }
  }
}
