# Fixes Applied - CloudAuthSystem and Backend Initialization

## Date: February 27, 2026

### Issues Fixed

#### 1. **CloudAuthSystem Not Initialized Error** ✅
**Problem:** User clicked login button and got "CloudAuthSystem not initialized" error.

**Root Cause:** The `_on_login_pressed()` function was being called before `_initialize_cloud_auth()` had completed. The initialization was happening asynchronously, but the button press didn't wait for it to finish.

**Solution Applied:**
- Added `is_cloud_auth_ready: bool = false` flag to track initialization state
- Updated `_initialize_cloud_auth()` to set `is_cloud_auth_ready = true` after signals are connected
- Updated `_on_login_pressed()` to wait for `is_cloud_auth_ready` before proceeding
- Updated `_on_register_pressed()` to wait for `is_cloud_auth_ready` before proceeding
- Added timeout protection (5 second max wait) to prevent infinite waiting

**Files Modified:**
- `LoginScreen.gd` - Added initialization state tracking and wait logic

#### 2. **Backend Not Running in Correct Directory** ✅
**Problem:** Backend started but couldn't find `.env` file and database, causing health check timeouts.

**Root Cause:** `OS.create_process()` was launching the executable from the Godot project directory instead of the backend directory. The backend requires being in its own directory to find `.env` and `./classroom.db`.

**Solution Applied:**
- Modified `_start_backend_server()` to use `cmd /c` (Windows) or `sh -c` (Unix) to change directory before starting backend
- Command now: `cmd /c "cd /d {backend_dir} && {executable}"`
- This ensures `.env` file is found and database initializes correctly

**Files Modified:**
- `BackendLauncher.gd` - Fixed backend startup to use proper working directory

#### 3. **Double Backend Initialization** ✅
**Problem:** BackendLauncher was initializing twice, showing duplicate messages and starting multiple backend processes.

**Root Cause:** Autoload system may create duplicate instances in some scenarios.

**Solution Applied:**
- Added static `_already_initialized: bool = false` variable to prevent global double initialization
- Instance-level `is_initializing` flag maintains local protection
- First instance to initialize sets the static flag, subsequent instances skip initialization but still emit signals

**Files Modified:**
- `BackendLauncher.gd` - Added static initialization guard

#### 4. **Insufficient Backend Startup Time** ✅
**Problem:** Backend was timing out during health checks because 10 seconds wasn't enough time for database initialization.

**Root Cause:** Database migrations can take longer, especially on first run.

**Solution Applied:**
- Increased `MAX_STARTUP_WAIT` from 10 to 15 seconds
- Gives backend more time to initialize without being too long for user experience

**Files Modified:**
- `BackendLauncher.gd` - Extended timeout from 10s to 15s

### Technical Details

#### CloudAuthSystem Initialization Flow (Fixed)
```
LoginScreen._ready()
  ↓
Wait for BackendLauncher.wait_for_backend()
  ↓
await _initialize_cloud_auth()
  ├─ Load CloudAuthSystem script
  ├─ Create instance and add to root
  ├─ Wait 2 frames for child to be added
  ├─ Connect signals (auth_success, auth_failed)
  └─ Set is_cloud_auth_ready = true  ← KEY FIX
  ↓
User clicks Login button
  ↓
_on_login_pressed()
  ├─ Check is_cloud_auth_ready flag
  ├─ If false, wait up to 5 seconds for it to become true
  └─ Proceed with login
```

#### Backend Startup Process (Fixed)
```
BackendLauncher._ensure_backend_running()
  ↓
Check if backend healthy (http://localhost:8080/health)
  ↓
If not healthy, start backend:
  ├─ Get absolute path to classroom-server.exe
  ├─ Get absolute path to backend directory
  └─ OS.create_process("cmd", ["/c", "cd /d {dir} && {exe}"])
       ↑ This ensures .env is found
  ↓
Wait up to 15 seconds for backend to respond to health check
  ↓
When health check passes, emit backend_ready signal
```

### Testing Checklist

- [ ] Run Godot
- [ ] Observe BackendLauncher starts backend automatically
- [ ] Observe LoginScreen waits for backend
- [ ] Observe CloudAuthSystem initializes (check console for ✓ messages)
- [ ] Try clicking login button → should work without "not initialized" error
- [ ] Try registering → should work without "not initialized" error
- [ ] Check no duplicate backend processes in Task Manager
- [ ] Backend should initialize database on first run

### Console Output Expected

When everything is working correctly, you should see:

```
🚀 BackendLauncher initializing...
📡 Checking backend health...
⚠️  Backend not responding, attempting to start...
🎯 Starting backend from: learningClassRoomBackend-Go/classroom-server.exe
✅ Found .env file in backend directory
✅ Backend process started with PID: XXXXX
🔄 Backend started, waiting for it to be ready...
   Polling... (1.0/15 seconds)
   Polling... (2.0/15 seconds)
   ...
✅ Backend is now ready!
⏳ LoginScreen: Waiting for backend to be ready...
✅ Backend is ready!
CloudAuthSystem not found in root, creating new instance...
✓ CloudAuthSystem created and added to root
✓ CloudAuthSystem signals connected
✓ LoginScreen ready (auto-login disabled)
```

Then when you click login:
```
⏳ CloudAuthSystem to initialize is true (since wait is skipped)
🔐 Attempting login for: {username}
```

### Known Limitations

- Backend startup requires 15 seconds max wait time (can be adjusted in BackendLauncher)
- CloudAuthSystem initialization waits max 5 seconds in login/register (can be adjusted in LoginScreen)
- Double initialization protection uses static variable (survives scene reloads)

### Files Modified Summary

1. **LoginScreen.gd**
   - Added `is_cloud_auth_ready` flag
   - Updated `_initialize_cloud_auth()` to set flag when ready
   - Updated `_on_login_pressed()` to wait for initialization
   - Updated `_on_register_pressed()` to wait for initialization

2. **BackendLauncher.gd**
   - Added static `_already_initialized` flag
   - Updated `_ready()` to use static flag
   - Updated `_start_backend_server()` to use proper working directory
   - Increased `MAX_STARTUP_WAIT` to 15 seconds
