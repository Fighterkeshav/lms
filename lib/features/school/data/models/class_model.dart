import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'class_model.freezed.dart';
part 'class_model.g.dart';

@freezed
class ClassModel with _$ClassModel {
  const factory ClassModel({
    required String id,
    required String name,
    required String section,
    required String academicYear,
    String? teacherId,
    String? teacherName,
    required int capacity,
    required int currentStrength,
    required List<String> subjectIds,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ClassModel;

  factory ClassModel.fromJson(Map<String, dynamic> json) => _$ClassModelFromJson(json);

  factory ClassModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ClassModel(
      id: doc.id,
      name: data['name'],
      section: data['section'],
      academicYear: data['academicYear'],
      teacherId: data['teacherId'],
      teacherName: data['teacherName'],
      capacity: data['capacity'],
      currentStrength: data['currentStrength'],
      subjectIds: List<String>.from(data['subjectIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'section': section,
    'academicYear': academicYear,
    'teacherId': teacherId,
    'teacherName': teacherName,
    'capacity': capacity,
    'currentStrength': currentStrength,
    'subjectIds': subjectIds,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}
