import 'package:equatable/equatable.dart';

class GradeEntity extends Equatable {
  final String id;
  final String studentId;
  final String studentName;
  final String subjectId;
  final String subjectName;
  final String classId;
  final String academicYear;
  final String term; // e.g., "Term 1", "Semester 1"
  final String assessmentType; // e.g., "Quiz", "Midterm", "Final"
  final double marksObtained;
  final double totalMarks;
  final double percentage;
  final String? grade; // e.g., "A+", "B", "C"
  final String? remarks;
  final String gradedBy;
  final String gradedByName;
  final DateTime gradedAt;
  final DateTime createdAt;

  const GradeEntity({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subjectId,
    required this.subjectName,
    required this.classId,
    required this.academicYear,
    required this.term,
    required this.assessmentType,
    required this.marksObtained,
    required this.totalMarks,
    required this.percentage,
    this.grade,
    this.remarks,
    required this.gradedBy,
    required this.gradedByName,
    required this.gradedAt,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [
        id,
        studentId,
        studentName,
        subjectId,
        subjectName,
        classId,
        academicYear,
        term,
        assessmentType,
        marksObtained,
        totalMarks,
        percentage,
        grade,
        remarks,
        gradedBy,
        gradedByName,
        gradedAt,
        createdAt,
      ];
}
