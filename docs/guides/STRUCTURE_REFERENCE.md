# Clean Project Structure - Visual Reference

## Current Structure (MESSY ❌)

```
learning_classroom/
├── [ROOT - Too many files!]
├── LoginScreen.gd
├── LoginScreen.tscn
├── LoginScreen_CloudBased.gd (OLD)
├── CloudAuthLoginScreen.gd (OLD)
├── main_menu.gd
├── main_menu.tscn
├── Lobby.tscn
├── lobby_ui.gd
├── Player.gd
├── Player.tscn
├── study_scene.gd
├── soundManager.gd
├── diagnostic_backend.gd
├── AnnotationPopup.gd
├── AnnotationPopup.tscn
├── FriendsUI.gd
├── FriendsPanel.gd
├── FriendItem.gd
├── StudyArea.gd
├── StudyAreaManager.gd
├── StudyAreaSetupExample.gd
├── (30+ .md files scattered) 💥
├── (log files)
├── asset/
├── core/
├── Network/
├── StudyScene/
└── textTTF/
```

## Target Structure (CLEAN ✅)

```
learning_classroom/
│
├── 📂 scenes/                       # All visual/UI components
│   ├── 📂 login/
│   │   ├── LoginScreen.gd
│   │   ├── LoginScreen.tscn
│   │   └── LoginScreen.gd.uid
│   │
│   ├── 📂 menu/
│   │   ├── main_menu.gd
│   │   └── main_menu.tscn
│   │
│   ├── 📂 lobby/
│   │   ├── Lobby.tscn
│   │   ├── lobby_ui.gd
│   │   └── lobby_ui.gd.uid
│   │
│   ├── 📂 study/
│   │   ├── StudyScene.tscn
│   │   ├── study_scene.gd
│   │   └── study_scene.gd.uid
│   │
│   ├── 📂 study_area/
│   │   ├── StudyArea.gd
│   │   ├── StudyAreaManager.gd
│   │   ├── room.tscn
│   │   ├── 📂 examples/
│   │   │   └── StudyAreaSetupExample.gd
│   │   └── *.gd.uid files
│   │
│   ├── 📂 chat/
│   │   ├── ChatManager.gd
│   │   ├── AnnotationPopup.gd
│   │   ├── AnnotationPopup.tscn
│   │   └── *.gd.uid files
│   │
│   └── 📂 friends/
│       ├── FriendsUI.gd
│       ├── FriendsUI.tscn
│       ├── FriendsPanel.gd
│       ├── FriendsPanel.tscn
│       ├── FriendItem.gd
│       ├── FriendItem.tscn
│       └── *.gd.uid files
│
├── 📂 scripts/                      # Core game logic
│   ├── 📂 systems/
│   │   ├── CloudAuthSystem.gd       # 🔐 Backend auth
│   │   ├── UserSystem.gd            # 👤 User management
│   │   ├── NetworkController.gd     # 🌐 Multiplayer
│   │   └── *.gd.uid files
│   │
│   ├── 📂 managers/
│   │   ├── BackendLauncher.gd       # 🚀 Auto-launch backend
│   │   ├── soundManager.gd          # 🔊 Audio
│   │   └── *.gd.uid files
│   │
│   ├── 📂 entities/
│   │   ├── Player.gd
│   │   ├── Player.tscn
│   │   └── *.gd.uid files
│   │
│   ├── 📂 network/
│   │   ├── low_level_NetworkController.gd
│   │   ├── NetworkController.gd
│   │   └── *.gd.uid files
│   │
│   └── 📂 utilities/
│       ├── diagnostic_backend.gd
│       ├── 📂 tests/
│       │   ├── test_backend_launcher.gd
│       │   ├── test_scene_transition.gd
│       │   ├── test_syntax.gd
│       │   └── *.gd.uid files
│       └── *.gd.uid files
│
├── 📂 assets/                       # Game assets
│   ├── 📂 characters/
│   ├── 📂 images/
│   ├── 📂 music/
│   └── 📂 fonts/
│       └── Tanker-Regular.ttf
│
├── 📂 docs/                         # Documentation
│   ├── 📂 guides/
│   │   ├── AUTHENTICATION_GUIDE.md
│   │   ├── USER_SYSTEM_GUIDE.md
│   │   ├── CHAT_SYSTEM_GUIDE.md
│   │   ├── FRIEND_SYSTEM_GUIDE.md
│   │   ├── MULTIPLAYER_GUIDE.md
│   │   └── DATABASE_GUIDE.md
│   │
│   ├── 📂 setup/
│   │   ├── SETUP_CHECKLIST.md
│   │   ├── QUICK_START.md
│   │   └── SETUP_USERSYSTEM.md
│   │
│   ├── 📂 reference/
│   │   ├── QUICK_REFERENCE_CARD.md
│   │   ├── PROJECT_STRUCTURE.md
│   │   └── API_REFERENCE.md
│   │
│   └── 📂 archive/                  # Old documentation
│       ├── BACKEND_AUTO_LAUNCH_*.md
│       ├── FIX_*.md
│       └── (other superseded docs)
│
├── 📂 learningClassRoomBackend-Go/  # Go backend
│   ├── cmd/
│   ├── .env
│   ├── classroom.db
│   └── classroom-server.exe
│
├── 📄 project.godot                 # Main config
├── 📄 README.md                     # Project overview
├── 📄 CHANGELOG.md                  # Version history
├── 📄 STRUCTURE_PLAN.md             # This structure
└── 📄 FILE_MOVEMENT_GUIDE.md        # How to migrate files
```

