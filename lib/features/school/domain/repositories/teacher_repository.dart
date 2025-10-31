import '../entities/teacher_entity.dart';

abstract class TeacherRepository {
  Future<List<TeacherEntity>> getTeachers();
  Stream<List<TeacherEntity>> listenTeachers();
  Future<TeacherEntity?> getTeacherById(String id);
  Future<void> createTeacher(TeacherEntity entity);
  Future<void> updateTeacher(TeacherEntity entity);
  Future<void> deleteTeacher(String id);
}
