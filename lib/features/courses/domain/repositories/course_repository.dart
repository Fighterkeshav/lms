import 'package:dartz/dartz.dart';

import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/courses/domain/entities/course_entity.dart';

abstract class CourseRepository {
  Future<Either<Failure, List<CourseEntity>>> getCourses({
    int? limit,
    String? lastDocumentId,
  });

  Future<Either<Failure, CourseEntity>> getCourseById(String courseId);

  Future<Either<Failure, CourseEntity>> createCourse({
    required String title,
    required String description,
    required String instructorId,
    required String instructorName,
    required List<String> tags,
    required String difficulty,
  });

  Future<Either<Failure, void>> updateCourse(CourseEntity course);

  Future<Either<Failure, void>> deleteCourse(String courseId);
}
