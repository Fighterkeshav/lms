# School Management System - Requirements Document

## Introduction

This document outlines the requirements for implementing a comprehensive School Management System (SMS) within the existing Flutter LMS application. The system will extend the current course-based LMS to include school-specific features such as class management, attendance tracking, gradebook, timetables, and academic calendar management. The system supports three primary user roles: Admin, Teacher, and Student, with future support for Parents.

## Glossary

- **SMS**: School Management System - The complete school management platform
- **LMS**: Learning Management System - The existing course management platform
- **Admin**: School administrator with full system access and management capabilities
- **Teacher**: Instructor who teaches subjects, marks attendance, and grades students
- **Student**: Learner enrolled in classes who attends lessons and completes assessments
- **Class**: A group of students in a specific grade and section (e.g., Grade 10-A)
- **Subject**: An academic course taught in school (e.g., Mathematics, Physics)
- **Academic Year**: The school year period (e.g., 2024-2025)
- **Term**: A subdivision of the academic year (e.g., Semester 1, Term 2)
- **Timetable**: The schedule of classes showing subjects, periods, and teachers
- **Attendance**: Daily record of student presence in school
- **Gradebook**: System for recording and managing student grades and assessments
- **Firebase**: Backend service providing authentication, database, and storage
- **Firestore**: NoSQL database used for storing all application data

## Requirements

### Requirement 1: Class Management

**User Story:** As an Admin, I want to create and manage classes with grades and sections, so that I can organize students into appropriate groups.

#### Acceptance Criteria

1. WHEN the Admin creates a new class, THE SMS SHALL store the class with grade name, section, academic year, capacity, and optional class teacher assignment in Firestore
2. WHEN the Admin views the class list, THE SMS SHALL display all classes with their current student count and capacity
3. WHEN the Admin edits a class, THE SMS SHALL update the class information and maintain referential integrity with enrolled students
4. WHEN the Admin deletes a class, THE SMS SHALL prevent deletion if students are enrolled and display an appropriate error message
5. WHERE a class teacher is assigned, THE SMS SHALL display the teacher name and allow reassignment

### Requirement 2: Subject Management

**User Story:** As an Admin, I want to create and manage subjects with teacher assignments, so that I can define the curriculum and teaching responsibilities.

#### Acceptance Criteria

1. WHEN the Admin creates a subject, THE SMS SHALL store the subject with name, code, description, credits, and assigned classes in Firestore
2. WHEN the Admin assigns a teacher to a subject, THE SMS SHALL record the teacher ID and name for that subject
3. WHEN the Admin views subjects, THE SMS SHALL display all subjects with their assigned teachers and associated classes
4. WHEN a subject is assigned to multiple classes, THE SMS SHALL maintain separate teacher assignments per class if needed
5. WHERE a subject has no teacher assigned, THE SMS SHALL display "Unassigned" status

### Requirement 3: Student Dashboard

**User Story:** As a Student, I want to view my daily schedule, assignments, and grades, so that I can stay organized and track my academic progress.

#### Acceptance Criteria

1. WHEN a Student logs in, THE SMS SHALL display a dashboard with today's classes, upcoming assignments, and recent grades
2. WHEN the Student views attendance, THE SMS SHALL display attendance percentage and detailed attendance records
3. WHEN the Student views grades, THE SMS SHALL display grades organized by subject with marks, percentage, and letter grade
4. WHEN the Student views the timetable, THE SMS SHALL display the weekly schedule with subjects, periods, and room numbers
5. WHERE assignments are due soon, THE SMS SHALL highlight them with visual indicators showing urgency

### Requirement 4: Teacher Dashboard

**User Story:** As a Teacher, I want to access quick actions for attendance and grading, so that I can efficiently manage my daily teaching tasks.

#### Acceptance Criteria

1. WHEN a Teacher logs in, THE SMS SHALL display a dashboard with today's schedule and pending tasks
2. WHEN the Teacher views their schedule, THE SMS SHALL display all classes they teach with time, room, and class details
3. WHEN the Teacher accesses quick actions, THE SMS SHALL provide buttons for marking attendance and entering grades
4. WHEN the Teacher views pending tasks, THE SMS SHALL display ungraded assignments and unmarked attendance
5. WHERE the Teacher has multiple classes, THE SMS SHALL organize information by class and subject

### Requirement 5: Attendance Marking

**User Story:** As a Teacher, I want to mark daily attendance for my classes, so that I can track student presence and absences.

#### Acceptance Criteria

1. WHEN the Teacher selects a class for attendance, THE SMS SHALL display all enrolled students with their names and roll numbers
2. WHEN the Teacher marks attendance, THE SMS SHALL allow selection of Present, Absent, Late, Excused, or Half-Day status for each student
3. WHEN the Teacher submits attendance, THE SMS SHALL store the attendance record with date, status, teacher ID, and timestamp in Firestore
4. WHEN the Teacher views past attendance, THE SMS SHALL display attendance records with the ability to edit within 24 hours
5. WHERE a student is marked absent, THE SMS SHALL allow the teacher to add optional remarks

