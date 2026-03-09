# 🚀 Run Go Backend in VS Code (BEST WAY!)

## Why This is Better

✅ See all console output in real-time  
✅ Can set breakpoints and pause execution  
✅ Can inspect variables while paused  
✅ Easy to restart (just press F5 again)  
✅ Environment variables load correctly  
✅ Errors show with full stack traces  

---

## Step 1: Open Backend Folder in VS Code

```
File → Open Folder
→ Select: C:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
→ Click "Select Folder"
```

---

## Step 2: Install Go Extension (if not already installed)

1. Click Extensions (left sidebar icon that looks like 4 squares)
2. Search for "Go"
3. Install "Go" by Go Team at Google
4. It will ask to install other tools - click "Install All"

---

## Step 3: Start Debugging

### Option A: Press F5 (Easiest)
- Automatically runs the backend with debug mode
- You'll see console output immediately

### Option B: Use Debug Menu
1. Go to **Run → Start Debugging** (or press **F5**)
2. You'll see it says "Go Backend Server" at the top

---

## Step 4: See Console Output

The **DEBUG CONSOLE** at the bottom will show:

```
🚀 Starting Learning Classroom Backend on port 8080
✅ Database initialized successfully
⇨ http server started on [::]:8080
```

---

## Step 5: Test from Godot

While backend is running:
1. Run Godot game
2. Try to login
3. Watch VS Code console for output like:

```
📡 Request received: POST /api/auth/login
🔍 DEBUG: Username: ming
🔍 DEBUG: Checking credentials...
✅ Login successful!
📤 Sending response with token
```

---

## Set Breakpoints to Debug

### What are Breakpoints?

Breakpoints pause your program at a specific line so you can inspect variables.

### How to Set a Breakpoint

1. Open `internal/api/handlers.go`
2. Find the `Login` function
3. Click to the **LEFT** of a line number
4. A **red dot** appears
5. When that line runs, execution pauses

### When Paused

- Hover over variables to see their values
- Use these buttons:
  - ▶️ Continue (run until next breakpoint)
  - ⬇️ Step Over (execute next line)
  - ⬇️ Step Into (enter function)
  - ⬆️ Step Out (exit function)

---

## Example: Debug Login Failure

### 1. Set Breakpoint

Open `internal/api/handlers.go`:

```go
func (h *Handler) Login(c echo.Context) error {
    // Set breakpoint HERE ↓
    var req LoginRequest
    if err := c.Bind(&req); err != nil {
```

Click left of the line number where it says `var req LoginRequest`

### 2. Start Debugging

Press **F5**

### 3. Login from Godot

Run Godot game and try to login

### 4. Execution Pauses

Back in VS Code, execution pauses at your breakpoint

### 5. Inspect Variables

Hover over `req`, `err`, etc. to see values

### 6. Step Through

Press ⬇️ (Step Over) to go to next line

---

## Common Debug Workflow

```
1. Set breakpoint in Login handler
2. Press F5 to start debugging
3. Run Godot and try to login
4. VS Code pauses at breakpoint
5. Hover over variables to see values
6. Check if username/password are correct
7. Check if user exists in database
8. Check if token is being generated
9. Press ▶️ to continue or Ctrl+Shift+F5 to restart
```

---

## Stop Debugging

### Option A: Press Shift+F5
Stops the server

### Option B: Click Red Stop Button
Look for red stop button in VS Code top toolbar

### Option C: Close Terminal
Click X on DEBUG CONSOLE tab

---

## Restart Server

After making code changes:

1. Press **Shift+F5** (stop)
2. Press **F5** (start)
3. Code changes auto-reload!

---

## Keyboard Shortcuts

| Shortcut | Action |
|----------|--------|
| **F5** | Start debugging |
| **Shift+F5** | Stop debugging |
| **Ctrl+Shift+F5** | Restart debugging |
| **F10** | Step over |
| **F11** | Step into |
| **Shift+F11** | Step out |
| **Ctrl+K Ctrl+I** | Evaluate expression |

---

## View Debug Console

If you don't see the DEBUG CONSOLE:

1. Press **Ctrl+J** to open bottom panel
2. Click **DEBUG CONSOLE** tab

---

## Add Debug Print Statements

You can also add temporary debug output:

```go
fmt.Printf("🔍 DEBUG: Username = %s\n", req.Username)
fmt.Printf("🔍 DEBUG: Password length = %d\n", len(req.Password))
fmt.Printf("🔍 DEBUG: User found = %v\n", user != nil)
```

These will print to the DEBUG CONSOLE!

---

## Troubleshooting

### "Failed to locate debugging dependencies"
- VS Code will install them automatically
- Click "Install All" if prompted

### "Permission denied"
- Make sure you're running VS Code as Administrator
- Or grant folder permissions to VS Code

### Breakpoints don't pause execution
- Make sure you're in Debug mode (F5, not Ctrl+F5)
- Click Debug tab on left sidebar to see execution

### Can't see console output
- Press **Ctrl+J** to open bottom panel
- Click **DEBUG CONSOLE** tab

---

## Next Steps

1. **Open backend folder in VS Code**
   ```
   File → Open Folder → learningClassRoomBackend-Go
   ```

2. **Install Go extension**
   - Extensions → Search "Go" → Install

3. **Press F5 to start debugging**
   - You'll see console output immediately

4. **Set breakpoints** to inspect variables

5. **Run Godot** and test login

6. **Watch console** for real-time output

---

## Success Indicators

When everything is working:

```
[Running] /usr/local/go/bin/go run ./cmd/server/main.go

🚀 Starting Learning Classroom Backend on port 8080
✅ Database initialized successfully
⇨ http server started on [::]:8080

[Breakpoint hit at handlers.go:85]
> Login handler called
> Username: ming
> Password verified successfully
> Token generated
> Sending response...
```

---

## Pro Tips

1. **Pause button** stops all goroutines temporarily
2. **Variables panel** shows all local variables
3. **Call Stack** shows which function called what
4. **Goroutines** panel shows all running goroutines
5. **Debug Console** can execute expressions while paused

---

**This is the professional way to debug Go!** 🚀

Much better than running `.exe` because you can:
- ✅ See exactly what's happening
- ✅ Pause at any line
- ✅ Inspect all variables
- ✅ Step through code line by line
- ✅ Restart instantly with F5
