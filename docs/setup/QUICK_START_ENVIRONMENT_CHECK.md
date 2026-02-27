# 🎯 Quick Start - Backend Environment Verification

## The Problem You Asked

> "How to make sure when godot launch backend, environment is working correct?"

## The Answer

When Godot launches the backend, it needs to verify **7 critical things**. Here's how to ensure they all work:

---

## ✅ Quick Verification (30 seconds)

### Step 1: Run the Verification Script

Open PowerShell and run:

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\verify-backend-env.ps1
```

This checks all 8 critical items:
- ✅ .env file exists
- ✅ JWT_SECRET is configured
- ✅ Database path is correct
- ✅ PORT is set
- ✅ Port 8080 is available
- ✅ Backend executable is built
- ✅ Backend directory is accessible
- ℹ️  (Optional) Manual test instructions

**Output Example:**

```
═══════════════════════════════════════════════════════════
  Backend Environment Verification Tool
═══════════════════════════════════════════════════════════

1️⃣  Checking .env file...
   ✅ .env exists at: c:\...\learningClassRoomBackend-Go\.env

2️⃣  Checking JWT_SECRET configuration...
   ✅ JWT_SECRET is configured
      Value: your-super-secret...

3️⃣  Checking database configuration...
   ✅ DB_PATH is configured
      Path: ./classroom.db
   ✅ Database file exists

4️⃣  Checking port configuration...
   ✅ PORT is configured to: 8080

5️⃣  Checking if port 8080 is available...
   ✅ Port 8080 is available

6️⃣  Checking backend executable...
   ✅ Executable exists: c:\...\classroom-server.exe
      Size: 12.34 MB
      Modified: 2/27/2026 4:05:00 PM

7️⃣  Checking backend directory access...
   ✅ Backend directory is accessible
      Path: c:\...\learningClassRoomBackend-Go
      Files: 45

📋 Summary:
   ✅ Passed: 7
   ⚠️  Warnings: 0
   ❌ Issues: 0

✅ All critical checks passed! Environment is ready.

You can now:
   1. Open Godot Editor
   2. Press Play to start the game
   3. Backend will launch automatically
   4. Check console for '✅ Backend is now ready!' message
```

---

## 🎮 In Godot - What to Watch For

When you press **Play** in Godot, watch the **Console** for these messages:

### ✅ Success Sequence

```
🚀 BackendLauncher initializing...
📡 Checking backend health...

🔍 Environment Verification:
   ✅ .env file found
   ✅ JWT_SECRET configured (your-super-secret...)
   ✅ Database exists
   ✅ Backend executable found

🎯 Starting backend from: learningClassRoomBackend-Go/classroom-server.exe
📂 Backend directory: c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\
✅ Found .env file in backend directory
✅ Backend process started with PID: 12345
⏳ Waiting for backend to start (this may take 1-2 seconds)...
   Polling... (0.5/15 seconds)
   Polling... (1.0/15 seconds)
✅ Backend is now ready!

✓ CloudAuthSystem signals connected
✓ LoginScreen ready
```

### ❌ Problems to Watch For

**Problem 1: Port Already In Use**
```
❌ Backend started but didn't respond within 15 seconds
💡 Troubleshooting tips:
   3. Check if port 8080 is already in use
```

**Solution:**
```powershell
taskkill /IM classroom-server.exe /F
Start-Sleep -Seconds 2
# Then restart Godot
```

**Problem 2: Missing JWT_SECRET**
```
❌ Backend started but didn't respond within 15 seconds
💡 Troubleshooting tips:
   1. Check that JWT_SECRET is set in .env file
```

**Solution:**
```powershell
# Edit the .env file and make sure JWT_SECRET is set
notepad c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\.env
# Add or update: JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

**Problem 3: Backend Executable Missing**
```
❌ Backend executable not found at: learningClassRoomBackend-Go/classroom-server.exe
💡 Please build the backend first:
   Windows: cd learningClassRoomBackend-Go && go build -o classroom-server ./cmd/server/main.go
```

**Solution:**
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
go build -o classroom-server.exe ./cmd/server/main.go
# Then restart Godot
```

---

## 🔧 What BackendLauncher Checks (Now With Diagnostics!)

The BackendLauncher now performs **environment verification** before attempting to start the backend:

### Step 1: Check Backend Health
```
📡 Checking backend health...
```
Tries to connect to `http://localhost:8080/health`
- ✅ If responding → Backend already running, use it
- ❌ If not responding → Need to start backend

### Step 2: Verify Environment
```
🔍 Environment Verification:
   ✅ .env file found
   ✅ JWT_SECRET configured
   ✅ Database exists
   ✅ Backend executable found
```

Checks that all required environment is in place before starting

### Step 3: Start Backend Process
```
🎯 Starting backend from: learningClassRoomBackend-Go/classroom-server.exe
📂 Backend directory: c:\...\learningClassRoomBackend-Go\
```

Launches backend from correct directory (so `.env` can be found)

### Step 4: Wait for Startup
```
⏳ Waiting for backend to start (this may take 1-2 seconds)...
   Polling... (0.5/15 seconds)
   Polling... (1.0/15 seconds)
```

Polls health endpoint up to 15 seconds

### Step 5: Success
```
✅ Backend is now ready!
```

