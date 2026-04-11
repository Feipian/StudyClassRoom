# Backend Auto-Launch Setup Checklist

## Pre-Setup Requirements

- [ ] Godot 4.4.1 is installed
- [ ] Go 1.21+ is installed
- [ ] Backend source code exists in `learningClassRoomBackend-Go/`
- [ ] `.env` file exists in `learningClassRoomBackend-Go/`

## Step 1: Build Backend Executable

```powershell
cd learningClassRoomBackend-Go
go build -o classroom-server ./cmd/server/main.go
```

- [ ] Command executed without errors
- [ ] `classroom-server.exe` file created (for Windows)
- [ ] File size is > 10 MB (Go binaries are large)

**Verify:**
```powershell
ls classroom-server.exe
```

## Step 2: Verify .env File Configuration

Open `learningClassRoomBackend-Go\.env` and check:

- [ ] `JWT_SECRET` is set to a long random string (at least 32 chars)
  ```
  JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
  ```
- [ ] `PORT=8080` (or your desired port)
- [ ] `DATABASE_PATH=./classroom.db`
- [ ] File is NOT empty

**If .env is missing:**
```powershell
# Copy from example
copy .env.example .env

# Edit .env to set JWT_SECRET
notepad .env
```

## Step 3: Verify Godot Files Were Updated

Check `project.godot` contains BackendLauncher in autoload:

```
[autoload]

BackendLauncher="*res://core/BackendLauncher.gd"
SoundManager="*res://soundManager.gd"
NetworkController="*res://core/NetworkController.gd"
```

- [ ] `[autoload]` section exists
- [ ] `BackendLauncher="*res://core/BackendLauncher.gd"` is present
- [ ] BackendLauncher is listed FIRST (important for startup order)

**If missing:** Add it manually to project.godot

## Step 4: Verify New Files Exist

In Godot, check these files exist:

- [ ] `res://core/BackendLauncher.gd` (1,070 lines)
- [ ] `res://test_backend_launcher.gd` (optional, for testing)
- [ ] `res://BACKEND_AUTO_LAUNCH.md` (documentation)
- [ ] `res://BACKEND_AUTO_LAUNCH_SUMMARY.md` (quick start)
- [ ] `res://BACKEND_AUTO_LAUNCH_DIAGRAM.md` (diagrams)

## Step 5: Test Backend Manually

Before starting Godot, test that backend can start:

```powershell
cd learningClassRoomBackend-Go
.\classroom-server.exe
```

Expected output (wait 2-3 seconds):
```
🚀 Starting Learning Classroom Backend on port 8080

   ____    __
  / __/___/ /  ___
 / _// __/ _ \/ _ \
/___/\__/_//_/\___/ v4.15.0
⇨ http server started on [::]:8080
```

- [ ] Server starts without errors
- [ ] Server listens on port 8080
- [ ] No JWT_SECRET errors in output
- [ ] Database initializes: `✅ Database initialized successfully`

**Stop the server:**
Press `Ctrl+C`

## Step 6: Start Godot Game

Open Godot project and press F5 (or click Play).

**What you should see in console:**
```
🚀 BackendLauncher initializing...
📡 Checking backend health...
⚠️  Backend not responding, attempting to start...
🔄 Backend started, waiting for it to be ready...
✅ Backend is now ready!
```

- [ ] Console shows auto-launch messages
- [ ] No error messages about executable not found
- [ ] BackendLauncher says "✅ Backend is now ready!"

**If you see errors:**
See Troubleshooting section below

## Step 7: Test Login Screen

Once game loads, you should see login screen.

- [ ] Login screen appears (not an error message)
- [ ] Username/password fields are visible
- [ ] Buttons are clickable

## Step 8: Test Registration

In login screen:

1. Click "Register" tab (or button)
2. Enter:
   - Username: `testuser123`
   - Password: `password123`
   - Email: `test@example.com`
3. Click Register

**Expected result:**
- [ ] No error message
- [ ] Message says "Registration successful"
- [ ] Auto-logs you in and navigates to main menu

## Step 9: Test Login

If you didn't see auto-login, test manual login:

1. Go back to login screen
2. Enter:
   - Username: `testuser123`
   - Password: `password123`
3. Click Login

**Expected result:**
- [ ] No error message
- [ ] Navigates to main_menu.tscn
- [ ] Shows your username somewhere in UI
- [ ] No "Failed to generate token" errors

## Step 10: Verify Database Persistence

1. Close the game
2. Restart the game
3. Try logging in with same credentials

**Expected result:**
- [ ] Login still works
- [ ] User data persists (user exists in database)

## Troubleshooting Checklist

