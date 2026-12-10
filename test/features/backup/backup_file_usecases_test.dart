import 'package:daymark/core/error/exceptions.dart';
import 'package:daymark/core/error/failures.dart';
import 'package:daymark/core/usecase/usecase.dart';
import 'package:daymark/features/backup/domain/services/backup_file_service.dart';
import 'package:daymark/features/backup/domain/usecases/pick_backup_file.dart';
import 'package:daymark/features/backup/domain/usecases/save_backup_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockBackupFileService extends Mock implements BackupFileService {}

void main() {
  late _MockBackupFileService service;
  late PickBackupFile pickBackupFile;
  late SaveBackupFile saveBackupFile;

  setUp(() {
    service = _MockBackupFileService();
    pickBackupFile = PickBackupFile(service);
    saveBackupFile = SaveBackupFile(service);
  });

  test('returns selected backup JSON', () async {
    when(() => service.pickJsonBackup())
        .thenAnswer((_) async => '{"schemaVersion":1}');

    final result = await pickBackupFile(const NoParams());

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull, '{"schemaVersion":1}');
  });

  test('returns success with null when file selection is cancelled', () async {
    when(() => service.pickJsonBackup()).thenAnswer((_) async => null);

    final result = await pickBackupFile(const NoParams());

    expect(result.isSuccess, isTrue);
    expect(result.valueOrNull, isNull);
  });

  test(
    'saves JSON using the requested filename and localized dialog title',
    () async {
      when(
        () => service.saveJsonBackup(
          json: '{"schemaVersion":1}',
          fileName: 'daymark_backup_2026-12-10.json',
          dialogTitle: 'Save DAYMARK backup',
        ),
      ).thenAnswer((_) async => '/tmp/daymark_backup_2026-12-10.json');

      final result = await saveBackupFile(
        const SaveBackupFileParams(
          json: '{"schemaVersion":1}',
          fileName: 'daymark_backup_2026-12-10.json',
          dialogTitle: 'Save DAYMARK backup',
        ),
      );

      expect(result.isSuccess, isTrue);
      expect(result.valueOrNull, '/tmp/daymark_backup_2026-12-10.json');
    },
  );

  test('reports pick and save failures with distinct codes', () async {
    when(() => service.pickJsonBackup())
        .thenThrow(const BackupFileException('pick failed'));
    when(
      () => service.saveJsonBackup(
        json: any(named: 'json'),
        fileName: any(named: 'fileName'),
        dialogTitle: any(named: 'dialogTitle'),
      ),
    ).thenThrow(const BackupFileException('save failed'));

    final pickResult = await pickBackupFile(const NoParams());
    final saveResult = await saveBackupFile(
      const SaveBackupFileParams(
        json: '{}',
        fileName: 'backup.json',
        dialogTitle: 'Save',
      ),
    );

    expect((pickResult.failureOrNull as BackupFileFailure).code, 'pick');
    expect((saveResult.failureOrNull as BackupFileFailure).code, 'save');
  });
}
