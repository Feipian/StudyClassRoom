# Backend Auto-Launch Troubleshooting - "Didn't Respond" Error

## Problem
```
❌ Backend started but didn't respond within 10 seconds
```

The backend process starts but never becomes healthy (doesn't respond to health checks).

## Common Causes & Solutions

### ✅ Solution 1: Check .env File

The backend needs JWT_SECRET to be loaded from the `.env` file.

**Check if .env exists:**
```powershell
ls learningClassRoomBackend-Go\.env
```

**If not found, create it:**
```powershell
copy learningClassRoomBackend-Go\.env.example learningClassRoomBackend-Go\.env
```

**Verify JWT_SECRET is set (open with notepad):**
```powershell
notepad learningClassRoomBackend-Go\.env
```

Should contain:
```
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
PORT=8080
DATABASE_PATH=./classroom.db
```

### ✅ Solution 2: Test Backend Manually

Start the backend manually to see what error it produces:

```powershell
cd learningClassRoomBackend-Go
.\classroom-server.exe
```

**Look for error messages in the console output.**

Common errors:
- `❌ Failed to initialize database` → Database permission issue
- `Failed to generate token: JWT_SECRET not configured` → .env file not loaded
- `address already in use` → Port 8080 already in use

### ✅ Solution 3: Check Port Conflicts

If port 8080 is already in use:

```powershell
# Check what's using port 8080
Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue

# Kill any existing process
Stop-Process -Name classroom-server -Force
taskkill /IM classroom-server.exe /F

# Then change PORT in .env
notepad learningClassRoomBackend-Go\.env
# Change: PORT=8081
```

Also update in Godot:
```gdscript
# In CloudAuthSystem.gd
const BACKEND_URL = "http://localhost:8081/api"

# In BackendLauncher.gd
const BACKEND_URL = "http://localhost:8081/health"
```

### ✅ Solution 4: Run Diagnostic

Use the diagnostic script to identify the issue:

1. In Godot, create a new Node in any scene
2. Attach script: `diagnostic_backend.gd`
3. Run it (F5)
4. Check console output for detailed diagnostics

This will:
- ✅ Check if executable exists
- ✅ Check if .env file exists
- ✅ Verify JWT_SECRET is set
- ✅ Attempt to start backend manually
- ✅ Test health endpoint
- ✅ Report any issues

### ✅ Solution 5: Build Executable

Make sure you've built the backend:

```powershell
cd learningClassRoomBackend-Go
go build -o classroom-server ./cmd/server/main.go
```

Verify it created the executable:
```powershell
ls classroom-server.exe
```

### ✅ Solution 6: Check Godot Permissions

On Windows, make sure:
- Godot project folder is **not** in restricted locations (Program Files, Windows folder)
- Godot has write permissions to create database file
- Anti-virus is not blocking executable

### ✅ Solution 7: Increase Timeout

If backend is slow to start, increase the timeout in BackendLauncher:

```gdscript
# In core/BackendLauncher.gd
const MAX_STARTUP_WAIT = 15  # Increase from 10 to 15 seconds
```

### ✅ Solution 8: Check for Multiple Instances

You might have multiple backend processes running:

```powershell
# List all classroom-server processes
Get-Process | Where-Object {$_.Name -like "*classroom*"}

# Kill all of them
Stop-Process -Name classroom-server -Force

# Restart Godot
```

## Step-by-Step Debug Procedure

### 1. Stop Everything
```powershell
# Kill any existing backend
Stop-Process -Name classroom-server -Force -ErrorAction SilentlyContinue

# Close Godot
```

### 2. Test Backend Manually
```powershell
cd learningClassRoomBackend-Go
.\classroom-server.exe
```

Wait 2-3 seconds and look for:
```
⇨ http server started on [::]:8080
```

**If you see this:**
- ✅ Backend works manually
- Issue is with Godot's auto-launcher
- Go to Solution 4 (Diagnostic)

**If you see an error:**
- ❌ Backend itself has problem
- Check .env file (Solution 1)
- Check JWT_SECRET is set
- Check database permissions

### 3. Test Health Endpoint Manually
While backend is running:

```powershell
# In another PowerShell window
Invoke-WebRequest -Uri http://localhost:8080/health
```

Should return:
```
StatusCode        : 200
StatusDescription : OK
```

**If it fails:**
- Backend is not listening
- Check PORT setting in .env
- Check firewall settings

### 4. Then Test from Godot
Press F5 and watch console output. It should now work.

## Console Output Guide

| Message | Meaning | Action |
|---------|---------|--------|
| `⚠️ Backend not responding` | Can't reach health endpoint | Check port 8080 |
| `✅ Backend process started` | Process created | Wait for health check |
| `Polling... (2.0/10 seconds)` | Still waiting | Normal, wait more |
| `❌ didn't respond within 10 sec` | Timeout | Check manual startup |
| `❌ Failed to create backend process` | Process creation failed | Check executable path |

## Quick Checklist

- [ ] .env file exists in `learningClassRoomBackend-Go/`
- [ ] JWT_SECRET is set in .env (not empty, 32+ chars)
- [ ] PORT=8080 in .env
- [ ] classroom-server.exe exists (built with `go build`)
- [ ] No other process using port 8080
- [ ] Godot project not in restricted directory
- [ ] No antivirus blocking executable
- [ ] Tried manual backend startup (works?)
- [ ] Health endpoint responds manually (try Invoke-WebRequest)
- [ ] Increased timeout if backend is slow

## If Nothing Works

1. Run the diagnostic script
2. Share the output
3. Manually start backend and copy error messages
4. Check that you followed all build steps:
   ```powershell
   cd learningClassRoomBackend-Go
   go build -o classroom-server ./cmd/server/main.go
   ```

## Prevention Tips

✅ Always test backend manually first:
```powershell
cd learningClassRoomBackend-Go
.\classroom-server.exe
```

✅ Keep .env file in backend folder with JWT_SECRET

✅ Check port isn't in use before starting Godot

✅ Use diagnostic script periodically

## Next Steps

Once backend starts successfully:
1. You should see: `✅ Backend is now ready!`
2. LoginScreen appears
3. You can register/login normally

If still having issues, try starting backend in terminal and keeping it running while you test Godot - that isolates the auto-launch from the backend startup.
