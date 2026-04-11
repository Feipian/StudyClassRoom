# 🔧 Backend Troubleshooting Guide

## ❌ Common Backend Issues & Solutions

### Issue 1: "Backend can't running" or Port 8080 Already in Use

**Error Message:**
```
❌ Failed to start server: listen tcp :8080: bind: Only one usage of each 
socket address (protocol/network address/port) is normally permitted.
```

**Cause:** 
Port 8080 is already being used by another process (old backend instance or other service)

**Solution:**

**Step 1: Find process using port 8080**
```powershell
Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
```

**Step 2: Kill the process**
```powershell
# If classroom-server.exe is using it:
taskkill /IM classroom-server.exe /F

# If another process (PID 12345) is using it:
taskkill /PID 12345 /F
```

**Step 3: Wait for port to be released**
```powershell
Start-Sleep -Seconds 3
```

**Step 4: Verify port is free**
```powershell
Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
# Should return nothing if port is free
```

**Step 5: Try running backend again**
```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
.\classroom-server.exe
```

---

### Issue 2: Backend Starts but Godot Says "Backend not responding"

**Error in Godot Console:**
```
⚠️ Backend started but didn't respond within 15 seconds
```

**Cause:** 
Backend is running but not responding to health checks

**Solution:**

**Step 1: Check if backend process exists**
```powershell
Get-Process classroom-server -ErrorAction SilentlyContinue
```

**Step 2: Test health endpoint manually**
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/health" -ErrorAction SilentlyContinue
```

Should return:
```
StatusCode        : 200
StatusDescription : OK
```

**Step 3: Check backend logs**
```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
.\classroom-server.exe 2>&1 | Tee-Object -FilePath backend.log
```

**Step 4: Look for errors in output**
Common issues:
- ❌ `Failed to initialize database` → Database corruption
- ❌ `JWT_SECRET not found` → .env file missing
- ❌ `permission denied` → Firewall blocking port 8080

---

### Issue 3: ".env file not found" or Environment Variables Not Loading

**Error Message:**
```
Error loading .env file
or
JWT_SECRET environment variable not found
```

**Cause:** 
- `.env` file doesn't exist in backend directory
- Backend is running from wrong directory
- .env file has wrong permissions

**Solution:**

**Step 1: Verify .env file exists**
```powershell
Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\.env"
```

Should return: `True`

**Step 2: Check .env content**
```powershell
Get-Content "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\.env"
```

Should show:
```
PORT=8080
DB_PATH=./classroom.db
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

**Step 3: Run backend from correct directory**
```powershell
# CORRECT:
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
.\classroom-server.exe

# WRONG (don't do this):
cd "c:\Users\HongMingWang\Documents\learning_classroom"
.\classroom-server.exe  # Will fail - can't find .env
```

**Step 4: If .env missing, create it**
```powershell
$envContent = @"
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
"@

$envContent | Out-File -FilePath "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\.env" -Encoding UTF8
```

---

### Issue 4: "classroom-server.exe not found" or Backend Won't Start

**Error Message:**
```
Cannot find file 'classroom-server.exe'
or
'classroom-server.exe' is not recognized as an internal or external command
```

**Cause:** 
- Backend executable hasn't been built (Go compilation failed)
- You're in the wrong directory
- Executable is corrupted or deleted

**Solution:**

**Step 1: Check if executable exists**
```powershell
Get-ChildItem "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom-server.exe"
```

Should show the file with size ~20-25 MB

**Step 2: If missing, rebuild backend**
```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
go build -o classroom-server.exe ./cmd/server
```

This will take 1-2 minutes.

**Step 3: Verify build succeeded**
```powershell
Get-ChildItem "classroom-server.exe" | Select-Object Name, Length
```

Should show file size ~20-25 MB

**Step 4: Try running again**
```powershell
.\classroom-server.exe
```

---

### Issue 5: Database Errors or "Failed to initialize database"

**Error Messages:**
```
❌ Failed to initialize database
or
database is locked
or
cannot open database file
```

**Cause:** 
- Database file is corrupted
- Permissions issue
- Database is locked by another process

**Solution:**

**Step 1: Check database file**
```powershell
Get-ChildItem "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom.db"
```

**Step 2: Delete corrupted database (backend will recreate it)**
```powershell
Remove-Item "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom.db" -Force -ErrorAction SilentlyContinue
```

**Step 3: Run backend - it will recreate database**
```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
.\classroom-server.exe
```

Should see:
```
✅ Database initialized successfully
🚀 Starting Learning Classroom Backend on port 8080
```

---

### Issue 6: Firewall or Antivirus Blocking Port 8080

**Symptoms:**
- Backend starts (no errors)
- Godot can't connect
- Windows firewall warning appears

**Solution:**

**Step 1: Allow through Windows Firewall**
```powershell
netsh advfirewall firewall add rule name="Backend Port 8080" dir=in action=allow protocol=tcp localport=8080
```

