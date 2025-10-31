import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'student_model.freezed.dart';
part 'student_model.g.dart';

@freezed
class StudentModel with _$StudentModel {
  const factory StudentModel({
    required String id,
    required String name,
    required String email,
    required String grade,
    required int rollNumber,
    String? classId,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _StudentModel;

  factory StudentModel.fromJson(Map<String, dynamic> json) => _$StudentModelFromJson(json);

  factory StudentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return StudentModel(
      id: doc.id,
      name: data['name'],
      email: data['email'],
      grade: data['grade'],
      rollNumber: data['rollNumber'],
      classId: data['classId'],
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'email': email,
    'grade': grade,
    'rollNumber': rollNumber,
    'classId': classId,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}
