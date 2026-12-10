abstract interface class BackupFileService {
  Future<String?> pickJsonBackup();

  Future<String?> saveJsonBackup({
    required String json,
    required String fileName,
    required String dialogTitle,
  });
}
