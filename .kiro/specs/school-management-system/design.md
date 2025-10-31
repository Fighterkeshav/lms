# School Management System - Design Document

## Overview

The School Management System (SMS) extends the existing Flutter LMS with school-specific features including class management, attendance tracking, gradebook, timetables, and academic calendar. The system follows Clean Architecture principles with BLoC state management and Firebase backend integration.

## Architecture

### High-Level Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                     Presentation Layer                       │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Dashboards │  │    Pages     │  │   Widgets    │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
│  ┌──────────────────────────────────────────────────┐      │
│  │              BLoC/Cubit (State)                   │      │
│  └──────────────────────────────────────────────────┘      │
└─────────────────────────────────────────────────────────────┘
                            │
┌─────────────────────────────────────────────────────────────┐
│                      Domain Layer                            │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │   Entities   │  │  Use Cases   │  │ Repositories │     │
│  │              │  │              │  │  (Abstract)  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                            │
┌─────────────────────────────────────────────────────────────┐
│                       Data Layer                             │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │    Models    │  │ Repositories │  │ Data Sources │     │
│  │  (Freezed)   │  │    (Impl)    │  │  (Firebase)  │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
                            │
┌─────────────────────────────────────────────────────────────┐
│                    Firebase Backend                          │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐     │
│  │  Firestore   │  │    Storage   │  │     FCM      │     │
│  └──────────────┘  └──────────────┘  └──────────────┘     │
└─────────────────────────────────────────────────────────────┘
```

### Layer Responsibilities

**Presentation Layer:**
- UI components (Pages, Widgets)
- State management (BLoC/Cubit)
- User input handling
- Navigation

**Domain Layer:**
- Business entities
- Use cases (business logic)
- Repository interfaces
- Domain-specific rules

**Data Layer:**
- Data models (Freezed/JSON serializable)
- Repository implementations
- Remote data sources (Firebase)
- Local data sources (Cache)

## Components and Interfaces

### Feature Modules

```
lib/features/school/
├── data/
│   ├── datasources/
│   │   ├── class_remote_data_source.dart
│   │   ├── subject_remote_data_source.dart
│   │   ├── attendance_remote_data_source.dart
│   │   ├── grade_remote_data_source.dart
│   │   ├── timetable_remote_data_source.dart
│   │   └── calendar_remote_data_source.dart
│   ├── models/
│   │   ├── class_model.dart
│   │   ├── subject_model.dart
│   │   ├── attendance_model.dart
│   │   ├── grade_model.dart
│   │   ├── timetable_model.dart
│   │   └── calendar_model.dart
│   └── repositories/
│       ├── class_repository_impl.dart
│       ├── subject_repository_impl.dart
│       ├── attendance_repository_impl.dart
│       ├── grade_repository_impl.dart
│       ├── timetable_repository_impl.dart
│       └── calendar_repository_impl.dart
├── domain/
│   ├── entities/
│   │   ├── class_entity.dart (✓ Created)
│   │   ├── subject_entity.dart (✓ Created)
│   │   ├── attendance_entity.dart (✓ Created)
│   │   ├── grade_entity.dart (✓ Created)
│   │   ├── timetable_entity.dart (✓ Created)
│   │   └── academic_calendar_entity.dart (✓ Created)
│   ├── repositories/
│   │   ├── class_repository.dart
│   │   ├── subject_repository.dart
│   │   ├── attendance_repository.dart
│   │   ├── grade_repository.dart
│   │   ├── timetable_repository.dart
│   │   └── calendar_repository.dart
│   └── usecases/
│       ├── classes/
│       │   ├── create_class.dart
│       │   ├── get_classes.dart
│       │   ├── update_class.dart
│       │   └── delete_class.dart
│       ├── attendance/
│       │   ├── mark_attendance.dart
│       │   ├── get_attendance.dart
│       │   └── get_attendance_report.dart
│       ├── grades/
│       │   ├── enter_grade.dart
│       │   ├── get_student_grades.dart
│       │   └── get_class_grades.dart
│       └── [other use cases...]
└── presentation/
    ├── bloc/
    │   ├── class_bloc.dart
    │   ├── attendance_bloc.dart
    │   ├── grade_bloc.dart
    │   ├── timetable_bloc.dart
    │   └── calendar_bloc.dart
    ├── pages/
    │   ├── admin_dashboard_page.dart (✓ Created)
    │   ├── teacher_dashboard_page.dart (✓ Created)
    │   ├── student_dashboard_page.dart (✓ Created)
    │   ├── class_management_page.dart
    │   ├── attendance_marking_page.dart
    │   ├── grade_entry_page.dart
    │   ├── timetable_page.dart
    │   └── calendar_page.dart
    └── widgets/
        ├── class_card.dart
        ├── attendance_list_item.dart
        ├── grade_card.dart
        ├── timetable_grid.dart
        └── calendar_event_card.dart
