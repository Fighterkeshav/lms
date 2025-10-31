import 'package:dartz/dartz.dart';
import 'package:flutter_lms/core/error/failures.dart';
import 'package:flutter_lms/features/courses/domain/entities/course_entity.dart';
import 'package:flutter_lms/features/courses/domain/repositories/course_repository.dart';
import 'package:flutter_lms/features/courses/domain/usecases/create_course.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockCourseRepository extends Mock implements CourseRepository {}

void main() {
  late CreateCourse usecase;
  late MockCourseRepository mockCourseRepository;

  setUp(() {
    mockCourseRepository = MockCourseRepository();
    usecase = CreateCourse(mockCourseRepository);
  });

  const tTitle = 'Flutter Development';
  const tDescription = 'Learn Flutter from scratch';
  const tInstructorId = 'instructor-1';
  const tInstructorName = 'John Doe';
  const tTags = ['Flutter', 'Mobile'];
  const tDifficulty = 'Beginner';

  final tCourse = CourseEntity(
    id: '1',
    title: tTitle,
    description: tDescription,
    instructorId: tInstructorId,
    instructorName: tInstructorName,
    tags: tTags,
    difficulty: tDifficulty,
    isPublished: false,
    createdAt: DateTime.now(),
    updatedAt: DateTime.now(),
    enrollmentCount: 0,
  );

  test('should create course when all inputs are valid', () async {
    // arrange
    when(() => mockCourseRepository.createCourse(
          title: any(named: 'title'),
          description: any(named: 'description'),
          instructorId: any(named: 'instructorId'),
          instructorName: any(named: 'instructorName'),
          tags: any(named: 'tags'),
          difficulty: any(named: 'difficulty'),
        ),).thenAnswer((_) async => Right(tCourse));

    // act
    final result = await usecase(
      title: tTitle,
      description: tDescription,
      instructorId: tInstructorId,
      instructorName: tInstructorName,
      tags: tTags,
      difficulty: tDifficulty,
    );

    // assert
    expect(result, Right(tCourse));
    verify(() => mockCourseRepository.createCourse(
          title: tTitle,
          description: tDescription,
          instructorId: tInstructorId,
          instructorName: tInstructorName,
          tags: tTags,
          difficulty: tDifficulty,
        ),).called(1);
  });

  test('should return ValidationFailure when title is too short', () async {
    // act
    final result = await usecase(
      title: 'AB',
      description: tDescription,
      instructorId: tInstructorId,
      instructorName: tInstructorName,
      tags: tTags,
      difficulty: tDifficulty,
    );

    // assert
    expect(
      result,
      const Left(ValidationFailure('Title must be at least 3 characters')),
    );
    verifyZeroInteractions(mockCourseRepository);
  });

  test('should return ValidationFailure when description is too short',
      () async {
    // act
    final result = await usecase(
      title: tTitle,
      description: 'Short',
      instructorId: tInstructorId,
      instructorName: tInstructorName,
      tags: tTags,
      difficulty: tDifficulty,
    );

    // assert
    expect(
      result,
      const Left(
        ValidationFailure('Description must be at least 10 characters'),
      ),
    );
    verifyZeroInteractions(mockCourseRepository);
  });
}
