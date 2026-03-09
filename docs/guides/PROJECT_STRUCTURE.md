# 📁 Project Structure - Godot + Go Backend

Complete overview of your integrated project structure.

## 🎮 Godot Project
Located: `c:\Users\HongMingWang\Documents\learning_classroom`

```
learning_classroom/
├── 📄 project.godot                    ← Main Godot config
├── 📄 Learning_ClassRoom.csproj        ← C# project file
├── 📄 Learning_ClassRoom.sln           ← Solution file
│
├── 📚 DOCUMENTATION
│   ├── BACKEND_SETUP_COMPLETE.md       ← Start here! Overview
│   ├── BACKEND_INTEGRATION_GUIDE.md    ← Detailed integration guide
│   ├── CLOUD_AUTH_QUICK_REFERENCE.md   ← Quick method reference
│   ├── USER_GUIDE.md
│   ├── SERVER_STATUS_INDICATOR.md
│   ├── MULTIPLAYER_GUIDE.md
│   ├── SPAWN_ARCHITECTURE.md
│   └── todo.md
│
├── 🎬 SCENES (Root Level)
│   ├── main_menu.tscn
│   ├── Lobby.tscn
│   ├── room.tscn
│   ├── Player.tscn
│   ├── low_level_UI.tscn
│   └── test_scene_transition.tscn
│
├── 📜 SCRIPTS - Core Systems
│   ├── core/
│   │   ├── CloudAuthSystem.gd          ⭐ NEW! Cloud auth integration
│   │   ├── NetworkController.gd        ← Multiplayer networking
│   │   ├── UserSystem.gd               ← Local user management
│   │   └── ChatManager.gd              ← Chat system
│   │
│   ├── CloudAuthLoginScreen.gd         ⭐ NEW! Example login screen
│   ├── LoginScreen.gd                  ← Replace with CloudAuthLoginScreen
│   ├── main_menu.gd
│   ├── lobby_ui.gd
│   ├── soundManager.gd
│   └── test_syntax.gd
│
├── 🎓 STUDY & GAMEPLAY
│   ├── study_logic.gd
│   ├── study_scene.gd
│   ├── StudyArea.gd
│   ├── StudyAreaManager.gd
│   ├── StudyAreaSetupExample.gd
│   ├── Player.gd
│   │
│   └── StudyScene/
│       ├── StudyScene.tscn
│       ├── ChatUI.gd
│       ├── desk_area.gd
│       └── ChatUI.tscn
│
├── 🌐 NETWORK
│   └── Network/
│       └── HighLevelNetwork.gd
│
├── 🎨 ASSETS
│   ├── asset/
│   │   ├── characters/
│   │   │   └── Gemini_Generated_Image_*.png
│   │   ├── music/
│   │   │   └── mixkit-camera-shutter-click-*.wav
│   │   └── ChatGPT Image *.png
│   │
│   ├── textTTF/
│   │   └── Tanker-Regular.ttf
│   │
│   ├── icon.svg
│   └── (various .import files)
│
├── 🔄 OTHER
│   ├── FriendItem.tscn
│   ├── FriendsUI.gd
│   ├── low_level_NetworkController.gd
│   ├── NetworkController.gd.backup
│   ├── Lobby.tscn191930435469.tmp
│   └── test_scene_transition.gd
```

---

## 🖥️ Go Backend Project
Located: `c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go`

