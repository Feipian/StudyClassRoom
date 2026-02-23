extends Node

# User data storage
var users = {}  # Dictionary: {username: {points, sessions, last_played, joined_date, password_hash}}
var current_user = ""  # Currently logged in user

const USER_DATA_PATH := "user://users.cfg"
const USER_SECTION := "users"
const PASSWORD_SECTION := "passwords"

func _ready() -> void:
	load_all_users()
	print("✓ UserSystem initialized with ", users.size(), " users")

## Register a new user with password
func register_user_with_password(username: String, password: String) -> bool:
	"""Create a new user account with password"""
	username = username.to_lower().strip_edges()
	
	if username.is_empty():
		print("ERROR: Username cannot be empty!")
		return false
	
	if username.length() < 3:
		print("ERROR: Username must be at least 3 characters!")
		return false
	
	if password.is_empty():
		print("ERROR: Password cannot be empty!")
		return false
	
	if users.has(username):
		print("ERROR: User '", username, "' already exists!")
		return false
	
	# Hash the password
	var password_hash = _hash_password(password)
	
	# Create new user
	var user_data = {
		"username": username,
		"points": 0,
		"sessions": 0,
		"last_played": Time.get_ticks_msec(),
		"joined_date": Time.get_ticks_msec(),
		"peer_id": 0,
		"study_streak": 0,
		"perfect_focus_sessions": 0,
		"password_hash": password_hash
	}
	
	users[username] = user_data
	save_user(username)
	print("✓ New user account created: ", username)
	return true

## Login with username and password
func login_user(username: String, password: String) -> bool:
	"""Authenticate user and login"""
	username = username.to_lower().strip_edges()
	
	# Reload user data to ensure we have latest from file
	load_all_users()
	
	if not users.has(username):
		print("ERROR: User '", username, "' not found!")
		print("DEBUG: Available users: ", users.keys())
		return false
	
	# Verify password
	var user = users[username]
	var password_hash = user.get("password_hash", "")
	
	# Ensure password_hash is a string
	if password_hash == null:
		password_hash = ""
	password_hash = str(password_hash)
	
	if password_hash.is_empty():
		print("ERROR: No password hash found for user '", username, "'!")
		return false
	
	if not _verify_password(password, password_hash):
		print("ERROR: Invalid password for user '", username, "'!")
		return false
	
	current_user = username
	users[username]["last_played"] = Time.get_ticks_msec()
	save_user(username)
	print("✓ User '", username, "' logged in successfully!")
	return true

## Get currently logged in user
func get_current_user() -> String:
	return current_user

## Set current user (after login)
func set_current_user(username: String) -> void:
	current_user = username.to_lower().strip_edges()

## Logout current user
func logout_user() -> void:
	print("✓ User '", current_user, "' logged out")
	current_user = ""

## Register a new user or get existing user (backward compatibility)
func register_user(username: String, peer_id: int = 0) -> Dictionary:
	"""Register a new user or return existing user data - simplified version"""
	username = username.to_lower().strip_edges()
	
	if username.is_empty():
		print("ERROR: Username cannot be empty!")
		return {}
	
	if users.has(username):
		print("User '", username, "' already exists")
		return users[username]
	
	# Create new user without password (for existing code compatibility)
	var user_data = {
		"username": username,
		"points": 0,
		"sessions": 0,
		"last_played": Time.get_ticks_msec(),
		"joined_date": Time.get_ticks_msec(),
		"peer_id": peer_id,
		"study_streak": 0,
		"perfect_focus_sessions": 0,
		"password_hash": ""
	}
	
	users[username] = user_data
	save_user(username)
	print("✓ New user created: ", username)
	return user_data

## Get user by username
func get_user(username: String) -> Dictionary:
	"""Get user data by username"""
	username = username.to_lower().strip_edges()
	if users.has(username):
		return users[username]
	return {}

# --- PASSWORD HASHING ---

func _hash_password(password: String) -> String:
	"""Simple password hashing using Godot's hash function"""
	# Create a simple hash (in production, use bcrypt or similar)
	var salt = "studyclassroom_salt_2026"
	return (password + salt).sha256_text()

func _verify_password(password: String, hash: String) -> bool:
	"""Verify password against hash"""
	if hash == null or hash.is_empty():
		print("ERROR: Password hash is empty!")
		return false
	return _hash_password(password) == hash## Update user points
func add_user_points(username: String, points: int) -> void:
	"""Add points to a user"""
	username = username.to_lower().strip_edges()
	if not users.has(username):
		print("ERROR: User '", username, "' not found!")
		return
	
	users[username]["points"] += points
	users[username]["last_played"] = Time.get_ticks_msec()
	save_user(username)
	print("✓ Added ", points, " points to ", username, " (Total: ", users[username]["points"], ")")

## Update user sessions
func increment_user_sessions(username: String, had_perfect_focus: bool = false) -> void:
	"""Increment session count for a user"""
	username = username.to_lower().strip_edges()
	if not users.has(username):
		print("ERROR: User '", username, "' not found!")
		return
	
	users[username]["sessions"] += 1
	if had_perfect_focus:
		users[username]["perfect_focus_sessions"] += 1
	users[username]["last_played"] = Time.get_ticks_msec()
	save_user(username)
	print("✓ Session increment for ", username, " (Total: ", users[username]["sessions"], ")")

## Get user rank by points
func get_user_rank(username: String) -> int:
	"""Get user's rank (1st, 2nd, etc) based on points"""
	username = username.to_lower().strip_edges()
	if not users.has(username):
		return -1
	
	var user_points = users[username]["points"]
	var rank = 1
	
	for other_user in users:
		if other_user != username and users[other_user]["points"] > user_points:
			rank += 1
	
	return rank