## Benefits of New Structure

| Aspect | Before | After |
|--------|--------|-------|
| **Root Files** | 60+ scattered files | ~5 essential files |
| **Navigation** | 🔴 Hard to find things | 🟢 Clear organization |
| **Scalability** | 🔴 Will get worse | 🟢 Ready for growth |
| **Team Work** | 🔴 Confusing | 🟢 Clear structure |
| **Maintenance** | 🔴 Difficult | 🟢 Easy |
| **Documentation** | 🔴 30+ docs mixed in | 🟢 Organized by topic |

## File Count by Section

```
Before:
├── Root: 63 files
├── asset/: 5 files
├── core/: 10 files
├── Network/: 2 files
├── StudyScene/: 2 files
└── textTTF/: 2 files
Total: ~84 files (messy root)

After:
├── scenes/: 30 files (organized by feature)
├── scripts/: 20 files (organized by layer)
├── assets/: 8 files (organized by type)
├── docs/: 25 files (organized by purpose)
├── learningClassRoomBackend-Go/: (backend)
└── Root: 5 files (only essentials)
Total: ~88 files (clean structure)
```

## Color Legend

- 📂 Folder
- 📄 Document/Config file
- 🔐 Auth/Security system
- 👤 User/Profile system
- 🌐 Network/Multiplayer
- 🚀 Startup/Launch system
- 🔊 Audio/Sound system
- 💬 Chat/Communication system
- 👥 Friends/Social system

## How to Read This Structure

1. **Scenes** = All UI and visual components
2. **Scripts** = Game logic organized by responsibility:
   - **systems**: Core systems (auth, users, network)
   - **managers**: Resource managers (backend launcher, audio)
   - **entities**: Game entities (players)
   - **network**: Network-specific code
   - **utilities**: Tools and tests
3. **Assets** = All media files
4. **Docs** = Documentation organized by type
5. **Root** = Only project essentials

## Next Steps

1. Read `FILE_MOVEMENT_GUIDE.md` for detailed instructions
2. Use Godot Editor to move files (auto-updates references)
3. Test all scenes load without errors
4. Verify backend still launches
5. Play test the game
6. Commit clean structure to git

---

**Created:** February 27, 2026
**Status:** Ready to implement ✅
