# Backend Auto-Launch Architecture Diagram

## Startup Flow Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                    🎮 GODOT GAME STARTS                          │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│              🚀 AUTOLOAD SCRIPTS INITIALIZE                      │
│  (BackendLauncher, SoundManager, NetworkController, etc)        │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│          📡 BackendLauncher._ready() - HEALTH CHECK              │
│  GET http://localhost:8080/health                               │
└─────────────────────────────────────────────────────────────────┘
                              ↓
                    ┌─────────┴─────────┐
                    ↓                   ↓
            ┌──────────────┐    ┌──────────────────┐
            │ Response     │    │ No Response      │
            │ Status: 200  │    │ (Connection      │
            │              │    │  refused)        │
            └──────────────┘    └──────────────────┘
                  ↓                      ↓
         ✅ Backend OK       ❌ Backend Not Running
                  ↓                      ↓
                  │                ┌──────────────────┐
                  │                │ START BACKEND    │
                  │                │ OS.create_process│
                  │                │ classroom-server │
                  │                └──────────────────┘
                  │                      ↓
                  │                ┌──────────────────┐
                  │                │ POLL HEALTH      │
                  │                │ Every 0.5 sec    │
                  │                │ for 10 seconds   │
                  │                └──────────────────┘
                  │                      ↓
                  │                ┌──────────────────┐
                  │                │ HEALTH CHECK OK? │
                  │                └──────────────────┘
                  │                      ↓
                  │                    ✅ YES
                  │                      ↓
                  └──────────┬───────────┘
                             ↓
                ┌────────────────────────────┐
                │ Emit: backend_ready signal │
                └────────────────────────────┘
                             ↓
        ┌────────────────────────────────────────┐
        │ 📱 SCENES CAN NOW START                │
        │ (They wait for backend_ready signal)   │
        └────────────────────────────────────────┘
                             ↓
              ┌──────────────────────────┐
              │ 🔐 LoginScreen._ready()  │
              │ Initializes CloudAuthSys │
              │ Shows Login UI           │
              └──────────────────────────┘
                             ↓
              ┌──────────────────────────┐
              │ User Can Now Login ✅    │
              │ User Can Now Register ✅ │
              └──────────────────────────┘
```

## File Structure

```
📁 Learning_ClassRoom/
├── 📄 project.godot .................... [MODIFIED] Added BackendLauncher to autoload
│
├── 📁 core/ (Autoload scripts)
│   ├── 🚀 BackendLauncher.gd ........... [NEW] Auto-starts backend server
│   ├── ☁️  CloudAuthSystem.gd ......... Login/Register handler
│   ├── 🎮 NetworkController.gd ....... Multiplayer
│   └── 🔊 SoundManager.gd ............ Audio
│
├── 📁 learningClassRoomBackend-Go/ .... Backend server
│   ├── 🎯 classroom-server.exe ....... [BUILT] Binary that gets auto-launched
│   ├── .env ....................... Contains JWT_SECRET
│   ├── cmd/server/main.go ........ Server entry point
│   ├── internal/auth/jwt.go ...... Token generation
│   ├── internal/api/handlers.go .. Login/Register endpoints
│   └── internal/database/db.go .. User database
│
├── 🔐 LoginScreen.gd .................. [MODIFIED] Waits for backend
├── 📖 BACKEND_AUTO_LAUNCH.md ......... [NEW] Full documentation
├── 📋 BACKEND_AUTO_LAUNCH_SUMMARY.md . [NEW] Quick start guide
└── 🧪 test_backend_launcher.gd ....... [NEW] Test script
```

## Process Life Cycle

```
┌──────────────────────────────────────────────────────────────┐
│                      GODOT GAME RUNNING                      │
│                                                              │
│  BackendLauncher (AutoLoad)                                 │
│  ├─ backend_process_id = 12345 (PID)                       │
│  ├─ is_backend_ready = true                                │
│  └─ Monitoring health every 0.5 sec                        │
│                                                              │
│  ClassRoom Backend Process (PID: 12345)                    │
│  ├─ Listening on http://localhost:8080                    │
│  ├─ Database: classroom.db                                │
│  └─ Environment: JWT_SECRET loaded from .env             │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                              ↓
                    🎮 User Plays Game
                              ↓
┌──────────────────────────────────────────────────────────────┐
│              GODOT WINDOW CLOSED / ESC PRESSED               │
└──────────────────────────────────────────────────────────────┘
                              ↓
            BackendLauncher._exit_tree()
                              ↓
                  OS.kill(backend_process_id)
                              ↓
            ✅ Backend Process Terminated
                              ↓
┌──────────────────────────────────────────────────────────────┐
│                    GAME FULLY CLOSED                         │
│          All processes cleaned up automatically            │
└──────────────────────────────────────────────────────────────┘
```

## Communication Flow

```
USER INPUT (LoginScreen)
    ↓
login_user(username, password)
    ↓
CloudAuthSystem._make_request()
    ↓
