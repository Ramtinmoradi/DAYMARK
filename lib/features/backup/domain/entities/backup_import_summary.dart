import 'package:equatable/equatable.dart';

class BackupImportSummary extends Equatable {
  const BackupImportSummary({
    required this.taskCount,
    required this.projectCount,
    required this.reconciledReminderCount,
    this.languageCode,
    this.displayName,
  });

  final int taskCount;
  final int projectCount;
  final int reconciledReminderCount;
  final String? languageCode;
  final String? displayName;

  @override
  List<Object?> get props => [
    taskCount,
    projectCount,
    reconciledReminderCount,
    languageCode,
    displayName,
  ];
}

class BackupPreview extends Equatable {
  const BackupPreview({
    required this.schemaVersion,
    required this.exportedAtIso,
    required this.taskCount,
    required this.projectCount,
  });

  final int schemaVersion;
  final String exportedAtIso;
  final int taskCount;
  final int projectCount;

  @override
  List<Object?> get props => [
    schemaVersion,
    exportedAtIso,
    taskCount,
    projectCount,
  ];
}
