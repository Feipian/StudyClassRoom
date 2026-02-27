# Backend Startup Guide - Two Options

## ⚡ QUICK ANSWER

You have **TWO WAYS** to run the backend. Choose one:

### Option 1: Let Godot Auto-Launch (✅ RECOMMENDED)
**Best for:** Normal game development

1. Close any backend running in VS Code
2. Open Godot Editor
3. Click Play
4. Godot automatically launches backend on port 8080
5. ✅ Done! Backend works automatically

**Pros:**
- No extra setup
- Always matches Godot version
- Automatic cleanup when you close Godot
- Simple and foolproof

**Cons:**
- Backend logs mixed with Godot logs

---

### Option 2: Run Backend in VS Code (Manual)
**Best for:** Debugging backend independently

#### Step 1: Start Backend from Command Line
```bash
# In VS Code terminal, run:
start-backend.bat
```

Or manually:
```bash
# Navigate to backend directory
cd C:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go

# Build and run
go build -o classroom-server.exe ./cmd/server/main.go
.\classroom-server.exe
```

#### Step 2: Disable Godot Auto-Launch
Edit `scripts/managers/BackendLauncher.gd` and change:

```gdscript
const AUTO_START_BACKEND: bool = true   # Change to FALSE
```

to:

```gdscript
const AUTO_START_BACKEND: bool = false   # Now Godot won't auto-start
```

#### Step 3: Start Godot
- Open Godot
- Click Play
- Godot will **detect** your running backend and use it
- ✅ Done!

**Pros:**
- Backend runs independently
- See backend logs separately
- Can restart backend without restarting Godot
- Better for backend debugging

**Cons:**
- Need to remember to start backend before Godot
- Extra setup step

---

## ✅ Verify Backend is Working

Test the health endpoint:

```bash
# Run this to check if backend is responding:
powershell -Command "Invoke-WebRequest http://localhost:8080/health"
```

**Success looks like:**
```
StatusCode        : 200
StatusDescription : OK
Content           : {"status":"ok"}
```

**Failure looks like:**
```
Invoke-WebRequest : Unable to connect to the remote server
```

---

## 🚨 Current Problem (Your Situation)

Your VS Code terminal shows:
```
GetFileAttributesEx ./cmd/server/main.go: The system cannot find the path specified.
```

**This means:** Backend is NOT running. You tried to run it from the wrong directory.

**Solution:** Use `start-backend.bat` which handles the directory change automatically.

---

## 📝 Quick Troubleshooting

| Problem | Solution |
|---------|----------|
| `Port 8080 already in use` | Kill old process: `taskkill /IM classroom-server.exe /F` |
| `go not found` | Install Go from https://golang.org/dl/ |
| `main.go not found` | Run from backend directory: `cd learningClassRoomBackend-Go` |
| `.env file not found` | Create `.env` in backend directory with `JWT_SECRET=your_secret` |
| Backend won't start | Check `JWT_SECRET` is set in `.env` file |
| Godot keeps trying to launch backend | Set `AUTO_START_BACKEND = false` in BackendLauncher.gd |

---

## 🎯 RECOMMENDED WORKFLOW

For best experience during development:

1. **Use Option 1 (Auto-Launch) for most work**
   - Simpler
   - Fewer moving parts
   - Less configuration

2. **Use Option 2 (Manual) only when debugging backend**
   - When you need to see backend logs
   - When you want to test backend independently
   - When you want to use Go debugger

---

## 📋 Checklist

- [ ] Understand the two options
- [ ] Choose Option 1 OR Option 2
- [ ] If Option 1: Just open Godot and play
- [ ] If Option 2: Run `start-backend.bat` first, then set `AUTO_START_BACKEND = false`
- [ ] Test with health check: `powershell -Command "Invoke-WebRequest http://localhost:8080/health"`
- [ ] See `StatusCode: 200` in response
- [ ] Open Godot and click Play
- [ ] See `✅ Backend is already running!` message
- [ ] Login screen appears
- [ ] Try to login (should work or show proper error)

---

## 🆘 Still Not Working?

If you still see "Backend not responding", here's the diagnostic:

```powershell
# Check if anything is listening on port 8080
netstat -ano | findstr :8080

# If you see output, something is listening. If not, backend isn't running.
# Then check the backend logs:
cat .\learningClassRoomBackend-Go\server.log
```

---

**Need help?** Let me know which option you choose and I'll walk you through it!
