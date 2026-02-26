# ⚡ Quick Start: Run Backend in VS Code RIGHT NOW

## The Problem
Login is failing with "Failed to generate token" because the Go backend isn't loading the JWT_SECRET properly.

## The Solution
Run the backend in VS Code instead of the `.exe` - it will load environment variables correctly and you can debug!

---

## 3 Steps to Get Started

### Step 1: Open Backend in VS Code

```
1. Click: File → Open Folder
2. Navigate to: C:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
3. Click: Select Folder
```

### Step 2: Install Go Extension (if not already there)

```
1. Click: Extensions icon (left sidebar, 4 squares)
2. Search: "Go"
3. Install: "Go" by Go Team at Google
4. Wait for it to install tools
```

### Step 3: Press F5 to Start Debugging

```
1. Press: F5
2. Look at bottom panel - should show:
   🚀 Starting Learning Classroom Backend on port 8080
   ✅ Database initialized successfully
   ⇨ http server started on [::]:8080
```

---

## Test It

Now:
1. Run Godot game
2. Try to login with username: `ming`, password: `pass123`
3. Watch VS Code console for output
4. Login should work! ✅

---

## If It Still Fails

### Check Step 1: JWT_SECRET Loaded

In VS Code Debug Console, you should see the database connecting.

### Check Step 2: Login Endpoint Called

When you try to login in Godot, VS Code console should show requests coming in.

### Set a Breakpoint

1. Open `internal/api/handlers.go`
2. Find `func (h *Handler) Login`
3. Click left of line number to set breakpoint (red dot)
4. Try to login from Godot
5. Execution pauses in VS Code
6. Hover over variables to see values

---

## Stop Server

Press **Shift+F5** or click red stop button

---

## Restart After Changes

1. Make changes to Go code
2. Press **Shift+F5** (stop)
3. Press **F5** (start)
4. Code auto-reloads!

---

## That's It!

VS Code running the backend is **WAY better** than the `.exe` because:
- ✅ See console output immediately
- ✅ Can set breakpoints
- ✅ Can inspect variables
- ✅ Easy to restart
- ✅ Environment variables load correctly

**Go try it now!** 🚀
