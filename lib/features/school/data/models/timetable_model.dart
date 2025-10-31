import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'timetable_model.freezed.dart';
part 'timetable_model.g.dart';

@freezed
class TimetableModel with _$TimetableModel {
  const factory TimetableModel({
    required String id,
    required String classId,
    required String className,
    required String dayOfWeek,
    required List<TimetableSlot> slots,
    required String academicYear,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _TimetableModel;

  factory TimetableModel.fromJson(Map<String, dynamic> json) => _$TimetableModelFromJson(json);

  factory TimetableModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return TimetableModel(
      id: doc.id,
      classId: data['classId'],
      className: data['className'],
      dayOfWeek: data['dayOfWeek'],
      slots: (data['slots'] as List<dynamic>?)?.map((e) => TimetableSlot.fromJson(Map<String, dynamic>.from(e))).toList() ?? [],
      academicYear: data['academicYear'],
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'classId': classId,
    'className': className,
    'dayOfWeek': dayOfWeek,
    'slots': slots.map((s) => s.toJson()).toList(),
    'academicYear': academicYear,
    'createdAt': createdAt,
    'updatedAt': updatedAt,
  };
}

@freezed
class TimetableSlot with _$TimetableSlot {
  const factory TimetableSlot({
    required String period,
    required String startTime,
    required String endTime,
    String? subjectId,
    String? subjectName,
    String? teacherId,
    String? teacherName,
    String? room,
    required bool isBreak,
  }) = _TimetableSlot;

  factory TimetableSlot.fromJson(Map<String, dynamic> json) => _$TimetableSlotFromJson(json);
}
