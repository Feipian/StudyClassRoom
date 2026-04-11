# ⚡ Quick Debug Reference

## Start Here (Pick One)

### Option 1: See Errors Immediately (EASIEST)
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
go run ./cmd/server/main.go
```
✅ Shows all errors and output right away  
✅ Press Ctrl+C to stop  
✅ Auto-restarts when you change code  

---

### Option 2: Run EXE But Save Errors
```powershell
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
.\classroom-server.exe 2>&1 | Tee-Object -FilePath "error.log"
# Check later: cat error.log
```

---

### Option 3: Professional Debugging (VS Code)
1. Open backend folder in VS Code
2. Install Go extension
3. Create breakpoints (click left of line number)
4. Press F5 to debug
5. Run Godot request
6. Execution pauses at breakpoint

---

## Common Commands

| Command | What It Does |
|---------|-------------|
| `go run ./cmd/server/main.go` | Run server from source (BEST) |
| `go build ./cmd/server` | Build EXE |
| `.\classroom-server.exe` | Run the EXE |
| `Ctrl+C` | Stop server |
| `go test ./...` | Run tests |
| `go fmt ./...` | Format code |

---

## Check If Working

### Health Check
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/health" -UseBasicParsing
# Should return: {"status":"ok"}
```

### Try Registration
```powershell
$body = @{username="test"; password="pass123"; email="test@test.com"} | ConvertTo-Json
Invoke-WebRequest -Uri "http://localhost:8080/api/auth/register" -Method Post -ContentType "application/json" -Body $body -UseBasicParsing
```

---

## Debug Output Format

Add prints to see what's happening:

```go
println("🔍 DEBUG: Registration request received")
println("🔍 DEBUG: Username:", req.Username)
println("🔍 DEBUG: Email:", req.Email)
println("🔍 DEBUG: User exists:", userExists)
```

Output in console:
```
🔍 DEBUG: Registration request received
🔍 DEBUG: Username: alice
🔍 DEBUG: Email: alice@test.com
🔍 DEBUG: User exists: false
```

---

## What Each Output Means

| Output | Meaning |
|--------|---------|
| `🚀 Starting Learning Classroom Backend...` | Server starting |
| `✅ Database initialized successfully` | Database connected |
| `🔗 Server listening on http://localhost:8080` | Ready to receive requests |
| `[connection refused]` | Backend not running |
| `[port 8080 already in use]` | Another app using port 8080 |

---

## Fastest Debugging Process

1. **Start server:**
   ```powershell
   go run ./cmd/server/main.go
   ```

2. **Watch console for errors**

3. **Test from Godot** (register/login)

4. **Look at console output** - see what happened

5. **Make changes to code** (like adding more prints)

6. **Press Ctrl+C** to stop

7. **Run `go run` again** - changes auto-reload

---

## Still Stuck?

1. Show me the output from `go run ./cmd/server/main.go`
2. Show me the Godot console errors
3. Show me what API response you got
4. I can help fix it! 🎉

---

**Key Point:** Running from `go run` (source code) is **10x easier** to debug than the `.exe`!
