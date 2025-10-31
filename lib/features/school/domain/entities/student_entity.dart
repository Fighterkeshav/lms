import 'package:equatable/equatable.dart';

class StudentEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String grade;
  final int rollNumber;
  final String? classId;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const StudentEntity({
    required this.id,
    required this.name,
    required this.email,
    required this.grade,
    required this.rollNumber,
    this.classId,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    grade,
    rollNumber,
    classId,
    createdAt,
    updatedAt,
  ];
}
