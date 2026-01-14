# Firebase Setup Guide

## Step-by-Step Firebase Configuration

### 1. Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Click "Add project"
3. Enter project name: `task-star-adhd` (or your choice)
4. Disable Google Analytics (optional for this app)
5. Click "Create project"

### 2. Add Android App

1. In Firebase Console, click the Android icon
2. **Android package name**: `com.example.adhd` (must match `android/app/build.gradle`)
3. Click "Register app"
4. Download `google-services.json`
5. Place file in: `android/app/google-services.json`
6. Click "Next" through the remaining steps

### 3. Add iOS App (if targeting iOS)

1. Click the iOS icon in Firebase Console
2. **iOS bundle ID**: Get from `ios/Runner.xcodeproj/project.pbxproj` (search for PRODUCT_BUNDLE_IDENTIFIER)
3. Download `GoogleService-Info.plist`
4. Open Xcode: `open ios/Runner.xcworkspace`
5. Drag `GoogleService-Info.plist` into `Runner` folder in Xcode
6. Ensure "Copy items if needed" is checked

### 4. Enable Firestore Database

1. In Firebase Console, go to "Firestore Database"
2. Click "Create database"
3. Select location (choose closest to your users)
4. Start in **test mode** (allows read/write for 30 days)
5. Click "Enable"

### 5. Set Firestore Security Rules

For development, use these rules (in Firestore → Rules tab):

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    // Allow all reads and writes (DEVELOPMENT ONLY)
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

**For production**, use these secure rules:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /children/{childId} {
      allow read: if true;
      allow write: if true; // Add authentication later
      
      match /tasks/{taskId} {
        allow read: if true;
        allow write: if true; // Add authentication later
      }
    }
  }
}
```

### 6. Verify Setup

Run this command to check for issues:
```bash
flutter doctor
```

Then run the app:
```bash
flutter run
```

### 7. Test Firebase Connection

1. Launch the app
2. Go to Parent → Add Child
3. Create a child profile
4. Check Firebase Console → Firestore Database
5. You should see a new `children` collection

## Troubleshooting

### Android Issues

**Error: "google-services.json not found"**
- Ensure file is in `android/app/` directory
- Check `android/app/build.gradle` has: `apply plugin: 'com.google.gms.google-services'`

**Error: "Multidex error"**
- Add to `android/app/build.gradle`:
  ```gradle
  defaultConfig {
      multiDexEnabled true
  }
  ```

### iOS Issues

**Error: "GoogleService-Info.plist not found"**
- Open Xcode and verify file is in Runner target
- Clean build: `flutter clean && flutter pub get`

### Firestore Issues

**Error: "PERMISSION_DENIED"**
- Check Firestore rules allow read/write
- Verify you're in test mode or rules are correct

**Data not syncing**
- Check internet connection
- Verify Firebase initialization in `main.dart`
- Check Firebase Console for project status

## Next Steps

Once Firebase is working:
1. Test creating child profiles
2. Test creating tasks
3. Test marking tasks complete
4. Test approving tasks and point awards
5. Test back button restriction logic

## Security Notes

⚠️ **Important**: The current setup uses test mode (no authentication). For production:
1. Implement Firebase Authentication
2. Update Firestore security rules
3. Add user-specific data access controls
4. Enable App Check for additional security
