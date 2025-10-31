import 'package:equatable/equatable.dart';

enum AttendanceStatus {
  present,
  absent,
  late,
  excused,
  halfDay,
}

class AttendanceEntity extends Equatable {
  final String id;
  final String studentId;
  final String studentName;
  final String classId;
  final DateTime date;
  final AttendanceStatus status;
  final String? remarks;
  final String markedBy; // Teacher ID
  final String markedByName;
  final DateTime markedAt;

  const AttendanceEntity({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.classId,
    required this.date,
    required this.status,
    this.remarks,
    required this.markedBy,
    required this.markedByName,
    required this.markedAt,
  });

  @override
  List<Object?> get props => [
        id,
        studentId,
        studentName,
        classId,
        date,
        status,
        remarks,
        markedBy,
        markedByName,
        markedAt,
      ];
}
