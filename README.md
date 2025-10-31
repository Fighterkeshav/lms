# Flutter LMS - Learning Management System

A cross-platform Learning Management System built with Flutter, featuring role-based access control, offline-first architecture, and real-time updates powered by Firebase.

## Features

### Core Functionality
- **Multi-platform Support**: Android, iOS, and Web with responsive layouts
- **Role-Based Access**: Admin, Instructor, and Learner roles with appropriate permissions
- **Authentication**: Email/password and Google Sign-In with email verification
- **Course Management**: Full CRUD operations for courses, modules, and lessons
- **Content Types**: Support for text (Markdown/HTML), video, and file attachments
- **Assessments**: Timed quizzes with multiple question types and automatic scoring
- **Assignments**: File upload submissions with instructor grading and feedback
- **Progress Tracking**: Track learner progress through courses and lessons
- **Offline Support**: Cache lessons and queue submissions for offline access
- **Real-time Updates**: Firebase Cloud Messaging for notifications
- **Search & Filters**: Full-text search across courses with filtering options

### Architecture
- **Clean Architecture**: Separation of concerns with data, domain, and presentation layers
- **BLoC Pattern**: State management using flutter_bloc and hydrated_bloc
- **Dependency Injection**: GetIt for service locator pattern
- **Type Safety**: Freezed for immutable models and sealed unions
- **Code Generation**: json_serializable for JSON serialization

## Prerequisites

- Flutter SDK (>=3.2.0)
- Firebase project with the following services enabled:
  - Authentication (Email/Password and Google)
  - Cloud Firestore
  - Cloud Storage
  - Cloud Messaging
  - Analytics
- Node.js and npm (for Firebase CLI)

## Setup Instructions

### 1. Clone the Repository

```bash
git clone <repository-url>
cd flutter_lms
```

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Firebase Configuration

#### Install Firebase CLI
```bash
npm install -g firebase-tools
```

#### Login to Firebase
```bash
firebase login
```

#### Configure FlutterFire
```bash
flutterfire configure
```

This will:
- Create a new Firebase project or select an existing one
- Register your Flutter app with Firebase
- Generate `firebase_options.dart` with your configuration

#### Deploy Firestore Rules and Indexes
```bash
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes
firebase deploy --only storage
```

### 4. Enable Firebase Services

In the Firebase Console:

1. **Authentication**:
   - Enable Email/Password sign-in method
   - Enable Google sign-in method
   - Configure authorized domains for web

2. **Firestore Database**:
   - Create database in production mode
   - Rules will be deployed from `firestore.rules`

3. **Cloud Storage**:
   - Create default storage bucket
   - Rules will be deployed from `storage.rules`

4. **Cloud Messaging**:
   - No additional configuration needed for basic setup

### 5. Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 6. Run the App

```bash
# Android
flutter run -d android

# iOS
flutter run -d ios

# Web
flutter run -d chrome
```

## Project Structure

```
lib/
├── core/
│   ├── constants/          # App-wide constants
│   ├── di/                 # Dependency injection setup
│   ├── error/              # Error handling and failures
│   ├── routing/            # Navigation and routing
│   └── theme/              # App theming
├── features/
│   ├── auth/               # Authentication feature
│   │   ├── data/
│   │   │   ├── datasources/
│   │   │   ├── models/
│   │   │   └── repositories/
│   │   ├── domain/
│   │   │   ├── entities/
│   │   │   ├── repositories/
│   │   │   └── usecases/
│   │   └── presentation/
│   │       ├── bloc/
│   │       └── pages/
│   ├── courses/            # Course management feature
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── learning/           # Learning experience feature
│   │   └── presentation/
│   └── [other features]/
└── main.dart
```

## Testing

### Run Unit Tests
```bash
flutter test
```

### Run Integration Tests
```bash
flutter test integration_test/
```

### Run Tests with Coverage
```bash
flutter test --coverage
```

## Building for Production

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

### Web
```bash
flutter build web --release
```

## Configuration

### Environment Variables

Create a `.env` file for environment-specific configuration (not tracked in git):

```
FIREBASE_PROJECT_ID=your-project-id
FIREBASE_API_KEY=your-api-key
```

### Analytics Events

The app tracks the following analytics events:
- `course_view`: When a user views a course
- `lesson_view`: When a user views a lesson
- `quiz_start`: When a user starts a quiz
- `quiz_submit`: When a user submits a quiz
- `assignment_submit`: When a user submits an assignment
- `enroll`: When a user enrolls in a course
- `complete_course`: When a user completes a course

## Troubleshooting

### Common Issues

1. **Firebase Configuration Error**
   - Ensure `firebase_options.dart` is generated correctly
   - Verify Firebase project settings in console

2. **Build Runner Errors**
   - Delete generated files: `flutter clean`
   - Regenerate: `flutter pub run build_runner build --delete-conflicting-outputs`

3. **Firestore Permission Denied**
   - Check Firestore rules are deployed correctly
   - Verify user authentication status
   - Ensure user document has correct role field

4. **Google Sign-In Not Working**
   - Android: Ensure SHA-1 fingerprint is added to Firebase
   - iOS: Ensure URL schemes are configured in Info.plist
   - Web: Add authorized domains in Firebase Console

### Debug Mode

Enable debug logging:
```dart
// In main.dart
Logger.level = Level.debug;
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Commit your changes
4. Push to the branch
5. Create a Pull Request

## License

This project is licensed under the MIT License - see the LICENSE file for details.

## Support

For issues and questions:
- Create an issue in the repository
- Check existing documentation
- Review Firebase documentation

## Roadmap

### Planned Features
- [ ] Live video streaming for lessons
- [ ] Peer-to-peer discussions
- [ ] Gamification with badges and leaderboards
- [ ] Advanced analytics dashboard
- [ ] Multi-language support
- [ ] Dark mode improvements
- [ ] Accessibility enhancements
- [ ] Progressive Web App (PWA) support

## Acknowledgments

- Flutter team for the amazing framework
- Firebase team for backend services
- Open source community for packages used in this project
