class AppConstants {
  // Firestore Collections
  static const String usersCollection = 'users';
  static const String coursesCollection = 'courses';
  static const String modulesCollection = 'modules';
  static const String lessonsCollection = 'lessons';
  static const String quizzesCollection = 'quizzes';
  static const String questionsCollection = 'questions';
  static const String attemptsCollection = 'attempts';
  static const String enrollmentsCollection = 'enrollments';
  static const String submissionsCollection = 'submissions';
  static const String certificatesCollection = 'certificates';
  static const String announcementsCollection = 'announcements';
  static const String discussionsCollection = 'discussions';
  static const String notificationsCollection = 'notifications';
  
  // School Management Collections
  static const String classesCollection = 'classes';
  static const String subjectsCollection = 'subjects';
  static const String attendanceCollection = 'attendance';
  static const String gradesCollection = 'grades';
  static const String academicCalendarCollection = 'academic_calendar';
  static const String timetableCollection = 'timetable';
  static const String feesCollection = 'fees';
  static const String parentsCollection = 'parents';

  // Storage Paths
  static const String courseThumbnailsPath = 'course_thumbnails';
  static const String lessonVideosPath = 'lesson_videos';
  static const String lessonAttachmentsPath = 'lesson_attachments';
  static const String assignmentSubmissionsPath = 'assignment_submissions';
  static const String profileImagesPath = 'profile_images';

  // User Roles
  static const String roleAdmin = 'admin';
  static const String roleInstructor = 'instructor';
  static const String roleLearner = 'learner';

  // Analytics Events
  static const String eventCourseView = 'course_view';
  static const String eventLessonView = 'lesson_view';
  static const String eventQuizStart = 'quiz_start';
  static const String eventQuizSubmit = 'quiz_submit';
  static const String eventAssignmentSubmit = 'assignment_submit';
  static const String eventEnroll = 'enroll';
  static const String eventCompleteCourse = 'complete_course';

  // Pagination
  static const int coursesPerPage = 20;
  static const int lessonsPerPage = 50;
  static const int discussionsPerPage = 20;

  // Quiz Settings
  static const int defaultQuizTimeMinutes = 30;
  static const int minPassPercentage = 70;

  // Cache Keys
  static const String cacheKeyLastViewedLesson = 'last_viewed_lesson';
  static const String cacheKeyOfflineLessons = 'offline_lessons';
  static const String cacheKeyPendingSubmissions = 'pending_submissions';
}