### Requirement 6: Attendance Reports

**User Story:** As a Teacher, I want to view attendance reports for my classes, so that I can identify students with poor attendance.

#### Acceptance Criteria

1. WHEN the Teacher requests an attendance report, THE SMS SHALL display attendance statistics for the selected class and date range
2. WHEN viewing the report, THE SMS SHALL show each student's attendance percentage and total days present, absent, and late
3. WHEN filtering by date range, THE SMS SHALL calculate attendance statistics for only the selected period
4. WHERE a student's attendance falls below 75 percent, THE SMS SHALL highlight the student with a warning indicator
5. WHEN exporting the report, THE SMS SHALL generate a downloadable PDF or CSV file with attendance data

### Requirement 7: Grade Entry

**User Story:** As a Teacher, I want to enter grades for assessments, so that I can record student performance.

#### Acceptance Criteria

1. WHEN the Teacher selects a subject and assessment type, THE SMS SHALL display all students in the class
2. WHEN the Teacher enters marks, THE SMS SHALL validate that marks do not exceed total marks
3. WHEN the Teacher saves grades, THE SMS SHALL calculate percentage and assign letter grade based on grading scale
4. WHEN the Teacher submits grades, THE SMS SHALL store grade records with student ID, subject, marks, percentage, grade, and timestamp in Firestore
5. WHERE the Teacher adds remarks, THE SMS SHALL store the remarks with the grade record

### Requirement 8: Gradebook View

**User Story:** As a Student, I want to view my grades for all subjects, so that I can track my academic performance.

#### Acceptance Criteria

1. WHEN the Student views the gradebook, THE SMS SHALL display all grades organized by subject and term
2. WHEN viewing subject grades, THE SMS SHALL show assessment type, marks obtained, total marks, percentage, and letter grade
3. WHEN calculating overall performance, THE SMS SHALL compute average percentage across all subjects
4. WHERE teacher remarks are present, THE SMS SHALL display them with the corresponding grade
5. WHEN viewing grade trends, THE SMS SHALL display a visual chart showing performance over time

### Requirement 9: Timetable Management

**User Story:** As an Admin, I want to create and manage class timetables, so that students and teachers know their daily schedule.

#### Acceptance Criteria

1. WHEN the Admin creates a timetable, THE SMS SHALL allow defining periods with start time, end time, subject, teacher, and room
2. WHEN the Admin assigns subjects to periods, THE SMS SHALL validate that teachers are not double-booked
3. WHEN the Admin saves the timetable, THE SMS SHALL store the schedule for each day of the week in Firestore
4. WHEN the Admin edits a timetable, THE SMS SHALL update the schedule and notify affected teachers and students
5. WHERE a period is marked as break or lunch, THE SMS SHALL display it without subject or teacher assignment

### Requirement 10: Timetable Viewing

**User Story:** As a Student, I want to view my class timetable, so that I know which subjects I have each day.

#### Acceptance Criteria

1. WHEN the Student views the timetable, THE SMS SHALL display the weekly schedule in a grid format
2. WHEN viewing a specific day, THE SMS SHALL show all periods with subject name, teacher name, time, and room number
3. WHEN the current time falls within a period, THE SMS SHALL highlight that period as "Current Class"
4. WHERE the next period is approaching, THE SMS SHALL display a "Next" indicator
5. WHEN viewing on mobile, THE SMS SHALL display the timetable in a scrollable list format for better readability

### Requirement 11: Academic Calendar

**User Story:** As an Admin, I want to create and manage academic calendar events, so that the school community is aware of important dates.

#### Acceptance Criteria

1. WHEN the Admin creates a calendar event, THE SMS SHALL store the event with title, description, start date, end date, event type, and affected classes
2. WHEN the Admin marks an event as holiday, THE SMS SHALL indicate no classes on those dates
3. WHEN the Admin creates an exam event, THE SMS SHALL allow specifying which classes are affected
4. WHEN the Admin saves the event, THE SMS SHALL store it in Firestore and send notifications to affected users
5. WHERE an event spans multiple days, THE SMS SHALL display it as a multi-day event in the calendar view

### Requirement 12: Calendar Viewing

**User Story:** As a Student, I want to view the academic calendar, so that I can see upcoming holidays, exams, and school events.

#### Acceptance Criteria

1. WHEN the Student views the calendar, THE SMS SHALL display events in a monthly calendar view
2. WHEN the Student selects a date, THE SMS SHALL show all events scheduled for that date
3. WHEN viewing event details, THE SMS SHALL display title, description, event type, and location if applicable
4. WHERE an event is marked as holiday, THE SMS SHALL display it with a distinct visual indicator
5. WHEN filtering by event type, THE SMS SHALL show only events matching the selected type

### Requirement 13: Admin Dashboard

