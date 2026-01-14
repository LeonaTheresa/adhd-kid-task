# Quick Reference Card

## 🎯 Key Points

### Points System
- ✅ Points awarded **ONLY** when parent approves
- ❌ Child marking complete does NOT award points
- 🔄 Points reset to 0 when parent resets for next day

### Priority Points
| Priority | Points |
|----------|--------|
| Low      | 1      |
| Medium   | 2      |
| High     | 3      |

---

## 🔄 Daily Workflow

### Morning (Parent):
1. Create tasks for the day
2. Set appropriate priorities

### During Day (Child):
1. View tasks
2. Complete tasks
3. Mark as done

### Evening (Parent):
1. Review completed tasks
2. Approve tasks → Points awarded
3. When all done → Reset for tomorrow

---

## 🎮 How to Use

### Parent Actions:
- **Add Child**: Green button on parent dashboard
- **Create Task**: Green "New Task" button
- **Approve Task**: Green "Approve" button on completed tasks
- **Delete Task**: Red trash icon
- **Reset**: Refresh icon (appears when all tasks approved)

### Child Actions:
- **View Tasks**: Select your profile
- **Complete Task**: Green "Mark as Done" button
- **Check Points**: Top of screen

---

## 🔒 Back Button Rules

| Points | Restriction |
|--------|-------------|
| 0-5    | Must complete ALL tasks |
| 6-15   | Can go back if < 3 incomplete |
| 16+    | Can go back if < 5 incomplete |

---

## 🚨 Troubleshooting

### Blank Screen?
```bash
Press 'R' in terminal (hot restart)
```

### Points not updating?
- Check if parent approved (not just completed)
- Check Firebase Console for data

### Tasks not showing?
- Verify Firestore is enabled
- Check internet connection
- Check browser console (F12)

---

## 📱 Run Commands

```bash
# Web
flutter run -d chrome

# Android
flutter run -d android

# Clean and rebuild
flutter clean && flutter pub get && flutter run
```

---

## 🔗 Important Links

- Firebase Console: https://console.firebase.google.com/project/task-star-adhd
- Firestore Database: https://console.firebase.google.com/project/task-star-adhd/firestore

---

## 📋 Checklist Before First Use

- [ ] Firebase project created
- [ ] Firestore database enabled
- [ ] Firestore rules set to test mode
- [ ] `google-services.json` in `android/app/`
- [ ] `flutter pub get` completed
- [ ] App running without errors

---

## 🎉 Success Indicators

You know it's working when:
- ✅ Can create child profiles
- ✅ Can create tasks
- ✅ Child can mark tasks complete
- ✅ Parent can approve tasks
- ✅ Points increase after approval
- ✅ Reset button appears when all done
- ✅ Back button restriction works

---

## 💡 Pro Tips

1. **Start small**: Create 2-3 tasks first
2. **Use priorities wisely**: High priority for important tasks
3. **Reset daily**: Keep it fresh and motivating
4. **Celebrate wins**: Use the celebration messages
5. **Be consistent**: Daily routine works best

---

## 🆘 Need Help?

Check these files:
- `HOW_TO_RUN.md` - Detailed setup
- `FIREBASE_SETUP.md` - Firebase configuration
- `RESET_FEATURE.md` - Reset functionality
- `FEATURE_SUMMARY.md` - Complete feature list

---

**Remember**: Points are only awarded when parents approve! 🌟
