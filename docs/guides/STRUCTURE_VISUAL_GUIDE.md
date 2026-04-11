# Project Structure - Visual Cleanup Plan

## BEFORE vs AFTER

### BEFORE (Current - Messy) 🔴

```
learning_classroom/
├── ❌ LoginScreen.gd
├── ❌ LoginScreen.tscn
├── ❌ LoginScreen_CloudBased.gd (DUPLICATE)
├── ❌ CloudAuthLoginScreen.gd (DUPLICATE)
├── ❌ main_menu.gd
├── ❌ main_menu.tscn
├── ❌ Lobby.tscn
├── ❌ lobby_ui.gd
├── ❌ Player.gd
├── ❌ Player.tscn
├── ❌ study_scene.gd
├── ❌ soundManager.gd
├── ❌ diagnostic_backend.gd
├── ❌ AnnotationPopup.gd
├── ❌ AnnotationPopup.tscn
├── ❌ FriendsUI.gd
├── ❌ FriendsPanel.gd
├── ❌ FriendItem.gd
├── ❌ StudyArea.gd
├── ❌ StudyAreaManager.gd
├── ❌ StudyAreaSetupExample.gd
├── ❌ test_*.gd (multiple test files)
│
├── 📚 BACKEND_AUTO_LAUNCH_1.md
├── 📚 BACKEND_AUTO_LAUNCH_2.md
├── 📚 BACKEND_AUTO_LAUNCH_3.md
├── 📚 ... (many more) ...
├── 📚 FIX_CLOUDSYSTEM_INIT.md
├── 📚 FIX_EMAIL_ERROR_DISPLAY.md
├── 📚 ... (total ~30 .md files)
│
├── 📝 server.log (shouldn't be here)
├── 📝 backend.log (shouldn't be here)
├── ⚙️ test-backend.ps1 (shouldn't be here)
├── ⚙️ query-db.ps1 (shouldn't be here)
│
├── 📂 asset/ (small)
├── 📂 core/ (good start but wrong place)
├── 📂 Network/ (needs reorganizing)
├── 📂 StudyScene/ (will be moved)
└── 📂 textTTF/ (should be in assets/)

TOTAL: ~70 files in root - CHAOS! 😱
```

### AFTER (Clean) 🟢

```
learning_classroom/
│
├── 📂 scenes/                    ← ALL UI & VISUALS
│   ├── login/
│   │   ├── LoginScreen.gd        ✓
│   │   ├── LoginScreen.tscn      ✓
│   │   └── LoginScreen.gd.uid
│   ├── menu/
│   │   ├── main_menu.gd          ✓
│   │   ├── main_menu.tscn        ✓
│   │   └── main_menu.gd.uid
│   ├── lobby/
│   │   ├── Lobby.tscn            ✓
│   │   ├── lobby_ui.gd           ✓
│   │   └── lobby_ui.gd.uid
│   ├── study/
│   │   ├── StudyScene.tscn       ✓
│   │   ├── study_scene.gd        ✓
│   │   └── study_scene.gd.uid
│   ├── study_area/
│   │   ├── StudyArea.gd          ✓
│   │   ├── StudyAreaManager.gd   ✓
│   │   ├── room.tscn             ✓
│   │   ├── examples/
│   │   │   └── StudyAreaSetupExample.gd
│   │   └── *.uid files
│   ├── chat/
│   │   ├── ChatManager.gd        ✓ (moved from core/)
│   │   ├── AnnotationPopup.gd    ✓
│   │   ├── AnnotationPopup.tscn  ✓
│   │   └── *.uid files
│   └── friends/
│       ├── FriendsUI.gd          ✓
│       ├── FriendsUI.tscn        ✓
│       ├── FriendsPanel.gd       ✓
│       ├── FriendsPanel.tscn     ✓
│       ├── FriendItem.gd         ✓
│       ├── FriendItem.tscn       ✓
│       └── *.uid files
│
├── 📂 scripts/                   ← ALL GAME LOGIC
│   ├── systems/
│   │   ├── CloudAuthSystem.gd    ✓
│   │   ├── UserSystem.gd         ✓
│   │   ├── NetworkController.gd  ✓
│   │   └── *.uid files
│   ├── managers/
│   │   ├── BackendLauncher.gd    ✓
│   │   ├── soundManager.gd       ✓
│   │   └── *.uid files
│   ├── entities/
│   │   ├── Player.gd             ✓
│   │   ├── Player.tscn           ✓
│   │   └── *.uid files
│   ├── network/
│   │   ├── NetworkController.gd  ✓
│   │   ├── low_level_NetworkController.gd ✓
│   │   └── *.uid files
│   └── utilities/
│       ├── diagnostic_backend.gd ✓
│       ├── tests/
│       │   ├── test_backend_launcher.gd ✓
│       │   ├── test_scene_transition.gd ✓
│       │   ├── test_syntax.gd    ✓
│       │   └── *.uid files
│       └── *.uid files
│
├── 📂 assets/                    ← ALL GAME ASSETS
│   ├── characters/
│   ├── music/
│   ├── fonts/
│   │   └── Tanker-Regular.ttf    ✓
│   └── images/
│
├── 📂 docs/                      ← ORGANIZED DOCS
│   ├── guides/
│   │   ├── AUTHENTICATION_GUIDE.md
│   │   ├── USER_SYSTEM_GUIDE.md
│   │   ├── CHAT_SYSTEM_GUIDE.md
│   │   ├── FRIEND_SYSTEM_GUIDE.md
│   │   ├── MULTIPLAYER_GUIDE.md
│   │   └── DATABASE_GUIDE.md
│   ├── setup/
│   │   ├── SETUP_CHECKLIST.md
│   │   ├── QUICK_START.md
│   │   └── SETUP_USERSYSTEM.md
│   ├── reference/
│   │   ├── QUICK_REFERENCE_CARD.md
│   │   ├── PROJECT_STRUCTURE.md
│   │   └── API_REFERENCE.md
│   └── archive/
│       ├── BACKEND_AUTO_LAUNCH_*.md (OLD)
│       ├── FIX_*.md (OLD)
│       └── ... (all old docs)
│
├── 📂 learningClassRoomBackend-Go/
│   ├── cmd/
│   ├── .env
│   ├── classroom.db
│   └── classroom-server.exe
│
├── 📄 project.godot              ← ESSENTIAL ONLY
├── 📄 README.md                  ✓
├── 📄 CHANGELOG.md               ✓
└── 📄 CLEANUP_SUMMARY.md         ✓

TOTAL: ~5 files in root + organized folders - CLEAN! ✨
```

