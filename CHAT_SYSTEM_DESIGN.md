# Discord-Style Chat System Design

## 🏗️ Architecture Overview

### Hierarchy

```
School
  └── Servers (Communities)
      └── Channels
          └── Messages
```

## 📊 Firestore Structure

```javascript
// Collection: servers
servers/{serverId}
  - id: string
  - name: string
  - description: string
  - icon: string?
  - schoolId: string
  - createdAt: timestamp
  - admins: [userId]
  - moderators: [userId] // Teachers (hidden from students)
  - members: [userId]
  - privilegedMembers: [userId] // Can create channels
  - settings: {
      allowStudentChannelCreation: boolean
      requireInvitation: boolean
      moderationEnabled: boolean
      autoModeration: boolean
      allowedRoles: [string]
      maxChannels: number
      maxMembersPerChannel: number
    }
  - channelIds: [channelId]
  - isPublic: boolean

// Collection: channels
channels/{channelId}
  - id: string
  - name: string
  - description: string
  - icon: string?
  - type: 'text' | 'announcement' | 'general' | 'study' | 'project' | 'social'
  - serverId: string
  - createdBy: string
  - createdAt: timestamp
  - members: [userId]
  - moderators: [userId] // Hidden from students
  - privilegedMembers: [userId]
  - settings: {
      allowStudentMessages: boolean
      allowFileSharing: boolean
      allowReactions: boolean
      requireApproval: boolean
      messageRateLimit: number?
      bannedWords: [string]
      allowThreads: boolean
    }
  - isPrivate: boolean
  - messageCount: number
  - lastMessageAt: timestamp?

// Collection: messages
messages/{messageId}
  - id: string
  - channelId: string
  - senderId: string
  - senderName: string
  - senderAvatar: string?
  - content: string
  - type: 'text' | 'image' | 'file' | 'announcement' | 'system'
  - timestamp: timestamp
  - isEdited: boolean
  - editedAt: timestamp?
  - isDeleted: boolean
  - replyToId: string? // Thread support
  - attachments: [{
      id: string
      name: string
      url: string
      type: 'image' | 'video' | 'audio' | 'document' | 'file'
      size: number
      thumbnail: string?
    }]
  - reactions: {
      '👍': [userId],
      '❤️': [userId],
      ...
    }
  - status: 'pending' | 'approved' | 'rejected' | 'flagged'
  - isPinned: boolean
  - mentions: [userId]

// Collection: invitations
invitations/{invitationId}
  - id: string
  - serverId: string
  - channelId: string? // Specific channel or whole server
  - invitedBy: string
  - invitedUserId: string
  - invitedEmail: string? // If user not registered
  - createdAt: timestamp
  - expiresAt: timestamp?
  - status: 'pending' | 'accepted' | 'rejected' | 'expired' | 'revoked'
  - message: string?
  - maxUses: number?
  - usedCount: number

// Collection: user_servers (for quick lookup)
user_servers/{userId}/servers/{serverId}
  - serverId: string
  - joinedAt: timestamp
  - role: 'admin' | 'moderator' | 'privileged' | 'member'
  - unreadCount: number
  - lastReadAt: timestamp
  - isMuted: boolean

// Collection: moderation_logs (hidden from students)
moderation_logs/{logId}
  - id: string
  - serverId: string
  - channelId: string?
  - messageId: string?
  - moderatorId: string
  - action: 'approve' | 'reject' | 'delete' | 'flag' | 'warn' | 'ban'
  - reason: string
  - timestamp: timestamp
  - targetUserId: string?
```

## 🔐 Permission System

### Roles & Capabilities

#### **Admin**

- Create/delete servers
- Create/delete channels
- Add/remove members
- Grant privileges
- View moderation logs
- Manage all settings
- Silent moderation

#### **Moderator (Teacher)**

- **HIDDEN FROM STUDENTS**
- View all messages
- Approve/reject messages
- Delete inappropriate content
- Flag users
- View moderation logs
- Cannot be seen in member lists by students

#### **Privileged Member**

- Create channels (if allowed by admin)
- Invite members to their channels
- Pin messages in their channels
- Manage their channel settings

#### **Member (Student)**

- Send messages (if allowed)
- React to messages
- Upload files (if allowed)
- Create threads
- Cannot see moderators

## 🛡️ Moderation Features

### 1. **Silent Moderation**

```dart
// Moderators are stored separately and not shown to students
class ChannelView {
  List<String> getVisibleMembers(String userId, String userRole) {
    if (userRole == 'admin' || userRole == 'moderator') {
      return [...members, ...moderators]; // Show all
    }
    return members; // Hide moderators from students
  }
}
```

### 2. **Message Approval Workflow**

```
Student sends message
  ↓
Status: 'pending'
  ↓
Auto-moderation check (banned words, spam)
  ↓
If suspicious → Flag for manual review
  ↓
Moderator reviews
  ↓
Approve → Status: 'approved' → Visible to all
Reject → Status: 'rejected' → Not visible
```

### 3. **Auto-Moderation**

- Banned word filtering
- Spam detection
- Rate limiting
- Link validation
- File type restrictions

