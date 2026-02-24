# Quick Diagnostic - Users Not Showing in Browser

## Immediate Action Items

### Step 1: Run the Debug Command
In the console, paste this (when FriendsPanel is open):

```gdscript
UserSystem.debug_print_file_contents()
```

This will show:
- ✅ If the file exists
- ✅ What sections are in the file
- ✅ What users are actually stored
- ✅ Raw data contents

### Step 2: Check Console Output When Opening Friends Panel
Look for these messages:

**Good Signs:**
```
✓ FriendsPanel ready for user: mmmm
=== FriendsPanel.refresh_ui() ===
📂 Loading users from: user://users.cfg
📂 Found 3 keys in section: users
DEBUG: UserSystem users after load: 3
DEBUG: User keys: ['mmmm', 'user1', 'user2']
```

**Bad Signs:**
```
⚠️ No user data file found
⚠️ No users found in config file
DEBUG: UserSystem users after load: 0
```

### Step 3: Check If File Exists at All
The file should be at: `user://users.cfg`

In Windows, this translates to:
```
C:\Users\[YourUsername]\AppData\Local\Godot\app_userdata\[ProjectName]\users.cfg
```

Or check by running in Godot console:
```gdscript
print(ProjectSettings.globalize_path("user://users.cfg"))
```

## Most Common Causes

### 1. **File Never Created**
- ✗ No users have been registered yet
- ✗ Registration succeeded but save failed
- **Fix:** Register a new account and watch console for "✓ Saved user data for"

### 2. **File Path Wrong**
- ✗ ConfigFile saving to wrong location
- ✗ Loading from different location
- **Fix:** Check console output - it prints the path

### 3. **Data Format Changed**
- ✗ Old file format from before var_to_str() changes
- ✗ Corrupted file
- **Fix:** Delete users.cfg and re-register accounts

### 4. **Users Dictionary Never Populated**
- ✗ load_all_users() called but didn't find users
- ✗ File is empty or missing section
- **Fix:** Call `UserSystem.debug_print_file_contents()` to see raw file

## Step-by-Step Fix Process

### Option A: Start Fresh
1. **Delete the file:**
   ```
   Delete: user://users.cfg
   ```
2. **Register 3 new test users:**
   - testuser1 / password123
   - testuser2 / password123  
   - testuser3 / password123
3. **Each should show:**
   ```
   ✓ New user account created: testuser1
   ✓ Saved user data for: testuser1
   ```
4. **Open Friends Panel**
5. **Go to "All Users" tab**
6. **You should now see 2-3 users (excluding yourself)**

### Option B: Debug the File
1. **Open Friends Panel**
2. **Check console - note any error messages**
3. **Run command:** `UserSystem.debug_print_file_contents()`
4. **Post the output - it will show exactly what's wrong**

### Option C: Verify Login Works
1. **Make sure current_user is set:**
   ```gdscript
   print("Current user:", UserSystem.get_current_user())
   ```
2. **Should print your username, not empty**
3. **If empty, login didn't work properly**

## Testing Workflow

```
1. Login with "mmmm"
   └─ Check: current_user = "mmmm"

2. Click Friends button
   └─ Should see: "✓ FriendsPanel ready for user: mmmm"

3. Check console for load messages
   └─ Should see: "📂 Loading users from:"

4. Go to All Users tab
   └─ Should see: "All Users (0)" or more

5. If still 0:
   └─ Register test accounts with different username
   └─ Each registration should save user
   └─ Then refresh Friends panel
```

## What Should Happen

### After First User Registers
- File `user://users.cfg` is created
- Contains entry for that user

### After Second User Registers
- File updated with new user
- Now first user will see "All Users (1)" in browser

### After Both Login
- First user logs in → sees "All Users (1)"
- Opens Friends → tab shows the other user
- Can send friend request → request goes to second user

## If Still Not Working

**Check These Files:**
1. `UserSystem.gd` - Is load_all_users() being called?
2. `FriendsPanel.gd` - Is _update_all_users() being called?
3. ConfigFile - Is file being created?

**Run These Commands:**
```gdscript
# Check if file exists
print(ResourceLoader.exists("user://users.cfg"))

# Check file path
print(ProjectSettings.globalize_path("user://users.cfg"))

# Check what's in memory
print("Users in memory:", UserSystem.users.size())
print("User keys:", UserSystem.users.keys())

# Check raw file
UserSystem.debug_print_file_contents()
```

## Expected Console Output (Working)

```
✓ UserSystem initialized with 0 users
✓ New user account created: mmmm
✓ Saved user data for: mmmm
✓ UserSystem initialized with 1 users
✓ New user account created: testuser1
✓ Saved user data for: testuser1
✓ FriendsPanel ready for user: mmmm
=== FriendsPanel.refresh_ui() ===
DEBUG: UserSystem users after load: 2
DEBUG: User keys: ['mmmm', 'testuser1']
DEBUG: get_all_users returned: 2 users
DEBUG: All users keys: ['mmmm', 'testuser1']
DEBUG: Current user: mmmm
DEBUG: Current friends: []
DEBUG: User list after filtering: 1 users
All Users (1)
```

---

**Test Now:** Register 2-3 users, then check Friends Panel All Users tab!
