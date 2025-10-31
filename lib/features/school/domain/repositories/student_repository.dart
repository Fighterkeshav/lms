import '../entities/student_entity.dart';

abstract class StudentRepository {
  Future<List<StudentEntity>> getStudents();
  Stream<List<StudentEntity>> listenStudents();
  Future<StudentEntity?> getStudentById(String id);
  Future<void> createStudent(StudentEntity entity);
  Future<void> updateStudent(StudentEntity entity);
  Future<void> deleteStudent(String id);
}
