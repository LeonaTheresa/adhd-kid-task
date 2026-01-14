# Task Star - ADHD Helper App

A Flutter app designed for ADHD kids with Parent and Child logins. Parents can create and manage tasks, while children complete tasks to earn reward points. Features a unique back-button restriction system that encourages task completion.

## Features

### Parent Features
- Create child profiles
- Create, edit, and delete tasks
- Set task priority (Low/Medium/High)
- Approve completed tasks (points awarded only on approval)
- View child's reward points in real-time with percentage progress
- **Reset for next day** - Clear approved tasks and reset points when all tasks are done
- **Debug logging** - Console logs for troubleshooting reward points

### Child Features
- View assigned tasks with total possible points
- Mark tasks as complete (awaits parent approval)
- See current reward points with progress bar and percentage
- **Percentage-based back button unlock** - Temporarily unlock based on achievement
- **Auto-login for single child** - No profile selection needed if only one child
- Kid-friendly colorful UI with visual progress indicators
- **Timer-based unlock system** - Higher percentage = longer unlock time

### Back Button Logic
The app implements a **percentage-based unlock system**:
- **Default**: Back button is **locked**
- **Unlock**: Child can temporarily unlock by clicking "Unlock Back Button"
- **Time calculation**: Based on percentage of points earned
  - **0-10%**: 30 seconds unlock
  - **11-25%**: 60 seconds unlock
  - **26-50%**: 2 minutes unlock
  - **51-75%**: 3 minutes unlock
  - **76-100%**: 5 minutes unlock
- **Timer**: Countdown shows remaining unlock time
- **Auto-lock**: Back button locks again when timer expires

## Tech Stack
- **Flutter** - Cross-platform UI framework
- **Bloc Pattern** - State management
- **Firebase Firestore** - Real-time database
- **Equatable** - Efficient state comparison

## Setup Instructions

### 1. Install Dependencies
```bash
flutter pub get
```

### 2. Firebase Setup

#### For Android:
1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Create a new project or select existing one
3. Add an Android app
4. Download `google-services.json`
5. Place it in `android/app/` directory
6. Enable Firestore Database in Firebase Console

#### For iOS:
1. In Firebase Console, add an iOS app
2. Download `GoogleService-Info.plist`
3. Place it in `ios/Runner/` directory

#### For Web:
1. In Firebase Console, add a Web app
2. Copy the Firebase configuration
3. Create `web/firebase-config.js` with your config

### 3. Enable Firestore
1. Go to Firebase Console → Firestore Database
2. Click "Create Database"
3. Start in **test mode** (for development)
4. Set rules (for production, use proper security rules):

```
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /children/{childId} {
      allow read, write: if true;
      match /tasks/{taskId} {
        allow read, write: if true;
      }
    }
  }
}
```

### 4. Run the App
```bash
flutter run
```

## Project Structure

```
lib/
├── models/              # Data models
│   ├── task.dart
│   └── child_profile.dart
├── repositories/        # Firebase data layer
│   ├── task_repository.dart
│   └── child_repository.dart
├── blocs/              # State management
│   ├── task/
│   │   ├── task_bloc.dart
│   │   ├── task_event.dart
│   │   └── task_state.dart
│   └── child/
│       ├── child_bloc.dart
│       ├── child_event.dart
│       └── child_state.dart
└── screens/            # UI screens
    ├── role_selection_screen.dart
    ├── child_selection_screen.dart
    ├── child_dashboard_screen.dart
    ├── parent_dashboard_screen.dart
    ├── parent_task_management_screen.dart
    ├── create_child_screen.dart
    └── create_task_screen.dart
```

## How to Use

1. **First Time Setup**:
   - Launch app
   - Select "Parent"
   - Create a child profile
   - Create tasks for the child

2. **Parent Workflow**:
   - Select "Parent" → Choose child
   - Create tasks with title, description, and priority
   - Approve completed tasks to award points

3. **Child Workflow**:
   - Select "Child" → Choose your profile
   - View assigned tasks
   - Mark tasks as complete
   - Wait for parent approval to earn points

## Best Practices Applied

✅ **Clean Architecture**: Separation of concerns (UI, Business Logic, Data)  
✅ **Bloc Pattern**: Predictable state management  
✅ **Real-time Updates**: Firestore streams for instant sync  
✅ **Immutable State**: Using Equatable for efficient rebuilds  
✅ **Error Handling**: Try-catch blocks with user feedback  
✅ **Memory Management**: Proper stream disposal  

## Future Enhancements
- User authentication (Firebase Auth)
- Task scheduling and reminders
- Reward redemption system
- Progress charts and analytics
- Multiple parent accounts
- Task categories and filters

## License
MIT License
