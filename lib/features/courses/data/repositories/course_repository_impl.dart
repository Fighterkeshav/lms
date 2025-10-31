import 'package:dartz/dartz.dart';

import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/courses/domain/entities/course_entity.dart';
import 'package:flutter_lms/features/courses/domain/repositories/course_repository.dart';
import 'package:flutter_lms/features/courses/data/datasources/course_remote_data_source.dart';
import 'package:flutter_lms/features/courses/data/models/course_model.dart';

class CourseRepositoryImpl implements CourseRepository {

  CourseRepositoryImpl({required this.remoteDataSource});
  final CourseRemoteDataSource remoteDataSource;

  @override
  Future<Either<Failure, List<CourseEntity>>> getCourses({
    int? limit,
    String? lastDocumentId,
  }) async {
    try {
      final courses = await remoteDataSource.getCourses(
        limit: limit,
        lastDocumentId: lastDocumentId,
      );
      return Right(courses.map((c) => c.toEntity()).toList());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CourseEntity>> getCourseById(String courseId) async {
    try {
      final course = await remoteDataSource.getCourseById(courseId);
      return Right(course.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, CourseEntity>> createCourse({
    required String title,
    required String description,
    required String instructorId,
    required String instructorName,
    required List<String> tags,
    required String difficulty,
  }) async {
    try {
      final course = CourseModel(
        id: '',
        title: title,
        description: description,
        instructorId: instructorId,
        instructorName: instructorName,
        tags: tags,
        difficulty: difficulty,
        isPublished: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final createdCourse = await remoteDataSource.createCourse(course);
      return Right(createdCourse.toEntity());
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> updateCourse(CourseEntity course) async {
    try {
      final courseModel = CourseModel(
        id: course.id,
        title: course.title,
        description: course.description,
        instructorId: course.instructorId,
        instructorName: course.instructorName,
        thumbnailUrl: course.thumbnailUrl,
        tags: course.tags,
        difficulty: course.difficulty,
        isPublished: course.isPublished,
        createdAt: course.createdAt,
        updatedAt: DateTime.now(),
        enrollmentCount: course.enrollmentCount,
        rating: course.rating,
      );

      await remoteDataSource.updateCourse(courseModel);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Either<Failure, void>> deleteCourse(String courseId) async {
    try {
      await remoteDataSource.deleteCourse(courseId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure(e.toString()));
    }
  }
}
