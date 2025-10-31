import 'package:dartz/dartz.dart';

import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/courses/domain/entities/course_entity.dart';
import 'package:flutter_lms/features/courses/domain/repositories/course_repository.dart';

class CreateCourse {

  CreateCourse(this.repository);
  final CourseRepository repository;

  Future<Either<Failure, CourseEntity>> call({
    required String title,
    required String description,
    required String instructorId,
    required String instructorName,
    required List<String> tags,
    required String difficulty,
  }) async {
    if (title.isEmpty || title.length < 3) {
      return const Left(
        ValidationFailure('Title must be at least 3 characters'),
      );
    }

    if (description.isEmpty || description.length < 10) {
      return const Left(
        ValidationFailure('Description must be at least 10 characters'),
      );
    }

    return await repository.createCourse(
      title: title,
      description: description,
      instructorId: instructorId,
      instructorName: instructorName,
      tags: tags,
      difficulty: difficulty,
    );
  }
}
