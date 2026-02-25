## 🎮 Godot Integration Guide - Complete Code Examples

Complete step-by-step integration of your Go backend with your Godot game.

### Step 1: Update Your LoginScreen.gd

Replace your current LoginScreen.gd with this version that connects to the Go backend:

```gdscript
extends Control

# Backend URL configuration
const BACKEND_URL = "http://localhost:8080/api"

# User session variables
var auth_token: String = ""
var current_user_id: String = ""
var current_username: String = ""

func _ready() -> void:
	print("🎮 LoginScreen initialized - Backend URL: ", BACKEND_URL)
	# No longer using local UserSystem, using backend instead

## Register a new user with the backend
func register_user(username: String, password: String, email: String) -> bool:
	print("📝 Registering user: ", username)
	
	var url = BACKEND_URL + "/auth/register"
	var data = {
		"username": username,
		"password": password,
		"email": email
	}
	
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_register_response)
	
	var json_data = JSON.stringify(data)
	var error = http.request(
		url,
		["Content-Type: application/json"],
		HTTPClient.METHOD_POST,
		json_data
	)
	
	if error != OK:
		print("❌ Failed to send registration request: ", error)
		return false
	
	return true

func _on_register_response(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	print("📨 Registration Response Code: ", response_code)
	
	if response_code == 201:  # Created
		var json = JSON.new()
		if json.parse(response_text) == OK:
			var user_data = json.data["user"]
			print("✅ Registration successful!")
			print("   User ID: ", user_data["id"])
			# Auto-login after registration
			await get_tree().process_frame
			login_user(user_data["username"], "")  # Password will be prompted
		else:
			print("❌ Failed to parse response")
	else:
		var json = JSON.new()
		json.parse(response_text)
		var error_msg = json.data.get("error", "Unknown error") if json.data else response_text
		print("❌ Registration failed: ", error_msg)

## Login user with the backend
func login_user(username: String, password: String) -> bool:
	print("🔐 Logging in user: ", username)
	
	var url = BACKEND_URL + "/auth/login"
	var data = {
		"username": username,
		"password": password
	}
	
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_login_response)
	
	var json_data = JSON.stringify(data)
	var error = http.request(
		url,
		["Content-Type: application/json"],
		HTTPClient.METHOD_POST,
		json_data
	)
	
	if error != OK:
		print("❌ Failed to send login request: ", error)
		return false
	
	return true

func _on_login_response(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	print("📨 Login Response Code: ", response_code)
	
	if response_code == 200:  # OK
		var json = JSON.new()
		if json.parse(response_text) == OK:
			var response_data = json.data
			auth_token = response_data["token"]
			var user_data = response_data["user"]
			current_user_id = user_data["id"]
			current_username = user_data["username"]
			
			print("✅ Login successful!")
			print("   User: ", current_username)
			print("   Token: ", auth_token.substr(0, 20), "...")
			print("   Points: ", user_data["points"])
			
			# Navigate to game
			get_tree().change_scene_to_file("res://Lobby.tscn")
		else:
			print("❌ Failed to parse login response")
	else:
		var json = JSON.new()
		json.parse(response_text)
		var error_msg = json.data.get("error", "Unknown error") if json.data else "Login failed"
		print("❌ ", error_msg)

## Update user statistics
func update_user_stats(points: int, sessions: int, study_streak: int = 0) -> bool:
	if auth_token == "":
		print("❌ Not authenticated! Please login first.")
		return false
	
	print("📊 Updating stats - Points: +", points, ", Sessions: +", sessions)
	
	var url = BACKEND_URL + "/users/" + current_user_id + "/stats"
	var data = {
		"points": points,
		"sessions": sessions,
		"study_streak": study_streak,
		"perfect_focus_sessions": 0
	}
	
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_stats_response)
	
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + auth_token
	]
	
	var json_data = JSON.stringify(data)
	var error = http.request(url, headers, HTTPClient.METHOD_POST, json_data)
	
	if error != OK:
		print("❌ Failed to update stats: ", error)
		return false
	
	return true

func _on_stats_response(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code == 200:
		print("✅ Stats updated on backend!")
	else:
		var response_text = body.get_string_from_utf8()
		var json = JSON.new()
		json.parse(response_text)
		print("❌ Failed to update stats: ", response_code)

## Fetch leaderboard
func fetch_leaderboard(limit: int = 10) -> void:
	print("🏆 Fetching leaderboard...")
	
	var url = BACKEND_URL + "/leaderboard?limit=" + str(limit)
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_leaderboard_response)
	
	http.request(url, [], HTTPClient.METHOD_GET)

func _on_leaderboard_response(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code == 200:
		var json = JSON.new()
		json.parse(body.get_string_from_utf8())
		var leaderboard = json.data["leaderboard"]
		print("✅ Leaderboard fetched:")
		for entry in leaderboard:
			print("   ", entry["rank"], ". ", entry["username"], " - ", entry["points"], " pts")
	else:
		print("❌ Failed to fetch leaderboard")

## Get user profile
func get_user_profile(user_id: String) -> void:
	print("👤 Fetching profile for: ", user_id)
	
	var url = BACKEND_URL + "/users/" + user_id
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_profile_response)
	
	var headers = ["Authorization: Bearer " + auth_token]
	http.request(url, headers, HTTPClient.METHOD_GET)

func _on_profile_response(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code == 200:
		var json = JSON.new()
		json.parse(body.get_string_from_utf8())
		var user = json.data
		print("✅ Profile: ", user["username"], " - ", user["points"], " points")
	else:
		print("❌ Failed to fetch profile")

## Delete account
func delete_account() -> void:
	if auth_token == "":
		print("❌ Not authenticated!")
		return
	
	print("🗑️  Deleting account...")
	var url = BACKEND_URL + "/users/" + current_user_id
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_delete_response)
	
	var headers = ["Authorization: Bearer " + auth_token]
	http.request(url, headers, HTTPClient.METHOD_DELETE)

func _on_delete_response(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code == 200:
		print("✅ Account deleted!")
		auth_token = ""
		current_user_id = ""
		get_tree().change_scene_to_file("res://main_menu.tscn")
	else:
		print("❌ Failed to delete account")
```

