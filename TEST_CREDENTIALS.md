# Test Credentials for School Management System

## 🔐 Test Accounts

Use these credentials to test different user roles in the application.

### Admin Account
```
Email: admin@school.com
Password: admin123
Role: Admin
```

**Access:**
- Admin Dashboard
- All management features (Classes, Students, Teachers, Attendance, Grades)
- Full system access

---

### Teacher/Instructor Account
```
Email: teacher@school.com
Password: teacher123
Role: Instructor
```

**Access:**
- Teacher Dashboard
- Mark Attendance
- Enter Grades
- View Classes
- Manage Assignments

---

### Student/Learner Account
```
Email: student@school.com
Password: student123
Role: Learner
```

**Access:**
- Student Dashboard
- View Classes Schedule
- Submit Assignments
- View Grades
- Access Course Materials

---

## 📝 How to Create These Accounts

### Option 1: Sign Up Manually (Recommended)
1. Open the app
2. Click "Sign Up"
3. Fill in the details:
   - **Display Name**: Admin User / Teacher User / Student User
   - **Email**: Use the emails above
   - **Password**: Use the passwords above
   - **Role**: Select Admin / Instructor / Learner
4. Click "Sign Up"

### Option 2: Use Firebase Console
1. Go to [Firebase Console](https://console.firebase.google.com)
2. Select your project: `dataverse-ace3f`
3. Go to **Authentication** → **Users**
4. Click **Add User**
5. Enter email and password
6. Go to **Firestore Database**
7. Add user document in `users` collection with:
   ```json
   {
     "id": "user_uid_from_auth",
     "email": "admin@school.com",
     "displayName": "Admin User",
     "role": "admin",
     "createdAt": "timestamp",
     "emailVerified": true
   }
   ```

---

## 🧪 Additional Test Accounts

### More Students
```
Email: student1@school.com
Password: student123
Role: Learner

Email: student2@school.com
Password: student123
Role: Learner
```

### More Teachers
```
Email: teacher1@school.com
Password: teacher123
Role: Instructor

Email: teacher2@school.com
Password: teacher123
Role: Instructor
```

---

## ⚠️ Important Notes

1. **Email Verification**: Firebase may require email verification. For testing, you can disable this in Firebase Console:
   - Go to Authentication → Settings
   - Disable "Email enumeration protection" for testing

2. **Password Requirements**: 
   - Minimum 6 characters
   - Firebase enforces this by default

3. **Security**: 
   - These are TEST credentials only
   - DO NOT use in production
   - Change passwords after testing

4. **First Time Setup**:
   - You need to sign up at least once to create the user in Firestore
   - The app automatically creates the user document on signup

---

## 🚀 Quick Start Testing

1. **Test Admin Features:**
   - Login as `admin@school.com`
   - Navigate to Classes, Students, Attendance, Grades
   - Add new classes and students

2. **Test Teacher Features:**
   - Login as `teacher@school.com`
   - Mark attendance for a class
   - Enter grades for students

3. **Test Student Features:**
   - Login as `student@school.com`
   - View class schedule
   - Check assignments
   - View grades

---

## 🔄 Reset Password

If you forget the password:
1. Click "Forgot Password" on login screen (if implemented)
2. Or use Firebase Console to reset:
   - Authentication → Users → Select user → Reset password

---

## 📱 Testing Different Roles

To test role-based features:

1. **Sign out** from current account
2. **Sign in** with different role account
3. Observe different dashboard and features
4. Test navigation and permissions

---

## 🛠️ Troubleshooting

### "User not found" error
- Make sure you've signed up first
- Check Firebase Authentication console

### "Wrong password" error
- Verify you're using correct password
- Try resetting password

### "Network error"
- Check internet connection
- Verify Firebase configuration
- Check `google-services.json` is correct

### Role not working correctly
- Check Firestore `users` collection
- Verify `role` field is set correctly
- Should be: "admin", "instructor", or "learner"

---

## 📊 Test Data

The app currently uses dummy data for:
- Classes (Grade 9-12)
- Students (30 per class)
- Attendance records
- Grades and assignments
- Class schedules

This data is hardcoded for demonstration. In production, this would come from Firebase Firestore.

---

## 🔐 Security Best Practices

For production deployment:

1. **Strong Passwords**: Require complex passwords
2. **Email Verification**: Enable email verification
3. **2FA**: Implement two-factor authentication
4. **Role Validation**: Validate roles on backend
5. **Firestore Rules**: Set proper security rules
6. **API Keys**: Secure Firebase API keys
7. **HTTPS**: Use secure connections only

---

## 📞 Support

If you encounter issues:
1. Check Firebase Console for errors
2. Review app logs
3. Verify network connectivity
4. Check Firebase configuration

---

**Last Updated**: 2025-01-30
**App Version**: 1.0.0
