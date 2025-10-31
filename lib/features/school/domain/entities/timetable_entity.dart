import 'package:equatable/equatable.dart';

class TimetableEntity extends Equatable {
  final String id;
  final String classId;
  final String className;
  final String dayOfWeek; // Monday, Tuesday, etc.
  final List<TimetableSlot> slots;
  final String academicYear;
  final DateTime createdAt;
  final DateTime updatedAt;

  const TimetableEntity({
    required this.id,
    required this.classId,
    required this.className,
    required this.dayOfWeek,
    required this.slots,
    required this.academicYear,
    required this.createdAt,
    required this.updatedAt,
  });

  @override
  List<Object?> get props => [
        id,
        classId,
        className,
        dayOfWeek,
        slots,
        academicYear,
        createdAt,
        updatedAt,
      ];
}

class TimetableSlot extends Equatable {
  final String period; // e.g., "1", "2", "Break", "Lunch"
  final String startTime; // e.g., "09:00"
  final String endTime; // e.g., "09:45"
  final String? subjectId;
  final String? subjectName;
  final String? teacherId;
  final String? teacherName;
  final String? room;
  final bool isBreak;

  const TimetableSlot({
    required this.period,
    required this.startTime,
    required this.endTime,
    this.subjectId,
    this.subjectName,
    this.teacherId,
    this.teacherName,
    this.room,
    required this.isBreak,
  });

  @override
  List<Object?> get props => [
        period,
        startTime,
        endTime,
        subjectId,
        subjectName,
        teacherId,
        teacherName,
        room,
        isBreak,
      ];
}
