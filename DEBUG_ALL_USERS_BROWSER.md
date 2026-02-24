# Troubleshooting: Users Not Showing in Browser

## Problem
"All Users (0)" shows 0 users in the Friends Panel browser tab.

## Root Causes & Solutions

### **Issue 1: Users Not Saved to File**
**Symptom:** Brand new user account, nothing in browser
**Solution:** 
1. Create multiple user accounts to populate the system
2. Each registration should save to `user://users.cfg`
3. Check console output:
   ```
   ✓ New user account created: username
   ✓ Saved user data for: username
   ```

### **Issue 2: Data File Corruption or Missing**
**Symptom:** Users existed but now showing 0
**Solution:**
1. Navigate to `user://users.cfg` 
2. Delete the file or verify it exists
3. Re-register accounts
4. File should auto-create when saving first user

### **Issue 3: UserSystem Not Loading File on Startup**
**Symptom:** Console shows "No user data file found"
**Solution:**
1. Check console output when opening Friends Panel
2. Should see: `📂 Loading users from: user://users.cfg`
3. If not, UserSystem isn't calling `load_all_users()`
4. Click **Refresh** button to force reload

### **Issue 4: Current User Not Set**
**Symptom:** All Users tab still empty after refresh
**Solution:**
1. Make sure you're logged in with a valid username
2. Console should show: `✓ FriendsPanel ready for user: [username]`
3. If blank or "null", login is not working properly

## How to Debug

### **Step 1: Check Console Output**
When you open Friends Panel, look for:
```
✓ FriendsPanel ready for user: mmmm
=== FriendsPanel.refresh_ui() ===
DEBUG: UserSystem users after load: 5
DEBUG: User keys: ['mmmm', 'user1', 'user2', 'user3', 'user4']
DEBUG: get_all_users returned: 5 users
DEBUG: All users keys: ['mmmm', 'user1', 'user2', 'user3', 'user4']
DEBUG: Current user: mmmm
DEBUG: Current friends: []
DEBUG: User list after filtering: 4 users
✓ Updated all users list: 4 users
```

### **Step 2: Verify Users Exist**
1. Register multiple test accounts:
   - testuser1 / password123
   - testuser2 / password123
   - testuser3 / password123
2. Each should print: `✓ New user account created: testuser1`
3. Each should print: `✓ Saved user data for: testuser1`

### **Step 3: Test File Persistence**
1. Register a user
2. Close the game
3. Reopen the game
4. Login with same username
5. Open Friends Panel
6. You should now see other users in browser

## What's Happening Behind the Scenes

```
1. Login → UserSystem.login_user() called
   ↓
2. LoginScreen → Lobby.tscn loaded
   ↓
3. Click Friends button → FriendsPanel._ready()
   ↓
4. Gets UserSystem from /root/UserSystem
   ↓
5. refresh_ui() → calls load_all_users()
   ↓
6. Reads user://users.cfg file
   ↓
7. Populates users dictionary
   ↓
8. _update_all_users() displays them
```

## Quick Checklist

- [ ] Have you registered multiple user accounts?
- [ ] Did each registration show "✓ New user account created"?
- [ ] Did each show "✓ Saved user data for"?
- [ ] Are you logged in to a valid account?
- [ ] Does console show users being loaded?
- [ ] Did you click the Refresh button?
- [ ] Does `user://users.cfg` file exist?

## How to Fix If Still Not Working

### **Option 1: Force Refresh**
1. Click the **🔄 Refresh** button in Friends Panel
2. Watch console for debug output
3. Look for what's different

### **Option 2: Check File System**
1. Open file explorer
2. Navigate to your project folder
3. Find `.godot/exported/<platform>/` folder
4. Look for `user://users.cfg`
5. File should exist after first login

### **Option 3: Re-register Users**
1. Create 2-3 new test accounts
2. Make sure each registers successfully
3. Open Friends Panel
4. They should now appear in "All Users" tab

### **Option 4: Check Logs**
Look for these patterns in console:

**Good:**
```
✓ UserSystem initialized with 3 users
✓ Saved user data for: testuser1
📂 Loading users from: user://users.cfg
✓ Total users loaded: 3
```

**Bad:**
```
⚠️ No user data file found
No users found in config file
```

## Example Data Flow

**Scenario:** You're logged in as "mmmm", and 4 other users exist

```
All Users in System: [mmmm, alice, bob, charlie, david]
                         ↓
Current User: mmmm
                         ↓
Current Friends: [] (none yet)
                         ↓
Filter: Remove self (mmmm) and current friends
                         ↓
Result: [alice, bob, charlie, david]
                         ↓
Sort by points (highest first)
                         ↓
Display: 4 users in "All Users (4)" tab
```

## Expected Behavior

1. **First Time:** "All Users (0)" because only your account exists
2. **After 1 friend registers:** "All Users (1)"
3. **After 2 friends register:** "All Users (2)"
4. **After adding friend:** They disappear from browser, appear in Friends tab

## If Still Stuck

Add this to FriendsPanel._ready() to see UserSystem state:
```gdscript
print("DEBUG: UserSystem exists?", user_system != null)
print("DEBUG: UserSystem.users dict:", user_system.users)
print("DEBUG: Current user:", user_system.get_current_user())
print("DEBUG: File exists?", ResourceLoader.exists("user://users.cfg"))
```

---

**Last Updated:** February 24, 2026
**Status:** Debug features added - Check console output for detailed logs