**User Story:** As an Admin, I want to access all management functions from a central dashboard, so that I can efficiently administer the school system.

#### Acceptance Criteria

1. WHEN the Admin logs in, THE SMS SHALL display a dashboard with quick access cards for all management functions
2. WHEN the Admin views statistics, THE SMS SHALL display total students, teachers, classes, and subjects
3. WHEN the Admin accesses a management function, THE SMS SHALL navigate to the corresponding management screen
4. WHERE pending approvals exist, THE SMS SHALL display notification badges on relevant cards
5. WHEN viewing recent activity, THE SMS SHALL display a log of recent system changes and user actions

### Requirement 14: Role-Based Access Control

**User Story:** As the System, I want to enforce role-based permissions, so that users can only access features appropriate to their role.

#### Acceptance Criteria

1. WHEN a user attempts to access a feature, THE SMS SHALL verify the user's role against required permissions
2. WHEN an Admin accesses any feature, THE SMS SHALL grant full access to all management functions
3. WHEN a Teacher accesses features, THE SMS SHALL grant access only to their assigned classes and subjects
4. WHEN a Student accesses features, THE SMS SHALL grant access only to their own data and enrolled classes
5. WHERE a user lacks required permissions, THE SMS SHALL display an access denied message and prevent the action

### Requirement 15: Data Synchronization

**User Story:** As a User, I want my data to sync across devices, so that I can access updated information from anywhere.

#### Acceptance Criteria

1. WHEN data is modified on one device, THE SMS SHALL sync changes to Firestore within 2 seconds
2. WHEN a user opens the app on another device, THE SMS SHALL fetch the latest data from Firestore
3. WHEN offline, THE SMS SHALL cache data locally and queue write operations
4. WHEN connectivity is restored, THE SMS SHALL sync queued operations to Firestore in order
5. WHERE sync conflicts occur, THE SMS SHALL resolve conflicts using last-write-wins strategy

### Requirement 16: Responsive Design

**User Story:** As a User, I want the application to work well on mobile, tablet, and web, so that I can use it on any device.

#### Acceptance Criteria

1. WHEN the app is viewed on mobile, THE SMS SHALL display content in a single-column layout with bottom navigation
2. WHEN the app is viewed on tablet, THE SMS SHALL display content in a two-column layout where appropriate
3. WHEN the app is viewed on web, THE SMS SHALL display content with sidebar navigation and multi-column layouts
4. WHERE screen width is below 600 pixels, THE SMS SHALL hide secondary information and show only essential content
5. WHEN rotating the device, THE SMS SHALL adapt the layout to the new orientation within 300 milliseconds

### Requirement 17: Search and Filtering

**User Story:** As a Teacher, I want to search and filter students, so that I can quickly find specific students or groups.

#### Acceptance Criteria

1. WHEN the Teacher enters a search query, THE SMS SHALL filter results in real-time as they type
2. WHEN searching students, THE SMS SHALL match against name, roll number, and class
3. WHEN applying filters, THE SMS SHALL allow filtering by class, section, and academic year
4. WHERE no results match the search, THE SMS SHALL display a "No results found" message
5. WHEN clearing search, THE SMS SHALL restore the full list of students

### Requirement 18: Notifications

**User Story:** As a Student, I want to receive notifications for important events, so that I don't miss deadlines or announcements.

#### Acceptance Criteria

1. WHEN a new assignment is posted, THE SMS SHALL send a push notification to enrolled students
2. WHEN grades are published, THE SMS SHALL send a notification to the student
3. WHEN attendance is marked absent, THE SMS SHALL send a notification to the student
4. WHERE a calendar event is approaching, THE SMS SHALL send a reminder notification 24 hours before
5. WHEN a notification is received, THE SMS SHALL display it in the in-app notification inbox

### Requirement 19: Performance Optimization

**User Story:** As a User, I want the application to load quickly, so that I can access information without delays.

#### Acceptance Criteria

1. WHEN loading the dashboard, THE SMS SHALL display initial content within 2 seconds on 4G connection
2. WHEN fetching lists, THE SMS SHALL implement pagination with 20 items per page
3. WHEN loading images, THE SMS SHALL use cached versions when available
4. WHERE large datasets are queried, THE SMS SHALL use Firestore indexes to optimize query performance
5. WHEN scrolling lists, THE SMS SHALL implement lazy loading to render only visible items

### Requirement 20: Error Handling

**User Story:** As a User, I want clear error messages when something goes wrong, so that I understand what happened and how to fix it.

#### Acceptance Criteria

1. WHEN a network error occurs, THE SMS SHALL display a user-friendly message with retry option
2. WHEN validation fails, THE SMS SHALL highlight the invalid field and display specific error text
3. WHEN a permission error occurs, THE SMS SHALL explain why access was denied
4. WHERE an unexpected error occurs, THE SMS SHALL log the error details and display a generic error message to the user
5. WHEN an operation fails, THE SMS SHALL not leave the system in an inconsistent state and SHALL rollback partial changes
