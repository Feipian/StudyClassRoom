# ✅ Backend Environment Setup - Complete Guide

## Overview

When Godot launches the backend, several environment checks must pass for the backend to work correctly:

1. ✅ .env file exists in backend directory
2. ✅ JWT_SECRET is configured
3. ✅ Database path is correct
4. ✅ Port 8080 is available
5. ✅ Backend executable is built
6. ✅ Working directory is correct
7. ✅ Environment variables are loaded

---

## Part 1: Backend Environment File (.env)

### Location
```
learningClassRoomBackend-Go/.env
```

### What It Should Contain

```properties
# Server Configuration
PORT=8080
ENVIRONMENT=development

# Database
DB_PATH=./classroom.db
DB_TYPE=sqlite

# JWT Configuration
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
JWT_EXPIRY=24h

# Logging
LOG_LEVEL=debug

# CORS
CORS_ORIGINS=http://localhost:*,http://127.0.0.1:*
```

### Verify .env Exists
```powershell
# PowerShell command to verify
Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\.env"
```

✅ Should return `True`

---

## Part 2: JWT_SECRET Configuration

### Why It's Critical
- Backend uses JWT_SECRET to sign authentication tokens
- Backend cannot start without this environment variable
- CloudAuthSystem will fail if JWT tokens are invalid

### Current Value
```
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

### For Production (Best Practice)
Generate a strong random key:
```powershell
# PowerShell - Generate random 32-character secret
$secret = -join ((1..32) | ForEach-Object { [char][int](Get-Random -InputObject (48..57 + 65..90 + 97..122)) })
Write-Host "New JWT_SECRET: $secret"
```

Then update `.env`:
```properties
JWT_SECRET=your-new-random-32-char-key-here
```

### Verify JWT_SECRET is Set
When backend starts, look for:
```
✅ Server running with JWT enabled
✅ JWT_SECRET loaded from .env
```

---

## Part 3: Database Configuration

### Location
```
learningClassRoomBackend-Go/classroom.db
```

### How Database Gets Created
The backend automatically creates `classroom.db` on first run:

1. Backend starts
2. Looks for `classroom.db` in working directory
3. If not found, creates it
4. Runs migrations to set up tables
5. Ready to accept connections

### Verify Database Works
```powershell
# PowerShell - Check if database file exists
Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom.db"
```

✅ Should return `True` after backend runs once

### Database Location in .env
```properties
DB_PATH=./classroom.db
```

⚠️ **Important:** Must be `./classroom.db` (relative path) so it looks in the working directory

---

## Part 4: Port Configuration

### Which Port?
```
PORT=8080
```

### Check If Port is Free
```powershell
# PowerShell - Check if port 8080 is in use
Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
```

✅ Should return nothing if port is available

### If Port is Already In Use
Kill the old process:
```powershell
# Force kill old process on port 8080
taskkill /IM classroom-server.exe /F
Start-Sleep -Seconds 2
```

Then verify port is free:
```powershell
Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
```

---

## Part 5: Backend Executable

### Verify Build Status
```powershell
# PowerShell - Check if executable exists
Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom-server.exe"
```

✅ Should return `True`

### Build Backend If Missing
```powershell
# Navigate to backend directory
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go

# Build the executable
go build -o classroom-server.exe ./cmd/server/main.go
```

**This creates `classroom-server.exe` in the backend directory**

### Check Executable Permissions
Executable should be readable and runnable:
```powershell
# PowerShell - Get file info
Get-Item ".\classroom-server.exe" | Select-Object -Property Name, Length, LastWriteTime
```

---

## Part 6: Working Directory Configuration

### How BackendLauncher Sets Working Directory

The BackendLauncher uses this code to start the backend from the correct directory:

```gdscript
# For Windows:
var cmd = 'cd /d %s && %s' % [backend_dir, absolute_path]
pid = OS.create_process("cmd", PackedStringArray(["/c", cmd]))

