# School Management System - Implementation Tasks

- [ ] 1. Set up core infrastructure and data models
- [ ] 1.1 Create Freezed models for all school entities (Class, Subject, Attendance, Grade, Timetable, Calendar)

  - Create ClassModel with fromFirestore and toFirestore methods
  - Create SubjectModel with fromFirestore and toFirestore methods
  - Create AttendanceModel with fromFirestore and toFirestore methods
  - Create GradeModel with fromFirestore and toFirestore methods
  - Create TimetableModel with fromFirestore and toFirestore methods
  - Create CalendarModel with fromFirestore and toFirestore methods
  - Run build_runner to generate .freezed.dart and .g.dart files
  - _Requirements: 1.1, 2.1, 5.1, 7.1, 9.1, 11.1_

- [ ] 1.2 Update Firestore security rules for school collections

  - Add rules for classes collection with admin-only write access
  - Add rules for subjects collection with admin-only write access
  - Add rules for attendance collection with teacher/admin write access
  - Add rules for grades collection with teacher/admin write access
  - Add rules for timetable collection with admin-only write access
  - Add rules for academic_calendar collection with admin-only write access
  - _Requirements: 14.1, 14.2, 14.3, 14.4_

- [ ] 1.3 Update Firestore indexes for school queries

  - Add composite index for attendance by classId and date
  - Add composite index for attendance by studentId and date
  - Add composite index for grades by studentId, academicYear, and term
  - Add composite index for grades by classId, subjectId, and gradedAt
  - Deploy indexes to Firebase
  - _Requirements: 19.2, 19.4_

- [ ] 2. Implement Class Management feature
- [ ] 2.1 Create data layer for classes

  - Implement ClassRemoteDataSource with CRUD methods
  - Implement ClassRepositoryImpl with error handling
  - Add methods: getClasses, getClassById, createClass, updateClass, deleteClass
  - _Requirements: 1.1, 1.2, 1.3, 1.4_

- [ ] 2.2 Create domain layer for classes

  - Create ClassRepository interface
  - Implement CreateClass use case with validation
  - Implement GetClasses use case with filtering
  - Implement UpdateClass use case
  - Implement DeleteClass use case with enrollment check
  - _Requirements: 1.1, 1.2, 1.3, 1.4_

- [ ] 2.3 Create presentation layer for classes

  - Implement ClassBloc with events and states
  - Create ClassManagementPage with list view
  - Create CreateClassDialog with form validation
  - Create EditClassDialog with pre-filled data
  - Add delete confirmation dialog
  - _Requirements: 1.1, 1.2, 1.3, 1.4, 13.3_

- [ ] 2.4 Integrate class management into admin dashboard

  - Add navigation from admin dashboard to class management
  - Update AdminDashboardPage with class count statistics
  - Add quick action card for class management
  - _Requirements: 13.1, 13.2, 13.3_

- [ ] 3. Implement Subject Management feature
- [ ] 3.1 Create data layer for subjects

  - Implement SubjectRemoteDataSource with CRUD methods
  - Implement SubjectRepositoryImpl with error handling
  - Add methods: getSubjects, getSubjectById, createSubject, updateSubject, deleteSubject
  - _Requirements: 2.1, 2.2, 2.3_

- [ ] 3.2 Create domain layer for subjects

  - Create SubjectRepository interface
  - Implement CreateSubject use case with validation
  - Implement GetSubjects use case with filtering
  - Implement UpdateSubject use case
  - Implement AssignTeacherToSubject use case
  - _Requirements: 2.1, 2.2, 2.3, 2.4_

- [ ] 3.3 Create presentation layer for subjects

  - Implement SubjectBloc with events and states
  - Create SubjectManagementPage with list view
  - Create CreateSubjectDialog with form
  - Create AssignTeacherDialog with teacher selection
  - Display subjects with assigned teachers and classes
  - _Requirements: 2.1, 2.2, 2.3, 2.4, 2.5_

- [ ] 4. Implement Attendance System
- [ ] 4.1 Create data layer for attendance

  - Implement AttendanceRemoteDataSource with methods
  - Add markAttendance method with batch write
  - Add getAttendanceByClass method with date filtering
  - Add getAttendanceByStudent method
  - Add getAttendanceReport method with statistics calculation
  - Implement AttendanceRepositoryImpl
  - _Requirements: 5.1, 5.2, 5.3, 6.1_