## Get leaderboard
func get_leaderboard(limit: int = 10) -> Array:
	"""Get top players sorted by points"""
	var leaderboard = []
	
	for username in users:
		leaderboard.append({
			"username": username,
			"points": users[username]["points"],
			"sessions": users[username]["sessions"],
			"rank": 0
		})
	
	# Sort by points descending
	leaderboard.sort_custom(func(a, b): return a["points"] > b["points"])
	
	# Add ranks
	for i in range(min(limit, leaderboard.size())):
		leaderboard[i]["rank"] = i + 1
	
	return leaderboard.slice(0, limit)

## Save user data to file
func save_user(username: String) -> void:
	"""Save single user to config file"""
	username = username.to_lower().strip_edges()
	if not users.has(username):
		return
	
	var cfg = ConfigFile.new()
	cfg.load(USER_DATA_PATH)
	
	var user = users[username]
	
	# Store all user data in USER_SECTION with username as key for easy lookup
	var user_data_str = var_to_str(user)
	cfg.set_value(USER_SECTION, username, user_data_str)
	
	# Also save password hash to separate section for security/clarity
	if user.get("password_hash", ""):
		cfg.set_value(PASSWORD_SECTION, username, user["password_hash"])
	
	cfg.save(USER_DATA_PATH)
	print("✓ Saved user data for: ", username)

## Load all users from file
func load_all_users() -> void:
	"""Load all user data from config file"""
	users.clear()  # Clear existing data
	
	var cfg = ConfigFile.new()
	var err = cfg.load(USER_DATA_PATH)
	
	if err != OK:
		print("⚠️ No user data file found, starting fresh (Path: ", USER_DATA_PATH, ")")
		return
	
	print("📂 Loading users from: ", USER_DATA_PATH)
	
	var keys = cfg.get_section_keys(USER_SECTION)
	if not keys:
		print("⚠️ No users found in config file")
		return
	
	print("📂 Found ", keys.size(), " keys in section: ", USER_SECTION)
	
	# Load each user directly
	for username in keys:
		var user_data_str = cfg.get_value(USER_SECTION, username, "")
		
		# Convert to string if needed (sometimes stored as different type)
		if user_data_str != null:
			user_data_str = str(user_data_str)
		else:
			user_data_str = ""
		
		# Try to load serialized user data first
		if user_data_str is String and not user_data_str.is_empty():
			var user_data = str_to_var(user_data_str)
			if user_data is Dictionary:
				# Also load password hash if available
				var password_hash = cfg.get_value(PASSWORD_SECTION, username, "")
				if password_hash:
					user_data["password_hash"] = str(password_hash)
				users[username] = user_data
				print("✓ Loaded user: ", username)
				continue
		
		# Fallback: try to load from PASSWORD_SECTION (for backward compatibility)
		var password_hash = cfg.get_value(PASSWORD_SECTION, username, "")
		if password_hash:
			password_hash = str(password_hash)  # Ensure it's a string
			var user_data = {
				"username": username,
				"points": 0,
				"sessions": 0,
				"last_played": Time.get_ticks_msec(),
				"joined_date": Time.get_ticks_msec(),
				"perfect_focus_sessions": 0,
				"password_hash": password_hash
			}
			users[username] = user_data
			print("✓ Loaded user (from PASSWORD_SECTION): ", username)
	
	print("✓ Total users loaded: ", users.size())

## Get all users
func get_all_users() -> Dictionary:
	"""Get all user data"""
	return users.duplicate(true)

## Delete user
func delete_user(username: String) -> bool:
	"""Delete a user"""
	username = username.to_lower().strip_edges()
	if not users.has(username):
		print("ERROR: User '", username, "' not found!")
		return false
	
	users.erase(username)
	
	# Remove from config file
	var cfg = ConfigFile.new()
	cfg.load(USER_DATA_PATH)
	cfg.erase_section_key(USER_SECTION, username)
	cfg.erase_section_key(PASSWORD_SECTION, username)
	cfg.save(USER_DATA_PATH)
	
	print("✓ User '", username, "' deleted")
	return true

## Get user statistics
func get_user_stats(username: String) -> Dictionary:
	"""Get detailed stats for a user"""
	username = username.to_lower().strip_edges()
	if not users.has(username):
		return {}
	
	var user = users[username]
	var rank = get_user_rank(username)
	var avg_points = 0
	if user["sessions"] > 0:
		avg_points = user["points"] / user["sessions"]
	
	return {
		"username": username,
		"total_points": user["points"],
		"total_sessions": user["sessions"],
		"average_points_per_session": avg_points,
		"perfect_focus_sessions": user.get("perfect_focus_sessions", 0),
		"rank": rank,
		"joined_date": user["joined_date"],
		"last_played": user["last_played"]
	}

## Print user info (for debugging)
func print_user_info(username: String) -> void:
	"""Print user information to console"""
	var stats = get_user_stats(username)
	if stats.is_empty():
		print("User not found: ", username)
		return
	
	print("\n=== User: ", username, " ===")
	print("⭐ Points: ", stats["total_points"])
	print("📚 Sessions: ", stats["total_sessions"])
	print("📊 Average/Session: ", stats["average_points_per_session"])
	print("🌟 Perfect Focus: ", stats["perfect_focus_sessions"])
	print("🏆 Rank: #", stats["rank"])
	print("=".repeat(30))
