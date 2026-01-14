# Testing Guide - Reward Points & Back Button System

## 🧪 Complete Testing Checklist

### Prerequisites
- [ ] App is running (`flutter run -d chrome`)
- [ ] Firestore is enabled in Firebase Console
- [ ] Browser console is open (F12) to see debug logs

---

## Test 1: Reward Points System

### 1.1 Create Child and Tasks
```
Steps:
1. Click "Parent"
2. Click "Add Child"
3. Enter name: "TestChild"
4. Click "Create Profile"
5. Select "TestChild"
6. Click "New Task"
7. Create task:
   - Title: "Task 1"
   - Description: "Test task"
   - Priority: Low (1 point)
8. Create another task:
   - Title: "Task 2"
   - Priority: High (3 points)

Expected Result:
✅ Two tasks created
✅ Total possible points: 4
```

### 1.2 Child Completes Tasks
```
Steps:
1. Go back to home
2. Click "Child"
3. Select "TestChild"
4. Note: Points should be 0/4 (0%)
5. Click "Mark as Done" on Task 1
6. Note: Points still 0/4 (task awaiting approval)

Expected Result:
✅ Task shows "Waiting for parent approval..."
✅ Points remain at 0
✅ Back button is locked
✅ No unlock button visible (0 points)
```

### 1.3 Parent Approves Task
```
Steps:
1. Go back to home
2. Click "Parent"
3. Select "TestChild"
4. Click "Approve" on Task 1
5. Watch console for debug messages

Expected Console Output:
🔍 DEBUG: Starting approveTask for task: [taskId]
🔍 DEBUG: Task priority: low, Points: 1
🔍 DEBUG: Task marked as approved in batch
🔍 DEBUG: Points increment added to batch: 1
✅ DEBUG: Batch committed successfully
✅ DEBUG: Current reward points after approval: 1

Expected Result:
✅ Task marked as approved
✅ Points display updates to 1
✅ Parent view shows: "1 Reward Points"
```

### 1.4 Verify Child View Updates
```
Steps:
1. Go back to home
2. Click "Child"
3. Select "TestChild"

Expected Result:
✅ Points show: 1/4
✅ Percentage shows: 25%
✅ Progress bar is 25% filled (orange color)
✅ "Unlock Back Button (25%)" button appears
✅ Back button still locked
```

### 1.5 Test Second Task Approval
```
Steps:
1. Mark Task 2 as done (3 points)
2. Go to Parent view
3. Approve Task 2
4. Check console for debug logs
5. Go to Child view

Expected Result:
✅ Points show: 4/4
✅ Percentage shows: 100%
✅ Progress bar is 100% filled (green color)
✅ Unlock button shows: "Unlock Back Button (100%)"
```

---

## Test 2: Back Button Freeze Logic

### 2.1 Test Default Locked State
```
Steps:
1. Create new child "TestChild2"
2. Create 1 task (3 points)
3. Go to Child view
4. Try to press back button

Expected Result:
✅ Back button is hidden/disabled
✅ Red message: "Back button locked by default"
✅ No unlock button (0 points earned)
```

### 2.2 Test Unlock at 10% (30 seconds)
```
Setup:
- Total points: 10 (create tasks: 3+3+2+2)
- Earned points: 1 (approve one 1-point task)

Steps:
1. Go to Child view
2. Note: 1/10 points (10%)
3. Click "Unlock Back Button (10%)"
4. Watch timer in top-right

Expected Result:
✅ Back button appears in AppBar
✅ Green badge shows: "🔓 0:30"
✅ Timer counts down: 0:29, 0:28, 0:27...
✅ Green status box: "Back button unlocked for 0:30"
✅ After 30 seconds: Back button locks again
✅ Red status box returns
```

### 2.3 Test Unlock at 50% (2 minutes)
```
Setup:
- Total points: 10
- Earned points: 5

Steps:
1. Approve tasks to reach 5 points
2. Go to Child view
3. Click "Unlock Back Button (50%)"

Expected Result:
✅ Timer shows: "🔓 2:00"
✅ Counts down for 2 minutes
✅ Can press back button during this time
✅ After 2 minutes: Locks again
```

### 2.4 Test Unlock at 100% (5 minutes)
```
Setup:
- Total points: 10
- Earned points: 10

Steps:
1. Approve all tasks
2. Go to Child view
3. Click "Unlock Back Button (100%)"

Expected Result:
✅ Timer shows: "🔓 5:00"
✅ Counts down for 5 minutes
✅ Plenty of time to navigate
```

### 2.5 Test Multiple Unlocks
```
Steps:
1. Unlock back button (50% = 2 minutes)
2. Wait 1 minute
3. Let it lock again
4. Unlock again

Expected Result:
✅ Can unlock multiple times
✅ Each unlock resets the timer
✅ Timer always starts from calculated time
```

### 2.6 Test Back Button During Lock
```
Steps:
1. Ensure back button is locked
2. Try to press back button (or use browser back)

Expected Result:
✅ Navigation blocked
✅ Red snackbar appears
✅ Message shows: "🔒 Back button is locked! Complete tasks to unlock."
✅ Shows current progress: "Current progress: 50% (5/10 points)"
```

---

## Test 3: Real-Time Updates

