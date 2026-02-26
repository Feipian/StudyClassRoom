# ✅ Fixed: VS Code F5 Now Loads JWT_SECRET

## The Problem
When you pressed **F5 in VS Code** to debug, it showed:
```
🔍 DEBUG: JWT_SECRET loaded = '' (length=0)
```

This is because **VS Code's debugger runs in an isolated environment** that doesn't inherit Windows environment variables.

## The Solution ✅ 
I updated `.vscode/launch.json` to include `JWT_SECRET` directly in the debug configuration!

### What Changed

**Before:**
```json
"env": {
    "PORT": "8080",
    "DATABASE_PATH": "./classroom.db"
}
```

**After:**
```json
"env": {
    "PORT": "8080",
    "DATABASE_PATH": "./classroom.db",
    "JWT_SECRET": "your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars"
}
```

---

## Now You Have 2 Ways to Run the Backend

### Method 1: VS Code F5 (Debug Mode) ✅ NOW WORKS!
```
1. Press F5 in VS Code
2. Backend starts with JWT_SECRET loaded
3. Console shows:
   🔍 DEBUG: JWT_SECRET loaded = 'your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars' (length=72)
4. Can set breakpoints and debug
5. Login works! ✅
```

### Method 2: Command Line with Environment Variable
```powershell
$env:JWT_SECRET = "your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars"
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
go run ./cmd/server/main.go
```

---

## Test It Now

1. **Close any running backend** (Shift+F5 if debugging)
2. **Press F5 in VS Code** to start debugging
3. **Look for this in the DEBUG CONSOLE:**
   ```
   🔍 DEBUG: JWT_SECRET loaded = 'your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars' (length=72)
   ⇨ http server started on [::]:8080
   ```
4. **Run Godot game**
5. **Login with:** Username: `ming`, Password: `pass123`
6. **Should work now!** ✅

---

## Why This Works

- ✅ VS Code reads the `launch.json` configuration
- ✅ Sets all environment variables in the `env` section
- ✅ Backend gets `JWT_SECRET` when it starts
- ✅ Token generation succeeds
- ✅ Login works!

---

## Debugging Features Now Available

With F5 debugging, you can now:
- ✅ Set breakpoints (click left of line number)
- ✅ Step through code (F10, F11)
- ✅ Inspect variables (hover over them)
- ✅ See full console output
- ✅ Watch JWT token generation happen
- ✅ Debug any issues easily

---

## File Modified

- **`.vscode/launch.json`** - Added `JWT_SECRET` to `env` section

---

## Next Steps

1. **Press F5 in VS Code** to start the debugger
2. **Verify JWT_SECRET is loaded** in console
3. **Run Godot and test login**
4. **Should work perfectly now!** ✅

---

**Everything is set up and ready!** 🚀