**Step 2: Allow classroom-server.exe**
```powershell
netsh advfirewall firewall add rule name="Backend Executable" dir=in action=allow program="c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom-server.exe" enable=yes
```

**Step 3: Check if Godot can connect now**

---

## ✅ Verification Checklist

Before opening Godot, verify all of these:

- [ ] No old backend processes running
- [ ] Port 8080 is free: `Get-NetTCPConnection -LocalPort 8080` (should return nothing)
- [ ] `.env` file exists in backend directory
- [ ] `.env` has JWT_SECRET, DB_PATH, PORT=8080
- [ ] `classroom-server.exe` file exists (20-25 MB)
- [ ] Backend directory is: `c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go`
- [ ] Database file `classroom.db` exists OR can be created
- [ ] Windows Firewall allows port 8080
- [ ] Antivirus isn't blocking the executable

**If all checked:** ✅ Backend is ready!

---

## 🚀 Quick Start: Get Backend Running Now

### Right Now (30 seconds):

```powershell
# 1. Kill any old processes
taskkill /IM classroom-server.exe /F 2>&1

# 2. Wait for port to be free
Start-Sleep -Seconds 3

# 3. Go to backend directory
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"

# 4. Start backend
.\classroom-server.exe
```

Should see:
```
2026/02/27 17:00:57 📂 Connecting to database at: ./classroom.db
2026/02/27 17:00:57 🔄 Running database migrations...
2026/02/27 17:00:57 ✅ Database initialized successfully
🚀 Starting Learning Classroom Backend on port 8080
```

When you see "Starting Learning Classroom Backend on port 8080", backend is ready! ✅

---

## 📋 Diagnostic Commands Reference

### Check if backend is running
```powershell
Get-Process classroom-server -ErrorAction SilentlyContinue
```

### Check if port 8080 is in use
```powershell
Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
```

### Kill backend
```powershell
taskkill /IM classroom-server.exe /F
```

### Test backend health
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/health"
```

### Check .env file exists
```powershell
Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\.env"
```

### Check if executable exists
```powershell
Test-Path "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom-server.exe"
```

### View backend logs
```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
.\classroom-server.exe 2>&1
```

---

## 🎯 When Backend Works Correctly

You should see in console:
```
2026/02/27 17:00:57 📂 Connecting to database at: ./classroom.db
2026/02/27 17:00:57 🔄 Running database migrations...
2026/02/27 17:00:57 ✅ Database initialized successfully
🚀 Starting Learning Classroom Backend on port 8080

   ____    __
  / __/___/ /  ___
 / _// __/ _ \/ _ \
/___/\__/_//_/\___/ v4.15.0
High performance, minimalist Go web framework
```

Then in Godot:
```
🚀 BackendLauncher initializing...
✅ Backend is now ready!
✓ CloudAuthSystem signals connected
```

---

## 💡 Pro Tips

1. **Always kill old processes first**
   ```powershell
   taskkill /IM classroom-server.exe /F
   Start-Sleep -Seconds 3
   ```

2. **Run from backend directory, not project root**
   ```powershell
   # ✅ CORRECT
   cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
   .\classroom-server.exe
   
   # ❌ WRONG
   cd "c:\Users\HongMingWang\Documents\learning_classroom"
   .\classroom-server.exe
   ```

3. **Check errors immediately**
   - If backend exits, scroll up to see the error
   - First errors are usually most important

4. **Keep terminal open after starting backend**
   - Backend runs in foreground
   - If terminal closes, backend dies
   - Use `isBackground=true` in Godot launcher to keep it running

5. **Reset database if corrupted**
   ```powershell
   Remove-Item "classroom.db" -Force
   # Backend will recreate on next start
   ```

---

## 🆘 Still Not Working?

If issues persist:

1. **Check this document** - Most issues are covered above
2. **Check main.go** - Look for error messages
3. **Rebuild backend**
   ```powershell
   cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
   go clean
   go build -o classroom-server.exe ./cmd/server
   ```
4. **Check for port conflicts**
   ```powershell
   netstat -ano | findstr :8080
   ```
5. **Try different port** (in .env: `PORT=8081`)

---

## 📞 Quick Reference Table

| Problem | Check This | Solution |
|---------|-----------|----------|
| Port 8080 in use | `Get-NetTCPConnection -LocalPort 8080` | `taskkill /IM classroom-server.exe /F` |
| .env missing | `Test-Path c:\..\\.env` | Create .env with required variables |
| Executable missing | `Test-Path c:\..\classroom-server.exe` | Rebuild: `go build -o classroom-server.exe ./cmd/server` |
| Database locked | `Get-ChildItem classroom.db` | Delete: `Remove-Item classroom.db -Force` |
| Health check fails | `Invoke-WebRequest http://localhost:8080/health` | Check backend console for errors |
| Firewall issue | Test from another terminal | Allow port 8080 in Windows Firewall |
| Working directory | `pwd` in backend directory | Always `cd` to backend directory first |

---

**Updated: 2026-02-27**
**Status: Ready to use**
**Difficulty: Easy - Most solutions are 1-2 commands**
