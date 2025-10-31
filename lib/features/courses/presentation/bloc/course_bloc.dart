import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:flutter_lms/features/courses/domain/entities/course_entity.dart';
import 'package:flutter_lms/features/courses/domain/usecases/create_course.dart';
import 'package:flutter_lms/features/courses/domain/usecases/get_courses.dart';

part 'course_bloc.freezed.dart';
part 'course_event.dart';
part 'course_state.dart';

class CourseBloc extends Bloc<CourseEvent, CourseState> {

  CourseBloc({
    required this.getCourses,
    required this.createCourse,
  }) : super(const CourseState.initial()) {
    on<CourseEvent>((event, emit) async {
      await event.when(
        loadCourses: () => _onLoadCourses(emit),
        createCourseRequested: (title, description, instructorId,
                instructorName, tags, difficulty) =>
            _onCreateCourse(
          emit,
          title,
          description,
          instructorId,
          instructorName,
          tags,
          difficulty,
        ),
      );
    });
  }
  final GetCourses getCourses;
  final CreateCourse createCourse;

  Future<void> _onLoadCourses(Emitter<CourseState> emit) async {
    emit(const CourseState.loading());

    final result = await getCourses();

    result.fold(
      (failure) => emit(CourseState.error(failure.message)),
      (courses) => emit(CourseState.loaded(courses)),
    );
  }

  Future<void> _onCreateCourse(
    Emitter<CourseState> emit,
    String title,
    String description,
    String instructorId,
    String instructorName,
    List<String> tags,
    String difficulty,
  ) async {
    emit(const CourseState.loading());

    final result = await createCourse(
      title: title,
      description: description,
      instructorId: instructorId,
      instructorName: instructorName,
      tags: tags,
      difficulty: difficulty,
    );

    result.fold(
      (failure) => emit(CourseState.error(failure.message)),
      (course) {
        // Reload courses after creation
        add(const CourseEvent.loadCourses());
      },
    );
  }
}
