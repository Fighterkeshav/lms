import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_lms/core/constants/app_constants.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Classes
  Stream<QuerySnapshot> getClasses() {
    return _firestore.collection(AppConstants.classesCollection).snapshots();
  }

  Future<void> addClass(Map<String, dynamic> classData) async {
    await _firestore.collection(AppConstants.classesCollection).add({
      ...classData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateClass(String classId, Map<String, dynamic> classData) async {
    await _firestore
        .collection(AppConstants.classesCollection)
        .doc(classId)
        .update(classData);
  }

  Future<void> deleteClass(String classId) async {
    await _firestore.collection(AppConstants.classesCollection).doc(classId).delete();
  }

  // Students
  Stream<QuerySnapshot> getStudents() {
    return _firestore
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: 'learner')
        .snapshots();
  }

  Future<void> addStudent(Map<String, dynamic> studentData) async {
    await _firestore.collection(AppConstants.usersCollection).add({
      ...studentData,
      'role': 'learner',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Teachers
  Stream<QuerySnapshot> getTeachers() {
    return _firestore
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: 'instructor')
        .snapshots();
  }

  Future<void> addTeacher(Map<String, dynamic> teacherData) async {
    await _firestore.collection(AppConstants.usersCollection).add({
      ...teacherData,
      'role': 'instructor',
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Subjects
  Stream<QuerySnapshot> getSubjects() {
    return _firestore.collection(AppConstants.subjectsCollection).snapshots();
  }

  Future<void> addSubject(Map<String, dynamic> subjectData) async {
    await _firestore.collection(AppConstants.subjectsCollection).add({
      ...subjectData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  // Attendance
  Future<void> saveAttendance(Map<String, dynamic> attendanceData) async {
    await _firestore.collection(AppConstants.attendanceCollection).add({
      ...attendanceData,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<QuerySnapshot> getAttendance(String classId, DateTime date) {
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    return _firestore
        .collection(AppConstants.attendanceCollection)
        .where('classId', isEqualTo: classId)
        .where('date', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .where('date', isLessThanOrEqualTo: Timestamp.fromDate(endOfDay))
        .snapshots();
  }

  // Grades
  Future<void> saveGrades(List<Map<String, dynamic>> gradesData) async {
    final batch = _firestore.batch();

    for (final grade in gradesData) {
      final docRef = _firestore.collection(AppConstants.gradesCollection).doc();
      batch.set(docRef, {
        ...grade,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    await batch.commit();
  }

  Stream<QuerySnapshot> getGradesByStudent(String studentId) {
    return _firestore
        .collection(AppConstants.gradesCollection)
        .where('studentId', isEqualTo: studentId)
        .snapshots();
  }

  Stream<QuerySnapshot> getGradesByClass(String classId, String subject) {
    return _firestore
        .collection(AppConstants.gradesCollection)
        .where('classId', isEqualTo: classId)
        .where('subject', isEqualTo: subject)
        .snapshots();
  }

  // Get statistics
  Future<Map<String, int>> getStatistics() async {
    final studentsCount = await _firestore
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: 'learner')
        .count()
        .get();

    final teachersCount = await _firestore
        .collection(AppConstants.usersCollection)
        .where('role', isEqualTo: 'instructor')
        .count()
        .get();

    final classesCount =
        await _firestore.collection(AppConstants.classesCollection).count().get();

    return {
      'students': studentsCount.count ?? 0,
      'teachers': teachersCount.count ?? 0,
      'classes': classesCount.count ?? 0,
    };
  }
}