## 🎯 Key Features

### 1. **Invitation System**

```dart
// Admin creates invitation
Invitation invitation = Invitation(
  serverId: 'server123',
  invitedBy: 'admin_id',
  invitedUserId: 'student_id',
  expiresAt: DateTime.now().add(Duration(days: 7)),
  maxUses: 1,
);

// Student accepts
await acceptInvitation(invitationId);
```

### 2. **Channel Creation Permissions**

```dart
bool canCreateChannel(User user, Server server) {
  // Admin can always create
  if (server.admins.contains(user.id)) return true;

  // Check if student channel creation is allowed
  if (!server.settings.allowStudentChannelCreation) return false;

  // Check if user is privileged
  return server.privilegedMembers.contains(user.id);
}
```

### 3. **Member Management**

```dart
// Admin adds member to server
await addMemberToServer(serverId, userId);

// Admin grants privilege
await grantChannelCreationPrivilege(serverId, userId);

// Admin adds to specific channel
await addMemberToChannel(channelId, userId);
```

## 🎨 UI Components Needed

### 1. **Server List** (Left Sidebar)

- Server icons
- Unread indicators
- Quick switch

### 2. **Channel List** (Middle Sidebar)

- Channel categories
- Channel names with icons
- Unread counts
- Create channel button (if privileged)

### 3. **Chat View** (Main Area)

- Message list
- Message input
- File upload
- Emoji picker
- Thread view

### 4. **Member List** (Right Sidebar)

- Online/offline status
- Role badges (but hide moderators from students)
- User profiles

### 5. **Admin Panel**

- Server settings
- Channel management
- Member management
- Invitation management
- Moderation logs

## 🔒 Security Rules

```javascript
// Firestore Security Rules
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {

    // Helper functions
    function isAuthenticated() {
      return request.auth != null;
    }

    function isAdmin() {
      return isAuthenticated() &&
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'admin';
    }

    function isModerator(serverId) {
      return isAuthenticated() &&
             get(/databases/$(database)/documents/servers/$(serverId)).data.moderators.hasAny([request.auth.uid]);
    }

    function isServerMember(serverId) {
      return isAuthenticated() &&
             get(/databases/$(database)/documents/servers/$(serverId)).data.members.hasAny([request.auth.uid]);
    }

    // Servers
    match /servers/{serverId} {
      allow read: if isAuthenticated() && isServerMember(serverId);
      allow create: if isAdmin();
      allow update, delete: if isAdmin() || isModerator(serverId);
    }

    // Channels
    match /channels/{channelId} {
      allow read: if isAuthenticated() &&
                     resource.data.members.hasAny([request.auth.uid]);
      allow create: if isAdmin() ||
                       (isAuthenticated() &&
                        get(/databases/$(database)/documents/servers/$(resource.data.serverId)).data.privilegedMembers.hasAny([request.auth.uid]));
      allow update, delete: if isAdmin() || isModerator(resource.data.serverId);
    }

    // Messages
    match /messages/{messageId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() &&
                       get(/databases/$(database)/documents/channels/$(request.resource.data.channelId)).data.settings.allowStudentMessages;
      allow update: if request.auth.uid == resource.data.senderId ||
                       isAdmin() ||
                       isModerator(resource.data.serverId);
      allow delete: if isAdmin() || isModerator(resource.data.serverId);
    }

    // Invitations
    match /invitations/{invitationId} {
      allow read: if isAuthenticated() &&
                     (request.auth.uid == resource.data.invitedUserId ||
                      isAdmin());
      allow create: if isAdmin();
      allow update: if isAuthenticated() &&
                       request.auth.uid == resource.data.invitedUserId;
    }

    // Moderation logs - ONLY admins and moderators
    match /moderation_logs/{logId} {
      allow read, write: if isAdmin() ||
                            isModerator(resource.data.serverId);
    }
  }
}
```

## 📱 Implementation Phases

### Phase 1: Core Chat (Week 1-2)

- [ ] Server creation (admin only)
- [ ] Channel creation (admin only)
- [ ] Text messaging
- [ ] Real-time updates
- [ ] Basic UI

### Phase 2: Moderation (Week 3)

- [ ] Silent moderator system
- [ ] Message approval workflow
- [ ] Auto-moderation (banned words)
- [ ] Moderation logs

### Phase 3: Invitations & Permissions (Week 4)

- [ ] Invitation system
- [ ] Privileged member system
- [ ] Channel creation by privileged students
- [ ] Member management

### Phase 4: Enhanced Features (Week 5-6)

- [ ] File sharing
- [ ] Reactions
- [ ] Threads/replies
- [ ] Message search
- [ ] Notifications

### Phase 5: Advanced (Week 7+)

- [ ] Voice channels
- [ ] Video calls
- [ ] Screen sharing
- [ ] AI moderation
- [ ] Analytics dashboard

## 🎯 Next Steps

1. Review this design
2. Approve architecture
3. Start with Phase 1 implementation
4. Test with small group
5. Iterate based on feedback

Would you like me to start implementing the UI screens and backend logic?
