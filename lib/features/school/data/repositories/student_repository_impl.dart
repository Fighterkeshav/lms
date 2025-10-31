import '../../domain/entities/student_entity.dart';
import '../../domain/repositories/student_repository.dart';
import '../datasources/student_remote_data_source.dart';
import '../models/student_model.dart';

class StudentRepositoryImpl implements StudentRepository {
  final StudentRemoteDataSource remoteDataSource;
  StudentRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<StudentEntity>> getStudents() async {
    try {
      final result = await remoteDataSource.getStudents();
      return result;
    } catch (e) {
      throw Exception('Failed to load students: $e');
    }
  }

  @override
  Stream<List<StudentEntity>> listenStudents() {
    try {
      return remoteDataSource.listenStudents();
    } catch (e) {
      throw Exception('Failed to listen to students: $e');
    }
  }

  @override
  Future<StudentEntity?> getStudentById(String id) async {
    try {
      return await remoteDataSource.getStudentById(id);
    } catch (e) {
      throw Exception('Failed to load student: $e');
    }
  }

  @override
  Future<void> createStudent(StudentEntity entity) async {
    try {
      await remoteDataSource.createStudent(entity as StudentModel);
    } catch (e) {
      throw Exception('Failed to create student: $e');
    }
  }

  @override
  Future<void> updateStudent(StudentEntity entity) async {
    try {
      await remoteDataSource.updateStudent(entity as StudentModel);
    } catch (e) {
      throw Exception('Failed to update student: $e');
    }
  }

  @override
  Future<void> deleteStudent(String id) async {
    try {
      await remoteDataSource.deleteStudent(id);
    } catch (e) {
      throw Exception('Failed to delete student: $e');
    }
  }
}