```
learningClassRoomBackend-Go/
├── 📚 DOCUMENTATION
│   ├── README.md                       ← Backend overview
│   ├── GODOT_INTEGRATION.md            ← Godot integration examples
│   ├── GODOT_CHANGES.md               ← What changed for Godot
│   ├── QUICKSTART.md                  ← Quick setup guide
│   └── PROJECT_COMPLETE.md            ← Project status
│
├── 🔧 CONFIGURATION
│   ├── .env                           ← Environment variables (local)
│   ├── .env.example                   ← Template for .env
│   ├── go.mod                         ← Go dependencies
│   └── go.sum                         ← Dependency checksums
│
├── 🎯 MAIN APPLICATION
│   └── cmd/
│       └── server/
│           └── main.go                ← Entry point
│
├── 🏗️ INTERNAL PACKAGES
│   └── internal/
│       ├── api/
│       │   ├── handlers.go            ← HTTP handlers
│       │   └── routes.go              ← Route definitions
│       │
│       ├── auth/
│       │   ├── jwt.go                 ← JWT token logic
│       │   └── password.go            ← Password hashing
│       │
│       ├── database/
│       │   └── db.go                  ← Database connection
│       │
│       ├── models/
│       │   └── user.go                ← User data model
│       │
│       └── middleware/
│           ├── cors.go                ← CORS middleware
│           ├── auth.go                ← JWT validation
│           └── logging.go             ← Request logging
│
├── 📦 PUBLIC PACKAGES
│   └── pkg/
│       └── config/
│           └── config.go              ← Config management
│
├── 💾 DATABASE
│   ├── migrations/
│   │   └── 001_init_users.sql         ← Database schema
│   │
│   └── classroom.db                   ← SQLite database (auto-created)
│
├── 🔨 BUILD OUTPUT
│   └── classroom-server.exe           ← Compiled binary
│
└── 🚀 GITCONFIG
    ├── .gitignore
    └── .github/
        └── copilot-instructions.md
```

---

## 🔄 Integration Flow

```
┌─────────────────────────────────────────────────────────┐
│         🎮 Godot Game (learning_classroom)              │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  CloudAuthLoginScreen.gd                              │
│         ↓ (uses)                                       │
│  CloudAuthSystem.gd (res://core/)                     │
│         ↓ (HTTP)                                       │
│  ┌──────────────────────────────────────────────────┐ │
│  │ StudyScene, LobbyUI, etc.                       │ │
│  │ (also use CloudAuthSystem)                       │ │
│  └──────────────────────────────────────────────────┘ │
└──────────────────┬──────────────────────────────────────┘
                   │
              HTTP/REST
              (localhost:8080)
                   │
                   ▼
┌─────────────────────────────────────────────────────────┐
│      🖥️ Go Backend (learningClassRoomBackend-Go)        │
├─────────────────────────────────────────────────────────┤
│                                                         │
│  cmd/server/main.go                                   │
│         ↓                                              │
│  internal/api/routes.go                               │
│  ├── POST /auth/register                             │
│  ├── POST /auth/login                                │
│  ├── GET  /auth/verify                               │
│  ├── GET  /users/me                                  │
│  ├── GET  /users/{id}                                │
│  ├── PUT  /users/me                                  │
│  ├── POST /users/{id}/stats                          │
│  └── GET  /leaderboard                               │
│         ↓                                              │
│  internal/auth/                                       │
│  ├── jwt.go (Token creation/validation)              │
│  └── password.go (bcrypt hashing)                    │
│         ↓                                              │
│  internal/database/db.go                             │
│         ↓                                              │
│  🗄️ SQLite (classroom.db)                            │
│  └── users table                                     │
│      ├── id (primary key)                            │
│      ├── username (unique)                           │
│      ├── email                                       │
│      ├── password_hash (bcrypt)                      │
│      ├── points                                      │
│      ├── sessions                                    │
│      ├── study_streak                                │
│      └── timestamps                                  │
│                                                      │
└─────────────────────────────────────────────────────────┘
```

---

## 📝 Key Files to Know

### Godot Side (Client)

| File | Purpose | Edit? |
|------|---------|-------|
| `CloudAuthSystem.gd` | Main cloud integration class | ❌ No - use as-is |
| `CloudAuthLoginScreen.gd` | Example login using cloud auth | ✅ Yes - customize for your UI |
| `LoginScreen.gd` | Your current login scene | ✅ Replace with CloudAuthLoginScreen |
| `BACKEND_INTEGRATION_GUIDE.md` | Complete integration guide | ❌ No - read for reference |
| `CLOUD_AUTH_QUICK_REFERENCE.md` | Quick method lookup | ❌ No - read for reference |

### Backend Side (Server)

| File | Purpose | Edit? |
|------|---------|-------|
| `cmd/server/main.go` | Server entry point | ⚠️ Only for advanced customization |
| `internal/api/handlers.go` | Request handlers | ⚠️ Only for new endpoints |
| `internal/auth/jwt.go` | Token management | ❌ Usually leave as-is |
| `internal/auth/password.go` | Password hashing | ❌ Usually leave as-is |
| `.env` | Configuration (LOCAL ONLY) | ✅ Yes - configure ports, secrets |
| `.env.example` | Configuration template | ❌ No - reference only |
| `migrations/001_init_users.sql` | Database schema | ❌ No - auto-applied |

