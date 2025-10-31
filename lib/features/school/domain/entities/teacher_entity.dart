import 'package:equatable/equatable.dart';

class TeacherEntity extends Equatable {
  final String id;
  final String name;
  final String email;
  final String? subject;
  final int? experience;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const TeacherEntity({
    required this.id,
    required this.name,
    required this.email,
    this.subject,
    this.experience,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    subject,
    experience,
    createdAt,
    updatedAt,
  ];
}
