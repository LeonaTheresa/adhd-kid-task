# Quick Start Guide

## Current Status
✅ Firebase configuration added  
✅ Provider/Bloc context issues fixed  
✅ Web support enabled  

## To Run the App

### 1. Hot Restart (if app is already running)
Press `R` (capital R) in the terminal where Flutter is running, or:
```bash
# Stop the current app (Ctrl+C) and run:
flutter run -d chrome
```

### 2. First Time Setup
If this is your first time running:

1. **Enable Firestore in Firebase Console**:
   - Go to https://console.firebase.google.com/project/task-star-adhd
   - Click "Firestore Database" in the left menu
   - Click "Create database"
   - Choose "Start in test mode"
   - Select a location (closest to you)
   - Click "Enable"

2. **Set Firestore Rules** (in Firebase Console → Firestore → Rules):
```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

3. **Run the app**:
```bash
flutter run -d chrome
```

## Testing the App

### Test Flow:
1. **Select "Parent"**
2. **Click "Add Child"** → Create a child profile (e.g., "Alex")
3. **Select the child** from the list
4. **Click "New Task"** → Create a task:
   - Title: "Clean your room"
   - Description: "Put toys away and make bed"
   - Priority: High (3 points)
5. **Go back** to home → Select "Child"
6. **Select the child profile** (Alex)
7. **Mark the task as complete**
8. **Go back** to Parent view
9. **Approve the task** → Child gets 3 points!

### Test Back Button Restriction:
1. As Child, try to press back button with incomplete tasks
2. With 0-5 points: Back button is locked until all tasks are done
3. Complete tasks to earn more points
4. With more points, back button unlocks sooner

## Troubleshooting

### Blank Screen
- Check browser console (F12) for errors
- Ensure Firestore is enabled in Firebase Console
- Do a hot restart: Press `R` in terminal

### "Permission Denied" Error
- Check Firestore rules allow read/write
- Make sure you're in test mode

### "Provider not found" Error
- Do a hot restart (not hot reload)
- Press `R` (capital R) in the terminal

## Platform Support

Currently configured for:
- ✅ Web (Chrome)
- ✅ Android (with google-services.json)
- ⚠️ iOS (needs GoogleService-Info.plist)
- ⚠️ macOS (needs GoogleService-Info.plist)

## Next Steps

Once the app is working:
1. Test creating multiple children
2. Test creating tasks with different priorities
3. Test the reward point system
4. Test back button restriction logic
5. Add authentication (optional)
