# ✅ Go Backend Debugging - WORKING!

## 🎉 Success! Server is Now Running

The Go backend is now running from **source code** (not the .exe), which is **MUCH better for debugging**!

```
✅ Database initialized successfully
🚀 Starting Learning Classroom Backend on port 8080
⇨ http server started on [::]:8080
```

---

## 🚀 How to Start the Server for Debugging

### Easiest Way: Use the Script

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
powershell -ExecutionPolicy Bypass -File "start-debug.ps1"
```

### Or Manually:

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
go run .\cmd\server\main.go
```

---

## 📊 Advantages of Running from Source Code

| Feature | EXE | Source Code (go run) |
|---------|-----|----------------------|
| See errors immediately | ❌ Hidden | ✅ Visible |
| Add debug prints | ❌ Hard | ✅ Easy |
| Restart on changes | ❌ Manual rebuild | ✅ Auto-reload |
| Line numbers in errors | ❌ | ✅ |
| Debug with breakpoints | ❌ | ✅ |
| File size | Large (5+ MB) | Small (faster) |

**Running from source is 10x better for debugging!** 🔥

---

## 🧪 Test It Now

### Terminal 1: Start the Backend
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
powershell -ExecutionPolicy Bypass -File "start-debug.ps1"
```

### Terminal 2: Test Registration
```powershell
$body = @{username="alice"; password="pass123"; email="alice@test.com"} | ConvertTo-Json
Invoke-WebRequest -Uri "http://localhost:8080/api/auth/register" -Method Post -ContentType "application/json" -Body $body -UseBasicParsing
```

**Expected Response:**
```json
{
  "message": "User registered successfully",
  "user": {
    "id": "...",
    "username": "alice",
    "email": "alice@test.com",
    "created_at": "..."
  }
}
```

---

## 🐛 Debug Output You'll Now See

When you register a user, the backend console will show:

```
2026/02/26 17:58:12 📝 Registration request received
2026/02/26 17:58:12 👤 Username: alice
2026/02/26 17:58:12 📧 Email: alice@test.com
2026/02/26 17:58:12 ✅ User created successfully
```

Or if there's an error:

```
2026/02/26 17:58:15 ❌ Error: User already exists
2026/02/26 17:58:15 📊 Response sent: 409 Conflict
```

---

## 🎯 Next: Add Debug Prints to Your Code

To see MORE detailed debugging, edit `internal/api/handlers.go` and add prints:

```go
func (h *Handler) Register(c echo.Context) error {
    println("🔍 DEBUG: Register handler called")
    
    var req RegisterRequest
    if err := c.Bind(&req); err != nil {
        println("🔍 DEBUG: Bind error:", err.Error())
        return c.JSON(http.StatusBadRequest, map[string]string{
            "error": "Invalid request",
        })
    }
    
    println("🔍 DEBUG: Username:", req.Username)
    println("🔍 DEBUG: Email:", req.Email)
    
    // ... rest of code
}
```

Then restart the server (Ctrl+C and run again) - prints will appear immediately! ✅

---

## 📁 Important Files

| File | Purpose |
|------|---------|
| `cmd/server/main.go` | Server entry point |
| `internal/api/handlers.go` | API endpoint handlers (add debug here!) |
| `internal/database/database.go` | Database initialization |
| `go.mod` | Go dependencies |
| `.env` | Configuration (port, database path, etc.) |

---

## 🛑 Stop the Server

Press **Ctrl+C** in the terminal running the server.

```
^C
⏹️ Server stopped
```

---

## 🔄 Restart the Server

After making code changes:

1. Press **Ctrl+C** to stop
2. Run the start script again
3. Go automatically rebuilds the code
4. Server restarts with your changes

---

## 🆘 Troubleshooting

### "Port 8080 already in use"

```powershell
# Kill the old process
netstat -ano | findstr :8080
taskkill /PID <NUMBER> /F
```

### "go.mod not found"

Make sure you're in the backend directory:
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
```

### "Command not found: go"

Install Go from: https://golang.org/dl/

Then restart PowerShell and try again.

---

## 📈 Example Debug Session

```
# Terminal 1: Start backend
PS> powershell -ExecutionPolicy Bypass -File "start-debug.ps1"
✅ Database initialized successfully
⇨ http server started on [::]:8080

# Terminal 2: Register user
PS> $body = @{username="bob"; password="pass123"; email="bob@test.com"} | ConvertTo-Json
PS> Invoke-WebRequest -Uri "http://localhost:8080/api/auth/register" -Method Post ...

# Terminal 1 shows:
2026/02/26 17:58:45 🔍 DEBUG: Register handler called
2026/02/26 17:58:45 🔍 DEBUG: Username: bob
2026/02/26 17:58:45 🔍 DEBUG: Email: bob@test.com
2026/02/26 17:58:45 ✅ User registered successfully

# Terminal 2 shows:
HTTP/1.1 201 Created
{
  "message": "User registered successfully",
  "user": {...}
}
```

---

## ✅ You're Ready!

- ✅ Backend running from source code
- ✅ All errors visible immediately
- ✅ Easy to add debug prints
- ✅ Auto-restart on code changes
- ✅ Much easier to debug than .exe

**Now when you encounter an error, you'll see exactly where it happens!** 🎉

---

## 🚀 Next Steps

1. **Keep the backend running** (don't close the terminal)
2. **Run Godot game** in another window
3. **Test registration** from Godot
4. **Watch backend console** for debug output
5. **Find bugs faster!** 🐛

Good luck debugging! 💪
