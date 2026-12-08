import '../models/project_model.dart';

abstract interface class ProjectLocalDataSource {
  Future<List<ProjectModel>> getAllProjects();
  Future<ProjectModel> getProjectById(String id);
  Future<ProjectModel> createProject(ProjectModel project);
  Future<ProjectModel> updateProject(ProjectModel project);
  Future<void> deleteProject(String id);
}