## Step 2: Update NetworkController.gd

Add backend sync to your NetworkController:

```gdscript
# In NetworkController.gd
extends Node

@onready var login_screen = get_node("/root/LoginScreen")

# When a player finishes studying, sync to backend
func _on_study_session_complete(points: int, sessions: int) -> void:
	print("🎓 Study session complete!")
	
	if login_screen and login_screen.auth_token != "":
		# Send stats to backend
		login_screen.update_user_stats(points, sessions)
		
		# Also broadcast to multiplayer
		if is_multiplayer_authority():
			broadcast_stats_update.rpc(points, sessions)

@rpc("authority", "reliable")
func broadcast_stats_update(points: int, sessions: int) -> void:
	"""Notify other players of stats update"""
	print("📢 Player stats updated: +", points, " points, +", sessions, " session")
```

## Step 3: Update Your Study Scene
	
	var json_data = JSON.stringify(data)
	var error = http.request(url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, json_data)
	
	if error != OK:
		print("❌ Failed to send registration request")
		return false
	
	return true

func _on_register_response(result, response_code, headers, body):
	if response_code == 201:  # Created
		var json = JSON.new()
		json.parse(body.get_string_from_utf8())
		var data = json.data
		
		if data and data.has("user"):
			var user = data["user"]
			print("✅ User registered: ", user["username"])
			# Also save locally
			user_system.register_user_with_password(user["username"], "password")
			return true
	
	print("❌ Registration failed: ", response_code)
	return false

# Login with backend
func login_user_online(username: String, password: String) -> bool:
	var url = BACKEND_URL + "/auth/login"
	var data = {
		"username": username,
		"password": password
	}
	
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_login_response)
	
	var json_data = JSON.stringify(data)
	var error = http.request(url, ["Content-Type: application/json"], HTTPClient.METHOD_POST, json_data)
	
	if error != OK:
		print("❌ Failed to send login request")
		return false
	
	return true

func _on_login_response(result, response_code, headers, body):
	if response_code == 200:  # OK
		var json = JSON.new()
		json.parse(body.get_string_from_utf8())
		var data = json.data
		
		if data and data.has("token"):
			auth_token = data["token"]
			var user = data["user"]
			print("✅ User logged in: ", user["username"])
			print("🔐 Token: ", auth_token.substr(0, 20), "...")
			
			# Store token for authenticated requests
			return true
	
	print("❌ Login failed: ", response_code)
	return false