---

## 🚀 Quick Navigation

**I want to...**

- 📖 **Learn about integration** → Read `BACKEND_INTEGRATION_GUIDE.md`
- ⚡ **Quick method lookup** → Check `CLOUD_AUTH_QUICK_REFERENCE.md`
- 🔧 **Setup backend** → Run `go run cmd/server/main.go`
- 🎮 **Update my game** → Copy/modify `CloudAuthLoginScreen.gd`
- 🐛 **Debug issues** → Check "Troubleshooting" section
- 🔒 **Deploy to production** → Read production section in guide

---

## 💾 Database Schema

Automatically created on first backend start:

```sql
CREATE TABLE users (
    id TEXT PRIMARY KEY,
    username TEXT UNIQUE NOT NULL,
    email TEXT,
    password_hash TEXT NOT NULL,
    points INTEGER DEFAULT 0,
    sessions INTEGER DEFAULT 0,
    study_streak INTEGER DEFAULT 0,
    perfect_focus_sessions INTEGER DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_username ON users(username);
CREATE INDEX idx_points ON users(points DESC);
```

---

## 🔐 Configuration Files

### Godot (`project.godot`)
```ini
[autoload]
CloudAuth="*res://core/CloudAuthSystem.gd"  # ← Add this
```

### Backend (`.env`)
```env
SERVER_PORT=8080
SERVER_HOST=0.0.0.0
DB_TYPE=sqlite
DB_PATH=./classroom.db
JWT_SECRET=your-secret-key
JWT_EXPIRY=24h
CORS_ALLOWED_ORIGINS=*
```

---

## 📊 Data Storage

### Client Side (Godot)
- **RAM**: User data, tokens stored in `CloudAuthSystem`
- **Disk**: Save token to `user://` if persistent login wanted
- **LocalStorage**: Could be used for offline features

### Server Side (Backend)
- **SQLite**: User accounts, stats, profiles
- **JWT Tokens**: Stateless auth (no server-side sessions)
- **Logs**: Request logs (configurable verbosity)

---

## 🎯 Typical Workflow

```
1. Player starts Godot game
   ↓
2. Loads LoginScreen / CloudAuthLoginScreen
   ↓
3. Player registers or logs in
   ↓
4. CloudAuthSystem sends HTTP request to backend
   ↓
5. Backend validates, creates JWT token
   ↓
6. Godot receives token, stores it
   ↓
7. Player enters game, CloudAuthSystem used for stats sync
   ↓
8. When stats update, sends HTTP request with token
   ↓
9. Backend validates token, updates database
   ↓
10. Godot receives confirmation
```

---

## ✨ What's Connected

### Godot ↔ Backend Communication

| Godot | ↔ | Backend |
|-------|---|---------|
| CloudAuthSystem.login_user() | → | POST /auth/login |
| CloudAuthSystem.register_user() | → | POST /auth/register |
| CloudAuthSystem.update_user_stats() | → | POST /users/{id}/stats |
| CloudAuthSystem.get_leaderboard() | → | GET /leaderboard |
| CloudAuthSystem.verify_token() | → | GET /auth/verify |

All communication is **HTTP/REST JSON** based.

---

## 🎓 Learning Path

**New to this setup?**

1. ✅ Read `BACKEND_SETUP_COMPLETE.md` (this is overview)
2. ✅ Read `BACKEND_INTEGRATION_GUIDE.md` (detailed guide)
3. ✅ Look at `CloudAuthLoginScreen.gd` (example code)
4. ✅ Start backend: `go run cmd/server/main.go`
5. ✅ Update your LoginScreen
6. ✅ Test register/login flow
7. ✅ Update study scenes to sync stats

**Want to customize?**
- Modify `CloudAuthLoginScreen.gd` for your UI
- Update `CloudAuthSystem.gd` signals if needed
- Add new endpoints in backend as needed

---

**Everything is in place! You're ready to integrate.** 🚀
