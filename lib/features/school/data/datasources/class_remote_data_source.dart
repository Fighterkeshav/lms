import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/class_model.dart';

abstract class ClassRemoteDataSource {
  Future<List<ClassModel>> getClasses();
  Future<ClassModel?> getClassById(String id);
  Future<void> createClass(ClassModel model);
  Future<void> updateClass(ClassModel model);
  Future<void> deleteClass(String id);
}

class ClassRemoteDataSourceImpl implements ClassRemoteDataSource {
  final FirebaseFirestore firestore;

  ClassRemoteDataSourceImpl({required this.firestore});

  @override
  Future<List<ClassModel>> getClasses() async {
    final snapshot = await firestore.collection('classes').get();
    return snapshot.docs.map((doc) => ClassModel.fromFirestore(doc)).toList();
  }
  @override
  Future<ClassModel?> getClassById(String id) async {
    final doc = await firestore.collection('classes').doc(id).get();
    if (!doc.exists) return null;
    return ClassModel.fromFirestore(doc);
  }
  @override
  Future<void> createClass(ClassModel model) async {
    await firestore.collection('classes').doc(model.id).set(model.toFirestore());
  }
  @override
  Future<void> updateClass(ClassModel model) async {
    await firestore.collection('classes').doc(model.id).update(model.toFirestore());
  }
  @override
  Future<void> deleteClass(String id) async {
    await firestore.collection('classes').doc(id).delete();
  }
}
