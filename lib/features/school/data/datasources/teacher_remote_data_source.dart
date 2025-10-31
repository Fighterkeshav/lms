import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/teacher_model.dart';

abstract class TeacherRemoteDataSource {
  Future<List<TeacherModel>> getTeachers();
  Stream<List<TeacherModel>> listenTeachers();
  Future<TeacherModel?> getTeacherById(String id);
  Future<void> createTeacher(TeacherModel model);
  Future<void> updateTeacher(TeacherModel model);
  Future<void> deleteTeacher(String id);
}

class TeacherRemoteDataSourceImpl implements TeacherRemoteDataSource {
  final FirebaseFirestore firestore;

  TeacherRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<TeacherModel>> getTeachers() async {
    final snapshot = await firestore.collection('teachers').get();
    return snapshot.docs.map((doc) => TeacherModel.fromFirestore(doc)).toList();
  }

  @override
  Stream<List<TeacherModel>> listenTeachers() {
    return firestore.collection('teachers').snapshots().map(
      (snapshot) => snapshot.docs.map((doc) => TeacherModel.fromFirestore(doc)).toList(),
    );
  }

  @override
  Future<TeacherModel?> getTeacherById(String id) async {
    final doc = await firestore.collection('teachers').doc(id).get();
    if (!doc.exists) return null;
    return TeacherModel.fromFirestore(doc);
  }

  @override
  Future<void> createTeacher(TeacherModel model) async {
    await firestore.collection('teachers').doc(model.id).set(model.toFirestore());
  }

  @override
  Future<void> updateTeacher(TeacherModel model) async {
    await firestore.collection('teachers').doc(model.id).update(model.toFirestore());
  }

  @override
  Future<void> deleteTeacher(String id) async {
    await firestore.collection('teachers').doc(id).delete();
  }
}