# Get leaderboard
func fetch_leaderboard() -> Array:
	var url = BACKEND_URL + "/leaderboard?limit=10"
	
	var http = HTTPRequest.new()
	add_child(http)
	
	var error = http.request(url, [], HTTPClient.METHOD_GET)
	
	if error != OK:
		print("❌ Failed to fetch leaderboard")
		return []
	
	var response = await http.request_completed
	var body = response[3].get_string_from_utf8()
	var json = JSON.new()
	json.parse(body)
	
	if response[1] == 200:
		var data = json.data
		if data and data.has("leaderboard"):
			return data["leaderboard"]
	
	return []

# Update user stats (requires auth token)
func update_user_stats(user_id: String, points: int, sessions: int) -> bool:
	var url = BACKEND_URL + "/users/" + user_id + "/stats"
	var data = {
		"points": points,
		"sessions": sessions,
		"study_streak": 0,
		"perfect_focus_sessions": 0
	}
	
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_stats_response)
	
	var json_data = JSON.stringify(data)
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + auth_token
	]
	
	var error = http.request(url, headers, HTTPClient.METHOD_POST, json_data)
	
	if error != OK:
		print("❌ Failed to update stats")
		return false
	
	return true

func _on_stats_response(result, response_code, headers, body):
	if response_code == 200:
		print("✅ Stats updated successfully")
		return true
	
	print("❌ Failed to update stats: ", response_code)
	return false
```

### Example NetworkController Usage

```gdscript
# In NetworkController.gd, after a player finishes studying:

func _on_study_session_completed(points: int, session_count: int):
	var player_id = multiplayer.get_unique_id()
	var user_id = get_current_user_id()  # Get from UserSystem
	
	# Update backend
	var url = BACKEND_URL + "/users/" + user_id + "/stats"
	var http = HTTPRequest.new()
	add_child(http)
	
	var data = {
		"points": points,
		"sessions": session_count
	}
	
	var json_data = JSON.stringify(data)
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + get_auth_token()
	]
	
	http.request(url, headers, HTTPClient.METHOD_POST, json_data)
	print("📤 Sent stats to backend: points=", points, " sessions=", session_count)
```

### Database Sync Strategy

**Option 1: Always Sync** (recommended for multiplayer)
- Update backend immediately after every user action
- Update local database as backup
- Pros: Data is always current, leaderboard accurate
- Cons: More network requests

**Option 2: Periodic Sync** (good for mobile)
- Update local database immediately
- Sync to backend every 5-10 minutes
- On connect, pull latest data from backend
- Pros: Better performance, works offline
- Cons: Data can be out of sync

**Option 3: Hybrid** (best)
- Stats: Sync immediately to backend
- Profile: Sync on save
- Leaderboard: Cache locally, refresh on demand

### Example Implementation

```gdscript
# Hybrid approach
func update_player_stats(stat_name: String, value: int):
	# Update immediately
	var user_id = multiplayer.get_unique_id()
	
	# Local update (fast)
	users[user_id][stat_name] = value
	save_user(user_id)
	
	# Network sync (async)
	sync_stats_to_backend.call_deferred(user_id, stat_name, value)

func sync_stats_to_backend(user_id: String, stat_name: String, value: int):
	if not is_multiplayer_active():
		return
	
	# Send to backend
	rpc_unreliable("_sync_stat_remote", user_id, stat_name, value)

@rpc("unreliable")
func _sync_stat_remote(user_id: String, stat_name: String, value: int):
	# Only server handles backend sync
	if not is_multiplayer_authority():
		return
	
	# Send to HTTP backend
	var url = BACKEND_URL + "/users/" + user_id + "/stats"
	# ... make request ...
```

### Security Notes

1. **Always validate token** before accepting authenticated requests
2. **NEVER store passwords** - only hashes
3. **Use HTTPS in production** - don't send tokens over HTTP
4. **Regenerate JWT_SECRET** for production
5. **Implement rate limiting** on backend
6. **Validate all inputs** on both client and server

### Testing the Integration

```bash
# 1. Start backend server
cd learningClassRoomBackend-Go
go run ./cmd/server/main.go

# 2. Run Godot game
# 3. Register a player
# 4. Login
# 5. Update stats after gameplay
# 6. Check leaderboard

# 7. Verify database
sqlite3 classroom.db "SELECT * FROM users;"
```

### Migration from Local to Cloud

When ready to use real cloud backend (Firebase, Supabase, etc.):

1. Only change the `BACKEND_URL` constant
2. Add authentication headers if needed
3. Update request/response handling for new API format
4. Add error handling for network failures
5. Implement offline queue for failed requests

All game logic remains the same!
