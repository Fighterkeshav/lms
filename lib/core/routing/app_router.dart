import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:flutter_lms/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:flutter_lms/features/auth/presentation/pages/sign_in_page.dart';
import 'package:flutter_lms/features/auth/presentation/pages/sign_up_page.dart';
import 'package:flutter_lms/features/courses/presentation/pages/course_detail_page.dart';
import 'package:flutter_lms/features/courses/presentation/pages/course_list_page.dart';
import 'package:flutter_lms/features/courses/presentation/pages/create_course_page.dart';
import 'package:flutter_lms/features/learning/presentation/pages/lesson_viewer_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/admin_dashboard_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/teacher_dashboard_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/student_dashboard_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/classes_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/students_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/attendance_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/grades_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/student_classes_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/student_assignments_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/student_grades_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/settings_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/reports_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/subjects_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/teachers_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/timetable_page.dart';
import 'package:flutter_lms/features/school/presentation/pages/profile_page.dart';
import 'package:flutter_lms/features/chat/presentation/pages/chat_page.dart';
import 'package:flutter_lms/core/constants/app_constants.dart';
import 'package:flutter_lms/core/routing/error_page.dart';

class AppRouter {

  AppRouter(this.authBloc);
  final AuthBloc authBloc;

  late final GoRouter router = GoRouter(
    initialLocation: '/',
    errorBuilder: (context, state) => ErrorPage(error: state.error?.toString()),
    redirect: (context, state) {
      final isAuthenticated = authBloc.state.maybeWhen(
        authenticated: (_) => true,
        orElse: () => false,
      );

      final isAuthRoute = state.matchedLocation.startsWith('/auth');

      if (!isAuthenticated && !isAuthRoute) {
        return '/auth/sign-in';
      }

      if (isAuthenticated && isAuthRoute) {
        // Redirect to appropriate dashboard based on role
        return authBloc.state.maybeWhen(
          authenticated: (user) {
            if (user.role == AppConstants.roleAdmin) {
              return '/admin';
            } else if (user.role == AppConstants.roleInstructor) {
              return '/teacher';
            } else {
              return '/student';
            }
          },
          orElse: () => '/student',
        );
      }

      // Redirect root to appropriate dashboard
      if (isAuthenticated && state.matchedLocation == '/') {
        return authBloc.state.maybeWhen(
          authenticated: (user) {
            print('🔀 Redirecting user with role: ${user.role}');
            if (user.role == AppConstants.roleAdmin) {
              print('➡️ Going to /admin');
              return '/admin';
            } else if (user.role == AppConstants.roleInstructor) {
              print('➡️ Going to /teacher');
              return '/teacher';
            } else {
              print('➡️ Going to /student');
              return '/student';
            }
          },
          orElse: () {
            print('⚠️ No user in state, defaulting to /student');
            return '/student';
          },
        );
      }

      return null;
    },
    routes: [
      // Auth Routes
      GoRoute(
        path: '/auth/sign-in',
        name: 'sign-in',
        builder: (context, state) => const SignInPage(),
      ),
      GoRoute(
        path: '/auth/sign-up',
        name: 'sign-up',
        builder: (context, state) => const SignUpPage(),
      ),
      
      // Dashboard Routes
      GoRoute(
        path: '/admin',
        name: 'admin-dashboard',
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: '/teacher',
        name: 'teacher-dashboard',
        builder: (context, state) => const TeacherDashboardPage(),
      ),
      GoRoute(
        path: '/student',
        name: 'student-dashboard',
        builder: (context, state) => const StudentDashboardPage(),
      ),
      
      // School Management Routes
      GoRoute(
        path: '/classes',
        name: 'classes',
        builder: (context, state) => const ClassesPage(),
      ),
      GoRoute(
        path: '/students',
        name: 'students',
        builder: (context, state) => const StudentsPage(),
      ),
      GoRoute(
        path: '/attendance',
        name: 'attendance',
        builder: (context, state) => const AttendancePage(),
      ),
      GoRoute(
        path: '/grades',
        name: 'grades',
        builder: (context, state) => const GradesPage(),
      ),
      
      // Student Routes
      GoRoute(
        path: '/student/classes',
        name: 'student-classes',
        builder: (context, state) => const StudentClassesPage(),
      ),
      GoRoute(
        path: '/student/assignments',
        name: 'student-assignments',
        builder: (context, state) => const StudentAssignmentsPage(),
      ),
      GoRoute(
        path: '/student/grades',
        name: 'student-grades',
        builder: (context, state) => const StudentGradesPage(),
      ),
      
      // Additional Management Routes
      GoRoute(
        path: '/subjects',
        name: 'subjects',
        builder: (context, state) => const SubjectsPage(),
      ),
      GoRoute(
        path: '/teachers',
        name: 'teachers',
        builder: (context, state) => const TeachersPage(),
      ),
      GoRoute(
        path: '/timetable',
        name: 'timetable',
        builder: (context, state) => const TimetablePage(),
      ),
      GoRoute(
        path: '/reports',
        name: 'reports',
        builder: (context, state) => const ReportsPage(),
      ),
      GoRoute(
        path: '/settings',
        name: 'settings',
        builder: (context, state) => const SettingsPage(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfilePage(),
      ),
      
      // Course Routes
      GoRoute(
        path: '/courses',
        name: 'courses',
        builder: (context, state) => const CourseListPage(),
      ),
      GoRoute(
        path: '/courses/create',
        name: 'create-course',
        builder: (context, state) => const CreateCoursePage(),
      ),
      GoRoute(
        path: '/courses/:courseId',
        name: 'course-detail',
        builder: (context, state) {
          final courseId = state.pathParameters['courseId']!;
          return CourseDetailPage(courseId: courseId);
        },
      ),
      GoRoute(
        path: '/courses/:courseId/lessons/:lessonId',
        name: 'lesson-viewer',
        builder: (context, state) {
          final courseId = state.pathParameters['courseId']!;
          final lessonId = state.pathParameters['lessonId']!;
          return LessonViewerPage(
            courseId: courseId,
            lessonId: lessonId,
          );
        },
      ),
      
      // Chat Route
      GoRoute(
        path: '/chat',
        name: 'chat',
        builder: (context, state) => const ChatPage(),
      ),
    ],
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen(
          (dynamic _) => notifyListeners(),
        );
  }

  late final StreamSubscription _subscription;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
