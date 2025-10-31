import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_lms/features/auth/domain/entities/user_entity.dart';
import 'package:flutter_lms/core/constants/app_constants.dart';

class NavigationHelper {
  /// Safely navigate back or to dashboard based on user role
  static void navigateBack(BuildContext context, UserEntity? user) {
    // Always use go() to navigate to dashboard to avoid black screen
    // This ensures we're always navigating to a valid route
    debugPrint('🔙 NavigationHelper.navigateBack called');
    debugPrint('   User: ${user?.displayName ?? "null"}');
    debugPrint('   Role: ${user?.role ?? "null"}');
    
    if (user == null) {
      debugPrint('   ➡️ Navigating to /auth/sign-in');
      context.go('/auth/sign-in');
    } else if (user.role == AppConstants.roleAdmin) {
      debugPrint('   ➡️ Navigating to /admin');
      context.go('/admin');
    } else if (user.role == AppConstants.roleInstructor) {
      debugPrint('   ➡️ Navigating to /teacher');
      context.go('/teacher');
    } else {
      debugPrint('   ➡️ Navigating to /student');
      context.go('/student');
    }
  }

  /// Navigate to dashboard based on user role
  static void navigateToDashboard(BuildContext context, UserEntity? user) {
    if (user == null) {
      context.go('/auth/sign-in');
    } else if (user.role == AppConstants.roleAdmin) {
      context.go('/admin');
    } else if (user.role == AppConstants.roleInstructor) {
      context.go('/teacher');
    } else {
      context.go('/student');
    }
  }
}

