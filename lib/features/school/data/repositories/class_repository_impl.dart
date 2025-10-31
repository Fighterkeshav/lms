import '../../domain/entities/class_entity.dart';
import '../../domain/repositories/class_repository.dart';
import '../datasources/class_remote_data_source.dart';
import '../models/class_model.dart';

class ClassRepositoryImpl implements ClassRepository {
  final ClassRemoteDataSource remoteDataSource;
  ClassRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<ClassEntity>> getClasses() async {
    try {
      final result = await remoteDataSource.getClasses();
      return result;
    } catch (e) {
      throw Exception('Failed to load classes: $e');
    }
  }

  @override
  Future<ClassEntity?> getClassById(String id) async {
    try {
      return await remoteDataSource.getClassById(id);
    } catch (e) {
      throw Exception('Failed to load class: $e');
    }
  }

  @override
  Future<void> createClass(ClassEntity entity) async {
    try {
      await remoteDataSource.createClass(entity as ClassModel);
    } catch (e) {
      throw Exception('Failed to create class: $e');
    }
  }

  @override
  Future<void> updateClass(ClassEntity entity) async {
    try {
      await remoteDataSource.updateClass(entity as ClassModel);
    } catch (e) {
      throw Exception('Failed to update class: $e');
    }
  }

  @override
  Future<void> deleteClass(String id) async {
    try {
      await remoteDataSource.deleteClass(id);
    } catch (e) {
      throw Exception('Failed to delete class: $e');
    }
  }
}
