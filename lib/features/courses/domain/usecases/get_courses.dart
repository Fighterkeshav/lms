import 'package:dartz/dartz.dart';

import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/courses/domain/entities/course_entity.dart';
import 'package:flutter_lms/features/courses/domain/repositories/course_repository.dart';

class GetCourses {

  GetCourses(this.repository);
  final CourseRepository repository;

  Future<Either<Failure, List<CourseEntity>>> call({
    int? limit,
    String? lastDocumentId,
  }) async {
    return await repository.getCourses(
      limit: limit,
      lastDocumentId: lastDocumentId,
    );
  }
}
