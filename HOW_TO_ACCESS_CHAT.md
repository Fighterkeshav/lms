# How to Access Chat System

## ✅ Setup Complete!

The Discord-style chat system is now integrated into your LMS.

## 🚀 How to Access

### Method 1: From Dashboard

1. Sign in to your account
2. Go to your dashboard (Admin/Teacher/Student)
3. Click on the **"Chat"** card
4. You'll be taken to the chat interface

### Method 2: Direct URL

Navigate to: `http://localhost:XXXX/chat`

### Method 3: From Navigation Menu

Add a chat menu item to your drawer/navigation bar (optional)

## 📱 Chat Interface Layout

```
┌─────────────────────────────────────────────────────┐
│  [Server Icons]  │  [Channels]  │  [Chat Messages]  │
│                  │              │                    │
│   🏫 School      │  # general   │  User: Hello!     │
│   📚 Class A     │  # study     │  User: Hi there   │
│   🎓 Class B     │  # project   │                   │
│                  │              │  [Message Input]  │
└─────────────────────────────────────────────────────┘
```

## 🎯 Current Features (Phase 1)

✅ Server list (left sidebar)
✅ Channel list (middle sidebar)  
✅ Real-time messaging
✅ Message display with timestamps
✅ Message input with send button
✅ User avatars
✅ Channel types (text, announcement, study, etc.)

## 🔧 Admin Setup Required

Before students can use chat, an admin needs to:

### 1. Create a Server

```dart
// Admins can create servers via Firestore console or admin panel
// Example server structure:
{
  "name": "School Community",
  "description": "Main school server",
  "schoolId": "your-school-id",
  "admins": ["admin-user-id"],
  "members": ["user-id-1", "user-id-2"],
  "isPublic": true
}
```

### 2. Create Channels

```dart
// Create channels within the server
{
  "name": "general",
  "description": "General discussion",
  "type": "general",
  "serverId": "server-id",
  "members": ["user-id-1", "user-id-2"],
  "settings": {
    "allowStudentMessages": true,
    "allowFileSharing": true
  }
}
```

## 📝 Quick Start for Testing

### Option 1: Manual Setup (Firestore Console)

1. Go to Firebase Console → Firestore
2. Create a collection called `servers`
3. Add a document with:

   ```json
   {
     "name": "Test Server",
     "description": "Testing chat",
     "schoolId": "test-school",
     "admins": ["your-user-id"],
     "moderators": [],
     "members": ["your-user-id"],
     "privilegedMembers": [],
     "settings": {
       "allowStudentChannelCreation": false,
       "requireInvitation": false,
       "moderationEnabled": false,
       "autoModeration": false,
       "allowedRoles": [],
       "maxChannels": 50,
       "maxMembersPerChannel": 100
     },
     "channelIds": [],
     "isPublic": true,
     "createdAt": "2024-01-01T00:00:00.000Z"
   }
   ```

4. Create a collection called `channels`
5. Add a document with:
   ```json
   {
     "name": "general",
     "description": "General chat",
     "type": "general",
     "serverId": "your-server-id",
     "createdBy": "your-user-id",
     "members": ["your-user-id"],
     "moderators": [],
     "privilegedMembers": [],
     "settings": {
       "allowStudentMessages": true,
       "allowFileSharing": true,
       "allowReactions": true,
       "requireApproval": false,
       "bannedWords": [],
       "allowThreads": true
     },
     "isPrivate": false,
     "messageCount": 0,
     "createdAt": "2024-01-01T00:00:00.000Z"
   }
   ```

### Option 2: Create Admin Panel (Recommended)

Create an admin interface to manage servers and channels (coming in Phase 3)

## 🐛 Troubleshooting

### "No servers available"

- Make sure you've created at least one server in Firestore
- Check that your user ID is in the server's `members` array
- Verify Firestore security rules allow reading servers

### "No channels"

- Create at least one channel in the server
- Make sure the channel's `serverId` matches your server ID
- Check that your user ID is in the channel's `members` array

### Black screen or errors

- Check console for error messages
- Verify all Freezed files are generated: `dart run build_runner build`
- Hot restart the app

## 📚 Next Steps

### Phase 2: Moderation (Coming Soon)

- Silent moderator system
- Message approval workflow
- Auto-moderation
- Moderation logs

### Phase 3: Invitations & Permissions

- Invitation system
- Privileged member management
- Student channel creation

### Phase 4: Enhanced Features

- File sharing
- Emoji picker
- Reactions
- Threads
- Message search

## 🎨 Customization

### Change Chat Icon

Edit `admin_dashboard_page.dart`:

```dart
_DashboardCard(
  icon: Icons.forum, // Change this icon
  label: 'Chat',
  onTap: () => context.go('/chat'),
),
```

### Add to Other Dashboards

Copy the chat card to:

- `teacher_dashboard_page.dart`
- `student_dashboard_page.dart`

## 📖 Documentation

For detailed architecture and design, see:

- `CHAT_SYSTEM_DESIGN.md` - Complete system design
- `CHAT_IMPLEMENTATION_STATUS.md` - Implementation progress

## ✅ Ready to Chat!

1. Hot restart your app
2. Sign in as admin
3. Click "Chat" from dashboard
4. Create your first server and channel
5. Start messaging!

Enjoy your new Discord-style chat system! 🎉