- [ ] 4.2 Create domain layer for attendance

  - Create AttendanceRepository interface
  - Implement MarkAttendance use case with validation
  - Implement GetAttendance use case
  - Implement GetAttendanceReport use case with percentage calculation
  - Add validation for duplicate attendance marking
  - _Requirements: 5.1, 5.2, 5.3, 5.4, 5.5, 6.1, 6.2, 6.3, 6.4_

- [ ] 4.3 Create attendance marking UI

  - Implement AttendanceBloc with marking and viewing states
  - Create AttendanceMarkingPage with student list
  - Add status selection buttons (Present, Absent, Late, Excused, Half-Day)
  - Add bulk actions (Mark All Present)
  - Add remarks input field
  - Implement submit functionality with confirmation
  - _Requirements: 5.1, 5.2, 5.3, 5.5, 4.1_

- [ ] 4.4 Create attendance reports UI

  - Create AttendanceReportPage with date range selector
  - Display attendance statistics table
  - Show attendance percentage per student
  - Highlight students with low attendance
  - Add export to PDF/CSV functionality
  - _Requirements: 6.1, 6.2, 6.3, 6.4, 6.5_

- [ ] 5. Implement Gradebook System
- [ ] 5.1 Create data layer for grades

  - Implement GradeRemoteDataSource with CRUD methods
  - Add enterGrade method with validation
  - Add getGradesByStudent method
  - Add getGradesByClass method
  - Add calculateGPA method
  - Implement GradeRepositoryImpl
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 8.1, 8.2_

- [ ] 5.2 Create domain layer for grades

  - Create GradeRepository interface
  - Implement EnterGrade use case with marks validation
  - Implement GetStudentGrades use case
  - Implement GetClassGrades use case
  - Add letter grade calculation logic
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 8.1, 8.2, 8.3_

- [ ] 5.3 Create grade entry UI

  - Implement GradeBloc with entry and viewing states
  - Create GradeEntryPage with subject and assessment selection
  - Display student list with marks input fields
  - Add total marks configuration
  - Add remarks input field
  - Implement save and submit functionality
  - _Requirements: 7.1, 7.2, 7.3, 7.4, 7.5, 4.2_

- [ ] 5.4 Create gradebook viewing UI

  - Create GradebookPage for students
  - Display grades organized by subject and term
  - Show marks, percentage, and letter grade
  - Display teacher remarks
  - Add grade trend chart
  - Calculate and display overall average
  - _Requirements: 8.1, 8.2, 8.3, 8.4, 8.5_

- [ ] 6. Implement Timetable System
- [ ] 6.1 Create data layer for timetable

  - Implement TimetableRemoteDataSource with CRUD methods
  - Add createTimetable method with slot validation
  - Add getTimetableByClass method
  - Add getTimetableByTeacher method
  - Add validateTeacherAvailability method
  - Implement TimetableRepositoryImpl
  - _Requirements: 9.1, 9.2, 9.3, 10.1_

- [ ] 6.2 Create domain layer for timetable

  - Create TimetableRepository interface
  - Implement CreateTimetable use case with conflict detection
  - Implement GetTimetable use case
  - Implement UpdateTimetable use case
  - Add teacher double-booking validation
  - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

- [ ] 6.3 Create timetable management UI

  - Implement TimetableBloc with creation and viewing states
  - Create TimetableManagementPage for admin
  - Add period configuration form
  - Add subject and teacher assignment dropdowns
  - Add room number input
  - Implement drag-and-drop for period rearrangement
  - _Requirements: 9.1, 9.2, 9.3, 9.4, 9.5_

- [ ] 6.4 Create timetable viewing UI

  - Create TimetablePage for students and teachers
  - Display weekly schedule in grid format
  - Highlight current period
  - Show next period indicator
  - Add mobile-friendly list view
  - Implement day selector for mobile
  - _Requirements: 10.1, 10.2, 10.3, 10.4, 10.5_

- [ ] 7. Implement Academic Calendar
- [ ] 7.1 Create data layer for calendar

  - Implement CalendarRemoteDataSource with CRUD methods
  - Add createEvent method
  - Add getEvents method with date range filtering
  - Add updateEvent method
  - Add deleteEvent method
  - Implement CalendarRepositoryImpl
  - _Requirements: 11.1, 11.2, 11.3, 11.4, 12.1_

