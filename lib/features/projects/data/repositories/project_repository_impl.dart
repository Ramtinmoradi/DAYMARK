import '../../../../core/error/error_mapper.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/project.dart';
import '../../domain/repositories/project_repository.dart';
import '../datasources/project_local_datasource.dart';
import '../models/project_model.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  const ProjectRepositoryImpl(this._localDataSource);

  final ProjectLocalDataSource _localDataSource;

  @override
  Future<Result<List<ProjectEntity>>> getAllProjects() async {
    try {
      final models = await _localDataSource.getAllProjects();
      return Success(models.map((m) => m.toEntity()).toList());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<ProjectEntity>> getProjectById(String id) async {
    try {
      final model = await _localDataSource.getProjectById(id);
      return Success(model.toEntity());
    } on NotFoundException {
      return const ResultFailure(ProjectNotFoundFailure());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<ProjectEntity>> createProject(ProjectEntity project) async {
    try {
      final model = ProjectModel.fromEntity(project);
      final saved = await _localDataSource.createProject(model);
      return Success(saved.toEntity());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<ProjectEntity>> updateProject(ProjectEntity project) async {
    try {
      final model = ProjectModel.fromEntity(project);
      final updated = await _localDataSource.updateProject(model);
      return Success(updated.toEntity());
    } on NotFoundException {
      return const ResultFailure(ProjectNotFoundFailure());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }

  @override
  Future<Result<void>> deleteProject(String id) async {
    try {
      await _localDataSource.deleteProject(id);
      return const Success(null);
    } on NotFoundException {
      return const ResultFailure(ProjectNotFoundFailure());
    } catch (e) {
      return ResultFailure(ErrorMapper.mapExceptionToFailure(e));
    }
  }
}
