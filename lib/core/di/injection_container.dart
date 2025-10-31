import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:flutter_lms/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:flutter_lms/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:flutter_lms/features/auth/domain/repositories/auth_repository.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_in_with_email.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_out.dart';
import 'package:flutter_lms/features/auth/domain/usecases/sign_up_with_email.dart';
import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/courses/data/datasources/course_remote_data_source.dart';
import 'package:flutter_lms/features/courses/data/repositories/course_repository_impl.dart';
import 'package:flutter_lms/features/courses/domain/repositories/course_repository.dart';
import 'package:flutter_lms/features/courses/domain/usecases/create_course.dart';
import 'package:flutter_lms/features/courses/domain/usecases/get_courses.dart';
import 'package:flutter_lms/features/courses/presentation/bloc/course_bloc.dart';
import 'package:flutter_lms/features/chat/data/repositories/chat_repository_impl.dart';
import 'package:flutter_lms/features/chat/domain/repositories/chat_repository.dart';
import 'package:flutter_lms/features/chat/presentation/bloc/chat_bloc.dart';

final getIt = GetIt.instance;

Future<void> initializeDependencies() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerLazySingleton(() => sharedPreferences);
  getIt.registerLazySingleton(() => FirebaseAuth.instance);
  getIt.registerLazySingleton(() => FirebaseFirestore.instance);
  getIt.registerLazySingleton(() => FirebaseStorage.instance);

  // Data sources
  getIt.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(
      firebaseAuth: getIt(),
      firestore: getIt(),
    ),
  );

  getIt.registerLazySingleton<CourseRemoteDataSource>(
    () => CourseRemoteDataSourceImpl(
      firestore: getIt(),
      storage: getIt(),
    ),
  );

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(remoteDataSource: getIt()),
  );

  getIt.registerLazySingleton<CourseRepository>(
    () => CourseRepositoryImpl(remoteDataSource: getIt()),
  );

  getIt.registerLazySingleton<ChatRepository>(
    () => ChatRepositoryImpl(getIt()),
  );

  // Use cases - Auth
  getIt.registerLazySingleton(() => SignInWithEmail(getIt()));
  getIt.registerLazySingleton(() => SignUpWithEmail(getIt()));
  getIt.registerLazySingleton(() => SignOut(getIt()));

  // Use cases - Courses
  getIt.registerLazySingleton(() => GetCourses(getIt()));
  getIt.registerLazySingleton(() => CreateCourse(getIt()));

  // BLoCs
  getIt.registerFactory(
    () => AuthBloc(
      signInWithEmail: getIt(),
      signUpWithEmail: getIt(),
      signOut: getIt(),
      firebaseAuth: getIt(),
      firestore: getIt(),
    ),
  );

  getIt.registerFactory(
    () => CourseBloc(
      getCourses: getIt(),
      createCourse: getIt(),
    ),
  );

  getIt.registerFactory(
    () => ChatBloc(getIt()),
  );
}
