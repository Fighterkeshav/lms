import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/student_model.dart';

abstract class StudentRemoteDataSource {
  Future<List<StudentModel>> getStudents();
  Stream<List<StudentModel>> listenStudents();
  Future<StudentModel?> getStudentById(String id);
  Future<void> createStudent(StudentModel model);
  Future<void> updateStudent(StudentModel model);
  Future<void> deleteStudent(String id);
}

class StudentRemoteDataSourceImpl implements StudentRemoteDataSource {
  final FirebaseFirestore firestore;

  StudentRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<StudentModel>> getStudents() async {
    final snapshot = await firestore.collection('students').get();
    return snapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList();
  }

  @override
  Stream<List<StudentModel>> listenStudents() {
    return firestore.collection('students').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => StudentModel.fromFirestore(doc)).toList(),
    );
  }

  @override
  Future<StudentModel?> getStudentById(String id) async {
    final doc = await firestore.collection('students').doc(id).get();
    if (!doc.exists) return null;
    return StudentModel.fromFirestore(doc);
  }

  @override
  Future<void> createStudent(StudentModel model) async {
    await firestore.collection('students').doc(model.id).set(model.toFirestore());
  }

  @override
  Future<void> updateStudent(StudentModel model) async {
    await firestore.collection('students').doc(model.id).update(model.toFirestore());
  }

  @override
  Future<void> deleteStudent(String id) async {
    await firestore.collection('students').doc(id).delete();
  }
}