Backend is now responding and ready for authentication

---

## 📋 The 7 Things Being Checked

When Godot launches the backend, the BackendLauncher verifies:

| # | Check | Why Important | Location |
|---|-------|---------------|----------|
| 1 | ✅ .env file exists | Backend needs environment variables | `learningClassRoomBackend-Go/.env` |
| 2 | ✅ JWT_SECRET configured | Needed for token signing | In `.env` file |
| 3 | ✅ DB_PATH set | Database file location | In `.env` file |
| 4 | ✅ PORT set | Server listening port | In `.env` file (default: 8080) |
| 5 | ✅ Port 8080 available | Can't bind if in use | System network check |
| 6 | ✅ Executable exists | Backend binary is built | `classroom-server.exe` |
| 7 | ✅ Working directory | Backend finds `.env` and database | Auto-set by launcher |

---

## 🚀 Complete Workflow

### Before Starting Godot

1. **Run verification script** (1 minute)
   ```powershell
   .\verify-backend-env.ps1
   ```
   
2. **Fix any issues** (if any found)
   - ❌ .env missing → Create it
   - ❌ Port in use → Kill old process
   - ❌ Exe missing → Build backend

3. **Verify all ✅** before proceeding

### Starting Godot

1. **Open Godot Editor**
2. **Press Play** (F5)
3. **Watch Console** for environment verification messages
4. **Look for** "✅ Backend is now ready!" message
5. **Proceed** when that message appears

### Testing

1. **Backend is running?** ✅ You see "✅ Backend is now ready!"
2. **Port working?** ✅ No "port in use" errors
3. **JWT working?** ✅ CloudAuthSystem initializes
4. **Database working?** ✅ No database errors
5. **Environment working?** ✅ All green messages

---

## 🆘 Troubleshooting Quick Reference

| Error Message | Cause | Fix |
|---|---|---|
| `.env file NOT found` | .env doesn't exist | Create file with correct variables |
| `JWT_SECRET not found` | JWT_SECRET not in .env | Add: `JWT_SECRET=your-super-secret-key` |
| `Backend executable NOT found` | Not built yet | Run: `go build -o classroom-server.exe ./cmd/server/main.go` |
| `Port 8080 is IN USE` | Old process still running | Run: `taskkill /IM classroom-server.exe /F` |
| `Backend started but didn't respond` | Environment issue | Run verification script again |
| `Backend directory NOT accessible` | Permission issue | Check folder permissions |

---

## 📊 Environment Variables Explained

### JWT_SECRET
```
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```
- **Purpose:** Signing authentication tokens
- **Required:** YES
- **Default:** None - must be set
- **Production:** Use strong random value (32+ chars)

### DB_PATH
```
DB_PATH=./classroom.db
```
- **Purpose:** Location of SQLite database
- **Required:** YES
- **Must be relative:** `./classroom.db` (runs from backend directory)
- **Auto-created:** If database doesn't exist

### PORT
```
PORT=8080
```
- **Purpose:** Which port to listen on
- **Default:** 8080
- **Must be available:** Check with verification script

### ENVIRONMENT
```
ENVIRONMENT=development
```
- **Purpose:** Dev vs production settings
- **Development:** More logging, verbose errors
- **Production:** Minimal logging, quiet errors

### LOG_LEVEL
```
LOG_LEVEL=debug
```
- **Purpose:** How much logging detail
- **Options:** debug, info, warn, error
- **Development:** Use debug

### CORS_ORIGINS
```
CORS_ORIGINS=http://localhost:*,http://127.0.0.1:*
```
- **Purpose:** Which origins can access backend
- **Development:** Allow localhost
- **Production:** Restrict to your domain

---

## 🎯 Success Checklist

Before you consider the environment "working correctly":

- [ ] Verification script shows all ✅
- [ ] Godot starts without errors
- [ ] Console shows environment verification messages
- [ ] Console shows "✅ Backend is now ready!"
- [ ] CloudAuthSystem initializes
- [ ] No "file not found" errors
- [ ] No "port in use" errors
- [ ] No JWT-related errors
- [ ] Login screen appears
- [ ] Can type username/password

When all these are ✅ your environment is working correctly!

---

## 📚 Where to Find More Info

| Topic | File |
|-------|------|
| **Complete setup guide** | `docs/setup/BACKEND_ENVIRONMENT_SETUP.md` |
| **Verification script** | `verify-backend-env.ps1` |
| **BackendLauncher code** | `scripts/managers/BackendLauncher.gd` |
| **Backend .env config** | `learningClassRoomBackend-Go/.env` |
| **Backend source** | `learningClassRoomBackend-Go/cmd/server/main.go` |

---

## 🚀 Next Steps

1. **Now:** Run `.\verify-backend-env.ps1` to check everything
2. **Then:** Fix any issues it reports
3. **Next:** Open Godot and press Play
4. **Finally:** Watch console for "✅ Backend is now ready!"

---

**Question:** "How to make sure when godot launch backend, environment is working correct?"

**Answer:** 
1. Run the verification script
2. Fix any red ❌ issues
3. Open Godot and press Play
4. Watch console for the "✅ Backend is now ready!" message
5. When you see that message, environment is 100% working correctly! ✨

