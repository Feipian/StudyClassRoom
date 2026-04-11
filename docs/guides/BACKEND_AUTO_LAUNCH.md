# Backend Auto-Launch Guide

## Overview

When you start your Godot game, it will **automatically**:
1. Check if the Go backend server is running
2. If not running, automatically start it
3. Wait for the backend to be ready
4. Then proceed with login/authentication

## How It Works

### Architecture

```
Game Start
    ↓
BackendLauncher (Autoload)
    ├─ Check health: GET http://localhost:8080/health
    ├─ If healthy → Continue
    └─ If not → Start classroom-server.exe
        └─ Wait for health check to pass
            ↓
LoginScreen
    └─ Wait for BackendLauncher.wait_for_backend()
        ↓
CloudAuthSystem
    └─ Now safe to make auth requests
```

### Files Created/Modified

**New File: `core/BackendLauncher.gd`**
- Autoload script that runs at game startup
- Checks backend health via HTTP request
- Automatically starts `classroom-server.exe` if needed
- Signals when backend is ready

**Modified: `project.godot`**
- Added `BackendLauncher` to autoload list
- Runs before any other scene

**Modified: `LoginScreen.gd`**
- Updated `_ready()` to wait for `BackendLauncher.wait_for_backend()`
- Shows "Starting backend server..." while waiting

## How to Use

### Option 1: Normal Game Start (Recommended)
```
1. Open Godot editor
2. Press F5 or click Play
3. LoginScreen automatically waits for backend
4. Backend starts automatically if not running
5. Login/Register normally
```

### Option 2: Pre-Start Backend (If Preferred)
```
1. In terminal, start backend manually:
   cd learningClassRoomBackend-Go
   go run ./cmd/server/main.go
   
   OR use the executable:
   cd learningClassRoomBackend-Go
   .\classroom-server.exe

2. Then start Godot game
3. BackendLauncher detects it's already running
4. Game proceeds immediately
```

## Configuration Options

Edit `core/BackendLauncher.gd` to customize behavior:

```gdscript
# Timeout waiting for backend to start (seconds)
const MAX_STARTUP_WAIT = 10

# How often to check if backend is ready (seconds)
const CHECK_INTERVAL = 0.5

# Backend health check URL
const BACKEND_URL = "http://localhost:8080/health"

# Executable paths (platform-specific)
const BACKEND_EXECUTABLE_WIN = "learningClassRoomBackend-Go/classroom-server.exe"
const BACKEND_EXECUTABLE_LINUX = "learningClassRoomBackend-Go/classroom-server"
const BACKEND_EXECUTABLE_MAC = "learningClassRoomBackend-Go/classroom-server"
```

## Troubleshooting

### "Backend executable not found"
**Problem:** Game shows error that executable not found

**Solution:**
```powershell
# Build the backend executable
cd learningClassRoomBackend-Go
go build -o classroom-server ./cmd/server/main.go
```

Then restart the game.

### "Backend started but didn't respond"
**Problem:** Backend process starts but doesn't become healthy

**Solution:**
1. Check backend folder for `.env` file with JWT_SECRET
2. Check console output in Godot for error messages
3. Manually run backend to see errors:
   ```powershell
   cd learningClassRoomBackend-Go
   .\classroom-server.exe
   ```

### Backend won't start on other ports
**Problem:** Port 8080 already in use

**Solution:** Edit `.env` file in backend folder:
```
PORT=8081
```

Also update `CloudAuthSystem.gd`:
```gdscript
const BACKEND_URL = "http://localhost:8081/api"
```

And update `BackendLauncher.gd`:
```gdscript
const BACKEND_URL = "http://localhost:8081/health"
```

### Manually Stop/Restart Backend

From within Godot script:
```gdscript
# Retry backend startup
BackendLauncher.retry_backend()

# Check if backend is ready
if BackendLauncher.is_backend_ready:
    print("Backend is ready!")

# Wait for backend signal
await BackendLauncher.backend_ready
```

### View Backend Logs

The backend process runs in the background. To see logs:

**Option 1: Run backend separately**
```powershell
cd learningClassRoomBackend-Go
.\classroom-server.exe
```

**Option 2: Check if process exists
```powershell
Get-Process | Where-Object {$_.Name -like "*classroom*"}
```

**Option 3: In Godot console
The BackendLauncher prints status messages:
- ✅ Backend is already running!
- ⚠️ Backend not responding, attempting to start...
- ✅ Backend is now ready!
- ❌ Backend started but didn't respond...

## How to Kill Backend Process

If backend gets stuck:

**PowerShell:**
```powershell
Stop-Process -Name classroom-server -Force
# OR
taskkill /IM classroom-server.exe /F
```

**Or restart Godot** - BackendLauncher will kill the process on exit.

## Development Tips

### Disable Auto-Launch During Development
If you want to run backend separately (for better debugging):

**In `BackendLauncher.gd`, edit `_ensure_backend_running()`:**
```gdscript
# Return early to skip auto-launch
return
```

Then run backend in terminal:
```powershell
cd learningClassRoomBackend-Go
go run ./cmd/server/main.go
```

### Monitor Backend Health
Add this to any script to check backend status:
```gdscript
func _ready():
    # Wait for backend
    if await BackendLauncher.wait_for_backend():
        print("✅ Backend ready")
    else:
        print("❌ Backend failed")

func _process(_delta):
    # Check current status
    if BackendLauncher.is_backend_ready:
        print("Backend is still running")
    else:
        print("Backend is not ready")
```

## Signals

`BackendLauncher` emits two signals:

```gdscript
# Emitted when backend becomes healthy and ready
signal backend_ready

# Emitted if backend fails to start
signal backend_failed(error: String)
```

Use them like this:
```gdscript
func _ready():
    BackendLauncher.backend_ready.connect(_on_backend_ready)
    BackendLauncher.backend_failed.connect(_on_backend_failed)

func _on_backend_ready():
    print("✅ Backend is ready!")

func _on_backend_failed(error: String):
    print("❌ Backend failed:", error)
```

## Platform Support

✅ **Windows** - Uses `classroom-server.exe`
✅ **Linux** - Uses `classroom-server` 
✅ **macOS** - Uses `classroom-server`

The script auto-detects your platform using `OS.get_name()`.

## Performance Impact

- **First startup:** ~1-2 seconds (time to start backend process)
- **Subsequent startups:** Instant (backend already running, health check only)
- **Background:** Auto-launcher runs as autoload, minimal CPU/memory

## What's Next?

1. ✅ Build the backend executable:
   ```powershell
   cd learningClassRoomBackend-Go
   go build -o classroom-server ./cmd/server/main.go
   ```

2. ✅ Make sure `.env` file exists with `JWT_SECRET` set

3. ✅ Start the Godot game - backend will auto-start!

4. ✅ Test login/register functionality

---

**Questions?** Check the console output in Godot - BackendLauncher logs every step of the startup process.