- [ ] 7.2 Create domain layer for calendar

  - Create CalendarRepository interface
  - Implement CreateCalendarEvent use case
  - Implement GetCalendarEvents use case with filtering
  - Implement UpdateCalendarEvent use case
  - Implement DeleteCalendarEvent use case
  - _Requirements: 11.1, 11.2, 11.3, 11.4_

- [ ] 7.3 Create calendar management UI

  - Implement CalendarBloc with event management states
  - Create CalendarManagementPage for admin
  - Add event creation dialog with date picker
  - Add event type selector
  - Add class selection for targeted events
  - Implement holiday marking functionality
  - _Requirements: 11.1, 11.2, 11.3, 11.4, 11.5_

- [ ] 7.4 Create calendar viewing UI

  - Create CalendarPage for all users
  - Display monthly calendar view
  - Show events on calendar dates
  - Add event detail view on date selection
  - Implement event type filtering
  - Highlight holidays with distinct styling
  - _Requirements: 12.1, 12.2, 12.3, 12.4, 12.5_

- [ ] 8. Implement Dashboard Features
- [ ] 8.1 Complete Student Dashboard

  - Fetch and display student's class information
  - Load today's timetable from Firestore
  - Fetch upcoming assignments with due dates
  - Load recent grades
  - Calculate and display attendance percentage
  - Add navigation to detailed views
  - _Requirements: 3.1, 3.2, 3.3, 3.4, 3.5_

- [ ] 8.2 Complete Teacher Dashboard

  - Fetch and display teacher's schedule for today
  - Load assigned classes and subjects
  - Display pending grading tasks count
  - Show unmarked attendance count
  - Add quick action buttons with navigation
  - Implement task completion tracking
  - _Requirements: 4.1, 4.2, 4.3, 4.4, 4.5_

- [ ] 8.3 Complete Admin Dashboard

  - Fetch and display system statistics (total students, teachers, classes)
  - Show recent activity log
  - Display pending approval count
  - Add quick access cards for all management functions
  - Implement navigation to management pages
  - _Requirements: 13.1, 13.2, 13.3, 13.4, 13.5_

- [ ] 9. Implement Search and Filtering
- [ ] 9.1 Add search functionality

  - Implement search in class management
  - Implement search in student lists
  - Implement search in subject management
  - Add real-time search filtering
  - _Requirements: 17.1, 17.2, 17.3, 17.4, 17.5_

- [ ] 9.2 Add filtering capabilities

  - Add class filter dropdown
  - Add section filter dropdown
  - Add academic year filter
  - Add subject filter for grades
  - Implement combined filter logic
  - _Requirements: 17.3, 17.4, 17.5_

- [ ] 10. Implement Notifications
- [ ] 10.1 Set up FCM for school notifications

  - Configure FCM topics for classes
  - Implement notification sending for new assignments
  - Implement notification sending for grade publication
  - Implement notification sending for attendance marking
  - Implement notification sending for calendar events
  - _Requirements: 18.1, 18.2, 18.3, 18.4, 18.5_

- [ ] 10.2 Create notification inbox

  - Create NotificationPage with list view
  - Display notification title, message, and timestamp
  - Add mark as read functionality
  - Add delete notification functionality
  - Show unread count badge
  - _Requirements: 18.5_

- [ ] 11. Update routing and navigation
- [ ] 11.1 Add school management routes

  - Add route for admin dashboard
  - Add route for teacher dashboard
  - Add route for student dashboard
  - Add route for class management
  - Add route for attendance marking
  - Add route for grade entry
  - Add route for timetable viewing
  - Add route for calendar viewing
  - Update AppRouter with new routes
  - _Requirements: 13.3, 4.3, 3.5_

- [ ] 11.2 Implement role-based navigation

  - Redirect admin users to admin dashboard
  - Redirect teachers to teacher dashboard
  - Redirect students to student dashboard
  - Add navigation guards for protected routes
  - _Requirements: 14.1, 14.2, 14.3, 14.4, 14.5_

- [ ] 12. Update dependency injection
- [ ] 12.1 Register school management dependencies

  - Register all data sources in GetIt
  - Register all repositories in GetIt
  - Register all use cases in GetIt
  - Register all BLoCs in GetIt
  - Update initializeDependencies function
  - _Requirements: All_

