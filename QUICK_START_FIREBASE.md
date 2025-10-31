# Quick Start: Firebase Integration

## What's Currently Working
✅ **Authentication** - Users can sign up/login with roles
✅ **User Profiles** - Stored in Firestore `/users` collection
✅ **UI/UX** - All dashboards and pages are complete

## What Needs Firebase Integration
❌ Classes, Students, Teachers, Subjects - Using dummy data
❌ Attendance, Grades - Not persisting to database
❌ Assignments, Timetable - Hardcoded data

## Step-by-Step Integration

### Step 1: Set Up Firestore Security Rules

Go to Firebase Console → Firestore Database → Rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow authenticated users to read their profile
    match /users/{userId} {
      allow read: if request.auth != null;
      allow write: if request.auth.uid == userId || 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Classes - Admin can write, all can read
    match /classes/{classId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Students - Admin can write, all can read
    match /students/{studentId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Teachers - Admin can write, all can read
    match /teachers/{teacherId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Subjects - Admin can write, all can read
    match /subjects/{subjectId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }
    
    // Attendance - Teachers and Admin can write, all can read
    match /attendance/{attendanceId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'instructor'];
    }
    
    // Grades - Teachers and Admin can write, all can read
    match /grades/{gradeId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'instructor'];
    }
    
    // Assignments - Teachers and Admin can write, all can read
    match /assignments/{assignmentId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null && 
                     get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'instructor'];
    }
    
    // Submissions - Students can write their own, teachers can read/grade
    match /submissions/{submissionId} {
      allow read: if request.auth != null;
      allow create: if request.auth != null && 
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'learner';
      allow update: if request.auth != null && 
                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['admin', 'instructor'];
    }
  }
}
```

### Step 2: Add Sample Data to Firestore

Use Firebase Console to manually add some test data:

#### Add a Class:
Collection: `classes`
Document ID: Auto-generate
```json
{
  "name": "Grade 10 - A",
  "grade": 10,
  "section": "A",
  "teacherId": "",
  "studentCount": 30,
  "createdAt": "2025-01-30T00:00:00Z"
}
```

#### Add a Subject:
Collection: `subjects`
Document ID: Auto-generate
```json
{
  "name": "Mathematics",
  "code": "MATH101",
  "teacherIds": [],
  "description": "Advanced Mathematics",
  "createdAt": "2025-01-30T00:00:00Z"
}
```

### Step 3: Test the Integration

1. **Sign in as Admin**
2. **Go to Classes page** - Should show real data from Firestore
3. **Add a new class** - Should save to Firestore
4. **Refresh app** - Data should persist

### Step 4: Verify Synchronization

1. **Open Firebase Console** → Firestore Database
2. **Make changes in the app**
3. **See changes reflected in Firebase Console**
4. **Make changes in Firebase Console**
5. **See changes reflected in the app** (real-time)

## Current Implementation Status

### ✅ Already Integrated:
- User authentication
- User profiles
- Role-based access

### 🔄 Partially Integrated:
- Classes (UI ready, needs Firestore connection)
- Students (UI ready, needs Firestore connection)
- Teachers (UI ready, needs Firestore connection)

### ❌ Not Yet Integrated:
- Attendance persistence
- Grades persistence
- Assignments
- Timetable
- Reports (needs real data)

## What You Can Do Now

1. **Use the app with dummy data** - Everything works, just not persistent
2. **Sign up with different roles** - Test Admin, Teacher, Student views
3. **Navigate between sections** - All UI is functional
4. **Wait for Firebase integration** - Or implement it yourself using the plan above

## Benefits After Full Integration

- **Real-time updates** across all users
- **Data persistence** - No data loss on app restart
- **Multi-user collaboration** - Admin, teachers, students see same data
- **Scalable** - Can handle thousands of users
- **Secure** - Role-based access control

---

**Current Status**: App is fully functional with UI/UX complete. Firebase integration for data persistence is the next step.
