import 'package:equatable/equatable.dart';

class CourseEntity extends Equatable {

  const CourseEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.instructorId,
    required this.instructorName,
    this.thumbnailUrl,
    required this.tags,
    required this.difficulty,
    required this.isPublished,
    required this.createdAt,
    required this.updatedAt,
    required this.enrollmentCount,
    this.rating,
  });
  final String id;
  final String title;
  final String description;
  final String instructorId;
  final String instructorName;
  final String? thumbnailUrl;
  final List<String> tags;
  final String difficulty;
  final bool isPublished;
  final DateTime createdAt;
  final DateTime updatedAt;
  final int enrollmentCount;
  final double? rating;

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        instructorId,
        instructorName,
        thumbnailUrl,
        tags,
        difficulty,
        isPublished,
        createdAt,
        updatedAt,
        enrollmentCount,
        rating,
      ];
}
