import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'package:flutter_lms/core/constants/app_constants.dart';
import 'package:flutter_lms/features/courses/data/models/course_model.dart';

abstract class CourseRemoteDataSource {
  Future<List<CourseModel>> getCourses({
    int? limit,
    String? lastDocumentId,
  });

  Future<CourseModel> getCourseById(String courseId);

  Future<CourseModel> createCourse(CourseModel course);

  Future<void> updateCourse(CourseModel course);

  Future<void> deleteCourse(String courseId);

  Future<String> uploadThumbnail(String courseId, String filePath);
}

class CourseRemoteDataSourceImpl implements CourseRemoteDataSource {

  CourseRemoteDataSourceImpl({
    required this.firestore,
    required this.storage,
  });
  final FirebaseFirestore firestore;
  final FirebaseStorage storage;

  @override
  Future<List<CourseModel>> getCourses({
    int? limit,
    String? lastDocumentId,
  }) async {
    try {
      Query query = firestore
          .collection(AppConstants.coursesCollection)
          .where('isPublished', isEqualTo: true)
          .orderBy('createdAt', descending: true);

      if (limit != null) {
        query = query.limit(limit);
      }

      if (lastDocumentId != null) {
        final lastDoc = await firestore
            .collection(AppConstants.coursesCollection)
            .doc(lastDocumentId)
            .get();
        query = query.startAfterDocument(lastDoc);
      }

      final snapshot = await query.get();

      return snapshot.docs
          .map((doc) => CourseModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      throw Exception('Failed to fetch courses: ${e.toString()}');
    }
  }

  @override
  Future<CourseModel> getCourseById(String courseId) async {
    try {
      final doc = await firestore
          .collection(AppConstants.coursesCollection)
          .doc(courseId)
          .get();

      if (!doc.exists) {
        throw Exception('Course not found');
      }

      return CourseModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to fetch course: ${e.toString()}');
    }
  }

  @override
  Future<CourseModel> createCourse(CourseModel course) async {
    try {
      final docRef = await firestore
          .collection(AppConstants.coursesCollection)
          .add(course.toFirestore());

      final doc = await docRef.get();
      return CourseModel.fromFirestore(doc);
    } catch (e) {
      throw Exception('Failed to create course: ${e.toString()}');
    }
  }

  @override
  Future<void> updateCourse(CourseModel course) async {
    try {
      await firestore
          .collection(AppConstants.coursesCollection)
          .doc(course.id)
          .update(course.toFirestore());
    } catch (e) {
      throw Exception('Failed to update course: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteCourse(String courseId) async {
    try {
      await firestore
          .collection(AppConstants.coursesCollection)
          .doc(courseId)
          .delete();
    } catch (e) {
      throw Exception('Failed to delete course: ${e.toString()}');
    }
  }

  @override
  Future<String> uploadThumbnail(String courseId, String filePath) async {
    try {
      final ref = storage
          .ref()
          .child(AppConstants.courseThumbnailsPath)
          .child('$courseId.jpg');

      await ref.putFile(filePath as dynamic);
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload thumbnail: ${e.toString()}');
    }
  }
}
