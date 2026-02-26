# 🐛 Go Backend Debugging Guide

## Problem
Using `classroom-server.exe` makes it hard to see errors and debug. Here are the best solutions!

---

## 🔥 Solution 1: Run from Source Code (RECOMMENDED)

This is the **best way** to debug! Run Go code directly instead of the `.exe`.

### Step 1: Open Terminal in Backend Folder

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
```

### Step 2: Run Go Code Directly

```powershell
go run ./cmd/server/main.go
```

### What You'll See
```
🚀 Starting Learning Classroom Backend...
📝 Loading configuration from environment...
✅ Database initialized successfully
🔗 Server listening on http://localhost:8080
```

### Advantages
✅ See console output immediately  
✅ Errors print to console with line numbers  
✅ Can add debug prints to code  
✅ Easy to restart (just press Ctrl+C and run again)  

---

## 🔥 Solution 2: Check Server Logs After Running EXE

If you're running the `.exe`, check what error it's showing:

### Step 1: Run EXE with Error Capture

```powershell
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
.\classroom-server.exe 2>&1 | Tee-Object -FilePath "server-error.log"
```

This saves all output (including errors) to `server-error.log`.

### Step 2: Check the Log File

```powershell
Get-Content server-error.log -Tail 50
```

---

## 🔥 Solution 3: Add Debug Logging to Your Code

Let me show you how to add debug output to your handlers!

### Example: Add Logging to Registration Handler

In `internal/api/handlers.go`, add debug prints:

```go
func (h *Handler) Register(c echo.Context) error {
    println("🔍 DEBUG: Register handler called")
    
    var req RegisterRequest
    if err := c.Bind(&req); err != nil {
        println("🔍 DEBUG: Failed to parse request body:", err.Error())
        return c.JSON(http.StatusBadRequest, map[string]string{
            "error": "Invalid request format",
        })
    }
    
    println("🔍 DEBUG: Request username:", req.Username)
    println("🔍 DEBUG: Request email:", req.Email)
    
    // Check if user exists
    var existingUser models.User
    if err := h.db.Where("username = ? OR email = ?", req.Username, req.Email).First(&existingUser).Error; err != nil {
        println("🔍 DEBUG: User not found (good) - creating new user")
    } else {
        println("🔍 DEBUG: User already exists!")
        return c.JSON(http.StatusConflict, map[string]string{
            "error": "Username or email already exists",
        })
    }
    
    // Continue with registration...
    println("🔍 DEBUG: Creating new user")
    // ... rest of code
}
```

---

## 🔥 Solution 4: VS Code Debugging (Professional Setup)

If you want to debug like a professional:

### Step 1: Install Go Extension in VS Code

```
Extensions → Search "Go" → Install "Go" by Go Team at Google
```

### Step 2: Install Debugger

```powershell
go install github.com/go-delve/delve/cmd/dlv@latest
```

### Step 3: Create `.vscode/launch.json`

In your backend folder, create folder `.vscode` and file `launch.json`:

```json
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Connect to Server",
            "type": "go",
            "request": "launch",
            "mode": "debug",
            "program": "${workspaceFolder}/cmd/server",
            "env": {},
            "args": [],
            "showLog": true,
            "trace": "verbose"
        }
    ]
}
```

### Step 4: Set Breakpoints and Debug

1. Open `cmd/server/main.go` in VS Code
2. Click left of line number to set breakpoint (red dot appears)
3. Press `F5` to start debugging
4. Run request from Godot (register/login)
5. Execution stops at breakpoint
6. Hover over variables to see values
7. Step through code with `F10`

---

## 🎯 Quick Debugging Checklist

### Is server running?
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/health" -UseBasicParsing
```
Should return `200 OK` with `{"status":"ok"}`

### Check if registration endpoint is working
```powershell
$body = @{username="test"; password="pass123"; email="test@test.com"} | ConvertTo-Json
Invoke-WebRequest -Uri "http://localhost:8080/api/auth/register" -Method Post -ContentType "application/json" -Body $body -UseBasicParsing
```

