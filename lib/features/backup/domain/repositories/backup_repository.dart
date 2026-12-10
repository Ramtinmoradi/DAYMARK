import '../../../../core/result/result.dart';
import '../entities/backup_import_summary.dart';

abstract interface class BackupRepository {
  Future<Result<String>> exportBackupJson();

  Future<Result<BackupPreview>> validateBackupJson(String rawJson);

  Future<Result<BackupImportSummary>> importBackupJson(String rawJson);
}
