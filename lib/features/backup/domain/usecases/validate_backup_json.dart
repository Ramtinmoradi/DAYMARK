import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/backup_import_summary.dart';
import '../repositories/backup_repository.dart';

class ValidateBackupJsonParams extends Equatable {
  const ValidateBackupJsonParams({required this.rawJson});

  final String rawJson;

  @override
  List<Object?> get props => [rawJson];
}

class ValidateBackupJson
    implements UseCase<BackupPreview, ValidateBackupJsonParams> {
  const ValidateBackupJson(this._repository);

  final BackupRepository _repository;

  @override
  Future<Result<BackupPreview>> call(ValidateBackupJsonParams params) {
    return _repository.validateBackupJson(params.rawJson);
  }
}
