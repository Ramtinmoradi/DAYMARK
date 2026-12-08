import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';
import '../../../../core/utils/date_time_utils.dart';
import '../models/project_model.dart';
import 'project_local_datasource.dart';

class ProjectLocalDataSourceImpl implements ProjectLocalDataSource {
  ProjectLocalDataSourceImpl(this._storage);

  static const String _projectsSeededKey = 'initial_projects_seeded';

  final LocalStorage _storage;

  Future<void> _seedInitialProjectsIfNeeded() async {
    final alreadySeeded =
        await _storage.readBool(StorageKeys.settingsBox, _projectsSeededKey);
    if (alreadySeeded == true) return;

    final existing = await _storage.readAllRecords(StorageKeys.projectsBox);
    if (existing.isNotEmpty) {
      await _storage.writeBool(
        StorageKeys.settingsBox,
        _projectsSeededKey,
        true,
      );
      return;
    }

    final seedProjects = _buildDefaultProjects();
    final entries = <String, Map<String, dynamic>>{
      for (final project in seedProjects) project.id: project.toJson(),
    };
    await _storage.writeAllRecords(StorageKeys.projectsBox, entries);
    await _storage.writeBool(
      StorageKeys.settingsBox,
      _projectsSeededKey,
      true,
    );
  }

  @override
  Future<List<ProjectModel>> getAllProjects() async {
    await _seedInitialProjectsIfNeeded();
    final records = await _storage.readAllRecords(StorageKeys.projectsBox);
    try {
      return records.map(ProjectModel.fromJson).toList();
    } catch (e) {
      throw CorruptedDataException('Failed to parse stored projects: $e');
    }
  }

  @override
  Future<ProjectModel> getProjectById(String id) async {
    await _seedInitialProjectsIfNeeded();
    final record = await _storage.readRecord(StorageKeys.projectsBox, id);
    if (record == null) {
      throw NotFoundException('Project "$id" not found.');
    }
    try {
      return ProjectModel.fromJson(record);
    } catch (e) {
      throw CorruptedDataException('Failed to parse project "$id": $e');
    }
  }

  @override
  Future<ProjectModel> createProject(ProjectModel project) async {
    await _storage.writeRecord(
      StorageKeys.projectsBox,
      project.id,
      project.toJson(),
    );
    return project;
  }

  @override
  Future<ProjectModel> updateProject(ProjectModel project) async {
    final existing =
        await _storage.readRecord(StorageKeys.projectsBox, project.id);
    if (existing == null) {
      throw NotFoundException('Project "${project.id}" not found.');
    }
    await _storage.writeRecord(
      StorageKeys.projectsBox,
      project.id,
      project.toJson(),
    );
    return project;
  }

  @override
  Future<void> deleteProject(String id) async {
    final existing = await _storage.readRecord(StorageKeys.projectsBox, id);
    if (existing == null) {
      throw NotFoundException('Project "$id" not found.');
    }
    await _storage.deleteRecord(StorageKeys.projectsBox, id);
  }

  List<ProjectModel> _buildDefaultProjects() {
    final today = DateTimeUtils.today();
    final d0 = DateTimeUtils.toIsoDate(today);
    return [
      ProjectModel(
        id: 'p1',
        name: 'Product Strategy',
        category: 'Product',
        dueDate: DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, 7)),
        createdAt: d0,
      ),
      ProjectModel(
        id: 'p2',
        name: 'Enterprise Onboarding',
        category: 'Client',
        dueDate: DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, 13)),
        createdAt: d0,
      ),
      ProjectModel(
        id: 'p3',
        name: 'Mobile Design System',
        category: 'Product',
        dueDate: DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, 4)),
        createdAt: d0,
      ),
      ProjectModel(
        id: 'p4',
        name: 'Annual Security Audit',
        category: 'Internal',
        dueDate: DateTimeUtils.toIsoDate(DateTimeUtils.addDays(today, 5)),
        createdAt: d0,
      ),
    ];
  }
}