# For Linux/Mac:
var cmd = 'cd %s && %s' % [backend_dir, absolute_path]
pid = OS.create_process("sh", PackedStringArray(["-c", cmd]))
```

### Why Working Directory Matters
✅ Backend reads `.env` from current directory
✅ Backend creates `classroom.db` in current directory  
✅ Backend logs are written to current directory
✅ All relative paths work correctly

### Current Backend Directory
```
c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\
```

---

## Part 7: Environment Variable Loading

### How Backend Loads Environment Variables

The Go backend uses `godotenv` library to load `.env` file:

```go
// From main.go
if err := godotenv.Load(); err != nil {
    log.Println("No .env file found")
    // Uses defaults
}

// Read from environment
jwtSecret := os.Getenv("JWT_SECRET")
port := os.Getenv("PORT")
dbPath := os.Getenv("DB_PATH")
```

### What Gets Loaded
✅ `JWT_SECRET` - for token signing
✅ `PORT` - server port (8080)
✅ `DB_PATH` - database file location
✅ `ENVIRONMENT` - dev/prod setting
✅ `LOG_LEVEL` - logging verbosity
✅ `CORS_ORIGINS` - allowed origins

---

## Complete Environment Verification Checklist

### Before Godot Launches Backend

- [ ] `.env` file exists in `learningClassRoomBackend-Go/`
- [ ] `JWT_SECRET` is set in `.env`
- [ ] `DB_PATH=./classroom.db` in `.env`
- [ ] `PORT=8080` in `.env`
- [ ] Port 8080 is not in use
- [ ] `classroom-server.exe` exists and is built
- [ ] Backend directory is accessible

### When Godot Starts the Game

Watch the console for these messages:

```
🚀 BackendLauncher initializing...
📡 Checking backend health...
🎯 Starting backend from: learningClassRoomBackend-Go/classroom-server.exe
📂 Backend directory: c:\...\learningClassRoomBackend-Go\
✅ Found .env file in backend directory
✅ Backend process started with PID: XXXX
⏳ Waiting for backend to start (this may take 1-2 seconds)...
   Polling... (0.5/15 seconds)
   Polling... (1.0/15 seconds)
✅ Backend is now ready!
```

### What Means Success

✅ "✅ Backend is now ready!" appears in console
✅ No error messages about .env or JWT_SECRET
✅ No error messages about database
✅ No error messages about port 8080
✅ "✓ CloudAuthSystem signals connected" appears next

---

## Troubleshooting Environment Issues

### Problem: "❌ .env file not found"

**Solution:**
```powershell
# Create .env file with correct content
$envContent = @"
PORT=8080
ENVIRONMENT=development
DB_PATH=./classroom.db
DB_TYPE=sqlite
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
JWT_EXPIRY=24h
LOG_LEVEL=debug
CORS_ORIGINS=http://localhost:*,http://127.0.0.1:*
"@

$envPath = "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\.env"
Set-Content -Path $envPath -Value $envContent

# Verify it was created
Test-Path $envPath
```

### Problem: "Backend started but didn't respond"

**Check these things in order:**

1. **Port 8080 in use?**
   ```powershell
   Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
   ```
   If something is listening, kill it:
   ```powershell
   taskkill /IM classroom-server.exe /F
   ```

2. **Backend executable exists?**
   ```powershell
   Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom-server.exe"
   ```
   If not, build it:
   ```powershell
   cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
   go build -o classroom-server.exe ./cmd/server/main.go
   ```

3. **Can backend start manually?**
   ```powershell
   cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
   .\classroom-server.exe
   ```
   Watch for error messages about JWT_SECRET or database

4. **JWT_SECRET configured?**
   ```powershell
   # Check .env
   Get-Content ".\learningClassRoomBackend-Go\.env" | Select-String "JWT_SECRET"
   ```
   Should show the JWT_SECRET line

### Problem: "CloudAuthSystem not initialized"

**This means backend is responding but environment variables aren't properly configured**

Check:
1. JWT_SECRET is valid in .env
2. Backend is running from correct directory
3. Try restarting Godot

---

## How to Monitor Backend Environment

### Check Backend Log Output

The backend writes to console. When Godot launches it, you should see:

```
[INFO] Server starting on port 8080
[INFO] JWT_SECRET loaded from environment
[INFO] Database initialized: classroom.db
[INFO] Running migrations...
[OK] All migrations complete
[INFO] Server listening on [::]:8080
```

### Monitor Real-Time

While game is running:
```powershell
# PowerShell - Monitor process
Get-Process | Where-Object { $_.ProcessName -like "*classroom*" }
```

### Check Working Directory of Running Process

```powershell
# Get process information
$process = Get-Process | Where-Object { $_.ProcessName -eq "classroom-server" }
if ($process) {
    Get-WmiObject Win32_Process -Filter "ProcessId=$($process.Id)" | Select-Object CommandLine, WorkingDirectory
}
```

---

## Environment Verification Script

Create a PowerShell script to verify everything:

```powershell
# File: verify-backend-env.ps1

