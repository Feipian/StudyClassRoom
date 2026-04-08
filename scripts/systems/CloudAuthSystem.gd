extends Node

## CloudAuthSystem - Integration layer between Godot and Go Backend
## Handles all HTTP requests to your Go backend API

# ============ CONFIGURATION ============
const BACKEND_URL = "http://localhost/api/v1"

# Signals for UI feedback
signal system_ready  # New signal to indicate CloudAuthSystem is initialized
signal auth_success(token: String, user_data: Dictionary)
signal auth_failed(error: String)
signal stats_updated(user_data: Dictionary)
signal user_loaded(user_data: Dictionary)
signal leaderboard_loaded(leaderboard: Array)

# ============ SESSION DATA ============
var auth_token: String = ""
var current_user_id: String = ""
var current_username: String = ""
var current_user_data: Dictionary = {}

# ============ PRIVATE VARIABLES ============
# Tracking for concurrent requests (optional optimization)
var is_ready: bool = false  # Flag to track initialization status
var active_requests: Array = []  # Keep HTTPRequest nodes alive!

var friendship_cache: Dictionary = {}  # Cache for friendship status to reduce redundant checks
var CACHE_TTL: int = 300  # Cache Time-To-Live in seconds (5 minutes)

func _ready() -> void:
	print("☁️ CloudAuthSystem initialized - Backend: ", BACKEND_URL)
	# Emit signal after one frame to ensure proper initialization
	await get_tree().process_frame
	is_ready = true  # Set flag FIRST
	system_ready.emit()
	print("✓ CloudAuthSystem is ready!")


# ============ AUTHENTICATION METHODS ============

## Register a new user on the backend
func register_user(username: String, password: String, email: String = "") -> void:
	print("📝 Registering user: ", username)
	
	var url = BACKEND_URL + "/auth/register"
	var request_data = {
		"username": username,
		"password": password,
		"email": email if email != "" else username + "@classroom.local"
	}
	
	_make_request(url, HTTPClient.METHOD_POST, request_data, "_on_register_complete")


func _on_register_complete(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 201:  # Created
		var parsed = _parse_json(response_text)
		if parsed == null:
			auth_failed.emit("Failed to parse registration response")
			return
		
		# Backend returns "user" not "data"
		var user_data = parsed.get("user", {})
		if user_data.is_empty():
			user_data = parsed.get("data", {})  # Fallback for compatibility
		
		print("✅ Registration successful! User ID: ", user_data.get("id", "unknown"))
		auth_success.emit("", user_data)
	else:
		var parsed = _parse_json(response_text)
		# Backend returns "error" field for failures
		var error_msg = parsed.get("error", parsed.get("message", "Registration failed")) if parsed else response_text
		print("❌ Registration failed: ", error_msg)
		auth_failed.emit(str(error_msg))

## Check friendShip status between current user and another user

func check_friendship(current_user_id: String, friend_user_id: String) -> bool:
	var cache_key = _make_cache_key(current_user_id, friend_user_id)
	
	# Check cache first
	if friendship_cache.has(cache_key):
		var cached = friendship_cache[cache_key]
		if Time.get_ticks_msec() - cached["timestamp"] < CACHE_TTL * 1000:
			print("✅ Using cached friendship status for ", cache_key)
			return cached["is_friend"]
		else:
			friendship_cache.erase(cache_key)
	
	# Cache miss - query backend
	var http = HTTPRequest.new()
	add_child(http)
	
	var url = BACKEND_URL + "/friends/check"
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + get_token()
]
	var body = JSON.stringify({
	"user_id": current_user_id,
	"friend_id": friend_user_id
	})
	
	http.request(url, headers, HTTPClient.METHOD_POST, body)
	var result = await http.request_completed
	http.queue_free()
	
	var is_friend = false
	if result[1] == 200:
		var parsed = _parse_json(result[3].get_string_from_utf8())
		is_friend = parsed.get("is_friend", false)
		print("✅ Friendship check result: ", is_friend)
	else:
		print("⚠️ Failed to check friendship: HTTP ", result[1])
	
	friendship_cache[cache_key] = {
		"is_friend": is_friend,
		"timestamp": Time.get_ticks_msec()
}
	
	return is_friend

func _make_cache_key(user1: String, user2: String) -> String:
	# Create a consistent key regardless of order
	var ids = [user1, user2]
	ids.sort()
	return ids[0] + "_" + ids[1]

func clear_friendship_cache() -> void:
	"""Clear the friendship cache (call on logout)"""
	friendship_cache.clear()
	print("🗑️ Friendship cache cleared")

