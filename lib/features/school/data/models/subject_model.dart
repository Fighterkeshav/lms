import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'subject_model.freezed.dart';
part 'subject_model.g.dart';

@freezed
class SubjectModel with _$SubjectModel {
  const factory SubjectModel({
    required String id,
    required String name,
    required String code,
    String? description,
    required int credits,
    String? teacherId,
    String? teacherName,
    required List<String> classIds,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _SubjectModel;

  factory SubjectModel.fromJson(Map<String, dynamic> json) => _$SubjectModelFromJson(json);

  factory SubjectModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return SubjectModel(
      id: doc.id,
      name: data['name'],
      code: data['code'],
      description: data['description'],
      credits: data['credits'],
      teacherId: data['teacherId'],
      teacherName: data['teacherName'],
      classIds: List<String>.from(data['classIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'name': name,
    'code': code,
    'description': description,
    'credits': credits,
    'teacherId': teacherId,
    'teacherName': teacherName,
    'classIds': classIds,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}
