extends Node

## CloudAuthSystem - Integration layer between Godot and Go Backend
## Handles all HTTP requests to your Go backend API

# ============ CONFIGURATION ============
const BACKEND_URL = "http://localhost:8080/api"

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


## Login user and receive JWT token
func login_user(username: String, password: String) -> void:
	print("🔐 Logging in: ", username)
	
	var url = BACKEND_URL + "/auth/login"
	var request_data = {
		"username": username,
		"password": password
	}
	
	_make_request(url, HTTPClient.METHOD_POST, request_data, "_on_login_complete")


func _on_login_complete(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 200:  # OK
		var parsed = _parse_json(response_text)
		if parsed == null:
			auth_failed.emit("Failed to parse login response")
			return
		
		# Backend returns token and user directly, not wrapped in "data"
		auth_token = parsed.get("token", "")
		var user_data = parsed.get("user", {})
		
		current_user_id = user_data.get("id", "")
		current_username = user_data.get("username", "")
		current_user_data = user_data
		
		print("✅ Login successful!")
		print("   User: ", current_username)
		print("   Token: ", auth_token.substr(0, 20) + "...")
		print("   Points: ", user_data.get("points", 0))
		
		auth_success.emit(auth_token, user_data)
	else:
		var parsed = _parse_json(response_text)
		# Backend returns "error" field for failures
		var error_msg = parsed.get("error", parsed.get("message", "Login failed")) if parsed else response_text
		print("❌ Login failed: ", error_msg)
		auth_failed.emit(str(error_msg))


## Verify current token is still valid
func verify_token() -> void:
	if auth_token == "":
		print("❌ No token available")
		return
	
	print("🔑 Verifying token...")
	var url = BACKEND_URL + "/v1/auth/verify"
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


# ============ USER PROFILE METHODS ============

## Get current logged-in user's profile
func get_current_user() -> void:
	if auth_token == "":
		print("❌ Not authenticated!")
		return
	
	print("👤 Loading current user profile...")
	var url = BACKEND_URL + "/v1/users/me"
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
	var url = BACKEND_URL + "/v1/users/" + user_id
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
	
	var url = BACKEND_URL + "/v1/users/" + current_user_id + "/stats"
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
	var url = BACKEND_URL + "/v1/leaderboard?limit=" + str(limit) + "&offset=" + str(offset)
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
	http.request_completed.connect(Callable(self, callback))
	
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
	var error = http.request(url, headers, method, body_str)
	
	if error != OK:
		print("❌ Failed to send request: ", error)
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
