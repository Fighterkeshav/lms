# Black Screen Navigation Fix - Complete Solution

## Problem
Clicking the back button on certain pages shows a black screen instead of navigating back.

## Root Causes Identified
1. **Invalid Navigation Stack**: Using `context.go()` without proper route validation
2. **Missing Error Handler**: Router had no error page for invalid routes
3. **Wrong User Entity Import**: Using non-existent `user.dart` instead of `user_entity.dart`

## Solutions Implemented

### 1. Created Navigation Helper (`lib/core/utils/navigation_helper.dart`)
- Uses `context.go()` to always navigate to valid dashboard routes
- Role-based navigation (Admin → /admin, Teacher → /teacher, Student → /student)
- Added debug logging to track navigation flow
- Handles null user by redirecting to sign-in

### 2. Added Error Page (`lib/core/routing/error_page.dart`)
- Displays user-friendly error message
- Provides "Go to Home" button
- Prevents black screen on invalid routes

### 3. Updated Router Configuration
- Added `errorBuilder` to handle navigation errors
- Shows ErrorPage instead of black screen

### 4. Fixed All Pages with Back Navigation
✅ classes_page.dart
✅ timetable_page.dart
✅ subjects_page.dart
✅ reports_page.dart
✅ student_grades_page.dart
✅ student_classes_page.dart
✅ student_assignments_page.dart

## How to Test

### Test 1: Admin Dashboard Navigation
1. Sign in as admin
2. Click on "Classes" from dashboard
3. Click back button
4. Should return to admin dashboard (not black screen)

### Test 2: Student Dashboard Navigation
1. Sign in as student
2. Click on "My Classes"
3. Click back button
4. Should return to student dashboard

### Test 3: Multiple Page Navigation
1. Dashboard → Classes → Students → Back → Back
2. Should navigate correctly at each step

### Test 4: Invalid Route
1. Manually navigate to `/invalid-route`
2. Should show error page (not black screen)

## Debug Output
When clicking back button, you should see in console:
```
🔙 NavigationHelper.navigateBack called
   User: John Doe
   Role: admin
   ➡️ Navigating to /admin
```

## Files Modified
- ✅ `lib/core/utils/navigation_helper.dart` - Created
- ✅ `lib/core/routing/error_page.dart` - Created
- ✅ `lib/core/routing/app_router.dart` - Added errorBuilder
- ✅ `lib/features/school/presentation/pages/*.dart` - Fixed 7 pages

## Next Steps if Issue Persists

### Check 1: Verify User State
```dart
// In the page, add this to debug:
final authState = context.watch<AuthBloc>().state;
authState.maybeWhen(
  authenticated: (user) {
    print('User: ${user.name}, Role: ${user.role}');
  },
  orElse: () => print('No user authenticated'),
);
```

### Check 2: Verify Routes Exist
Make sure these routes are defined in `app_router.dart`:
- `/admin` → AdminDashboardPage
- `/teacher` → TeacherDashboardPage
- `/student` → StudentDashboardPage
- `/auth/sign-in` → SignInPage

### Check 3: Hot Restart
After making changes, do a **hot restart** (not just hot reload):
- Press `Shift + R` in terminal
- Or stop and restart the app

### Check 4: Clear Build Cache
```bash
flutter clean
flutter pub get
flutter run
```

## Alternative Solution (If Still Not Working)

If the issue persists, we can use a different approach with explicit route management:

```dart
// In navigation_helper.dart
static void navigateBack(BuildContext context, UserEntity? user) {
  // Force replace the entire navigation stack
  final route = _getDashboardRoute(user);
  context.go(route);
  
  // Then immediately rebuild to ensure clean state
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (context.mounted) {
      // Force rebuild
    }
  });
}

static String _getDashboardRoute(UserEntity? user) {
  if (user == null) return '/auth/sign-in';
  if (user.role == AppConstants.roleAdmin) return '/admin';
  if (user.role == AppConstants.roleInstructor) return '/teacher';
  return '/student';
}
```

## Common Mistakes to Avoid
❌ Don't use `Navigator.pop()` without checking `canPop()`
❌ Don't use `context.go()` to non-existent routes
❌ Don't forget to import `user_entity.dart` (not `user.dart`)
❌ Don't forget to hot restart after changes

## Success Criteria
✅ No black screens when clicking back
✅ Always returns to appropriate dashboard
✅ Error page shows for invalid routes
✅ Debug logs show navigation flow
✅ Works for all user roles (admin, teacher, student)
