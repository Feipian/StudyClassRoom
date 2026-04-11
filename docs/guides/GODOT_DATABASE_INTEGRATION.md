# 🔗 Godot to Database Integration Guide

How to connect your Godot LoginScreen to your Go backend database.

---

## 🎯 The Problem

Your current `LoginScreen.gd` uses `UserSystem` which only stores data **locally** in Godot. It doesn't connect to the backend database!

**Before:**
```gdscript
# Only stores data in Godot memory
user_system.register_user_with_password(username, password)
```

**After:**
```gdscript
# Sends data to backend database
cloud_auth.register_user(username, password, email)
```

---

## ✅ Solution: Use CloudAuthSystem

I've created `LoginScreen_CloudBased.gd` which:

1. ✅ **Sends registration to backend database** 
   - Data is saved in SQLite
   - Username/email become permanent

2. ✅ **Sends login to backend**
   - Validates against database
   - Gets JWT token for security

3. ✅ **Handles authentication signals**
   - Waits for backend response
   - Shows loading status to user
   - Displays proper error messages

---

## 📝 How to Use It

### Step 1: Replace Your LoginScreen

Replace your current `LoginScreen.gd` with the new `LoginScreen_CloudBased.gd`:

**Option A: Copy the new version**
```powershell
Copy-Item LoginScreen_CloudBased.gd LoginScreen.gd -Force
```

**Option B: Update manually**
Compare the two files and copy the key changes.

---

### Step 2: Make Sure CloudAuthSystem Exists

The script needs `res://core/CloudAuthSystem.gd` (which you already have).

Check it exists:
- File: `res://core/CloudAuthSystem.gd`
- Status: ✅ Already created in previous session

---

### Step 3: Verify Backend is Running

Before testing, start your backend:

```powershell
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
go run cmd/server/main.go
# Or use the compiled exe:
.\classroom-server.exe
```

---

## 🔄 How It Works

### Registration Flow

```
User enters: username + password
     ↓
LoginScreen validates input
     ↓
Calls: cloud_auth.register_user(username, password, email)
     ↓
CloudAuthSystem sends HTTP POST to backend:
  POST /api/auth/register
  Body: {"username": "alice", "password": "pass123", "email": "alice@classroom.local"}
     ↓
Backend validates and hashes password
     ↓
Backend saves to SQLite database
     ↓
Backend returns: {"message": "User registered successfully", "user": {...}}
     ↓
CloudAuthSystem emits: auth_success(token, user_data)
     ↓
LoginScreen receives signal and moves to main menu
```

### Login Flow

```
User enters: username + password
     ↓
LoginScreen validates input
     ↓
Calls: cloud_auth.login_user(username, password)
     ↓
CloudAuthSystem sends HTTP POST to backend:
  POST /api/auth/login
  Body: {"username": "alice", "password": "pass123"}
     ↓
Backend finds user in database
     ↓
Backend verifies password hash
     ↓
Backend generates JWT token
     ↓
Backend returns: {"token": "eyJ...", "user": {...}}
     ↓
CloudAuthSystem emits: auth_success(token, user_data)
     ↓
LoginScreen receives signal and moves to main menu
```

---

## 📊 Key Differences

### Old LoginScreen (Local Only)
```gdscript
var user_system: Node = null

func _on_register_pressed() -> void:
	# Only stores in Godot
	if user_system.register_user_with_password(username, password):
		_proceed_to_lobby()
```

**Problems:**
- ❌ Data lost when game closes
- ❌ No persistent database
- ❌ No backend integration
- ❌ No security (passwords unencrypted)

### New LoginScreen (Cloud-Based)
```gdscript
var cloud_auth: Node = null

func _on_register_pressed() -> void:
	# Sends to backend database
	cloud_auth.register_user(username, password, email)
	# Wait for signal...
	
func _on_auth_success(token: String, user_data: Dictionary) -> void:
	# Backend confirmed, now proceed
	get_tree().change_scene_to_file("res://main_menu.tscn")
```

**Benefits:**
- ✅ Data persists in database
- ✅ Passwords hashed with bcrypt
- ✅ JWT tokens for security
- ✅ Multiplayer ready
- ✅ Scalable to real servers

---

## 🧪 Testing the Integration

### Test 1: Register New User

1. Start backend: `.\classroom-server.exe`
2. Start Godot game
3. Enter username: `testuser_alice`
4. Enter password: `pass123`
5. Click Register
6. Should see "Creating account..." then move to main menu

### Test 2: Login with Registered User

1. Game is running with backend
2. Enter username: `testuser_alice`
3. Enter password: `pass123`
4. Click Login
5. Should see "Logging in..." then move to main menu

### Test 3: Verify Data in Database

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\check-database.ps1
```

Should show your new user in the leaderboard!

---

## 🔌 Connection Details

**Backend URL:** `http://localhost:8080/api`

If you need to change it, edit in `CloudAuthSystem.gd`:

```gdscript
var backend_url = "http://localhost:8080/api"  # Change this if needed
```

---

## ⚠️ Common Issues

### Issue: "Backend not responding"

**Solution:**
1. Make sure backend is running: `.\classroom-server.exe`
2. Check port 8080 is available: `netstat -ano | findstr :8080`
3. Check backend logs for errors

### Issue: "Username already exists"

**Solution:**
- ✅ This is correct! Database is working
- Use a different username

### Issue: "Invalid username or password"

**Solution:**
- ✅ This is correct! Login validation is working
- Check username and password are correct
- Make sure user was registered first

### Issue: Scene doesn't change after login

**Solution:**
1. Make sure `res://main_menu.tscn` exists
2. Check error_label for error messages
3. Check Godot console for debug output

---

## 📂 Files Involved

| File | Purpose |
|------|---------|
| `LoginScreen_CloudBased.gd` | Updated login screen (NEW) |
| `res://core/CloudAuthSystem.gd` | Backend communication system |
| Backend API | `http://localhost:8080/api` |
| Database | `classroom.db` (SQLite) |

---

## ✅ What Gets Saved to Database

When you register, these fields are saved:

```json
{
  "id": "uuid-here",
  "username": "testuser_alice",
  "email": "testuser_alice@classroom.local",
  "password_hash": "bcrypt_hash_here",
  "points": 0,
  "sessions": 0,
  "created_at": "2026-02-26T10:30:00Z"
}
```

---

## 🔐 Security Features

1. **Passwords are hashed** - Never stored in plaintext
2. **JWT tokens** - For secure session management
3. **HTTPS ready** - Change URL to https when deployed
4. **CORS enabled** - Safe cross-origin requests

---

## 📈 Next Steps

After integrating the login screen:

1. Update other scenes to use CloudAuthSystem
2. Add user profile management (update stats, etc.)
3. Implement leaderboard display
4. Add chat/multiplayer features
5. Deploy to production server

---

## 🎯 Quick Checklist

Before testing:
- [ ] Backend running on port 8080
- [ ] CloudAuthSystem exists at `res://core/CloudAuthSystem.gd`
- [ ] LoginScreen updated to use CloudAuthSystem
- [ ] main_menu.tscn exists
- [ ] No compilation errors in Godot

After testing:
- [ ] Can register new users
- [ ] New users appear in database
- [ ] Can login with registered account
- [ ] JWT token is received
- [ ] Scene changes to main menu

---

**Ready to integrate?** 
1. Replace LoginScreen.gd with LoginScreen_CloudBased.gd
2. Start backend: `.\classroom-server.exe`
3. Play the game and test registration/login
4. Check database: `.\check-database.ps1`
