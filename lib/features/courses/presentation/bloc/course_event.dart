part of 'course_bloc.dart';

@freezed
class CourseEvent with _$CourseEvent {
  const factory CourseEvent.loadCourses() = _LoadCourses;
  const factory CourseEvent.createCourseRequested({
    required String title,
    required String description,
    required String instructorId,
    required String instructorName,
    required List<String> tags,
    required String difficulty,
  }) = _CreateCourseRequested;
}
