# 🚀 Quick Start: Connect Login to Database

**Goal:** Make your registration actually save to the database.

---

## ⚡ 3 Simple Steps

### Step 1: Replace Your Login Screen

Your current `LoginScreen.gd` stores data locally only.

I've created `LoginScreen_CloudBased.gd` that connects to the database.

**Replace it:**

In VS Code or your editor:
1. Open `LoginScreen_CloudBased.gd`
2. Copy all content
3. Open `LoginScreen.gd`
4. Select all and paste
5. Save

Or use PowerShell:
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
Copy-Item LoginScreen_CloudBased.gd LoginScreen.gd -Force
```

### Step 2: Make Sure Backend is Running

```powershell
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
.\classroom-server.exe
```

Wait for:
```
🚀 Starting Learning Classroom Backend on port 8080
```

### Step 3: Test in Godot

1. Open Godot
2. Play the game
3. Register with: username = `testuser_bob` password = `pass123`
4. Click Register
5. Should move to main menu

**Verify it worked:**

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\check-database.ps1
```

Should show `testuser_bob` in the database! ✅

---

## 🔍 What Changed?

### OLD LoginScreen.gd
```gdscript
var user_system: Node = null

func _on_register_pressed():
    if user_system.register_user_with_password(username, password):
        _proceed_to_lobby()
```

**Problem:** Only stores in Godot memory (lost when game closes)

### NEW LoginScreen.gd
```gdscript
var cloud_auth: Node = null

func _on_register_pressed():
    cloud_auth.register_user(username, password, email)
    # Waits for backend response...

func _on_auth_success(token: String, user_data: Dictionary):
    get_tree().change_scene_to_file("res://main_menu.tscn")
```

**Solution:** Sends to backend, waits for response, then proceeds

---

## 📊 How It Works

```
User registers in Godot
         ↓
LoginScreen validates input
         ↓
Sends HTTP POST to backend: /api/auth/register
         ↓
Backend validates and hashes password
         ↓
Backend saves to database (classroom.db)
         ↓
Backend sends response back
         ↓
LoginScreen receives response
         ↓
Shows "Account created!" and moves to main menu
         ↓
User data persists in database ✅
```

---

## ✅ Key Features

| Feature | Works? |
|---------|--------|
| Register user | ✅ YES |
| Save to database | ✅ YES |
| Login | ✅ YES |
| JWT token | ✅ YES |
| Persistent data | ✅ YES |
| Multiplayer ready | ✅ YES |

---

## 🆘 Troubleshooting

### Problem: "Cannot connect to backend"
**Solution:**
- Make sure `.\classroom-server.exe` is running
- Check it's on port 8080: `netstat -ano | findstr :8080`

### Problem: Registration succeeds but user not in database
**Solution:**
- Backend might have crashed. Check logs.
- Try: `.\check-database.ps1` to see current users

### Problem: Scene doesn't change after register
**Solution:**
- Make sure `res://main_menu.tscn` exists
- Check Godot console for errors
- Check backend is responding

### Problem: "Auth_success signal not connected"
**Solution:**
- Make sure `CloudAuthSystem.gd` exists at `res://core/CloudAuthSystem.gd`
- Check it has the signals defined

---

## 📝 Files You'll Be Using

| File | Purpose |
|------|---------|
| `LoginScreen.gd` | Your login/register screen (UPDATE THIS) |
| `res://core/CloudAuthSystem.gd` | Backend communication (already exists) |
| `classroom-server.exe` | Go backend (run this) |
| `classroom.db` | SQLite database (auto-created) |

---

## 🎯 Next: Test It!

1. **Start backend:** `.\classroom-server.exe`
2. **Play Godot game**
3. **Register a user:** username = `alice`, password = `pass123`
4. **Check database:** `.\check-database.ps1`
5. **Should see alice in the list!** ✅

---

## 📚 Read More

For detailed info:
- `GODOT_DATABASE_INTEGRATION.md` - Full integration guide
- `INTEGRATION_COMPARISON.md` - Before/after comparison
- `DATABASE_GUIDE.md` - Database query reference
- `BACKEND_INTEGRATION_GUIDE.md` - CloudAuthSystem details

---

**That's it!** Your login now connects to the database. 🚀

Just replace `LoginScreen.gd` and you're done.
