# Backend Auto-Launch Setup - Quick Summary

## What Was Done

✅ **Created `BackendLauncher.gd`** - Autoload script that:
- Checks if backend is running via health endpoint (`/health`)
- Automatically starts `classroom-server.exe` if not running
- Waits for backend to become healthy
- Emits signals when ready or failed

✅ **Updated `project.godot`** - Added BackendLauncher to autoload

✅ **Updated `LoginScreen.gd`** - Now waits for backend before showing login UI

✅ **Created `BACKEND_AUTO_LAUNCH.md`** - Complete documentation

✅ **Created `test_backend_launcher.gd`** - Test script to verify setup

## How to Use Right Now

### Step 1: Build the Backend Executable
```powershell
cd learningClassRoomBackend-Go
go build -o classroom-server ./cmd/server/main.go
```

This creates `classroom-server.exe` which BackendLauncher will auto-start.

### Step 2: Ensure .env File Exists
Verify `learningClassRoomBackend-Go\.env` has JWT_SECRET:
```
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

### Step 3: Start Godot Game
Press F5 in Godot or click Play button.

**What you'll see:**
```
⏳ LoginScreen: Waiting for backend to be ready...
(shows "Starting backend server..." message)

🚀 BackendLauncher initializing...
📡 Checking backend health...
⚠️  Backend not responding, attempting to start...
🔄 Backend started, waiting for it to be ready...
✅ Backend is now ready!
```

Then login screen appears and you can login normally.

## How It Works

1. **Game Starts** → Godot loads all autoload scripts
2. **BackendLauncher._ready()** → Checks health endpoint
3. **Health Check Fails** → Backend not running
4. **Start Backend** → Launches `classroom-server.exe`
5. **Poll Health** → Every 0.5 seconds, checks if ready
6. **Backend Ready** → Emits `backend_ready` signal
7. **LoginScreen._ready()** → Waits for `backend_ready` signal
8. **Login UI Appears** → User can now login

## Troubleshooting

**"Backend executable not found"**
→ Run: `cd learningClassRoomBackend-Go && go build -o classroom-server ./cmd/server/main.go`

**"Backend started but didn't respond"**
→ Check `learningClassRoomBackend-Go\.env` has JWT_SECRET set

**Want to debug backend separately?**
→ Start it manually first:
```powershell
cd learningClassRoomBackend-Go
.\classroom-server.exe
```
Then start Godot - it will detect backend is already running.

**Want to disable auto-launch during development?**
→ Edit `core/BackendLauncher.gd`, go to `_ensure_backend_running()`, add `return` at the start

## Files Modified

| File | Change |
|------|--------|
| `core/BackendLauncher.gd` | **NEW** - Auto-launcher script |
| `project.godot` | Added `BackendLauncher="*res://core/BackendLauncher.gd"` to autoload |
| `LoginScreen.gd` | Updated `_ready()` to wait for backend |
| `BACKEND_AUTO_LAUNCH.md` | **NEW** - Full documentation |
| `test_backend_launcher.gd` | **NEW** - Test script |

## Test It

Create a test scene with this node:
```gdscript
extends Node

func _ready():
    # This will print if backend auto-launch is working
    await load("res://test_backend_launcher.gd").new().test_backend_launcher()
```

Or just start the game normally - you'll see all the debug messages in the Godot console.

## What Gets Auto-Killed

When Godot closes, the backend process is automatically terminated:
```gdscript
func _exit_tree() -> void:
    if backend_process_id > 0:
        OS.kill(backend_process_id)
```

So you don't have to manually kill the process.

## Next Steps

1. ✅ Build backend: `go build -o classroom-server ./cmd/server/main.go`
2. ✅ Ensure `.env` file has JWT_SECRET
3. ✅ Press F5 to start game
4. ✅ Watch console for auto-launch messages
5. ✅ Login should now work automatically!

---

**Ready?** Press F5 in Godot and watch the magic happen! 🚀
