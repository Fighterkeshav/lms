# Deploy Chat System - Complete Guide

## 🚨 Issue: Channels Disappearing After Restart

### Root Causes:

1. Firestore indexes not deployed
2. Firestore security rules not deployed
3. Existing channels missing `createdAt` field
4. Query failing silently

## ✅ Solution Steps

### Step 1: Deploy Firestore Indexes

**File**: `firestore.indexes.json`

```bash
# From project root
firebase deploy --only firestore:indexes
```

**Wait Time**: 5-10 minutes for indexes to build

**Verify**:

- Go to Firebase Console → Firestore → Indexes
- Check if indexes are "Enabled" (not "Building")

### Step 2: Deploy Firestore Rules

**File**: `firestore.rules`

```bash
# From project root
firebase deploy --only firestore:rules
```

**Verify**:

- Go to Firebase Console → Firestore → Rules
- Check if rules are updated

### Step 3: Fix Existing Channels

Run this script in Firebase Console (Firestore → Query):

```javascript
// Get all channels
const channels = await db.collection("channels").get();

for (const channel of channels.docs) {
  const data = channel.data();

  // Fix missing createdAt
  if (!data.createdAt) {
    await channel.ref.update({
      createdAt: firebase.firestore.FieldValue.serverTimestamp(),
    });
    console.log(`Fixed channel: ${channel.id}`);
  }

  // Ensure members array exists
  if (!data.members || data.members.length === 0) {
    // Get server members
    const server = await db.collection("servers").doc(data.serverId).get();
    if (server.exists) {
      await channel.ref.update({
        members: server.data().members || [],
      });
      console.log(`Added members to channel: ${channel.id}`);
    }
  }
}

console.log("All channels fixed!");
```

### Step 4: Hot Restart App

```bash
# Stop the app completely
# Then restart
flutter run
```

**Important**: Hot reload won't work, you need a full restart!

## 📋 Deployment Checklist

- [ ] Deploy Firestore indexes (`firebase deploy --only firestore:indexes`)
- [ ] Wait for indexes to finish building (5-10 min)
- [ ] Deploy Firestore rules (`firebase deploy --only firestore:rules`)
- [ ] Run fix script for existing channels
- [ ] Hot restart the app (not hot reload!)
- [ ] Test: Create a channel
- [ ] Test: Restart app
- [ ] Test: Channel still visible ✅

## 🔍 Verification Tests

### Test 1: Create and Persist Channel

```
1. Login as admin
2. Create channel "test-channel"
3. Send a message
4. Hot restart app
5. ✅ Channel should still be visible
6. ✅ Message should still be there
```

### Test 2: Member Access

```
1. Login as admin
2. Add student to server
3. Logout, login as student
4. ✅ Should see server
5. ✅ Should see all channels
```

### Test 3: Query Performance

```
1. Create 10 channels
2. Check console logs
3. ✅ Should see "Loaded 10 channels"
4. ✅ No "Firestore index not found" errors
```

## 🐛 Troubleshooting

### Channels Still Disappearing?

**Check Console Logs**:

```
Loading channels for server: abc123
Firestore index not found, using fallback query
Loaded 0 channels
```

**If you see "index not found"**:
→ Indexes not deployed or still building
→ Wait 10 minutes and try again

**If you see "Loaded 0 channels"**:
→ Channels might not have correct `serverId`
→ Run the fix script above

### Permission Denied Errors?

**Check Firestore Rules**:

```
Error loading channels: [cloud_firestore/permission-denied]
```

→ Deploy rules: `firebase deploy --only firestore:rules`
→ Ensure user is in channel.members array

### Channels Visible But Empty?

**Check Messages**:

- Messages might have different issue
- Check message query in repository
- Verify message.channelId matches channel.id

## 📊 Expected Console Output

### Successful Load:

```
Loading channels for server: abc123
Loaded 3 channels
```

### With Fallback (Temporary):

```
Loading channels for server: abc123
Firestore index not found, using fallback query: ...
Loaded 3 channels
```

### Error:

```
Loading channels for server: abc123
Error loading channels: [error message]
Loaded 0 channels
```

## 🚀 Production Deployment

### Before Going Live:

1. **Test Thoroughly**:

   - Create 20+ channels
   - Add 10+ members
   - Restart app multiple times
   - Test on different devices

2. **Monitor Firestore**:

   - Check read/write counts
   - Monitor query performance
   - Watch for errors

3. **Backup Data**:

   ```bash
   gcloud firestore export gs://[BUCKET_NAME]
   ```

4. **Deploy in Order**:
   - Indexes first
   - Wait for completion
   - Rules second
   - Fix existing data
   - Deploy app

## 📝 Firebase Commands Reference

```bash
# Login to Firebase
firebase login

# Initialize (if not done)
firebase init firestore

# Deploy indexes only
firebase deploy --only firestore:indexes

# Deploy rules only
firebase deploy --only firestore:rules

# Deploy both
firebase deploy --only firestore

# Check deployment status
firebase deploy:list
```

## ⚠️ Important Notes

### Index Building Time:

- Small dataset (< 100 docs): 2-5 minutes
- Medium dataset (100-1000 docs): 5-10 minutes
- Large dataset (> 1000 docs): 10-30 minutes

### During Index Building:

- Fallback query will be used
- Performance might be slower
- No data loss
- App still works

### After Index Complete:

- Queries use index
- Much faster performance
- No more fallback messages

## ✅ Success Indicators

You'll know it's working when:

- ✅ No "index not found" in console
- ✅ Channels persist after restart
- ✅ Members can see channels
- ✅ Fast query performance
- ✅ No permission errors

## 🎉 Final Check

Run this complete test:

1. Deploy indexes and rules
2. Wait 10 minutes
3. Create 3 channels
4. Add 2 members
5. Send messages in each channel
6. Close app completely
7. Restart app
8. ✅ All 3 channels visible
9. ✅ All messages visible
10. ✅ Both members can see everything

**If all checks pass**: Production Ready! 🚀

## 📞 Support

If issues persist:

1. Check Firebase Console for errors
2. Review Firestore logs
3. Verify all deployment steps completed
4. Check app console logs
5. Ensure hot restart (not hot reload)

---

**Status**: Follow these steps and channels will persist! ✅
