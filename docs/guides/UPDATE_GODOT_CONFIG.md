# ⚡ NEXT STEPS - Update Godot Configuration

## Critical Step: Update project.godot AutoLoads

The AutoLoads have moved to their new locations. You MUST update `project.godot` before opening Godot Editor.

### How to Update project.godot

1. **Open the file:**
   ```
   c:\Users\HongMingWang\Documents\learning_classroom\project.godot
   ```

2. **Find the [autoload] section**
   - Look for: `[autoload]`
   - Should be early in the file

3. **Replace these lines:**

**OLD (Current):**
```godot
[autoload]

BackendLauncher="*res://core/BackendLauncher.gd"
CloudAuthSystem="*res://core/CloudAuthSystem.gd"
UserSystem="*res://core/UserSystem.gd"
NetworkController="*res://core/NetworkController.gd"
```

**NEW (Updated):**
```godot
[autoload]

BackendLauncher="*res://scripts/managers/BackendLauncher.gd"
CloudAuthSystem="*res://scripts/systems/CloudAuthSystem.gd"
UserSystem="*res://scripts/systems/UserSystem.gd"
NetworkController="*res://scripts/systems/NetworkController.gd"
```

4. **Save the file**

---

## Step-by-Step Update Instructions

### Using VS Code or Text Editor

1. Open `project.godot` with VS Code/Text Editor
2. Press `Ctrl+F` to find
3. Search for: `BackendLauncher="*res://core/`
4. Replace all occurrences:
   - Replace: `BackendLauncher="*res://core/` 
   - With: `BackendLauncher="*res://scripts/managers/`

5. Do the same for:
   - `CloudAuthSystem="*res://core/` → `CloudAuthSystem="*res://scripts/systems/`
   - `UserSystem="*res://core/` → `UserSystem="*res://scripts/systems/`
   - `NetworkController="*res://core/` → `NetworkController="*res://scripts/systems/`

6. Save the file

---

## After Updating project.godot

1. **Open Godot Editor**
   - File → Open Project
   - Select the project folder
   - Click "Open"

2. **Check for Errors**
   - Look at the bottom right output panel
   - Should say "Godot Editor" not error messages
   - Check Project → Project Settings → AutoLoad tab
   - All 4 AutoLoads should have ✓ green checkmarks

3. **Expected Result:**
   ```
   ✅ BackendLauncher (green checkmark)
   ✅ CloudAuthSystem (green checkmark)
   ✅ UserSystem (green checkmark)
   ✅ NetworkController (green checkmark)
   ```

4. **If You See Red X:**
   - The path is wrong
   - Go back to project.godot
   - Verify the paths are exactly:
     - `res://scripts/managers/BackendLauncher.gd`
     - `res://scripts/systems/CloudAuthSystem.gd`
     - `res://scripts/systems/UserSystem.gd`
     - `res://scripts/systems/NetworkController.gd`

---

## Test the Game

After AutoLoads are fixed:

1. **Open LoginScreen Scene**
   - In FileSystem panel
   - Go to: scenes/login/LoginScreen.tscn
   - Double-click to open

2. **Click the Play Button**
   - Top right corner: "Play" button
   - Or press F5

3. **Watch the Console for:**
   ```
   🚀 BackendLauncher initializing...
   📡 Checking backend health...
   ⏳ Waiting for backend to be ready...
   ✅ Backend is now ready!
   CloudAuthSystem created and added to root
   ✓ CloudAuthSystem signals connected
   ✓ LoginScreen ready (auto-login disabled)
   ```

4. **If You See Errors:**
   - Check console messages
   - Missing resource errors? Check file locations
   - AutoLoad not found? Update project.godot again
   - File path issues? Verify scenes/ and scripts/ exist

---

## Troubleshooting Guide

### Problem: "Godot can't find BackendLauncher"
**Solution:**
- Check project.godot AutoLoad section
- Verify path is: `res://scripts/managers/BackendLauncher.gd`
- Make sure file exists at: `c:\...\learning_classroom\scripts\managers\BackendLauncher.gd`

### Problem: "Missing resource error"
**Solution:**
- Check the error message for file path
- Go to that location in FileSystem panel
- If file doesn't exist, copy it from root directory to new location

### Problem: "Scene won't load"
**Solution:**
- Check if scene file exists in new location
- Open the .tscn file in text editor
- Look for any `res://` paths
- May need to re-link references manually

### Problem: "Game won't start / plays then errors"
**Solution:**
- Check console for specific error
- Look for missing resource paths
- Check CloudAuthSystem is initialized
- Verify BackendLauncher is running

---

## Quick Verification Commands

Run these in PowerShell to verify files are in correct locations:

```powershell
# Check BackendLauncher exists
Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\scripts\managers\BackendLauncher.gd"
# Should return: True

# Check LoginScreen exists
Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\scenes\login\LoginScreen.tscn"
# Should return: True

# Check all key systems exist
Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\scripts\systems\CloudAuthSystem.gd"
# Should return: True
```

---

## File Organization Summary

### ✅ Now In scenes/
```
scenes/
├── login/LoginScreen.gd → Login UI
├── menu/main_menu.gd → Main menu
├── lobby/lobby_ui.gd → Lobby UI
├── study/study_scene.gd → Study scene
├── study_area/StudyArea.gd → Study areas
├── chat/ChatManager.gd → Chat system
└── friends/FriendsUI.gd → Friends UI
```

### ✅ Now In scripts/
```
scripts/
├── systems/CloudAuthSystem.gd → Backend auth
├── systems/UserSystem.gd → User management
├── systems/NetworkController.gd → Network sync
├── managers/BackendLauncher.gd → Auto-launch backend
├── managers/soundManager.gd → Audio
├── entities/Player.gd → Player entity
├── network/HighLevelNetwork.gd → Network code
└── utilities/diagnostic_backend.gd → Debugging
```

---

## Summary: What You Need to Do

1. ✅ **Update project.godot** AutoLoad paths
   - Replace `res://core/` with `res://scripts/systems/` or `res://scripts/managers/`
   
2. ✅ **Open Godot Editor**
   - Check AutoLoads have green checkmarks
   
3. ✅ **Test the game**
   - Run LoginScene
   - Verify no errors
   - Check backend launches

4. ✅ **Done!**
   - Your project is now cleanly organized
   - All files are in logical locations
   - Easy to navigate and maintain

---

## Expected Timeline

- **Update project.godot:** 5 minutes
- **Open Godot and check AutoLoads:** 2 minutes  
- **Run and test game:** 5-10 minutes
- **Fix any issues:** 10-30 minutes (if any)

**Total:** 30-60 minutes ⏱️

---

## Success Indicators

✅ Godot opens without errors
✅ All AutoLoads show green checkmarks
✅ LoginScreen opens without resource warnings
✅ Game runs and backend launches
✅ No file path errors in console
✅ CloudAuthSystem initializes
✅ Login screen is functional

---

## Next: Clean Up Old Files (Optional)

Once everything is working perfectly, you can delete the old files from root:

```
❌ LoginScreen_CloudBased.gd (delete)
❌ CloudAuthLoginScreen.gd (delete)
❌ low_level_UI.tscn (delete)
❌ server.log (delete)
❌ backend.log (delete)
```

But keep them for now - they're your safety backup!

---

**Start with Step 1: Update project.godot** 👆

Questions? Check REORGANIZATION_COMPLETE.md for more details.

Good luck! 🚀
