# Quick Setup Guide

## Prerequisites Checklist

- [ ] Flutter SDK installed (>=3.2.0)
- [ ] Firebase CLI installed
- [ ] Google account for Firebase
- [ ] Android Studio / Xcode (for mobile development)

## Quick Start (5 minutes)

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Configure Firebase

```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase (creates firebase_options.dart)
flutterfire configure
```

Follow the prompts to:
- Select or create a Firebase project
- Choose platforms (Android, iOS, Web)
- Register your app

### 3. Enable Firebase Services

Go to [Firebase Console](https://console.firebase.google.com):

**Authentication:**
- Navigate to Authentication > Sign-in method
- Enable "Email/Password"
- Enable "Google"

**Firestore Database:**
- Navigate to Firestore Database
- Click "Create database"
- Start in production mode (rules will be deployed next)

**Cloud Storage:**
- Navigate to Storage
- Click "Get started"
- Use default settings

### 4. Deploy Firebase Configuration

```bash
# Deploy Firestore rules and indexes
firebase deploy --only firestore:rules
firebase deploy --only firestore:indexes

# Deploy Storage rules
firebase deploy --only storage
```

### 5. Generate Code

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### 6. Run the App

```bash
# For web (fastest for testing)
flutter run -d chrome

# For Android
flutter run -d android

# For iOS
flutter run -d ios
```

## First User Setup

### Create Admin User

1. Sign up through the app with your email
2. Go to Firebase Console > Firestore Database
3. Find your user document in the `users` collection
4. Edit the document and change `role` field to `"admin"`

### Create Test Data

You can manually add test courses in Firestore:

```json
{
  "title": "Introduction to Flutter",
  "description": "Learn Flutter basics",
  "instructorId": "your-user-id",
  "instructorName": "Your Name",
  "tags": ["Flutter", "Mobile"],
  "difficulty": "Beginner",
  "isPublished": true,
  "createdAt": "2024-01-01T00:00:00Z",
  "updatedAt": "2024-01-01T00:00:00Z",
  "enrollmentCount": 0
}
```

## Troubleshooting

### "firebase_options.dart not found"
Run: `flutterfire configure`

### "Build runner errors"
Run: `flutter clean && flutter pub get && flutter pub run build_runner build --delete-conflicting-outputs`

### "Permission denied" in Firestore
- Ensure rules are deployed: `firebase deploy --only firestore:rules`
- Check user is authenticated
- Verify user document has `role` field

### Google Sign-In not working

**Android:**
```bash
# Get SHA-1 fingerprint
cd android
./gradlew signingReport
```
Add the SHA-1 to Firebase Console > Project Settings > Your apps > Android app

**iOS:**
Ensure URL schemes are configured (done automatically by FlutterFire)

**Web:**
Add authorized domains in Firebase Console > Authentication > Settings > Authorized domains

## Development Workflow

### Making Changes

1. Edit code
2. Hot reload: Press `r` in terminal or save file
3. Hot restart: Press `R` in terminal

### Running Tests

```bash
# Unit tests
flutter test

# Integration tests
flutter test integration_test/

# With coverage
flutter test --coverage
```

### Code Generation

After modifying models with `@freezed` or `@JsonSerializable`:

```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

Or watch for changes:

```bash
flutter pub run build_runner watch --delete-conflicting-outputs
```

## Next Steps

1. **Customize Theme**: Edit `lib/core/theme/app_theme.dart`
2. **Add Features**: Follow Clean Architecture pattern in `lib/features/`
3. **Configure Analytics**: Add your analytics events
4. **Add Translations**: Set up i18n in `lib/core/l10n/`
5. **Deploy**: Build for production and deploy to stores

## Useful Commands

```bash
# Clean build
flutter clean

# Update dependencies
flutter pub upgrade

# Check for issues
flutter doctor

# Analyze code
flutter analyze

# Format code
dart format .

# Build release
flutter build apk --release  # Android
flutter build ios --release  # iOS
flutter build web --release  # Web
```

## Resources

- [Flutter Documentation](https://docs.flutter.dev/)
- [Firebase Documentation](https://firebase.google.com/docs)
- [Clean Architecture Guide](https://blog.cleancoder.com/uncle-bob/2012/08/13/the-clean-architecture.html)
- [BLoC Pattern](https://bloclibrary.dev/)

## Support

If you encounter issues:
1. Check this guide
2. Review README.md
3. Check Firebase Console for errors
4. Review Flutter logs: `flutter logs`
5. Create an issue in the repository