```

## Data Models

### Class Model

```dart
@freezed
class ClassModel with _$ClassModel {
  const factory ClassModel({
    required String id,
    required String name,
    required String section,
    required String academicYear,
    String? teacherId,
    String? teacherName,
    required int capacity,
    required int currentStrength,
    required List<String> subjectIds,
    required DateTime createdAt,
    required DateTime updatedAt,
  }) = _ClassModel;

  factory ClassModel.fromJson(Map<String, dynamic> json) =>
      _$ClassModelFromJson(json);
  
  factory ClassModel.fromFirestore(DocumentSnapshot doc);
  Map<String, dynamic> toFirestore();
}
```

### Attendance Model

```dart
@freezed
class AttendanceModel with _$AttendanceModel {
  const factory AttendanceModel({
    required String id,
    required String studentId,
    required String studentName,
    required String classId,
    required DateTime date,
    required String status, // present, absent, late, excused, halfDay
    String? remarks,
    required String markedBy,
    required String markedByName,
    required DateTime markedAt,
  }) = _AttendanceModel;

  factory AttendanceModel.fromJson(Map<String, dynamic> json) =>
      _$AttendanceModelFromJson(json);
  
  factory AttendanceModel.fromFirestore(DocumentSnapshot doc);
  Map<String, dynamic> toFirestore();
}
```

### Grade Model

```dart
@freezed
class GradeModel with _$GradeModel {
  const factory GradeModel({
    required String id,
    required String studentId,
    required String studentName,
    required String subjectId,
    required String subjectName,
    required String classId,
    required String academicYear,
    required String term,
    required String assessmentType,
    required double marksObtained,
    required double totalMarks,
    required double percentage,
    String? grade,
    String? remarks,
    required String gradedBy,
    required String gradedByName,
    required DateTime gradedAt,
    required DateTime createdAt,
  }) = _GradeModel;

  factory GradeModel.fromJson(Map<String, dynamic> json) =>
      _$GradeModelFromJson(json);
  
  factory GradeModel.fromFirestore(DocumentSnapshot doc);
  Map<String, dynamic> toFirestore();
}
```

### Firestore Collections Structure

```
/classes/{classId}
  - name: string
  - section: string
  - academicYear: string
  - teacherId: string?
  - teacherName: string?
  - capacity: number
  - currentStrength: number
  - subjectIds: array
  - createdAt: timestamp
  - updatedAt: timestamp

/subjects/{subjectId}
  - name: string
  - code: string
  - description: string?
  - credits: number
  - teacherId: string?
  - teacherName: string?
  - classIds: array
  - createdAt: timestamp
  - updatedAt: timestamp

/attendance/{attendanceId}
  - studentId: string
  - studentName: string
  - classId: string
  - date: timestamp
  - status: string
  - remarks: string?
  - markedBy: string
  - markedByName: string
  - markedAt: timestamp

/grades/{gradeId}
  - studentId: string
  - studentName: string
  - subjectId: string
  - subjectName: string
  - classId: string
  - academicYear: string
  - term: string
  - assessmentType: string
  - marksObtained: number
  - totalMarks: number
  - percentage: number
  - grade: string?
  - remarks: string?
  - gradedBy: string
  - gradedByName: string
  - gradedAt: timestamp
  - createdAt: timestamp

/timetable/{timetableId}
  - classId: string
  - className: string
  - dayOfWeek: string
  - slots: array[
      {
        period: string
        startTime: string
        endTime: string
        subjectId: string?
        subjectName: string?
        teacherId: string?
        teacherName: string?
        room: string?
        isBreak: boolean
      }
    ]
  - academicYear: string
  - createdAt: timestamp
  - updatedAt: timestamp

