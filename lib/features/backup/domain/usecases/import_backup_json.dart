import 'package:equatable/equatable.dart';

import '../../../../core/result/result.dart';
import '../../../../core/usecase/usecase.dart';
import '../entities/backup_import_summary.dart';
import '../repositories/backup_repository.dart';

class ImportBackupJsonParams extends Equatable {
  const ImportBackupJsonParams({required this.rawJson});

  final String rawJson;

  @override
  List<Object?> get props => [rawJson];
}

class ImportBackupJson
    implements UseCase<BackupImportSummary, ImportBackupJsonParams> {
  const ImportBackupJson(this._repository);

  final BackupRepository _repository;

  @override
  Future<Result<BackupImportSummary>> call(ImportBackupJsonParams params) {
    return _repository.importBackupJson(params.rawJson);
  }
}