### 3.1 Test Parent-Child Sync
```
Steps:
1. Open app in two browser tabs
2. Tab 1: Parent view
3. Tab 2: Child view
4. In Tab 1: Approve a task
5. Watch Tab 2

Expected Result:
✅ Tab 2 updates immediately
✅ Points increase in real-time
✅ Progress bar updates
✅ Percentage updates
✅ No manual refresh needed
```

### 3.2 Test Firestore Persistence
```
Steps:
1. Approve tasks to earn 5 points
2. Close the app
3. Reopen the app
4. Go to Child view

Expected Result:
✅ Points are still 5
✅ Progress bar shows correct percentage
✅ Approved tasks remain approved
✅ Data persisted in Firestore
```

---

## Test 4: Reset for Next Day

### 4.1 Test Reset Functionality
```
Steps:
1. Complete and approve all tasks
2. Go to Parent view
3. Note: Green celebration message
4. Click refresh icon (🔄)
5. Confirm reset

Expected Result:
✅ Points reset to 0
✅ Approved tasks deleted
✅ Child view shows 0/0 points
✅ Back button locked again
✅ Ready for new tasks
```

---

## Test 5: Edge Cases

### 5.1 Test with 0 Tasks
```
Steps:
1. Create child with no tasks
2. Go to Child view

Expected Result:
✅ Shows: 0/0 points
✅ Percentage: 0%
✅ No unlock button
✅ Back button locked
✅ Message: "No tasks yet"
```

### 5.2 Test with All Tasks Incomplete
```
Steps:
1. Create 5 tasks
2. Don't complete any
3. Go to Child view

Expected Result:
✅ Shows: 0/15 points (example)
✅ Percentage: 0%
✅ No unlock button
✅ All tasks show "Mark as Done" button
```

### 5.3 Test Rapid Approvals
```
Steps:
1. Create 5 tasks
2. Complete all as child
3. As parent, approve all rapidly

Expected Result:
✅ Points update correctly for each
✅ No race conditions
✅ Final total is correct
✅ Debug logs show each approval
```

---

## Test 6: UI/UX Validation

### 6.1 Visual Indicators
```
Check:
- [ ] Progress bar color changes with percentage
- [ ] Lock/unlock icons are clear
- [ ] Timer is visible and readable
- [ ] Buttons are appropriately sized
- [ ] Colors are kid-friendly
- [ ] Text is large enough
```

### 6.2 Responsiveness
```
Test on:
- [ ] Desktop browser (Chrome)
- [ ] Mobile browser
- [ ] Different screen sizes
- [ ] Tablet view
```

---

## Test 7: Firebase Console Verification

### 7.1 Check Data Structure
```
Steps:
1. Open Firebase Console
2. Go to Firestore Database
3. Navigate to: children/{childId}

Expected Structure:
children/
  {childId}/
    - name: "TestChild"
    - rewardPoints: 5
    
    tasks/
      {taskId}/
        - title: "Task 1"
        - priority: "low"
        - isCompleted: true
        - isApproved: true
        - createdAt: [timestamp]
```

### 7.2 Verify Points Update
```
Steps:
1. Note current rewardPoints in Firestore
2. Approve a task (3 points)
3. Refresh Firestore view

Expected Result:
✅ rewardPoints increased by 3
✅ Task isApproved changed to true
✅ Timestamp is correct
```

---

## Test 8: Error Handling

### 8.1 Test Network Failure
```
Steps:
1. Disconnect internet
2. Try to approve task
3. Reconnect internet

Expected Result:
✅ Error message shown
✅ Operation retries when online
✅ Data syncs correctly
```

### 8.2 Test Invalid Data
```
Steps:
1. Manually edit Firestore data
2. Set rewardPoints to negative
3. Reload app

Expected Result:
✅ App handles gracefully
✅ Shows 0 or error message
✅ Doesn't crash
```

---

## Debug Checklist

### Console Messages to Look For:

**Successful Approval:**
```
🔍 DEBUG: Starting approveTask for task: abc123
🔍 DEBUG: Task priority: high, Points: 3
🔍 DEBUG: Task marked as approved in batch
🔍 DEBUG: Points increment added to batch: 3
✅ DEBUG: Batch committed successfully
✅ DEBUG: Current reward points after approval: 8
```

**Errors:**
```
❌ DEBUG: Error in approveTask: [error message]
```

### Common Issues:

| Issue | Possible Cause | Solution |
|-------|---------------|----------|
| Points not updating | Firestore rules | Check test mode enabled |
| Timer not working | State not updating | Check setState calls |
| Back button always locked | Points not syncing | Check Firebase connection |
| Debug logs not showing | Console not open | Open browser DevTools (F12) |

---

## Performance Testing

### Load Test:
```
1. Create 20 tasks
2. Complete all
3. Approve all rapidly
4. Check performance

Expected:
✅ No lag
✅ Smooth animations
✅ Quick updates
```

---

## Success Criteria

All tests pass when:
- ✅ Points update only after parent approval
- ✅ Back button is locked by default
- ✅ Unlock time scales with percentage
- ✅ Timer counts down correctly
- ✅ Real-time sync works
- ✅ Reset functionality works
- ✅ Debug logs are clear
- ✅ UI is responsive
- ✅ No crashes or errors

---

## Reporting Issues

If tests fail, report:
1. Which test failed
2. Expected vs actual result
3. Console error messages
4. Firestore data state
5. Steps to reproduce

---

**Happy Testing! 🧪**
