import 'package:equatable/equatable.dart';

class ClassEntity extends Equatable {
  final String id;
  final String name; // e.g., "Grade 1", "Grade 10"
  final String section; // e.g., "A", "B", "C"
  final String academicYear; // e.g., "2024-2025"
  final String? teacherId; // Class teacher
  final String? teacherName;
  final int capacity;
  final int currentStrength;
  final List<String> subjectIds;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ClassEntity({
    required this.id,
    required this.name,
    required this.section,
    required this.academicYear,
    this.teacherId,
    this.teacherName,
    required this.capacity,
    required this.currentStrength,
    required this.subjectIds,
    required this.createdAt,
    required this.updatedAt,
  });

  String get displayName => '$name - Section $section';

  @override
  List<Object?> get props => [
        id,
        name,
        section,
        academicYear,
        teacherId,
        teacherName,
        capacity,
        currentStrength,
        subjectIds,
        createdAt,
        updatedAt,
      ];
}