HTTP POST to http://localhost:8080/api/auth/login
    ↓
┌─────────────────────────┐
│  ClassRoom Backend      │
│  (Running automatically)│
│                         │
│  handlers.go            │
│  └─ Login Handler      │
│     ├─ Validate user   │
│     ├─ Check password  │
│     ├─ Generate JWT    │ ← Uses JWT_SECRET from .env
│     └─ Return token    │
└─────────────────────────┘
    ↓
HTTP Response: { token: "...", user: {...} }
    ↓
CloudAuthSystem Signal
    ↓
LoginScreen Handler
    ↓
Navigate to main_menu.tscn
```

## Startup Timeline

```
Time  Event                           Console Output
────────────────────────────────────────────────────────────
0s    Game starts
      BackendLauncher autoload        🚀 BackendLauncher initializing...
                                      📡 Checking backend health...

0.1s  Health check request
      No response (backend not       ⚠️ Backend not responding, 
      listening)                      attempting to start...

0.2s  Create backend process         🔄 Backend started, waiting for 
      PID 12345 assigned              it to be ready...
      
0.3s  classroom-server.exe starts   [Backend console output]
                                     🚀 Starting Learning Classroom
                                         Backend on port 8080
                                     ⇨ http server started on [::]:8080

0.5s  Poll health - still starting
      (not yet listening)

1.0s  Poll health - started          ✅ Backend is now ready!
      Status: 200 OK

1.1s  LoginScreen._ready()
      Wait for backend → satisfied   ✅ Backend is ready!
      Initialize CloudAuthSystem      ✓ LoginScreen ready

2.0s  LoginScreen visible
      User can type username/password
      Ready for login!
```

## Error Scenarios

### Scenario 1: Backend Starts Successfully
```
BackendLauncher checks health     ✓ Responds
                                  ↓
                            ✅ Continue immediately
                            No need to start process
```

### Scenario 2: Backend Not Running, Auto-Starts
```
BackendLauncher checks health     ✗ No response
                                  ↓
                    Start classroom-server.exe
                                  ↓
                    Poll health every 0.5s
                                  ↓
                            ✅ Health OK (after ~1s)
                                  ↓
                            Continue to login
```

### Scenario 3: Build Missing
```
BackendLauncher tries to start
                                  ↓
            Executable not found: classroom-server.exe
                                  ↓
❌ Backend executable not found at: learningClassRoomBackend-Go/classroom-server.exe
   Please build the backend first:
   cd learningClassRoomBackend-Go && go build -o classroom-server ./cmd/server/main.go
                                  ↓
                    LoginScreen shows error
                    User cannot login
```

### Scenario 4: .env File Missing JWT_SECRET
```
Backend starts successfully
                                  ↓
        User attempts login → Request sent to backend
                                  ↓
        Backend tries to generate JWT token
                                  ↓
        🔍 Checks os.Getenv("JWT_SECRET")
                                  ↓
                    JWT_SECRET is empty ✗
                                  ↓
        ❌ Failed to generate token: JWT_SECRET not configured
                                  ↓
                    LoginScreen shows error to user
```

## Debug Commands

From PowerShell terminal:

```powershell
# Check if backend is running
Get-Process | Where-Object {$_.Name -like "*classroom*"}

# Kill backend if stuck
Stop-Process -Name classroom-server -Force
taskkill /IM classroom-server.exe /F

# Check if port 8080 is listening
Test-NetConnection localhost -Port 8080

# Test health endpoint
Invoke-WebRequest -Uri http://localhost:8080/health

# Check current working directory (for .env loading)
pwd

# See all environment variables
Get-ChildItem env: | grep JWT_SECRET
```

## Configuration Priorities

```
BackendLauncher looks for .env in this order:
1. .env (current directory)
2. ../.env (parent)
3. ../../.env (grandparent)
4. Executable directory/.env
5. System environment variable (if .env not found)

↓ When BackendLauncher starts backend:

Backend process receives environment from:
1. OS environment variables
2. godotenv.Load() from .env file

↓ JWT generation needs JWT_SECRET from:

1. os.Getenv("JWT_SECRET") 
2. Falls back to .env if not in os.Getenv()
```

## Monitoring

BackendLauncher provides these status variables:

```gdscript
BackendLauncher.is_backend_ready: bool
    ├─ true = Backend is responding to health checks
    └─ false = Not started or not healthy yet

BackendLauncher.backend_process_id: int
    ├─ > 0 = Process running with this PID
    └─ -1 = No process started

BackendLauncher.startup_time: float
    └─ Seconds elapsed since startup started
```

Check status anytime:
```gdscript
if BackendLauncher.is_backend_ready:
    print("Backend is ready!")
else:
    print("Waiting for backend...")
    await BackendLauncher.backend_ready
    print("Now it's ready!")
```

---

**Visual Summary:** Game → Check Backend → Not Running → Start It → Poll Health → Ready → Login! 🚀
