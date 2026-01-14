# Reset for Next Day Feature

## Overview

The app now includes a **"Reset for Next Day"** feature that allows parents to reset reward points and clear completed tasks after all tasks are done and approved.

---

## How It Works

### 1. Points Are Only Awarded on Approval ✅

- **Child marks task complete** → Task shows "Waiting for parent approval..." (NO points yet)
- **Parent approves task** → Points are added to child's total
- Points accumulate as more tasks are approved

### 2. Reset When All Tasks Are Done 🔄

When **all tasks are completed and approved**:

1. A **refresh icon** (🔄) appears in the parent's task management screen (top right)
2. Parent clicks the refresh icon
3. A confirmation dialog appears explaining what will happen:
   - Reset reward points to 0
   - Delete all approved tasks
   - Start fresh for tomorrow

4. Parent confirms → Everything resets for the next day!

---

## Visual Indicators

### Parent View:
- **Normal state**: Yellow/amber points display
- **All tasks approved**: Green celebration display with "🎉 All tasks completed!"
- **Reset button**: Only appears when all tasks are approved

### Child View:
- Shows current reward points
- Displays pending, completed, and approved tasks
- Back button restriction based on points and incomplete tasks

---

## Example Workflow

### Day 1:
1. **Morning**: Parent creates 5 tasks for the child
2. **Afternoon**: Child completes 3 tasks (points still at 0)
3. **Evening**: Parent approves 3 tasks → Child has 6 points
4. **Next day**: Child completes remaining 2 tasks
5. **Parent approves** → Child has 10 points total
6. **All tasks approved** → Green celebration message appears
7. **Parent clicks reset** → Points reset to 0, tasks cleared
8. **Ready for Day 2!**

---

## Benefits

✅ **Clear daily goals**: Each day starts fresh  
✅ **Motivation**: Children work towards completing all tasks  
✅ **Parent control**: Parents decide when to reset  
✅ **No clutter**: Approved tasks are automatically removed  
✅ **Points only on approval**: Ensures parent oversight  

---

## Technical Details

### What Happens During Reset:

1. **Reward points** → Set to 0
2. **Approved tasks** → Deleted from database
3. **Incomplete tasks** → Remain (if any)
4. **Child profile** → Preserved with reset points

### Database Operations:

```dart
// Atomic batch operation ensures consistency
- Update child.rewardPoints = 0
- Delete all tasks where isApproved = true
- Commit both operations together
```

---

## Optional: Automatic Reset

If you want automatic daily reset at midnight, you can:

1. Use **Firebase Cloud Functions** with scheduled triggers
2. Add a **cron job** to reset all children at a specific time
3. Implement **local notifications** to remind parents to reset

---

## Customization Ideas

### Alternative Reset Options:

1. **Weekly reset**: Reset every Sunday instead of daily
2. **Points bank**: Save points before reset (lifetime total)
3. **Reward tiers**: Different rewards at 10, 20, 30 points
4. **Archive tasks**: Move to history instead of deleting
5. **Partial reset**: Keep some points as "savings"

---

## Testing the Feature

1. Create a child profile
2. Create 2-3 tasks
3. As child, mark all tasks complete
4. As parent, approve all tasks
5. Notice the green celebration message
6. Click the refresh icon (top right)
7. Confirm reset
8. Verify points are 0 and tasks are cleared

---

## Important Notes

⚠️ **Reset is permanent**: Deleted tasks cannot be recovered  
⚠️ **Parent only**: Only parents can reset (not accessible to children)  
⚠️ **All tasks must be approved**: Reset button only appears when all tasks are done  

---

## Future Enhancements

Consider adding:
- Task history/archive
- Points redemption system
- Weekly/monthly reports
- Streak tracking (consecutive days)
- Bonus points for early completion