- [ ] 13. Implement responsive layouts
- [ ] 13.1 Add responsive breakpoints

  - Define mobile, tablet, and desktop breakpoints
  - Create ResponsiveBuilder widget
  - Implement adaptive layouts for dashboards
  - Implement adaptive layouts for management pages
  - _Requirements: 16.1, 16.2, 16.3, 16.4, 16.5_

- [ ] 13.2 Optimize for mobile

  - Implement bottom navigation for mobile
  - Create mobile-friendly forms
  - Add swipe gestures where appropriate
  - Optimize list scrolling performance
  - _Requirements: 16.1, 16.4, 16.5_

- [ ] 14. Add error handling and validation
- [ ] 14.1 Implement form validation

  - Add validation for class creation form
  - Add validation for subject creation form
  - Add validation for attendance marking
  - Add validation for grade entry
  - Add validation for timetable creation
  - _Requirements: 20.2, 7.2, 5.2_

- [ ] 14.2 Implement error handling

  - Add network error handling with retry
  - Add permission error handling with clear messages
  - Add validation error display
  - Add unexpected error logging
  - Implement transaction rollback on failures
  - _Requirements: 20.1, 20.2, 20.3, 20.4, 20.5_

- [ ] 15. Implement data synchronization
- [ ] 15.1 Add offline support

  - Cache class and subject data locally
  - Cache student's timetable
  - Queue attendance marking when offline
  - Queue grade entry when offline
  - _Requirements: 15.3, 15.4_

- [ ] 15.2 Implement sync logic

  - Sync changes to Firestore within 2 seconds when online
  - Fetch latest data on app launch
  - Sync queued operations on reconnect
  - Implement conflict resolution
  - _Requirements: 15.1, 15.2, 15.3, 15.4, 15.5_

- [ ] 16. Add analytics tracking
- [ ] 16.1 Implement analytics events

  - Track class_created event
  - Track attendance_marked event
  - Track grade_entered event
  - Track timetable_viewed event
  - Track calendar_event_created event
  - Track student_enrolled event
  - Track report_generated event
  - _Requirements: All (for monitoring)_

- [ ] 17. Implement accessibility features
- [ ] 17.1 Add semantic labels

  - Add labels to all interactive elements
  - Add labels to form fields
  - Add labels to navigation items
  - Add labels to action buttons
  - _Requirements: All (accessibility)_

- [ ] 17.2 Ensure proper contrast and sizing

  - Verify color contrast ratios meet 4.5:1 minimum
  - Ensure touch targets are minimum 48x48 dp
  - Add focus indicators
  - Test with screen readers
  - _Requirements: All (accessibility)_

- [ ] 18. Performance optimization
- [ ] 18.1 Implement pagination

  - Add pagination to class list
  - Add pagination to student list
  - Add pagination to attendance records
  - Add pagination to grade records
  - _Requirements: 19.2_

- [ ] 18.2 Optimize queries

  - Use Firestore indexes for all queries
  - Implement query result caching
  - Limit query results to necessary fields
  - Use batch reads where appropriate
  - _Requirements: 19.1, 19.3, 19.4, 19.5_

- [ ] 19. Add internationalization support
- [ ] 19.1 Set up i18n

  - Create localization files for English
  - Add date/time formatting
  - Add number formatting
  - Prepare for RTL support
  - _Requirements: All (i18n)_

- [ ] 20. Integration and testing
- [ ] 20.1 Update existing features integration

  - Link courses to subjects
  - Link enrollments to classes
  - Update user profile with class assignment
  - Ensure backward compatibility with existing LMS features
  - _Requirements: All_

- [ ]\* 20.2 Write integration tests

  - Test complete attendance marking flow
  - Test grade entry and viewing flow
  - Test class creation and student enrollment
  - Test timetable creation and viewing
  - Test calendar event creation and viewing
  - _Requirements: All_

- [ ]\* 20.3 Write unit tests for use cases

  - Test CreateClass use case
  - Test MarkAttendance use case
  - Test EnterGrade use case
  - Test CreateTimetable use case
  - Test CreateCalendarEvent use case
  - _Requirements: All_

- [ ]\* 20.4 Write widget tests
  - Test dashboard pages render correctly
  - Test form validation
  - Test list filtering
  - Test navigation flows
  - _Requirements: All_
