import '../../domain/entities/teacher_entity.dart';
import '../../domain/repositories/teacher_repository.dart';
import '../datasources/teacher_remote_data_source.dart';
import '../models/teacher_model.dart';

class TeacherRepositoryImpl implements TeacherRepository {
  final TeacherRemoteDataSource remoteDataSource;
  TeacherRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<TeacherEntity>> getTeachers() async {
    try {
      final result = await remoteDataSource.getTeachers();
      return result;
    } catch (e) {
      throw Exception('Failed to load teachers: $e');
    }
  }

  @override
  Stream<List<TeacherEntity>> listenTeachers() {
    try {
      return remoteDataSource.listenTeachers();
    } catch (e) {
      throw Exception('Failed to listen to teachers: $e');
    }
  }

  @override
  Future<TeacherEntity?> getTeacherById(String id) async {
    try {
      return await remoteDataSource.getTeacherById(id);
    } catch (e) {
      throw Exception('Failed to load teacher: $e');
    }
  }

  @override
  Future<void> createTeacher(TeacherEntity entity) async {
    try {
      await remoteDataSource.createTeacher(entity as TeacherModel);
    } catch (e) {
      throw Exception('Failed to create teacher: $e');
    }
  }

  @override
  Future<void> updateTeacher(TeacherEntity entity) async {
    try {
      await remoteDataSource.updateTeacher(entity as TeacherModel);
    } catch (e) {
      throw Exception('Failed to update teacher: $e');
    }
  }

  @override
  Future<void> deleteTeacher(String id) async {
    try {
      await remoteDataSource.deleteTeacher(id);
    } catch (e) {
      throw Exception('Failed to delete teacher: $e');
    }
  }
}
