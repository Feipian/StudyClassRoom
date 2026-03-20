# Workspace Cleanup Plan

## Directory Structure (After Cleanup)

```
learning_classroom/
├── learningClassRoomBackend-Go/      # Go backend (keep)
├── scripts/                          # Godot scripts (keep)
│   ├── systems/                      # System scripts (PrivateChatSystem, etc)
│   ├── ui/                          # UI scripts (MessageBubble, PrivateChatPanel, etc)
│   └── scenes/                      # Scene management
├── scenes/                          # Godot scene files (keep)
│   ├── chat/                        # Chat scenes
│   ├── login/                       # Login scenes
│   └── main/                        # Main menu scenes
├── assets/                          # Game assets (sprites, audio, etc)
├── docs/                            # Documentation (move here)
├── tests/                           # Test scripts (move here)
├── project.godot                    # Godot project file (keep)
├── docker-compose.yml               # Docker config (keep)
├── .git/                            # Git repo (keep)
└── README.md                        # Main readme (update)
```

## Files to Clean Up

### 1. **Move to docs/:**
- All .md documentation files (except README.md)
- COMPLETE_SETUP_GUIDE.md
- DOCKER_COMPLETE_GUIDE.md
- INTEGRATION_VISUAL_DIAGRAM.md
- etc.

### 2. **Move to tests/:**
- All test_*.ps1 scripts
- All test_*.gd scripts
- All check-*.ps1 scripts
- diagnose-*.ps1, diagnose-*.bat
- verify-*.ps1

### 3. **Delete/Archive:**
- *.tmp files (Lobby.tscn191930435469.tmp)
- *.log files (backend.log, server.log, build.log)
- Duplicate files (LoginScreen vs LoginScreen_CloudBased)
- Old .backup files (NetworkController.gd.backup)
- Loose .gd files in root (should be in scripts/)

### 4. **Root Level Files to Organize:**

**Current loose files:**
- AnnotationPopup.gd → scripts/ui/
- CloudAuthLoginScreen.gd → scripts/ui/
- CONSOLE_DEBUG_TESTS.gd → tests/
- diagnostic_backend.gd → tests/
- FriendItem.gd → scripts/ui/
- FriendsPanel.gd → scripts/ui/
- FriendsUI.gd → scripts/ui/
- lobby_ui.gd → scripts/ui/
- LoginScreen.gd → scripts/ui/
- LoginScreen_CloudBased.gd → scripts/ui/
- low_level_NetworkController.gd → scripts/systems/
- main_menu.gd → scripts/ui/
- Player.gd → scripts/
- PlayerStatsDisplay.gd → scripts/ui/
- soundManager.gd → scripts/systems/
- study_logic.gd → scripts/systems/
- study_scene.gd → scripts/scenes/
- StudyArea.gd → scripts/systems/
- StudyAreaManager.gd → scripts/systems/
- StudyAreaSetupExample.gd → scripts/examples/
- test_backend_connection.gd → tests/
- test_backend_launcher.gd → tests/
- test_scene_transition.gd → tests/
- test_syntax.gd → tests/

## Quick Commands to Execute

```powershell
# Create new directories
mkdir -Force docs, tests, scripts/examples

# Move documentation
Move-Item *.md docs/ -Force

# Move tests
Move-Item test_*.ps1, test_*.gd, check_*.ps1, diagnose_*.* tests/ -Force
Move-Item verify_*.ps1 tests/ -Force

# Move loose scripts to appropriate locations
Move-Item AnnotationPopup.gd, CloudAuthLoginScreen.gd scripts/ui/ -Force
Move-Item CONSOLE_DEBUG_TESTS.gd tests/ -Force
# ... (etc for all the others)

# Remove temporary files
Remove-Item *.tmp -Force

# Remove log files (optional - keep if useful for debugging)
# Remove-Item *.log -Force

# Keep only essential files in root
```

## Benefits of Cleanup

✅ **Better Organization** - Find files quickly  
✅ **Easier Navigation** - Clear structure for new developers  
✅ **Smaller Root** - Less clutter, easier to see project config  
✅ **Git Hygiene** - Easier to manage .gitignore  
✅ **Professional** - Looks like a real project  

## What NOT to Delete

- ✅ learningClassRoomBackend-Go/ (backend)
- ✅ scripts/ (all scripts)
- ✅ scenes/ (all scenes)
- ✅ assets/ (assets)
- ✅ project.godot (Godot config)
- ✅ docker-compose.yml (Docker config)
- ✅ .git/ (Git history)
- ✅ .godot/ (Godot cache)
- ✅ Learning_ClassRoom.* (C# solution/project)
- ✅ Core/ (if used)
