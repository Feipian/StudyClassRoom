# Project Structure Reorganization Plan

## Clean Folder Structure

```
learning_classroom/
├── scenes/                          # All UI and game scenes
│   ├── login/
│   │   ├── LoginScreen.tscn
│   │   └── LoginScreen.gd
│   ├── menu/
│   │   ├── main_menu.tscn
│   │   └── main_menu.gd
│   ├── lobby/
│   │   ├── Lobby.tscn
│   │   └── lobby_ui.gd
│   ├── study/
│   │   ├── StudyScene.tscn
│   │   └── study_scene.gd
│   ├── study_area/
│   │   ├── StudyArea.tscn
│   │   └── StudyArea.gd
│   ├── chat/
│   │   ├── Chat.tscn (if exists)
│   │   └── ChatManager.gd (moved from core to here)
│   └── friends/
│       ├── FriendsUI.tscn
│       └── FriendsUI.gd
│
├── scripts/                         # Core game logic (non-UI)
│   ├── systems/
│   │   ├── CloudAuthSystem.gd       # Backend auth
│   │   ├── UserSystem.gd            # User management
│   │   └── NetworkController.gd     # Multiplayer sync
│   ├── managers/
│   │   ├── BackendLauncher.gd       # Auto-launch backend
│   │   └── soundManager.gd          # Audio management
│   ├── entities/
│   │   ├── Player.gd
│   │   └── Player.tscn
│   └── utilities/
│       ├── diagnostic_backend.gd    # Debugging tools
│       └── test_*.gd                # Test scripts
│
├── assets/                          # All game assets
│   ├── characters/
│   ├── music/
│   ├── fonts/
│   │   └── Tanker-Regular.ttf
│   └── images/
│
├── docs/                            # Documentation (organized)
│   ├── GUIDES/
│   │   ├── BACKEND_GUIDE.md
│   │   ├── AUTHENTICATION_GUIDE.md
│   │   ├── USER_SYSTEM_GUIDE.md
│   │   ├── CHAT_SYSTEM_GUIDE.md
│   │   └── FRIEND_SYSTEM_GUIDE.md
│   ├── SETUP/
│   │   ├── SETUP_CHECKLIST.md
│   │   ├── QUICK_START.md
│   │   └── TROUBLESHOOTING.md
│   ├── API/
│   │   └── QUICK_REFERENCE_CARD.md
│   └── ARCHIVE/                     # Old docs
│       └── (all deprecated docs)
│
├── backend/                         # Go backend (symlink or direct)
│   └── learningClassRoomBackend-Go/
│
├── project.godot                    # Project config
├── Learning_ClassRoom.sln           # C# solution (if needed)
├── README.md                        # Main project readme
└── CHANGELOG.md                     # Version history

```

## Files to Move/Delete

### Moving to scenes/login/
- LoginScreen.gd → scenes/login/LoginScreen.gd
- LoginScreen.tscn → scenes/login/LoginScreen.tscn
- ❌ LoginScreen_CloudBased.gd (DELETE - outdated)
- ❌ CloudAuthLoginScreen.gd (DELETE - outdated)

### Moving to scenes/menu/
- main_menu.gd → scenes/menu/main_menu.gd
- main_menu.tscn → scenes/menu/main_menu.tscn

### Moving to scenes/lobby/
- Lobby.tscn → scenes/lobby/Lobby.tscn
- lobby_ui.gd → scenes/lobby/lobby_ui.gd

### Moving to scenes/study/
- study_scene.gd → scenes/study/study_scene.gd
- StudyScene/StudyScene.tscn → scenes/study/StudyScene.tscn

### Moving to scenes/study_area/
- StudyArea.gd → scenes/study_area/StudyArea.gd
- StudyAreaManager.gd → scenes/study_area/StudyAreaManager.gd
- StudyAreaSetupExample.gd → scenes/study_area/examples/StudyAreaSetupExample.gd

### Moving to scenes/chat/
- ChatManager.gd → scenes/chat/ChatManager.gd (from core/)
- AnnotationPopup.gd → scenes/chat/AnnotationPopup.gd
- AnnotationPopup.tscn → scenes/chat/AnnotationPopup.tscn

### Moving to scenes/friends/
- FriendsUI.gd → scenes/friends/FriendsUI.gd
- FriendsPanel.gd → scenes/friends/FriendsPanel.gd
- FriendItem.gd → scenes/friends/FriendItem.gd
- (+ corresponding .tscn files)

### Moving to scripts/systems/
- CloudAuthSystem.gd (already in core/) → scripts/systems/CloudAuthSystem.gd
- UserSystem.gd (already in core/) → scripts/systems/UserSystem.gd
- NetworkController.gd (already in core/) → scripts/systems/NetworkController.gd

### Moving to scripts/managers/
- BackendLauncher.gd (already in core/) → scripts/managers/BackendLauncher.gd
- soundManager.gd → scripts/managers/soundManager.gd

### Moving to scripts/entities/
- Player.gd → scripts/entities/Player.gd
- Player.tscn → scripts/entities/Player.tscn

### Moving to scripts/utilities/
- diagnostic_backend.gd → scripts/utilities/diagnostic_backend.gd
- test_*.gd files → scripts/utilities/tests/

### Moving to docs/
All .md files organized by category

### Deleting Outdated Files
- ❌ LoginScreen_CloudBased.gd (duplicate/old)
- ❌ CloudAuthLoginScreen.gd (duplicate/old)
- ❌ low_level_NetworkController.gd (old version)
- ❌ low_level_UI.tscn (old version)
- ❌ NetworkController.gd.backup (backup file)
- ❌ Lobby.tscn*.tmp (temp file)
- ❌ *.log files (server.log, backend.log)
- ❌ *.ps1 files (PowerShell scripts - shouldn't be in project)

## Steps to Clean Up

1. **Create new folder structure** (in Godot editor or file explorer)
2. **Move files** to their appropriate locations
3. **Update Godot scene references** (Godot will auto-update internal paths)
4. **Update script imports** if any absolute paths are hardcoded
5. **Delete old/duplicate files**
6. **Archive old documentation** to docs/ARCHIVE/

## Benefits

✅ **Cleaner project root** - only essential files
✅ **Organized by function** - easier to find things
✅ **Scalable** - easy to add new features
✅ **Professional structure** - follows industry standards
✅ **Easier navigation** - less clutter in file browser

