import '../../../../core/error/exceptions.dart';
import '../../../../core/storage/local_storage.dart';
import '../../../../core/storage/storage_keys.dart';
import '../models/project_model.dart';
import 'project_local_datasource.dart';

class ProjectLocalDataSourceImpl implements ProjectLocalDataSource {
  const ProjectLocalDataSourceImpl(this._storage);

  final LocalStorage _storage;

  @override
  Future<List<ProjectModel>> getAllProjects() async {
    final records = await _storage.readAllRecords(StorageKeys.projectsBox);
    try {
      return records.map(ProjectModel.fromJson).toList();
    } catch (e) {
      throw CorruptedDataException('Failed to parse stored projects: $e');
    }
  }

  @override
  Future<ProjectModel> getProjectById(String id) async {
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
    final existing = await _storage.readRecord(
      StorageKeys.projectsBox,
      project.id,
    );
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
}