Write-Host "🔍 Backend Environment Verification" -ForegroundColor Cyan
Write-Host ""

# Check .env exists
$envPath = "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\.env"
if (Test-Path $envPath) {
    Write-Host "✅ .env file exists" -ForegroundColor Green
} else {
    Write-Host "❌ .env file NOT found at: $envPath" -ForegroundColor Red
    exit 1
}

# Check JWT_SECRET is set
$jwtSecret = (Get-Content $envPath | Select-String "JWT_SECRET" | ForEach-Object { $_.Line })
if ($jwtSecret) {
    Write-Host "✅ JWT_SECRET is set" -ForegroundColor Green
} else {
    Write-Host "❌ JWT_SECRET not found in .env" -ForegroundColor Red
}

# Check executable exists
$exePath = "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom-server.exe"
if (Test-Path $exePath) {
    Write-Host "✅ Backend executable exists" -ForegroundColor Green
} else {
    Write-Host "❌ Backend executable NOT found at: $exePath" -ForegroundColor Red
}

# Check if port 8080 is free
$portInUse = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
if ($portInUse) {
    Write-Host "⚠️  Port 8080 is IN USE (will be freed when old process killed)" -ForegroundColor Yellow
    Write-Host "   Process: $($portInUse.OwningProcess)" -ForegroundColor Yellow
} else {
    Write-Host "✅ Port 8080 is free" -ForegroundColor Green
}

Write-Host ""
Write-Host "✅ Environment verification complete!" -ForegroundColor Green
```

Save as `verify-backend-env.ps1` and run:
```powershell
.\verify-backend-env.ps1
```

---

## Summary

### What Godot Checks When Launching Backend

1. ✅ **Backend executable exists** at `learningClassRoomBackend-Go/classroom-server.exe`
2. ✅ **Port 8080 is available** (not in use)
3. ✅ **Working directory is correct** (`learningClassRoomBackend-Go/`)
4. ✅ **.env file exists** in backend directory
5. ✅ **JWT_SECRET is configured** (read from .env)
6. ✅ **Database path is correct** (`./classroom.db` relative to working directory)

### What Backend Checks When Starting

1. ✅ **Loads .env file** for environment variables
2. ✅ **Reads JWT_SECRET** for token signing
3. ✅ **Creates/opens database** at configured path
4. ✅ **Initializes tables** (runs migrations)
5. ✅ **Binds to port 8080** and starts listening
6. ✅ **Ready for requests** on `/health` endpoint

### When Everything Works

```
Game Start → BackendLauncher starts → Process launched in correct directory
→ Backend loads .env → JWT_SECRET configured → Database initialized
→ Server listens on 8080 → Health check succeeds → Backend ready signal
→ CloudAuthSystem initializes → LoginScreen ready → Player can login ✅
```

---

## Next Steps

1. **Verify environment** using the checklist above
2. **Run the verification script** to confirm everything is set up
3. **Start Godot** and watch console for backend startup messages
4. **Test login** to ensure JWT authentication works
5. **Monitor** for any "environment not initialized" errors

If you see the "✅ Backend is now ready!" message, your environment is configured correctly! 🎉

