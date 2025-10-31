import 'package:equatable/equatable.dart';

class SubjectEntity extends Equatable {
  final String id;
  final String name;
  final String code;
  final String? description;
  final int credits;
  final String? teacherId;
  final String? teacherName;
  final List<String> classIds; // Which classes have this subject
  final DateTime createdAt;
  final DateTime updatedAt;

  const SubjectEntity({
    required this.id,
    required this.name,
    required this.code,
    this.description,
    required this.credits,
    this.teacherId,
    this.teacherName,
    required this.classIds,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        name,
        code,
        description,
        credits,
        teacherId,
        teacherName,
        classIds,
        createdAt,
        updatedAt,
      ];
}