---

## Quick Reference: Where Things Go

| What | Where | Why |
|------|-------|-----|
| UI Scenes (.tscn) | `scenes/{feature}/` | Easy to find UI |
| Scene Scripts (.gd) | `scenes/{feature}/` | Together with scenes |
| Chat System | `scenes/chat/` | It's visual |
| Friends UI | `scenes/friends/` | It's visual |
| Auth System | `scripts/systems/` | Core system |
| User System | `scripts/systems/` | Core system |
| Network Code | `scripts/systems/` | Core system |
| Backend Launcher | `scripts/managers/` | Manages resources |
| Sound Manager | `scripts/managers/` | Manages resources |
| Player Entity | `scripts/entities/` | Game entity |
| Test Scripts | `scripts/utilities/tests/` | Development tools |
| Fonts/Music/Images | `assets/{type}/` | Game assets |
| Guides/Docs | `docs/guides/` | Documentation |
| Setup Guides | `docs/setup/` | Setup info |
| Old Docs | `docs/archive/` | History |

---

## Migration Path (What Moves Where)

### Phase 1: Delete
```
LoginScreen_CloudBased.gd         ❌ DELETE
CloudAuthLoginScreen.gd           ❌ DELETE
low_level_UI.tscn                 ❌ DELETE
NetworkController.gd.backup       ❌ DELETE
Lobby.tscn*.tmp                   ❌ DELETE
server.log                         ❌ DELETE
backend.log                        ❌ DELETE
*.ps1 files                        ❌ DELETE
```

### Phase 2-6: Move
```
LoginScreen.gd              → scenes/login/
LoginScreen.tscn            → scenes/login/
main_menu.gd                → scenes/menu/
main_menu.tscn              → scenes/menu/
Lobby.tscn                  → scenes/lobby/
lobby_ui.gd                 → scenes/lobby/
... (and 60+ more files)
```

### Phase 7: Test
```
✓ No errors in console
✓ AutoLoads working
✓ Login works
✓ Game works
✓ Commit to git
```

---

## Visual Flow

```
CURRENT STATE               PHASE 1              PHASE 2-6           PHASE 7
    🔴 MESS                 🔴 CLEAN UP         🟡 REORGANIZE       🟢 PERFECT
                               ↓                   ↓                   ↓
[63 files in root]  →  [No duplicates]  →  [Organized]  →  [Professional]
[30+ docs mixed]    →  [Docs archived]  →  [Docs sorted]  →  [Ready to ship]
[Hard to navigate]  →  [Files deleted]  →  [Moved files]  →  [Easy navigate]
                        ✂️ DELETE         📂 MOVE            ✅ TEST
                        ❌ Old files      📚 Organize        🚀 Ready
```

---

## File Count Summary

```
BEFORE:
  Root files:          63 ❌
  Documentation:       30+ 📚
  Organized folders:   3  📂
  Total:               ~100 items

AFTER:
  Root files:          5  ✓
  Documentation:       25 📚 (organized)
  Organized folders:   13 📂 (clean)
  Total:               ~70 items

IMPROVEMENT:
  - Reduced root files: 63 → 5 (92% cleaner!)
  - Added organization: 3 → 13 folders
  - Better structure: ✓
```

---

## Folder Purpose Legend

```
📂 scenes/          User Interface & Visuals
📂 scripts/         Game Logic & Systems
  ├── systems/     Core Systems (Auth, Users, Network)
  ├── managers/    Resource Managers
  ├── entities/    Game Objects (Players, etc)
  ├── network/     Network-Specific Code
  └── utilities/   Tools & Tests
📂 assets/          Game Media (Graphics, Sound, Fonts)
📂 docs/            Documentation
📂 backend/         Backend Server Code
```

---

## Color Coding

```
🔴 RED    = Needs to be deleted
🟡 YELLOW = Needs to be moved
🟢 GREEN  = Done / Good place
⚪ WHITE  = Essential files (keep in root)
```

---

## Status: READY TO START! ✅

All folders have been created.
All guides have been written.
You just need to follow CLEANUP_GUIDE_STEP_BY_STEP.md!

**Time to clean up:** ~60 minutes
**Difficulty:** Easy
**Payoff:** Huge! 🎉

---

**Let's make your project beautiful! 🚀**