func invalidate_friendship_cache(user1: String, user2: String) -> void:
	"""Invalidate one friendship cache entry so next check fetches fresh status."""
	if user1.is_empty() or user2.is_empty():
		return
	var cache_key = _make_cache_key(user1, user2)
	if friendship_cache.has(cache_key):
		friendship_cache.erase(cache_key)
		print("🗑️ Friendship cache invalidated for ", cache_key)

## Send a friend request to another user.
## Returns one of: ok, already_pending, already_friends, error
func send_friend_request(recipient_id: String) -> String:
	if recipient_id.is_empty():
		return "error"

	var http = HTTPRequest.new()
	add_child(http)

	var url = BACKEND_URL + "/friends/request"
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + get_token()
	]

	var username = current_username
	if username == "":
		username = current_user_data.get("username", "")

	var body = JSON.stringify({
		"from_user_name": username,
		"recipient_id": recipient_id
	})

	http.request(url, headers, HTTPClient.METHOD_POST, body)
	var result = await http.request_completed
	http.queue_free()

	var status_code = result[1]
	if status_code == 201:
		print("✅ Friend request sent to ", recipient_id)
		return "ok"

	if status_code == 409:
		var parsed = _parse_json(result[3].get_string_from_utf8())
		var error_msg = str(parsed.get("error", "")) if parsed else ""
		if error_msg.to_lower().find("already friends") != -1:
			return "already_friends"
		return "already_pending"

	print("⚠️ Failed to send friend request: HTTP ", status_code)
	return "error"

## Login user and receive JWT token
func login_user(username: String, password: String) -> void:
	print("🔐 Logging in: ", username)
	
	var url = BACKEND_URL + "/auth/login"
	var request_data = {
		"username": username,
		"password": password
	}
	
	_make_request(url, HTTPClient.METHOD_POST, request_data, "_on_login_response")