/academic_calendar/{eventId}
  - title: string
  - description: string?
  - startDate: timestamp
  - endDate: timestamp
  - eventType: string
  - isHoliday: boolean
  - classIds: array
  - location: string?
  - createdBy: string
  - createdAt: timestamp
  - updatedAt: timestamp
```

## Error Handling

### Error Types

```dart
abstract class SchoolFailure extends Failure {
  const SchoolFailure(String message) : super(message);
}

class ClassNotFoundFailure extends SchoolFailure {
  const ClassNotFoundFailure() : super('Class not found');
}

class ClassFullFailure extends SchoolFailure {
  const ClassFullFailure() : super('Class is at full capacity');
}

class AttendanceAlreadyMarkedFailure extends SchoolFailure {
  const AttendanceAlreadyMarkedFailure() 
      : super('Attendance already marked for this date');
}

class InvalidGradeFailure extends SchoolFailure {
  const InvalidGradeFailure(String message) : super(message);
}

class PermissionDeniedFailure extends SchoolFailure {
  const PermissionDeniedFailure() 
      : super('You do not have permission to perform this action');
}
```

### Error Handling Strategy

1. **Network Errors**: Retry with exponential backoff
2. **Validation Errors**: Display inline with form fields
3. **Permission Errors**: Show dialog with explanation
4. **Not Found Errors**: Navigate back with snackbar message
5. **Conflict Errors**: Show resolution options to user

## Testing Strategy

### Unit Tests

- Test all use cases with mocked repositories
- Test all BLoCs/Cubits with mocked use cases
- Test data model serialization/deserialization
- Test business logic in entities

### Widget Tests

- Test dashboard pages render correctly
- Test form validation
- Test list filtering and search
- Test navigation flows

### Integration Tests

- Test complete attendance marking flow
- Test grade entry and viewing flow
- Test class creation and student enrollment
- Test timetable creation and viewing

### Test Coverage Goals

- Use cases: 90%+
- BLoCs: 85%+
- Widgets: 70%+
- Overall: 80%+

## Performance Considerations

### Optimization Strategies

1. **Pagination**: Load 20 items per page for lists
2. **Caching**: Cache frequently accessed data (classes, subjects)
3. **Lazy Loading**: Load timetable and calendar data on demand
4. **Indexes**: Create composite indexes for common queries
5. **Batch Operations**: Batch attendance marking for entire class

### Firestore Indexes Required

```json
{
  "indexes": [
    {
      "collectionGroup": "attendance",
      "fields": [
        {"fieldPath": "classId", "order": "ASCENDING"},
        {"fieldPath": "date", "order": "DESCENDING"}
      ]
    },
    {
      "collectionGroup": "attendance",
      "fields": [
        {"fieldPath": "studentId", "order": "ASCENDING"},
        {"fieldPath": "date", "order": "DESCENDING"}
      ]
    },
    {
      "collectionGroup": "grades",
      "fields": [
        {"fieldPath": "studentId", "order": "ASCENDING"},
        {"fieldPath": "academicYear", "order": "ASCENDING"},
        {"fieldPath": "term", "order": "ASCENDING"}
      ]
    },
    {
      "collectionGroup": "grades",
      "fields": [
        {"fieldPath": "classId", "order": "ASCENDING"},
        {"fieldPath": "subjectId", "order": "ASCENDING"},
        {"fieldPath": "gradedAt", "order": "DESCENDING"}
      ]
    }
  ]
}
```

## Security Considerations

### Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Helper functions
    function isAdmin() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    function isTeacher() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'teacher';
    }
    
    function isStudent() {
      return get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'learner';
    }
    
    // Classes
    match /classes/{classId} {
      allow read: if request.auth != null;
      allow write: if isAdmin();
    }
    
    // Subjects
    match /subjects/{subjectId} {
      allow read: if request.auth != null;
      allow write: if isAdmin();
    }
    
    // Attendance
    match /attendance/{attendanceId} {
      allow read: if request.auth != null && 
                     (isAdmin() || isTeacher() || 
                      resource.data.studentId == request.auth.uid);
      allow create: if isTeacher() || isAdmin();
      allow update: if (isTeacher() || isAdmin()) &&
                       request.resource.data.markedBy == request.auth.uid;
      allow delete: if isAdmin();
    }
    
    // Grades
    match /grades/{gradeId} {
      allow read: if request.auth != null &&
                     (isAdmin() || isTeacher() ||
                      resource.data.studentId == request.auth.uid);
      allow create: if isTeacher() || isAdmin();
      allow update: if (isTeacher() || isAdmin()) &&
                       request.resource.data.gradedBy == request.auth.uid;
      allow delete: if isAdmin();
    }
    
    // Timetable
    match /timetable/{timetableId} {
      allow read: if request.auth != null;
      allow write: if isAdmin();
    }
    
    // Academic Calendar
    match /academic_calendar/{eventId} {
      allow read: if request.auth != null;
      allow write: if isAdmin();
    }
  }
}
```

