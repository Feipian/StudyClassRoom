# Backend - Quick Fix Guide

## Your Status: ✅ READY TO RUN

Based on diagnostic scan:
- ✅ Backend directory exists
- ✅ .env file configured correctly  
- ✅ Executable built (classroom-server.exe)
- ✅ Port 8080 is FREE
- ✅ Database file ready

---

## The Problem You Had

**Error:** "Backend seems can't running"

**Root Cause:** Port 8080 was being used by another process (old backend instance)

**Solution Applied:** Killed the old process with `taskkill /PID 37732 /F`

**Status Now:** ✅ Port is free and backend is ready!

---

## 🚀 GET BACKEND RUNNING NOW (2 minutes)

### Step 1: Open PowerShell
```
Win + R
powershell
```

### Step 2: Go to backend directory
```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
```

### Step 3: Run backend
```powershell
.\classroom-server.exe
```

### Step 4: Wait for startup message
You should see:
```
2026/02/27 17:00:57 📂 Connecting to database at: ./classroom.db
2026/02/27 17:00:57 🔄 Running database migrations...
2026/02/27 17:00:57 ✅ Database initialized successfully
🚀 Starting Learning Classroom Backend on port 8080
```

**When you see "Starting Learning Classroom Backend on port 8080" = ✅ BACKEND IS READY!**

---

## 📝 Important Notes

### Keep Terminal Open
- Do NOT close the terminal while backend is running
- Terminal closes = backend stops
- Just minimize it in background

### Check Health
While backend is running, open another terminal and test:
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/health"
```

Should return:
```
StatusCode        : 200
StatusDescription : OK
```

### If It Fails Again
Common issues:

**1. Port 8080 in use again**
```powershell
taskkill /IM classroom-server.exe /F
Start-Sleep -Seconds 3
# Then try running again
```

**2. "File not found" error**
```powershell
# Make sure you're in correct directory:
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
# Check file exists:
dir classroom-server.exe
# Then run
.\classroom-server.exe
```

**3. ".env not found" error**
```powershell
# .env must be in backend directory
Get-Content ".env"
# If it shows the file content = OK
# If "not found" = you're in wrong directory
```

---

## 🎮 Next: Open Godot

Once backend is running (and you see the startup message):

1. Open Godot Editor
2. Go to scenes/login/LoginScreen.tscn
3. Click Play (F5)
4. Watch Godot console for:
   ```
   🚀 BackendLauncher initializing...
   ✅ Backend is now ready!
   ✓ CloudAuthSystem signals connected
   ✓ LoginScreen ready
   ```

5. If you see those = **EVERYTHING IS WORKING!** ✅

---

## ⚡ Even Quicker: One-Command Start

Copy and run this entire command in PowerShell:

```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go" ; .\classroom-server.exe
```

---

## 🆘 Troubleshooting

| Error | Fix |
|-------|-----|
| "Port already in use" | `taskkill /IM classroom-server.exe /F` |
| "File not found" | Check you're in correct directory with `pwd` |
| ".env not found" | You're in wrong directory, use `cd` command above |
| "Failed to initialize database" | Delete `classroom.db`, backend will recreate it |
| Health check fails (HTTP error) | Check console output for error messages |

---

## 📚 For More Help

Read: `BACKEND_TROUBLESHOOTING_GUIDE.md`

It has:
- All common issues
- Step-by-step solutions
- Diagnostic commands
- Reference table

---

## ✅ Checklist: Backend Ready?

- [ ] I ran: `cd "c:\Users\...\learningClassRoomBackend-Go"`
- [ ] I ran: `.\classroom-server.exe`
- [ ] I see: "Starting Learning Classroom Backend on port 8080"
- [ ] Backend is still running (terminal is open)
- [ ] Ready to open Godot!

---

**Status: Backend is ready! 🚀**

**Next: Open Godot and press Play!**
