import 'package:equatable/equatable.dart';

import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../services/backup_file_service.dart';

class SaveBackupFileParams extends Equatable {
  const SaveBackupFileParams({
    required this.json,
    required this.fileName,
    required this.dialogTitle,
  });

  final String json;
  final String fileName;
  final String dialogTitle;

  @override
  List<Object?> get props => [json, fileName, dialogTitle];
}

class SaveBackupFile implements UseCase<String?, SaveBackupFileParams> {
  const SaveBackupFile(this._service);

  final BackupFileService _service;

  @override
  Future<Result<String?>> call(SaveBackupFileParams params) async {
    try {
      return Success(
        await _service.saveJsonBackup(
          json: params.json,
          fileName: params.fileName,
          dialogTitle: params.dialogTitle,
        ),
      );
    } catch (error) {
      return ResultFailure(
        BackupFileFailure(
          ErrorMapper.mapExceptionToFailure(error).message,
          code: 'save',
        ),
      );
    }
  }
}
