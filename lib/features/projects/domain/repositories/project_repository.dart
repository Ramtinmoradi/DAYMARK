import '../../../../core/result/result.dart';
import '../entities/project.dart';

abstract interface class ProjectRepository {
  Future<Result<List<ProjectEntity>>> getAllProjects();
  Future<Result<ProjectEntity>> getProjectById(String id);
  Future<Result<ProjectEntity>> createProject(ProjectEntity project);
  Future<Result<ProjectEntity>> updateProject(ProjectEntity project);
  Future<Result<void>> deleteProject(String id);
}
