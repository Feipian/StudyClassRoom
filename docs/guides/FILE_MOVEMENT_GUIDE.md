# File Movement Instructions

## How to Move Files (Method 1: Using Godot Editor)

**Best practice:** Use Godot's file browser to move .gd and .tscn files - Godot will automatically update all internal references.

1. Open Godot Editor
2. In FileSystem tab, right-click on file
3. Select "Move..." or drag to new location
4. Godot auto-updates all references

## How to Move Files (Method 2: Manual Steps)

If using file explorer:

1. Cut/paste files in file explorer
2. Open affected scenes in Godot
3. Godot will show warnings about missing resources
4. Click to re-link broken references
5. Save scene

## Files to Move

### Login Scene
```
FROM: LoginScreen.gd → TO: scenes/login/LoginScreen.gd
FROM: LoginScreen.tscn → TO: scenes/login/LoginScreen.tscn
```

### Main Menu
```
FROM: main_menu.gd → TO: scenes/menu/main_menu.gd
FROM: main_menu.tscn → TO: scenes/menu/main_menu.tscn
```

### Lobby
```
FROM: Lobby.tscn → TO: scenes/lobby/Lobby.tscn
FROM: lobby_ui.gd → TO: scenes/lobby/lobby_ui.gd
```

### Study Scene
```
FROM: study_scene.gd → TO: scenes/study/study_scene.gd
FROM: StudyScene/StudyScene.tscn → TO: scenes/study/StudyScene.tscn
```

### Study Area
```
FROM: StudyArea.gd → TO: scenes/study_area/StudyArea.gd
FROM: StudyAreaManager.gd → TO: scenes/study_area/StudyAreaManager.gd
FROM: StudyAreaSetupExample.gd → TO: scenes/study_area/examples/StudyAreaSetupExample.gd
FROM: room.tscn → TO: scenes/study_area/room.tscn
```

### Chat System
```
FROM: core/ChatManager.gd → TO: scenes/chat/ChatManager.gd
FROM: AnnotationPopup.gd → TO: scenes/chat/AnnotationPopup.gd
FROM: AnnotationPopup.tscn → TO: scenes/chat/AnnotationPopup.tscn
```

### Friends System
```
FROM: FriendsUI.gd → TO: scenes/friends/FriendsUI.gd
FROM: FriendsUI.gd.uid → TO: scenes/friends/FriendsUI.gd.uid
FROM: FriendsPanel.gd → TO: scenes/friends/FriendsPanel.gd
FROM: FriendsPanel.gd.uid → TO: scenes/friends/FriendsPanel.gd.uid
FROM: FriendItem.gd → TO: scenes/friends/FriendItem.gd
FROM: FriendItem.gd.uid → TO: scenes/friends/FriendItem.gd.uid
FROM: (*.tscn files) → TO: scenes/friends/(*.tscn)
```

### Core Systems (Move to scripts/systems/)
```
FROM: core/CloudAuthSystem.gd → TO: scripts/systems/CloudAuthSystem.gd
FROM: core/UserSystem.gd → TO: scripts/systems/UserSystem.gd
FROM: core/NetworkController.gd → TO: scripts/systems/NetworkController.gd
```

### Managers (Move to scripts/managers/)
```
FROM: core/BackendLauncher.gd → TO: scripts/managers/BackendLauncher.gd
FROM: soundManager.gd → TO: scripts/managers/soundManager.gd
```

### Entities
```
FROM: Player.gd → TO: scripts/entities/Player.gd
FROM: Player.tscn → TO: scripts/entities/Player.tscn
```

### Utilities
```
FROM: diagnostic_backend.gd → TO: scripts/utilities/diagnostic_backend.gd
FROM: test_backend_launcher.gd → TO: scripts/utilities/tests/test_backend_launcher.gd
FROM: test_scene_transition.gd → TO: scripts/utilities/tests/test_scene_transition.gd
FROM: test_syntax.gd → TO: scripts/utilities/tests/test_syntax.gd
```

### Network (Keep organized in scripts/)
```
FROM: Network/ → TO: scripts/network/
FROM: low_level_NetworkController.gd → TO: scripts/network/low_level_NetworkController.gd
```

## Files to Delete (Old/Duplicate)

```
❌ LoginScreen_CloudBased.gd (outdated variant)
❌ CloudAuthLoginScreen.gd (outdated variant)
❌ low_level_UI.tscn (old UI file)
❌ NetworkController.gd.backup (backup file)
❌ Lobby.tscn*.tmp (temp file)
❌ server.log (log file)
❌ backend.log (log file)
❌ test-backend.ps1 (shouldn't be in project)
❌ query-db.ps1 (shouldn't be in project)
❌ check-database.ps1 (shouldn't be in project)
```

## Documentation Files to Archive

Move to `docs/archive/` these outdated/superseded docs:

```
📁 docs/archive/:
  ├── BACKEND_AUTO_LAUNCH_*.md (many variants)
  ├── BACKEND_NOT_RESPONDING_FIX.md (replaced by FIXES_COMPLETE.md)
  ├── BACKEND_TIMEOUT_SOLUTION.md (replaced by FIXES_COMPLETE.md)
  ├── CLOUDSYSTEM_FIX_SUMMARY.md (old fix doc)
  ├── FIX_*.md (all old fix docs)
  ├── DO_THIS_NOW.md (temporary guidance)
  ├── ERROR_MESSAGE_GUIDE.md (old reference)
  └── (all other superseded docs)
```

## Active Documentation to Keep

Move to appropriate folders in `docs/`:

```
📁 docs/guides/:
  ├── AUTHENTICATION_GUIDE.md
  ├── USER_SYSTEM_GUIDE.md
  ├── CHAT_SYSTEM_GUIDE.md
  ├── FRIEND_SYSTEM_GUIDE.md
  ├── MULTIPLAYER_GUIDE.md
  ├── CHAT_GUIDE.md
  └── DATABASE_GUIDE.md

📁 docs/setup/:
  ├── SETUP_CHECKLIST.md
  ├── QUICK_START.md
  └── SETUP_USERSYSTEM.md

📁 docs/reference/:
  ├── QUICK_REFERENCE_CARD.md
  ├── PROJECT_STRUCTURE.md
  └── README.md
```

## After Moving Files

### Update project.godot AutoLoads

You may need to update paths in `project.godot` if AutoLoads are affected:

```godot
[autoload]
BackendLauncher="*res://scripts/managers/BackendLauncher.gd"
CloudAuthSystem="*res://scripts/systems/CloudAuthSystem.gd"
UserSystem="*res://scripts/systems/UserSystem.gd"
NetworkController="*res://scripts/systems/NetworkController.gd"
```

### Check for Hard-Coded Paths

Search all .gd files for any hard-coded paths:
```
load("res://...")
preload("res://...")
get_node("res://...")
```

Replace old paths with new ones in `scripts/managers/BackendLauncher.gd` if it has any scene loading.

## Verification Checklist

After moving all files:

- [ ] Open Godot project - no errors in output
- [ ] Run game from LoginScreen - no missing resource errors
- [ ] Check AutoLoads are still functioning
- [ ] All scenes load without errors
- [ ] Backend still launches automatically
- [ ] CloudAuthSystem initializes properly
- [ ] Test login flow works
- [ ] Test multiplayer features
- [ ] Test chat system
- [ ] Test friends system

## Summary

**Total new folders created:** 13
**Files to move:** ~60
**Files to delete:** ~20
**Documentation to organize:** ~30

**Result:** Clean, professional project structure ✅