func _on_login_response(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != 0:
		print("❌ HTTP Error: ", result)
		auth_failed.emit("Network error")
		return
	
	var response_text = body.get_string_from_utf8()
	var json = JSON.new()
	json.parse(response_text)
	var parsed = json.data
	
	if response_code == 200:
		auth_token = parsed.get("token", "")
		current_username = parsed.get("user", {}).get("username", "")
		current_user_id = parsed.get("user", {}).get("id", "")
		current_user_data = parsed.get("user", {})
		_save_token(auth_token)
		print("✅ Login successful!")
		auth_success.emit(auth_token, current_user_data)
	elif response_code == 409:
		# ✅ NEW: Handle duplicate login
		var error_msg = parsed.get("error", "User already logged in")
		print("❌ ", error_msg)
		print("   ", parsed.get("message", "Please logout from your other device first"))
		auth_failed.emit(error_msg)
	else:
		print("❌ Login failed: ", parsed.get("error", "Unknown error"))
		auth_failed.emit(parsed.get("error", "Login failed"))


## Verify current token is still valid
func verify_token() -> void:
	if auth_token == "":
		print("❌ No token available")
		return
	
	print("🔑 Verifying token...")
	var url = BACKEND_URL + "/auth/verify"
	_make_request(url, HTTPClient.METHOD_GET, {}, "_on_verify_complete", true)


func _on_verify_complete(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 200:
		var parsed = _parse_json(response_text)
		print("✅ Token is valid")
		print("   Expires: ", parsed.get("data", {}).get("exp", "unknown"))
	else:
		print("❌ Token is invalid or expired")
		auth_token = ""
		auth_failed.emit("Token expired")


## Logout current user and release session
func logout_user() -> void:
	"""Logout current user and release their session on the backend"""
	if auth_token == "":
		print("⚠️ No active session to logout from")
		_cleanup_local_session()
		return
	
	print("🚪 Logging out...")
	var url = BACKEND_URL + "/auth/logout"
	_make_request(url, HTTPClient.METHOD_POST, {}, "_on_logout_complete", true)


func logout_user_async() -> void:
	"""Logout user and wait for response - for clean exit"""
	if auth_token == "":
		print("⚠️ No active session to logout from")
		_cleanup_local_session()
		return
	
	print("🚪 [ASYNC] Logging out and waiting for response...")
	print("   🔑 Token: ", auth_token.substr(0, 20), "...")
	print("   👤 User ID: ", current_user_id)
	print("   📝 Username: ", current_username)
	
	# Send logout request
	var url = BACKEND_URL + "/auth/logout"
	
	# Include user info in request body for extra clarity
	var request_data = {
		"user_id": current_user_id,
		"username": current_username
	}
	
	print("📤 Sending logout with user data:")
	print("   User ID: ", current_user_id)
	print("   Username: ", current_username)
	print("   Auth Header: Bearer ", auth_token.substr(0, 20), "...")
	
	# Send request with auth token (backend will use JWT to verify)
	_make_request(url, HTTPClient.METHOD_POST, request_data, "_on_logout_complete", true)
	
	print("📡 Logout request sent to backend, waiting for response...")
	
	# Wait for HTTP response - increased to 2 full seconds
	# This is the CRITICAL part - must give enough time for callback
	var wait_frames = 120  # 2 seconds at 60fps
	for i in range(wait_frames):
		await get_tree().process_frame
		
		# Print progress every 30 frames
		if i > 0 and i % 30 == 0:
			print("   ⏳ Still waiting... ", (i / 60.0), " seconds elapsed")
	
	# Always cleanup local session after waiting
	# Whether backend responded or not, we should logout locally
	if auth_token != "":  # If still logged in after wait
		print("⚠️ No callback received, but cleaning up local session anyway")
		_cleanup_local_session()
	
	print("✓ Logout finalized")


func _on_logout_complete(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	"""Handle logout response from backend (for normal logout button)"""
	var response_text = body.get_string_from_utf8()
	print("📞 Logout callback triggered!")
	print("   📊 HTTP Result: ", _result)
	print("   🔢 Response Code: ", response_code)
	print("   📄 Response Body: ", response_text)
	
	if response_code == 200:
		var parsed = _parse_json(response_text)
		print("✅ Logout successful! ", parsed.get("message", "No message"))
		_cleanup_local_session()
	else:
		print("⚠️ Logout response code: ", response_code)
		print("   Backend message: ", response_text)
		_cleanup_local_session()


func _cleanup_local_session() -> void:
	"""Clear all local session data"""
	auth_token = ""
	current_user_id = ""
	current_username = ""
	current_user_data = {}
	_delete_token_file()
	print("✓ Local session cleared")


# ============ USER PROFILE METHODS ============

## Get current logged-in user's profile
func get_current_user() -> void:
	if auth_token == "":
		print("❌ Not authenticated!")
		return
	
	print("👤 Loading current user profile...")
	var url = BACKEND_URL + "/users/me"
	_make_request(url, HTTPClient.METHOD_GET, {}, "_on_user_loaded", true)


func _on_user_loaded(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 200:
		var parsed = _parse_json(response_text)
		var user_data = parsed.get("data", {})
		current_user_data = user_data
		
		print("✅ User loaded: ", user_data.get("username", "unknown"))
		print("   Points: ", user_data.get("points", 0))
		print("   Sessions: ", user_data.get("sessions", 0))
		
		user_loaded.emit(user_data)
	else:
		var parsed = _parse_json(response_text)
		var error_msg = parsed.get("message", "Failed to load user") if parsed else response_text
		print("❌ Failed to load user: ", error_msg)
		auth_failed.emit(str(error_msg))


## Get any user by ID (public profile)
func get_user_by_id(user_id: String) -> void:
	print("👤 Loading user profile: ", user_id)
	var url = BACKEND_URL + "/users/" + user_id
	_make_request(url, HTTPClient.METHOD_GET, {}, "_on_user_loaded", false)


# ============ STATISTICS METHODS ============

## Update user statistics after a study session
func update_user_stats(points_gained: int, sessions_completed: int, study_streak: int = 0) -> void:
	if auth_token == "":
		print("❌ Not authenticated!")
		return
	
	print("📊 Updating user stats...")
	print("   Points: +", points_gained)
	print("   Sessions: +", sessions_completed)
	
	var url = BACKEND_URL + "/users/" + current_user_id + "/stats"
	var request_data = {
		"points": points_gained,
		"sessions": sessions_completed,
		"study_streak": study_streak,
		"perfect_focus_sessions": 0
	}
	
	_make_request(url, HTTPClient.METHOD_POST, request_data, "_on_stats_updated", true)


func _on_stats_updated(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 200:
		var parsed = _parse_json(response_text)
		var user_data = parsed.get("data", {})
		current_user_data = user_data
		
		print("✅ Stats updated successfully!")
		print("   New Points: ", user_data.get("points", 0))
		print("   New Sessions: ", user_data.get("sessions", 0))
		
		stats_updated.emit(user_data)
	else:
		var parsed = _parse_json(response_text)
		var error_msg = parsed.get("message", "Failed to update stats") if parsed else response_text
		print("❌ Failed to update stats: ", error_msg)
		auth_failed.emit(str(error_msg))


# ============ LEADERBOARD METHODS ============

## Fetch top users leaderboard
func get_leaderboard(limit: int = 10, offset: int = 0) -> void:
	print("🏆 Loading leaderboard (top ", limit, ")...")
	var url = BACKEND_URL + "/leaderboard?limit=" + str(limit) + "&offset=" + str(offset)
	_make_request(url, HTTPClient.METHOD_GET, {}, "_on_leaderboard_loaded", false)


func _on_leaderboard_loaded(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 200:
		var parsed = _parse_json(response_text)
		var leaderboard = parsed.get("data", [])
		
		print("✅ Leaderboard loaded with ", leaderboard.size(), " users")
		for i in range(min(3, leaderboard.size())):
			var user = leaderboard[i]
			print("   #", user.get("rank", i+1), " - ", user.get("username", "?"), 
				  " (", user.get("points", 0), " pts)")
		
		leaderboard_loaded.emit(leaderboard)
	else:
		var parsed = _parse_json(response_text)
		var error_msg = parsed.get("message", "Failed to load leaderboard") if parsed else response_text
		print("❌ Failed to load leaderboard: ", error_msg)


# ============ HELPER METHODS ============

## Make HTTP request with proper headers and error handling
func _make_request(url: String, method: int, data: Dictionary, callback: String, requires_auth: bool = false) -> void:
	var http = HTTPRequest.new()
	add_child(http)
	
	# ⭐ CRITICAL: Keep reference to prevent garbage collection!
	active_requests.append(http)
	
	print("🔗 [HTTPRequest Created] URL: ", url, " Callback: ", callback)
	print("   📊 Active requests: ", active_requests.size())
	
	# Connect callback with cleanup
	http.request_completed.connect(func(result: int, response_code: int, resp_headers: PackedStringArray, body: PackedByteArray):
		print("   ✅ Callback handler triggered for: ", callback)
		# Call the actual callback
		call(callback, result, response_code, resp_headers, body)
		# Remove from active requests
		active_requests.erase(http)
		print("   🧹 Cleaned up request, remaining: ", active_requests.size())
		# Queue node for deletion
		http.queue_free()
	)
	
	var headers = ["Content-Type: application/json"]
	
	# Add authorization header if required
	if requires_auth:
		if auth_token == "":
			print("❌ Authorization required but no token available!")
			return
		headers.append("Authorization: Bearer " + auth_token)
	
	# Add CORS header
	headers.append("Access-Control-Allow-Credentials: true")
	
	# Send request
	var body_str = "" if data.is_empty() else JSON.stringify(data)
	print("   📤 Sending body: ", body_str if body_str != "" else "(empty)")
	var error = http.request(url, headers, method, body_str)
	
	if error != OK:
		print("❌ Failed to send request: ", error)
		active_requests.erase(http)
		http.queue_free()
		return
	
	print("📡 Request sent to: ", url)


## Parse JSON response safely
func _parse_json(json_string: String) -> Variant:
	if json_string.is_empty():
		return null
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error != OK:
		print("⚠️ Failed to parse JSON: ", json_string)
		return null
	
	return json.data


## Logout user and clear session
func logout() -> void:
	print("🚪 Logging out...")
	auth_token = ""
	current_user_id = ""
	current_username = ""
	current_user_data = {}
	_delete_token_file()
	print("✅ Logged out successfully")


## Check if user is authenticated
func is_authenticated() -> bool:
	return auth_token != "" and current_user_id != ""


## Get current auth token
func get_token() -> String:
	return auth_token


## Get current user ID
func get_user_id() -> String:
	return current_user_id


## Get current username
func get_username() -> String:
	return current_username


# ============ TOKEN PERSISTENCE ============

const TOKEN_FILE = "user://auth_token.save"

## Save auth token to file for persistence
func _save_token(token: String) -> void:
	"""Save auth token to file for persistence across sessions"""
	var file = FileAccess.open(TOKEN_FILE, FileAccess.WRITE)
	if file:
		file.store_var(token)
		print("✓ Token saved locally")
	else:
		print("⚠️ Failed to save token to file")


## Load saved token from file
func _load_token() -> String:
	"""Load saved token from file for auto-login"""
	if FileAccess.file_exists(TOKEN_FILE):
		var file = FileAccess.open(TOKEN_FILE, FileAccess.READ)
		if file:
			var token = file.get_var()
			print("✓ Token loaded from file")
			return token
	return ""


## Delete saved token file on logout
func _delete_token_file() -> void:
	"""Delete saved token file on logout"""
	if FileAccess.file_exists(TOKEN_FILE):
		DirAccess.remove_absolute(TOKEN_FILE)
		print("✓ Token file deleted")
