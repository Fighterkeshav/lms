import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:flutter_lms/features/courses/domain/entities/course_entity.dart';

part 'course_model.freezed.dart';
part 'course_model.g.dart';

@freezed
class CourseModel with _$CourseModel {

  const factory CourseModel({
    required String id,
    required String title,
    required String description,
    required String instructorId,
    required String instructorName,
    String? thumbnailUrl,
    required List<String> tags,
    required String difficulty,
    required bool isPublished,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(0) int enrollmentCount,
    double? rating,
  }) = _CourseModel;
  const CourseModel._();

  factory CourseModel.fromJson(Map<String, dynamic> json) =>
      _$CourseModelFromJson(json);

  factory CourseModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return CourseModel(
      id: doc.id,
      title: data['title'] as String,
      description: data['description'] as String,
      instructorId: data['instructorId'] as String,
      instructorName: data['instructorName'] as String,
      thumbnailUrl: data['thumbnailUrl'] as String?,
      tags: List<String>.from(data['tags'] as List),
      difficulty: data['difficulty'] as String,
      isPublished: data['isPublished'] as bool,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
      enrollmentCount: data['enrollmentCount'] as int? ?? 0,
      rating: (data['rating'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'description': description,
      'instructorId': instructorId,
      'instructorName': instructorName,
      'thumbnailUrl': thumbnailUrl,
      'tags': tags,
      'difficulty': difficulty,
      'isPublished': isPublished,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'enrollmentCount': enrollmentCount,
      'rating': rating,
    };
  }

  CourseEntity toEntity() {
    return CourseEntity(
      id: id,
      title: title,
      description: description,
      instructorId: instructorId,
      instructorName: instructorName,
      thumbnailUrl: thumbnailUrl,
      tags: tags,
      difficulty: difficulty,
      isPublished: isPublished,
      createdAt: createdAt,
      updatedAt: updatedAt,
      enrollmentCount: enrollmentCount,
      rating: rating,
    );
  }
}
