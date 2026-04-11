# Step-by-Step Cleanup Implementation Guide

## ⚠️ IMPORTANT: Backup First!

Before moving any files, commit your current work to git:

```bash
git add -A
git commit -m "Backup before structure cleanup"
```

## Phase 1: Delete Outdated Files ✂️

These files should be deleted first (they're duplicates or no longer needed):

### Delete Old Login Variants
```
❌ LoginScreen_CloudBased.gd (1st generation, old)
❌ CloudAuthLoginScreen.gd (1st generation, old)
```

### Delete Old Network Files
```
❌ low_level_UI.tscn (old UI)
❌ NetworkController.gd.backup (backup copy)
```

### Delete Build Artifacts
```
❌ Lobby.tscn*.tmp (temp file)
❌ server.log (runtime log)
❌ backend.log (runtime log)
```

### Delete System Files
```
❌ test-backend.ps1 (shouldn't be in project)
❌ query-db.ps1 (shouldn't be in project)
❌ check-database.ps1 (shouldn't be in project)
```

**Status After Phase 1:** Core project files cleaned up

---

## Phase 2: Move Scene Files 🎬

Open Godot Editor and use the FileSystem panel. For each file, right-click and select "Move..." or drag to the target folder.

### Login System
```
1. Right-click LoginScreen.gd
2. Move to: res://scenes/login/LoginScreen.gd

3. Right-click LoginScreen.tscn
4. Move to: res://scenes/login/LoginScreen.tscn
```
✅ *Godot will auto-update the reference in .tscn*

### Menu System
```
1. main_menu.gd → res://scenes/menu/main_menu.gd
2. main_menu.tscn → res://scenes/menu/main_menu.tscn
```

### Lobby System
```
1. Lobby.tscn → res://scenes/lobby/Lobby.tscn
2. lobby_ui.gd → res://scenes/lobby/lobby_ui.gd
```

### Study Scene
```
1. study_scene.gd → res://scenes/study/study_scene.gd
2. StudyScene/StudyScene.tscn → res://scenes/study/StudyScene.tscn
   (Note: This removes the StudyScene folder)
```

### Study Area System
```
1. StudyArea.gd → res://scenes/study_area/StudyArea.gd
2. StudyAreaManager.gd → res://scenes/study_area/StudyAreaManager.gd
3. room.tscn → res://scenes/study_area/room.tscn
4. StudyAreaSetupExample.gd → res://scenes/study_area/examples/StudyAreaSetupExample.gd
```

### Chat System
```
1. core/ChatManager.gd → res://scenes/chat/ChatManager.gd
2. AnnotationPopup.gd → res://scenes/chat/AnnotationPopup.gd
3. AnnotationPopup.tscn → res://scenes/chat/AnnotationPopup.tscn
```

### Friends System
```
1. FriendsUI.gd → res://scenes/friends/FriendsUI.gd
2. FriendsUI.tscn → res://scenes/friends/FriendsUI.tscn
3. FriendsPanel.gd → res://scenes/friends/FriendsPanel.gd
4. FriendsPanel.tscn → res://scenes/friends/FriendsPanel.tscn
5. FriendItem.gd → res://scenes/friends/FriendItem.gd
6. FriendItem.tscn → res://scenes/friends/FriendItem.tscn
```

**Status After Phase 2:** All scene/UI files organized

---

## Phase 3: Move Script Systems 🔧

These are core game systems. Move them to `scripts/systems/`:

### Auth & User Systems
```
1. core/CloudAuthSystem.gd → res://scripts/systems/CloudAuthSystem.gd
2. core/UserSystem.gd → res://scripts/systems/UserSystem.gd
3. core/NetworkController.gd → res://scripts/systems/NetworkController.gd
```

**⚠️ Update project.godot after moving!**

Open `project.godot` and update the [autoload] section:

```godot
[autoload]
BackendLauncher="*res://scripts/managers/BackendLauncher.gd"
CloudAuthSystem="*res://scripts/systems/CloudAuthSystem.gd"
UserSystem="*res://scripts/systems/UserSystem.gd"
NetworkController="*res://scripts/systems/NetworkController.gd"
```

### Managers
```
1. core/BackendLauncher.gd → res://scripts/managers/BackendLauncher.gd
2. soundManager.gd → res://scripts/managers/soundManager.gd
```

### Entities
```
1. Player.gd → res://scripts/entities/Player.gd
2. Player.tscn → res://scripts/entities/Player.tscn
```

### Network Layer
```
1. Create: res://scripts/network/ folder
2. low_level_NetworkController.gd → res://scripts/network/low_level_NetworkController.gd
3. network/NetworkController.gd → res://scripts/network/NetworkController.gd
```

**Status After Phase 3:** All core systems organized

---

## Phase 4: Move Utilities 🛠️

```
1. diagnostic_backend.gd → res://scripts/utilities/diagnostic_backend.gd
2. test_backend_launcher.gd → res://scripts/utilities/tests/test_backend_launcher.gd
3. test_scene_transition.gd → res://scripts/utilities/tests/test_scene_transition.gd
4. test_syntax.gd → res://scripts/utilities/tests/test_syntax.gd
```

**Status After Phase 4:** All tools and tests organized

---

## Phase 5: Archive Old Documentation 📚

Move all old/superseded documentation to `docs/archive/`:

```
docs/archive/:
├── BACKEND_AUTO_LAUNCH_*.md (multiple files)
├── BACKEND_NOT_RESPONDING_FIX.md
├── BACKEND_TIMEOUT_SOLUTION.md
├── CLOUDSYSTEM_FIX_SUMMARY.md
├── FIX_*.md (all old fix documents)
├── DO_THIS_NOW.md
├── ERROR_MESSAGE_GUIDE.md
├── QUICK_INTEGRATION_STEPS.md
├── START_BACKEND_AUTO_LAUNCH.md
├── START_HERE.md
├── BROWSER_ALL_USERS_FEATURE.md
├── CHAT_QUICK_START.md
├── CHAT_FIX_*.md
├── CHAT_POSITIONING.md
├── SYNC_ERROR_FIX.md
└── (other old docs)
```

## Phase 6: Organize Active Documentation 📖

Move current, useful documentation to appropriate folders:

### docs/guides/
```
- AUTHENTICATION_GUIDE.md
- USER_SYSTEM_GUIDE.md
- CHAT_SYSTEM_GUIDE.md
- FRIEND_SYSTEM_GUIDE.md
- MULTIPLAYER_GUIDE.md
- DATABASE_GUIDE.md
- GODOT_DATABASE_INTEGRATION.md
```

### docs/setup/
```
- SETUP_CHECKLIST.md
- QUICK_START.md
- SETUP_USERSYSTEM.md
```

### docs/reference/
```
- QUICK_REFERENCE_CARD.md
- PROJECT_STRUCTURE.md
- QUICK_REFERENCE_CARD.md
- API_REFERENCE.md (if exists)
```

### docs/ (Root)
```
- README.md (main project readme)
- CHANGELOG.md (version history)
```

**Status After Phase 6:** Documentation organized and archived

---

## Phase 7: Verification & Testing ✅

After moving all files, verify everything works:

### 1. Open Godot Project
```
- Should load without errors
- Check output console for warnings
- Look for missing resource warnings
```

### 2. Check AutoLoads
```
- Go to Project → Project Settings → AutoLoad
- Verify all entries point to correct new paths
- All should show green checkmarks ✅
```

### 3. Test Login Flow
```
- Run the project
- BackendLauncher should start automatically
- LoginScreen should load
- Should see: "✓ CloudAuthSystem signals connected"
- Test login/register
```

### 4. Test Game Scenes
```
- From main menu, try entering a study area
- Test multiplayer features
- Test chat system
- Test friends system
```

### 5. Final Check
```
- All errors? ❌ → Roll back and check file references
- All green? ✅ → Commit to git!
```

---

## If Something Breaks 🆘

### Missing Resource Errors?
```
1. Check the error message for file path
2. Go to reported scene file
3. Look for the broken reference node
4. Right-click and choose "Pick Node"
5. Select the new location of the resource
6. Save scene
```

### AutoLoad Not Working?
```
1. Open project.godot
2. Find [autoload] section
3. Verify paths are correct
4. Example: BackendLauncher="*res://scripts/managers/BackendLauncher.gd"
```

### Game Won't Start?
```
1. Open Main Scene in project settings
2. If it moved, update the path
3. Or right-click scene and "Set as Main Scene"
```

### Hard-Coded References?
```
Search all .gd files:
Ctrl+Shift+F → Find in files
Search: load("res://
         preload("res://
         get_node("res://

Replace old paths with new ones
Example: load("res://LoginScreen.gd")
         → load("res://scenes/login/LoginScreen.gd")
```

---

## Estimated Time

| Phase | Time | Complexity |
|-------|------|-----------|
| 1. Delete files | 5 min | Easy |
| 2. Move scenes | 15 min | Easy |
| 3. Move systems | 10 min | Easy |
| 4. Move utilities | 5 min | Easy |
| 5. Archive docs | 5 min | Easy |
| 6. Organize docs | 10 min | Easy |
| 7. Testing & fixes | 15 min | Medium |
| **Total** | **65 min** | **Easy** |

---

## Checklist

Use this checklist to track progress:

```
PHASE 1: Delete
- [ ] Deleted old login variants
- [ ] Deleted old network files
- [ ] Deleted build artifacts

PHASE 2: Move Scenes
- [ ] Moved login scene
- [ ] Moved menu scene
- [ ] Moved lobby scene
- [ ] Moved study scene
- [ ] Moved study area
- [ ] Moved chat system
- [ ] Moved friends system

PHASE 3: Move Scripts
- [ ] Moved CloudAuthSystem
- [ ] Moved UserSystem
- [ ] Moved NetworkController
- [ ] Moved BackendLauncher
- [ ] Moved soundManager
- [ ] Moved Player
- [ ] Updated project.godot [autoload]

PHASE 4: Move Utilities
- [ ] Moved diagnostic_backend.gd
- [ ] Moved test scripts

PHASE 5: Archive Docs
- [ ] Moved old docs to archive

PHASE 6: Organize Docs
- [ ] Organized guides
- [ ] Organized setup
- [ ] Organized reference

PHASE 7: Testing
- [ ] No console errors
- [ ] AutoLoads working
- [ ] Login works
- [ ] Game scenes work
- [ ] All features working

FINAL
- [ ] Committed to git
- [ ] Tested one more time
- [ ] Ready for production!
```

---

**Total Files to Move:** ~70
**Total Files to Delete:** ~25
**Time Estimate:** 1 hour
**Difficulty:** Easy (Godot auto-updates most references)

---

**Start with Phase 1 and work through each phase in order.**
**Save after each major phase.**
**Test frequently to catch issues early.**

✅ **Good luck cleaning up your project!**
