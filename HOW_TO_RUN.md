# How to Run the App - Step by Step

## ✅ All Issues Fixed!

The following issues have been resolved:
1. ✅ Firebase initialization error
2. ✅ Provider not found error  
3. ✅ Blank screen issue
4. ✅ Android configuration

---

## 🚀 Run the App Now

### If the app is currently running:

**Option 1: Hot Restart (Recommended)**
```
Press 'R' (capital R) in the terminal where Flutter is running
```

**Option 2: Stop and Restart**
```bash
# Press Ctrl+C to stop
# Then run:
flutter run -d chrome
```

### If starting fresh:

```bash
flutter clean
flutter pub get
flutter run -d chrome
```

---

## 📋 Before First Use - Enable Firestore

**IMPORTANT**: You must enable Firestore in Firebase Console:

1. Go to: https://console.firebase.google.com/project/task-star-adhd/firestore
2. Click **"Create database"**
3. Select **"Start in test mode"**
4. Choose your location (e.g., us-central)
5. Click **"Enable"**

### Set Firestore Rules:
In Firebase Console → Firestore → Rules tab, paste this:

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

Click **"Publish"**

---

## 🎮 Test the App

### 1. Create a Child Profile
- Click **"Parent"**
- Click **"Add Child"** (green button)
- Enter name: "Alex"
- Click **"Create Profile"**

### 2. Create Tasks
- Select **"Alex"** from the list
- Click **"New Task"** (green button)
- Fill in:
  - Title: "Clean your room"
  - Description: "Put toys away and make bed"
  - Priority: **High** (3 points)
- Click **"Create Task"**
- Create 2-3 more tasks with different priorities

### 3. Complete Tasks (Child View)
- Go back to home
- Click **"Child"**
- Select **"Alex"**
- Click **"Mark as Done"** on a task
- Notice: Task shows "Waiting for parent approval..."

### 4. Approve Tasks (Parent View)
- Go back to home
- Click **"Parent"**
- Select **"Alex"**
- Click **"Approve"** on completed tasks
- Watch the points increase! 🎉

### 5. Reset for Next Day
- After all tasks are approved, you'll see:
  - Green celebration message: "🎉 All tasks completed!"
  - Refresh icon (🔄) in the top right
- Click the **refresh icon**
- Confirm reset
- Points reset to 0, approved tasks cleared
- Ready for tomorrow! 🌟

### 6. Test Back Button Restriction
- Go to Child view with incomplete tasks
- Try pressing the back button
- With 0-5 points: Back button is locked
- Complete more tasks to earn points
- With more points, back button unlocks

---

## 🔍 Verify Everything Works

### Check Firebase Console:
1. Go to Firestore Database
2. You should see:
   - `children` collection
   - Inside: child documents with `name` and `rewardPoints`
   - Inside each child: `tasks` subcollection

### Check the App:
- ✅ Parent can create children
- ✅ Parent can create tasks
- ✅ Child can see tasks
- ✅ Child can mark tasks complete
- ✅ Parent can approve tasks
- ✅ Points update only after approval
- ✅ Points update in real-time
- ✅ Reset for next day works
- ✅ Back button restriction works

---

## 🐛 Troubleshooting

### Still seeing blank screen?
1. Check browser console (F12) for errors
2. Verify Firestore is enabled in Firebase Console
3. Do a **hot restart** (press `R`)
4. Try: `flutter clean && flutter pub get && flutter run`

### "Permission Denied" error?
- Check Firestore rules allow read/write
- Make sure you published the rules

### Tasks not showing up?
- Check Firebase Console → Firestore to see if data is being saved
- Check browser console for errors
- Verify internet connection

### App crashes on startup?
- Check that `firebase_options.dart` exists
- Verify `google-services.json` is in `android/app/`
- Try: `flutter clean && flutter pub get`

---

## 📱 Run on Android

```bash
# Connect Android device or start emulator
flutter run -d android
```

Make sure:
- ✅ `google-services.json` is in `android/app/`
- ✅ Google Services plugin is configured (already done)
- ✅ minSdk is 21 or higher (already set)

---

## 🌐 Run on Other Platforms

### iOS (requires additional setup):
1. Add iOS app in Firebase Console
2. Download `GoogleService-Info.plist`
3. Add to `ios/Runner/` in Xcode
4. Run: `flutter run -d ios`

### Windows/Linux:
Not configured yet. Web and Android/iOS are recommended.

---

## 📚 Documentation

- `README.md` - Project overview and features
- `FIREBASE_SETUP.md` - Detailed Firebase setup guide
- `FIXES_APPLIED.md` - Technical details of fixes
- `QUICK_START.md` - Quick reference guide

---

## 🎉 Success!

If you can:
1. ✅ Create a child profile
2. ✅ Create tasks
3. ✅ Mark tasks complete
4. ✅ Approve tasks and see points increase
5. ✅ Experience back button restriction

**Congratulations! Your ADHD Helper app is working!** 🎊

---

## 💡 Tips

- **Real-time sync**: Changes appear instantly on all devices
- **Offline support**: Firestore caches data for offline use
- **Back button logic**: Encourages task completion
- **Priority system**: Higher priority = more points
- **Kid-friendly UI**: Colorful and easy to use

---

## 🔐 Security Note

⚠️ Currently using **test mode** (no authentication). For production:
1. Implement Firebase Authentication
2. Update Firestore security rules
3. Add user-specific data access controls

---

## 🚀 Next Steps

Once everything works, consider adding:
- Task scheduling and reminders
- Reward redemption system
- Progress charts and analytics
- Multiple parent accounts
- Task categories and filters
- Photo attachments for tasks
- Voice commands for accessibility

Enjoy your ADHD Helper app! 🌟
