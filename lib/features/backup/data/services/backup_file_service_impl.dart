import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

import '../../../../core/error/exceptions.dart';
import '../../domain/services/backup_file_service.dart';

class BackupFileServiceImpl implements BackupFileService {
  @override
  Future<String?> pickJsonBackup() async {
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['json'],
      );
      if (file == null) return null;
      final bytes = await file.readAsBytes();
      return utf8.decode(bytes, allowMalformed: false);
    } on BackupFileException {
      rethrow;
    } on FormatException catch (error) {
      throw BackupFileException('The selected file is not valid UTF-8: $error');
    } catch (error) {
      throw BackupFileException('Unable to select the backup file: $error');
    }
  }

  @override
  Future<String?> saveJsonBackup({
    required String json,
    required String fileName,
    required String dialogTitle,
  }) async {
    try {
      final bytes = Uint8List.fromList(utf8.encode(json));
      final uri = await FilePicker.saveFile(
        dialogTitle: dialogTitle,
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/json',
      );
      return uri?.toString();
    } catch (error) {
      throw BackupFileException('Unable to save the backup file: $error');
    }
  }
}