### "Backend executable not found"
- [ ] Built the executable: `go build -o classroom-server ./cmd/server/main.go`
- [ ] File exists: `learningClassRoomBackend-Go/classroom-server.exe`
- [ ] Correct path in BackendLauncher.gd

**Fix:**
```powershell
cd learningClassRoomBackend-Go
go build -o classroom-server ./cmd/server/main.go
```

### "Backend started but didn't respond"
- [ ] .env file has JWT_SECRET set
- [ ] .env file is in `learningClassRoomBackend-Go/` directory
- [ ] No typos in JWT_SECRET=... line
- [ ] Port 8080 is not already in use

**Fix:**
```powershell
# Check if port 8080 is in use
Test-NetConnection localhost -Port 8080

# Kill any existing process
Stop-Process -Name classroom-server -Force

# Restart Godot
# BackendLauncher will try again
```

### "JWT_SECRET not configured"
- [ ] .env file has `JWT_SECRET=...` line
- [ ] Value is NOT empty
- [ ] Value is at least 32 characters long
- [ ] No spaces before/after the = sign

**Fix:**
Edit `learningClassRoomBackend-Go\.env`:
```
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

### Backend runs but login fails
- [ ] Database file exists: `learningClassRoomBackend-Go/classroom.db`
- [ ] User was registered (check with previous steps)
- [ ] Correct username/password entered
- [ ] No typos in credentials

**Debug:**
```powershell
# Check database exists
ls learningClassRoomBackend-Go/classroom.db

# Manually register a test user
curl -X POST http://localhost:8080/api/auth/register `
  -H "Content-Type: application/json" `
  -d '{"username":"test","password":"test123","email":"test@test.com"}'
```

### LoginScreen never appears
- [ ] BackendLauncher is in autoload in project.godot
- [ ] BackendLauncher.gd file exists in core/ folder
- [ ] No syntax errors in BackendLauncher.gd
- [ ] Console shows "✅ Backend is now ready!" message

**Debug:**
Add this to any script to test:
```gdscript
func _ready():
    print("BackendLauncher exists:", get_node_or_null("/root/BackendLauncher") != null)
    print("Backend ready:", BackendLauncher.is_backend_ready)
```

### Want to disable auto-launch for development

Edit `core/BackendLauncher.gd`, find `_ensure_backend_running()`:
```gdscript
func _ensure_backend_running() -> void:
    print("📡 Checking backend health...")
    return  # ADD THIS LINE to disable auto-launch
    
    # Rest of code...
```

Then run backend separately:
```powershell
cd learningClassRoomBackend-Go
go run ./cmd/server/main.go  # or .\classroom-server.exe
```

## Performance Checklist

After everything works, verify performance:

- [ ] Game loads in < 3 seconds (including backend startup)
- [ ] No lag when logging in
- [ ] No memory leaks (check Task Manager)
- [ ] Backend cleanup on game close (no orphaned processes)

**Check for orphaned processes:**
```powershell
Get-Process | Where-Object {$_.Name -like "*classroom*"}
# Should show nothing after closing game
```

## Production Checklist

Before deploying:

- [ ] Change JWT_SECRET to a strong random value (32+ chars)
- [ ] Change `ENVIRONMENT=development` to `ENVIRONMENT=production`
- [ ] Disable debug logging if needed
- [ ] Set CORS_ORIGINS to your actual domain
- [ ] Use HTTPS for login (update CloudAuthSystem.gd)
- [ ] Database backed up regularly
- [ ] Error messages don't reveal sensitive info

## Final Verification

Run complete flow:

1. [ ] Close any running Godot instances
2. [ ] Close any running backend instances
3. [ ] Delete `learningClassRoomBackend-Go/classroom.db`
4. [ ] Start Godot (F5)
5. [ ] See auto-launch messages
6. [ ] Register new user
7. [ ] Login with that user
8. [ ] Close game
9. [ ] Verify no orphaned processes

Expected result: **Everything works!** ✅

## Support

If something goes wrong:

1. Check the console output (copy full error messages)
2. Check `learningClassRoomBackend-Go\.env` has JWT_SECRET
3. Run backend manually to see detailed errors
4. Check file paths are correct (case-sensitive on Linux/Mac)
5. Verify Go version: `go version` (should be 1.21+)

## Next Steps

After auto-launch is working:

- [ ] Implement user profile system
- [ ] Add leaderboard
- [ ] Add user statistics
- [ ] Implement other game features
- [ ] Test on different machines
- [ ] Consider containerization (Docker)

---

**Status: ✅ READY TO TEST**

Start Godot and watch it auto-launch the backend! 🚀
