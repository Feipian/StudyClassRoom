# 🔧 Fix: "Failed to generate token" Error

## 🐛 The Problem

When you try to login in Godot, you get:
```
❌ Login failed: Failed to generate token
```

## 🔍 Root Cause

The Go backend can't find the `JWT_SECRET` environment variable. This happens because:

1. The `.env` file isn't being loaded properly
2. The Go server starts before environment variables are set
3. Running from EXE bypasses the `.env` loading

## ✅ The Solution: Use VS Code

VS Code properly loads environment variables when you press F5.

### Quick Fix (Do This Right Now):

1. **Close any running backend** (task manager or Shift+F5)

2. **Open backend folder in VS Code**
   ```
   File → Open Folder
   → C:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
   ```

3. **Install Go extension** (if you don't have it)
   - Extensions → Search "Go" → Install

4. **Press F5 to run with debugging**
   - This will properly load `.env` file
   - You'll see output like:
     ```
     🚀 Starting Learning Classroom Backend on port 8080
     ✅ Database initialized successfully
     ⇨ http server started on [::]:8080
     ```

5. **Test login from Godot**
   - Run Godot game
   - Login with: username=`ming`, password=`pass123`
   - Should work now! ✅

---

## 🔧 Alternative: Update .env File

If you want to use the PowerShell script, make sure JWT_SECRET is set:

**File: `.env`**

```properties
PORT=8080
DATABASE_PATH=./classroom.db

# JWT Configuration - MUST BE SET!
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
JWT_EXPIRY=24h
```

Then run:
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
go run .\cmd\server\main.go
```

---

## 🔍 Debug: Check if JWT_SECRET is Loaded

### Using VS Code Debugger:

1. Open `internal/auth/jwt.go`
2. Set breakpoint at line 37:
   ```go
   secret := os.Getenv("JWT_SECRET")  ← Click here to set breakpoint
   ```
3. Press F5 to debug
4. Try to login from Godot
5. When paused at breakpoint, hover over `secret`
6. Should show: `your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars`
7. If empty: `.env` file not loaded!

---

## 📝 How JWT_SECRET Works

The code checks for JWT_SECRET:

```go
secret := os.Getenv("JWT_SECRET")
if secret == "" {
    return "", fmt.Errorf("JWT_SECRET not configured")  ← This error!
}
```

If empty, it returns "Failed to generate token" error to Godot.

---

## 🎯 Recommended: Always Use VS Code

| Method | Why It Works | Why It Fails |
|--------|------------|------------|
| **VS Code F5** | ✅ Loads `.env` file properly | N/A |
| **go run cmd/server/main.go** | ✅ Loads `.env` file properly | ❌ Must be in right directory |
| **classroom-server.exe** | ❌ Doesn't load `.env` file | ❌ No environment variable support |
| **PowerShell script** | ⚠️ Sometimes works | ❌ Directory confusion |

---

## 🚀 Best Practice Going Forward

**Always run backend in VS Code:**

1. Open backend in VS Code
2. Press F5
3. Watch DEBUG CONSOLE for output
4. Can set breakpoints to debug
5. Restart with Shift+F5 then F5

This is how professional developers debug Go! 🎉

---

## Checklist to Fix Now

- [ ] Close running backend (Shift+F5 or task manager)
- [ ] Open backend folder in VS Code
- [ ] Install Go extension (if needed)
- [ ] Press F5 to run
- [ ] Wait for "http server started on [::]:8080"
- [ ] Run Godot game
- [ ] Try to login
- [ ] Should work now! ✅

---

## If Still Stuck

1. **Check DEBUG CONSOLE output** - should show:
   ```
   🚀 Starting Learning Classroom Backend on port 8080
   ✅ Database initialized successfully
   ⇨ http server started on [::]:8080
   ```

2. **Set breakpoint in login handler:**
   - Open `internal/api/handlers.go`
   - Find `func LoginUser`
   - Click left of line number
   - Try to login
   - Inspect variables

3. **Check if JWT_SECRET is loaded:**
   - Open `internal/auth/jwt.go`
   - Set breakpoint at line 37
   - Login from Godot
   - Hover over `secret` variable
   - Should NOT be empty!

---

## Summary

**The issue:** JWT_SECRET not being loaded  
**The fix:** Use VS Code to run the backend (press F5)  
**Time to fix:** 2 minutes  
**Debugging power:** You gain ability to see everything happening in real-time!  

**Do it now and login should work!** 🎉
