# 🚀 Quick Fix - Backend Not Responding (3 Steps)

## Your Error
```
❌ Backend started but didn't respond within 10 seconds
```

## Most Likely Cause
**JWT_SECRET is not set in .env file**

## 3-Step Fix

### Step 1: Open .env File
```powershell
cd learningClassRoomBackend-Go
notepad .env
```

### Step 2: Check JWT_SECRET Line
It should look like:
```
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

**If the line is missing or empty:** Add it!

### Step 3: Save and Close
Press Ctrl+S to save, then close Notepad

## Then Try Again
```
Press F5 in Godot
```

It should now work! You'll see:
```
✅ Backend is now ready!
```

---

## If That Didn't Work

### Check If .env File Exists
```powershell
ls learningClassRoomBackend-Go\.env
```

**If NOT found:**
```powershell
copy learningClassRoomBackend-Go\.env.example learningClassRoomBackend-Go\.env
notepad learningClassRoomBackend-Go\.env
```

Add these lines:
```
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
PORT=8080
DATABASE_PATH=./classroom.db
```

### Kill All Backend Processes
```powershell
Stop-Process -Name classroom-server -Force -ErrorAction SilentlyContinue
taskkill /IM classroom-server.exe /F -ErrorAction SilentlyContinue
```

### Test Backend Manually
```powershell
cd learningClassRoomBackend-Go
.\classroom-server.exe
```

**Look for this message (means it works):**
```
⇨ http server started on [::]:8080
```

**If you see error messages:**
- Read them carefully
- Most likely: JWT_SECRET related
- Fix: Add JWT_SECRET to .env

### Test Health Endpoint
```powershell
# While backend is running, open another PowerShell
Invoke-WebRequest -Uri http://localhost:8080/health
```

**Should show:**
```
StatusCode        : 200
StatusDescription : OK
```

---

## Checklist

- [ ] .env file exists in `learningClassRoomBackend-Go/`
- [ ] JWT_SECRET line exists and is not empty
- [ ] PORT=8080 is set
- [ ] No backend process running before Godot starts
- [ ] Backend starts manually: `.\classroom-server.exe`
- [ ] Health endpoint works: `Invoke-WebRequest -Uri http://localhost:8080/health`
- [ ] Close everything
- [ ] Start Godot fresh (F5)
- [ ] See "✅ Backend is now ready!"

---

## Full Debug Procedure

If above steps don't work, follow this:

```powershell
# 1. Stop everything
Stop-Process -Name classroom-server -Force -ErrorAction SilentlyContinue
# Wait 2 seconds

# 2. Check .env file
notepad learningClassRoomBackend-Go\.env
# Save and close

# 3. Test backend manually
cd learningClassRoomBackend-Go
.\classroom-server.exe
# Wait 3 seconds for startup

# 4. In NEW PowerShell window, test health
Invoke-WebRequest -Uri http://localhost:8080/health

# 5. If health check works, close backend (Ctrl+C)
# Then close Godot and all PowerShell windows

# 6. Start fresh Godot (F5)
```

---

## Backend Error Messages

**If you see this when running manually:**

### ❌ `JWT_SECRET not configured`
```
Fix: Add JWT_SECRET=... to .env file
```

### ❌ `address already in use`
```
Fix: Kill the process using port 8080
Stop-Process -Name classroom-server -Force
OR change PORT in .env to 8081
```

### ❌ `cannot open database`
```
Fix: Check folder permissions
OR delete classroom.db and restart
```

### ❌ Connection refused when testing health
```
Fix: Backend not listening yet
Wait longer (backend may need more time)
OR check .env PORT setting
```

---

## One More Thing...

Make sure the backend executable exists:
```powershell
ls learningClassRoomBackend-Go\classroom-server.exe
```

**If not found:**
```powershell
cd learningClassRoomBackend-Go
go build -o classroom-server ./cmd/server/main.go
```

Wait for build to complete, then try Godot again.

---

## Success!

When everything is working:
- ✅ See: `✅ Backend is now ready!` in console
- ✅ LoginScreen appears
- ✅ Can register/login normally
- ✅ No more timeout errors

---

**Problems?** Check TROUBLESHOOT_BACKEND_NOT_RESPONDING.md for detailed guide.
