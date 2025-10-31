import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'attendance_model.freezed.dart';
part 'attendance_model.g.dart';

@freezed
class AttendanceModel with _$AttendanceModel {
  const factory AttendanceModel({
    required String id,
    required String studentId,
    required String studentName,
    required String classId,
    required DateTime date,
    required String status,
    String? remarks,
    required String markedBy,
    required String markedByName,
    required DateTime markedAt,
  }) = _AttendanceModel;

  factory AttendanceModel.fromJson(Map<String, dynamic> json) => _$AttendanceModelFromJson(json);

  factory AttendanceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return AttendanceModel(
      id: doc.id,
      studentId: data['studentId'],
      studentName: data['studentName'],
      classId: data['classId'],
      date: (data['date'] as Timestamp).toDate(),
      status: data['status'],
      remarks: data['remarks'],
      markedBy: data['markedBy'],
      markedByName: data['markedByName'],
      markedAt: (data['markedAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'studentId': studentId,
    'studentName': studentName,
    'classId': classId,
    'date': date,
    'status': status,
    'remarks': remarks,
    'markedBy': markedBy,
    'markedByName': markedByName,
    'markedAt': markedAt,
  };
}
