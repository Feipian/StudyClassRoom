# 🎮 How to Integrate Your Go Backend with Godot

Complete step-by-step guide to connect your Learning Classroom game to the Go backend.

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Setup Your Go Backend](#setup-your-go-backend)
3. [Add CloudAuthSystem to Godot](#add-cloudauthsystem-to-godot)
4. [Update LoginScreen](#update-loginscreen)
5. [Update Study Scene](#update-study-scene)
6. [Common Integration Patterns](#common-integration-patterns)
7. [Testing](#testing)
8. [Troubleshooting](#troubleshooting)

---

## Prerequisites

- ✅ Go backend running on `http://localhost:8080`
- ✅ Godot 4.x installed
- ✅ `CloudAuthSystem.gd` in your `res://core/` folder
- ✅ Internet connection (localhost is fine for development)

---

## Setup Your Go Backend

### Start the Backend Server

```bash
cd learningClassRoomBackend-Go

# Copy environment file if not exists
copy .env.example .env

# Install dependencies
go mod download

# Run the server
go run cmd/server/main.go
```

You should see:
```
🚀 Learning Classroom API Server
✅ Connected to database
✅ Starting server on 0.0.0.0:8080
🎯 API available at http://localhost:8080/api
```

### Verify Backend is Working

Open your browser and visit:
```
http://localhost:8080/api/v1/leaderboard
```

You should get a JSON response with leaderboard data.

---

## Add CloudAuthSystem to Godot

The `CloudAuthSystem.gd` file has already been created in `res://core/CloudAuthSystem.gd`. This is your main integration point.

### Make it Global (Autoload)

To use CloudAuthSystem globally in your game:

1. Open `project.godot` in VS Code
2. Add this to the `[autoload]` section:

```ini
[autoload]
CloudAuth="*res://core/CloudAuthSystem.gd"
```

Now you can access it anywhere with `CloudAuth.method_name()`

**Or keep it local:** Add it only to scenes that need it using:
```gdscript
var cloud_auth = load("res://core/CloudAuthSystem.gd").new()
```

---

## Update LoginScreen

Replace your current `LoginScreen.gd` with this cloud-integrated version:

```gdscript
extends Control

# Reference to cloud auth system
var cloud_auth: Node = null

# UI elements
@onready var username_input = $CenterContainer/VBoxContainer/UsernameInput
@onready var password_input = $CenterContainer/VBoxContainer/PasswordInput
@onready var login_button = $CenterContainer/VBoxContainer/LoginButton
@onready var register_button = $CenterContainer/VBoxContainer/RegisterButton
@onready var error_label = $CenterContainer/VBoxContainer/ErrorLabel
@onready var title_label = $CenterContainer/VBoxContainer/TitleLabel

var mode = "login"  # "login" or "register"


func _ready() -> void:
	# Setup cloud auth
	cloud_auth = load("res://core/CloudAuthSystem.gd").new()
	add_child(cloud_auth)
	
	# Connect signals
	cloud_auth.auth_success.connect(_on_auth_success)
	cloud_auth.auth_failed.connect(_on_auth_failed)
	
	# Setup UI
	username_input.placeholder_text = "Enter username"
	password_input.placeholder_text = "Enter password"
	password_input.secret = true
	
	login_button.pressed.connect(_on_login_pressed)
	register_button.pressed.connect(_on_register_pressed)
	
	username_input.text_submitted.connect(_on_username_submitted)
	password_input.text_submitted.connect(_on_password_submitted)
	
	print("✅ LoginScreen ready - Connected to cloud auth")


func _on_username_submitted(_text: String) -> void:
	password_input.grab_focus()


func _on_password_submitted(_text: String) -> void:
	if mode == "login":
		_on_login_pressed()
	else:
		_on_register_pressed()


func _on_login_pressed() -> void:
	print("🔐 Login button pressed")
	
	var username = username_input.text.strip_edges()
	var password = password_input.text
	
	if username.is_empty():
		show_error("Please enter a username")
		return
	
	if password.is_empty():
		show_error("Please enter a password")
		return
	
	# Disable buttons during request
	login_button.disabled = true
	register_button.disabled = true
	
	# Send login request to backend
	cloud_auth.login_user(username, password)


func _on_register_pressed() -> void:
	print("📝 Register button pressed")
	
	var username = username_input.text.strip_edges()
	var password = password_input.text
	
	if username.is_empty():
		show_error("Please enter a username")
		return
	
	if username.length() < 3:
		show_error("Username must be at least 3 characters")
		return
	
	if password.is_empty():
		show_error("Please enter a password")
		return
	
	if password.length() < 6:
		show_error("Password must be at least 6 characters")
		return
	
	# Disable buttons during request
	login_button.disabled = true
	register_button.disabled = true
	
	# Send register request to backend
	cloud_auth.register_user(username, password, username + "@classroom.local")


func _on_auth_success(token: String, user_data: Dictionary) -> void:
	print("✅ Authentication successful!")
	print("   Username: ", user_data.get("username"))
	print("   Points: ", user_data.get("points", 0))
	
	show_error("")  # Clear errors
	
	# Store token in global variable if needed
	# GlobalData.auth_token = token
	
	# Navigate to main menu or lobby
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://Lobby.tscn")


func _on_auth_failed(error: String) -> void:
	print("❌ Authentication failed: ", error)
	show_error(str(error))
	
	# Re-enable buttons
	login_button.disabled = false
	register_button.disabled = false


func show_error(message: String) -> void:
	error_label.text = message
	if message != "":
		print("⚠️ ", message)


func toggle_mode() -> void:
	"""Toggle between login and register modes"""
	if mode == "login":
		mode = "register"
		title_label.text = "REGISTER"
		login_button.text = "Create Account"
		register_button.text = "Back to Login"
	else:
		mode = "login"
		title_label.text = "LOGIN"
		login_button.text = "Login"
		register_button.text = "Register"
```

---

## Update Study Scene

After login, update your study session to sync stats with the backend.

### Add to StudyScene.gd

```gdscript
extends Node3D

# Get cloud auth reference
var cloud_auth: Node = null

func _ready() -> void:
	# Get the cloud auth system (if global autoload)
	cloud_auth = get_tree().root.get_node_or_null("CloudAuth")
	
	# Or create local instance
	if cloud_auth == null:
		cloud_auth = load("res://core/CloudAuthSystem.gd").new()
		add_child(cloud_auth)
	
	print("✅ Study scene connected to cloud auth")


## Call this when a study session completes
func on_session_complete(points_earned: int, questions_answered: int) -> void:
	print("✅ Study session complete!")
	print("   Points earned: ", points_earned)
	print("   Questions answered: ", questions_answered)
	
	# Sync stats to backend
	if cloud_auth:
		cloud_auth.update_user_stats(
			points_earned,
			1,  # 1 session completed
			0   # study streak (optional)
		)
		
		# Connect to signal to handle response
		cloud_auth.stats_updated.connect(_on_stats_updated)


func _on_stats_updated(user_data: Dictionary) -> void:
	print("📊 Stats synced to cloud!")
	print("   New total points: ", user_data.get("points", 0))
	print("   New total sessions: ", user_data.get("sessions", 0))
```

---

## Common Integration Patterns

### Pattern 1: Get Leaderboard on Scene Load

```gdscript
func _ready() -> void:
	cloud_auth = load("res://core/CloudAuthSystem.gd").new()
	add_child(cloud_auth)
	
	# Load leaderboard when scene loads
	cloud_auth.leaderboard_loaded.connect(_on_leaderboard_ready)
	cloud_auth.get_leaderboard(10, 0)  # Top 10 users


func _on_leaderboard_ready(leaderboard: Array) -> void:
	print("🏆 Leaderboard loaded with ", leaderboard.size(), " entries")
	
	# Update UI with leaderboard
	for entry in leaderboard:
		print("#", entry["rank"], " - ", entry["username"], 
		      " (", entry["points"], " pts)")
```

### Pattern 2: Save User Data When Quitting

```gdscript
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("Saving stats before quit...")
		
		# Quick sync before closing
		if cloud_auth:
			cloud_auth.update_user_stats(
				accumulated_points,
				accumulated_sessions,
				current_streak
			)
		
		get_tree().quit()
```

### Pattern 3: Verify Token on Game Start

```gdscript
extends Node

var cloud_auth: Node = null


func _ready() -> void:
	cloud_auth = load("res://core/CloudAuthSystem.gd").new()
	add_child(cloud_auth)
	
	# If user was logged in before, verify token still works
	if ResourceLoader.exists("user://auth_token.txt"):
		var file = FileAccess.open("user://auth_token.txt", FileAccess.READ)
		var token = file.get_as_text()
		
		cloud_auth.auth_token = token
		cloud_auth.verify_token()


func _on_token_verified() -> void:
	print("✅ Token still valid, resuming game")
	get_tree().change_scene_to_file("res://Lobby.tscn")
```

### Pattern 4: Show Loading Indicator

```gdscript
@onready var loading_spinner = $LoadingSpinner

func _on_login_pressed() -> void:
	loading_spinner.show()
	loading_spinner.play_animation()
	
	cloud_auth.login_user(username, password)


func _on_auth_complete(token: String, user_data: Dictionary) -> void:
	loading_spinner.stop_animation()
	loading_spinner.hide()
	
	# Continue...
```

---

## Testing

### Test 1: Register New User

1. Start your Go backend: `go run cmd/server/main.go`
2. Run Godot game
3. Click "Register"
4. Enter username: `testuser123`
5. Enter password: `password123`
6. Check backend logs for confirmation
7. Check database: `sqlite3 classroom.db "SELECT * FROM users;"`

### Test 2: Login

1. Use same username/password from Test 1
2. Should redirect to Lobby
3. Check console for `Token: eyJh...`

### Test 3: Update Stats

1. Complete a study session
2. Backend should receive stats update
3. Check console: `📊 Stats updated successfully!`
4. Verify in database: `SELECT points, sessions FROM users WHERE username='testuser123';`

### Test 4: Get Leaderboard

1. Open browser console
2. Run: `http://localhost:8080/api/v1/leaderboard`
3. Should return JSON with top users

---

## Troubleshooting

### ❌ Connection Refused (Cannot reach backend)

**Problem:** `Connection refused: 127.0.0.1:8080`

**Solutions:**
1. ✅ Make sure Go backend is running
   ```bash
   go run cmd/server/main.go
   ```

2. ✅ Check if port 8080 is free
   ```bash
   netstat -ano | findstr :8080
   ```

3. ✅ Check firewall settings

4. ✅ Try with IP instead of localhost:
   ```gdscript
   const BACKEND_URL = "http://192.168.x.x:8080/api"
   ```

### ❌ CORS Error in Browser Console

**Problem:** `Cross-Origin Request Blocked`

**Solution:** Update `.env` in backend:
```env
CORS_ALLOWED_ORIGINS=http://127.0.0.1:8080,http://localhost:8080,*
```

### ❌ Invalid Token Error

**Problem:** `Token is invalid or expired`

**Solutions:**
1. ✅ Re-login to get new token
2. ✅ Check token format in Authorization header
3. ✅ Verify `JWT_SECRET` hasn't changed in backend

### ❌ User Already Exists Error

**Problem:** Cannot register same username twice

**Solutions:**
1. ✅ Use a different username
2. ✅ Clear database: `rm classroom.db` then restart backend

### ❌ JSON Parse Error

**Problem:** `Failed to parse JSON response`

**Solutions:**
1. ✅ Check backend is running
2. ✅ Check URL is correct
3. ✅ Check network tab in browser for actual response
4. ✅ Enable verbose logging in CloudAuthSystem

---

## Architecture Diagram

```
┌─────────────────┐
│  Godot Game     │
│                 │
│ LoginScreen ────┼─── CloudAuthSystem ───┐
│   StudyScene    │                       │
│  LobbyUI        │                       │
└─────────────────┘                       │
                                          │
                                   HTTP/REST
                                          │
                    ┌─────────────────────┘
                    │
                    ▼
         ┌──────────────────────┐
         │  Go Backend Server   │
         │  (localhost:8080)    │
         │                      │
         │  • Auth handlers     │
         │  • User routes       │
         │  • Stats endpoints   │
         │  • Leaderboard API   │
         └──────────────────────┘
                    │
                    ▼
         ┌──────────────────────┐
         │  SQLite Database     │
         │                      │
         │  • users table       │
         │  • profiles table    │
         │  • stats table       │
         └──────────────────────┘
```

---

## What's Next?

1. ✅ Add user profile pictures storage
2. ✅ Implement friend system
3. ✅ Add chat persistence
4. ✅ Create admin dashboard
5. ✅ Add email verification
6. ✅ Implement payment system for premium features

---

## Need Help?

Check these files:
- `GODOT_INTEGRATION.md` - Detailed code examples
- `API_DOCUMENTATION.md` - Complete API reference
- Backend `README.md` - Server setup details