## Navigation Flow

### Admin Flow
```
Admin Dashboard
├── Classes Management → Create/Edit/Delete Class
├── Subjects Management → Create/Edit/Delete Subject
├── Students Management → View/Edit Students
├── Teachers Management → View/Edit Teachers
├── Attendance Reports → View Statistics
├── Grade Reports → View Performance
├── Timetable Management → Create/Edit Timetable
└── Calendar Management → Create/Edit Events
```

### Teacher Flow
```
Teacher Dashboard
├── Mark Attendance → Select Class → Mark Students
├── Enter Grades → Select Subject → Enter Marks
├── My Classes → View Class Details
├── My Schedule → View Timetable
├── Assignments → View/Grade Submissions
└── Calendar → View Events
```

### Student Flow
```
Student Dashboard
├── My Attendance → View Records
├── My Grades → View Gradebook
├── My Timetable → View Schedule
├── Assignments → View/Submit
├── Calendar → View Events
└── Courses → Browse/Enroll
```

## State Management

### BLoC Pattern

Each feature will have its own BLoC/Cubit:

- **ClassBloc**: Manages class CRUD operations
- **AttendanceBloc**: Manages attendance marking and reports
- **GradeBloc**: Manages grade entry and viewing
- **TimetableBloc**: Manages timetable creation and viewing
- **CalendarBloc**: Manages calendar events

### State Structure Example

```dart
@freezed
class AttendanceState with _$AttendanceState {
  const factory AttendanceState.initial() = _Initial;
  const factory AttendanceState.loading() = _Loading;
  const factory AttendanceState.loaded(List<AttendanceEntity> records) = _Loaded;
  const factory AttendanceState.marking(List<AttendanceEntity> records) = _Marking;
  const factory AttendanceState.marked() = _Marked;
  const factory AttendanceState.error(String message) = _Error;
}
```

## Dependency Injection

Update `injection_container.dart` to register school management dependencies:

```dart
// Data sources
getIt.registerLazySingleton<ClassRemoteDataSource>(
  () => ClassRemoteDataSourceImpl(firestore: getIt()),
);

// Repositories
getIt.registerLazySingleton<ClassRepository>(
  () => ClassRepositoryImpl(remoteDataSource: getIt()),
);

// Use cases
getIt.registerLazySingleton(() => CreateClass(getIt()));
getIt.registerLazySingleton(() => GetClasses(getIt()));

// BLoCs
getIt.registerFactory(() => ClassBloc(
  createClass: getIt(),
  getClasses: getIt(),
));
```

## Responsive Design

### Breakpoints

- Mobile: < 600px
- Tablet: 600px - 1024px
- Desktop: > 1024px

### Layout Adaptations

**Mobile:**
- Single column layout
- Bottom navigation bar
- Collapsible sections
- Full-screen modals

**Tablet:**
- Two-column layout where appropriate
- Side navigation drawer
- Split-screen for master-detail views

**Desktop:**
- Multi-column layout
- Persistent sidebar navigation
- Inline modals/dialogs
- Data tables with sorting

## Accessibility

- Semantic labels for all interactive elements
- Minimum touch target size: 48x48 dp
- Color contrast ratio: 4.5:1 minimum
- Screen reader support for all content
- Keyboard navigation support (web)
- Focus indicators for all focusable elements

## Internationalization

- All user-facing strings in localization files
- Date/time formatting based on locale
- Number formatting based on locale
- RTL layout support
- Currency formatting for fees

## Analytics Events

Track the following events:

- `class_created`
- `attendance_marked`
- `grade_entered`
- `timetable_viewed`
- `calendar_event_created`
- `student_enrolled`
- `report_generated`