### Check database exists
```powershell
Test-Path "classroom.db"
```
Should return `True`

### Check recent database entries
```powershell
sqlite3 classroom.db "SELECT * FROM users ORDER BY created_at DESC LIMIT 5;"
```

---

## 📝 Most Common Go Backend Issues

### Issue 1: "Database connection failed"
**Cause:** `classroom.db` doesn't exist or wrong path  
**Fix:** Run server from backend folder where `classroom.db` is located
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
go run ./cmd/server/main.go
```

### Issue 2: "Port 8080 already in use"
**Cause:** Another server is running on port 8080  
**Fix:** Kill the process
```powershell
# Find process on port 8080
netstat -ano | findstr :8080

# Kill process (replace PID with actual number)
taskkill /PID 1234 /F
```

### Issue 3: "Godot gets 'Connection refused'"
**Cause:** Backend not running or on wrong port  
**Fix:** Start backend and verify with health check
```powershell
go run ./cmd/server/main.go
# In another terminal:
Invoke-WebRequest -Uri "http://localhost:8080/health" -UseBasicParsing
```

### Issue 4: "Email error not showing in Godot"
**Cause:** Backend returning `{"error":"..."}` but Godot looking for `{"message":"..."}`  
**Fix:** Already fixed in CloudAuthSystem.gd! Now checks both fields.

---

## 🚀 Recommended Debugging Workflow

### For Quick Testing (Fastest)
```powershell
# Terminal 1: Start backend with immediate output
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
go run ./cmd/server/main.go

# Terminal 2: Test API
$body = @{username="alice"; password="pass123"; email="alice@test.com"} | ConvertTo-Json
Invoke-WebRequest -Uri "http://localhost:8080/api/auth/register" -Method Post -ContentType "application/json" -Body $body -UseBasicParsing
```

### For Deep Debugging (Professional)
1. Open backend in VS Code
2. Set breakpoints in handlers
3. Press F5 to debug
4. Run request from Godot
5. Watch variables in VS Code

---

## 📊 File Locations

| What | Where |
|------|-------|
| Main server | `cmd/server/main.go` |
| API handlers | `internal/api/handlers.go` |
| Database | `classroom.db` |
| Configuration | `.env` |
| Go modules | `go.mod` and `go.sum` |

---

## 🎓 Next Steps

1. **Try Solution 1 first** (run from source code)
   ```powershell
   go run ./cmd/server/main.go
   ```

2. **Test registration error**
   - Try registering duplicate username
   - Watch console for output

3. **Add debug prints** if you need more info
   ```go
   println("🔍 DEBUG: Variable value:", someValue)
   ```

4. **If stuck:** Use Solution 4 (VS Code debugging) for professional debugging

---

## ✅ Success Indicators

When backend is working correctly, you should see:

```
🚀 Starting Learning Classroom Backend...
📝 Loading configuration from environment...
✅ Database initialized successfully
🔗 Server listening on http://localhost:8080
```

Then when Godot registers a user:

```
🔍 DEBUG: Register handler called
🔍 DEBUG: Request username: alice
🔍 DEBUG: Request email: alice@test.com
🔍 DEBUG: User not found (good) - creating new user
✅ User registered successfully
```

---

## 💡 Pro Tips

1. **Ctrl+C** stops the server gracefully
2. **go run** automatically rebuilds when you save Go files
3. Add `println()` statements for quick debugging (they appear in console)
4. Use `json.Marshal()` to print complex structures as JSON
5. Check `.env` file for configuration values

---

## Need More Help?

If you're still stuck:

1. **Take a screenshot** of the error
2. **Show the console output** from `go run ./cmd/server/main.go`
3. **Show the Godot console** output
4. **Check database** with `check-database.ps1`

Good luck debugging! 🎉
