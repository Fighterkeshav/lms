import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

part 'grade_model.freezed.dart';
part 'grade_model.g.dart';

@freezed
class GradeModel with _$GradeModel {
  const factory GradeModel({
    required String id,
    required String studentId,
    required String studentName,
    required String subjectId,
    required String subjectName,
    required String classId,
    required String academicYear,
    required String term,
    required String assessmentType,
    required double marksObtained,
    required double totalMarks,
    required double percentage,
    String? grade,
    String? remarks,
    required String gradedBy,
    required String gradedByName,
    required DateTime gradedAt,
    required DateTime createdAt,
  }) = _GradeModel;

  factory GradeModel.fromJson(Map<String, dynamic> json) => _$GradeModelFromJson(json);

  factory GradeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return GradeModel(
      id: doc.id,
      studentId: data['studentId'],
      studentName: data['studentName'],
      subjectId: data['subjectId'],
      subjectName: data['subjectName'],
      classId: data['classId'],
      academicYear: data['academicYear'],
      term: data['term'],
      assessmentType: data['assessmentType'],
      marksObtained: (data['marksObtained'] as num).toDouble(),
      totalMarks: (data['totalMarks'] as num).toDouble(),
      percentage: (data['percentage'] as num).toDouble(),
      grade: data['grade'],
      remarks: data['remarks'],
      gradedBy: data['gradedBy'],
      gradedByName: data['gradedByName'],
      gradedAt: (data['gradedAt'] as Timestamp).toDate(),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }

  Map<String, dynamic> toFirestore() => {
    'studentId': studentId,
    'studentName': studentName,
    'subjectId': subjectId,
    'subjectName': subjectName,
    'classId': classId,
    'academicYear': academicYear,
    'term': term,
    'assessmentType': assessmentType,
    'marksObtained': marksObtained,
    'totalMarks': totalMarks,
    'percentage': percentage,
    'grade': grade,
    'remarks': remarks,
    'gradedBy': gradedBy,
    'gradedByName': gradedByName,
    'gradedAt': gradedAt,
    'createdAt': createdAt,
  };
}
