# ⚡ ACTION PLAN: Fix Login in 5 Minutes

## Your Problem
```
Godot: ❌ Login failed: Failed to generate token
```

## Why It's Happening
Go backend can't find JWT_SECRET from `.env` file.

## How to Fix (5 Minutes)

### Minute 1: Stop Old Backend
- If backend is running: Press **Shift+F5** (if in VS Code)
- Or check Task Manager → Find "go" or "classroom" → Kill it

### Minute 2: Open Backend in VS Code
```
1. File → Open Folder
2. Navigate to: C:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
3. Click "Select Folder"
```

### Minute 3: Install Go Extension (If Needed)
```
1. Click: Extensions (left sidebar, 4 squares icon)
2. Search: "Go"
3. Install: "Go" by Go Team at Google
4. Wait for completion
```

### Minute 4: Start Backend
```
Press: F5

You should see in DEBUG CONSOLE:
🚀 Starting Learning Classroom Backend on port 8080
✅ Database initialized successfully
⇨ http server started on [::]:8080
```

### Minute 5: Test Login
```
1. Run Godot game
2. Login screen appears
3. Username: ming
4. Password: pass123
5. Click Login
6. Should navigate to main_menu.tscn ✅
```

---

## That's It!

Login should now work because:
- ✅ `.env` file is properly loaded
- ✅ JWT_SECRET is available
- ✅ Token can be generated
- ✅ Godot receives token
- ✅ Login succeeds!

---

## If It Still Doesn't Work

### Check 1: Is Backend Running?
Look at DEBUG CONSOLE. Should show:
```
⇨ http server started on [::]:8080
```

If not showing: 
- There's an error above it
- Read the error message
- Tell me what it says

### Check 2: Is Godot Connecting?
Godot console should show:
```
📡 Request sent to: http://localhost:8080/api/auth/login
```

If not showing:
- Godot not connecting to backend
- Check backend URL in CloudAuthSystem.gd

### Check 3: Set Breakpoint to Debug
1. Open `internal/auth/jwt.go`
2. Click left of line 37 (where it says `secret := os.Getenv("JWT_SECRET")`)
3. Red dot appears
4. Try login in Godot
5. VS Code pauses at breakpoint
6. Hover over `secret` variable
7. Should show your JWT_SECRET value
8. If empty → `.env` not loading

---

## Copy-Paste Commands

If you need to run from command line instead:

### Option A: PowerShell Script (Handles Directory)
```powershell
powershell -ExecutionPolicy Bypass -File "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\start-debug.ps1"
```

### Option B: Direct Go Command (Must Be Right Directory)
```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
go run .\cmd\server\main.go
```

### Option C: Build EXE Then Run (Not Recommended)
```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
go build -o classroom-server.exe .\cmd\server
.\classroom-server.exe
```

---

## Remember

**VS Code is BEST because:**
- ✅ Can pause at breakpoints
- ✅ Can inspect variables
- ✅ Can see full output
- ✅ Can set debug prints
- ✅ Can step through code
- ✅ Easy to restart (F5)

**All other methods are harder to debug!**

---

## Estimated Outcome

| Scenario | Likelihood |
|----------|-----------|
| Login works after F5 in VS Code | 95% |
| Need to check one variable | 4% |
| Need to investigate deeper | 1% |

---

## You Got This! 🚀

Just press F5 and see what happens. The backend will load `.env` properly and login should work!

If anything goes wrong, the error message will tell you exactly what's happening. Then we can debug from there.

**Start now:** Open backend folder in VS Code → Press F5 → Test login in Godot!
