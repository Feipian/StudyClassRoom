extends Control

# UI elements
@onready var username_input = $CenterContainer/VBoxContainer/UsernameInput
@onready var password_input = $CenterContainer/VBoxContainer/PasswordInput
@onready var login_button = $CenterContainer/VBoxContainer/LoginButton
@onready var register_button = $CenterContainer/VBoxContainer/RegisterButton
@onready var error_label = $CenterContainer/VBoxContainer/ErrorLabel
@onready var title_label = $CenterContainer/VBoxContainer/TitleLabel

# CloudAuthSystem instance - handles backend communication
var cloud_auth: Node = null

# Current user
var current_user = ""

# Initialization state
var is_cloud_auth_ready: bool = false

# DEBUG: Auto-login credentials (set to empty strings to disable)
const DEBUG_AUTO_LOGIN_USERNAME = ""  # Change this to auto-login
const DEBUG_AUTO_LOGIN_PASSWORD = ""  # Change this to auto-login

func _ready() -> void:
	username_input.placeholder_text = "Enter username"
	password_input.placeholder_text = "Enter password"
	password_input.secret = true
	
	login_button.pressed.connect(_on_login_pressed)
	register_button.pressed.connect(_on_register_pressed)
	
	# Allow Enter key to login
	username_input.text_submitted.connect(_on_username_submitted)
	password_input.text_submitted.connect(_on_password_submitted)
	
	# Handle window close
	# get_tree().root.window_close_requested.connect(_on_window_close_requested)
	
	# Wait for Docker backend to be ready
	print("📡 Waiting for Docker backend...")
	show_error("Waiting for backend...")
	
	if not await BackendLauncher.wait_for_backend():
		print("❌ Backend failed to start")
		show_error("Backend server failed to start. Please check: docker-compose logs")
		return
	
	print("✅ Backend is ready!")
	show_error("")
	
	# Now initialize CloudAuthSystem
	await _initialize_cloud_auth()
	
	# DEBUG: Try auto-login if credentials are set
	if DEBUG_AUTO_LOGIN_USERNAME != "" and DEBUG_AUTO_LOGIN_PASSWORD != "":
		print("🔐 DEBUG: Attempting auto-login with username: ", DEBUG_AUTO_LOGIN_USERNAME)
		_attempt_auto_login()
	else:
		print("✓ LoginScreen ready (auto-login disabled)")


func _notification(what: int) -> void:
	"""Handle system notifications including window close"""
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("🚪 Window closing - logging out user...")
		_logout_on_exit()
		get_tree().quit()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		print("🚪 Back button pressed - logging out user...")
		_logout_on_exit()
		get_tree().quit()


func _logout_on_exit() -> void:
	"""Logout the current user when the window closes"""
	if cloud_auth and cloud_auth.has_method("logout_user"):
		print("🔐 Calling logout_user()...")
		cloud_auth.logout_user()
	else:
		print("⚠️ CloudAuthSystem not available, deleting token file...")
		var token_file = "user://auth_token.save"
		if FileAccess.file_exists(token_file):
			DirAccess.remove_absolute(token_file)
			print("✓ Token file deleted on exit")


func _initialize_cloud_auth() -> void:
	"""Initialize CloudAuthSystem - handles backend communication"""
	print("⏳ Waiting for CloudAuthSystem to initialize...")
	
	cloud_auth = get_node_or_null("/root/CloudAuthSystem")
	
	if cloud_auth == null:
		print("CloudAuthSystem not found in root, creating from scene...")
		var cloud_auth_scene = load("res://core/CloudAuthSystem.tscn")
		if cloud_auth_scene:
			cloud_auth = cloud_auth_scene.instantiate()
			get_tree().root.add_child(cloud_auth)
			print("✓ CloudAuthSystem scene instantiated and added to root")
		else:
			print("ERROR: Could not load CloudAuthSystem scene!")
			show_error("System error: CloudAuthSystem scene not available")
			is_cloud_auth_ready = false
			return
	else:
		print("✓ Found existing CloudAuthSystem")
	
	# Wait for CloudAuthSystem to be ready (check is_ready flag)
	if cloud_auth:
		var timeout = 5.0
		var elapsed = 0.0
		var system_initialized = false
		
		# Wait for is_ready flag to become true
		while elapsed < timeout:
			# Check if CloudAuthSystem has is_ready flag and it's true
			if cloud_auth.get("is_ready") == true:
				system_initialized = true
				break
			
			await get_tree().process_frame
			elapsed += get_process_delta_time()
		
		if system_initialized:
			print("✓ CloudAuthSystem ready!")
			is_cloud_auth_ready = true
			
			# Connect to auth signals
			if cloud_auth.has_signal("auth_success"):
				cloud_auth.auth_success.connect(_on_auth_success)
			if cloud_auth.has_signal("auth_failed"):
				cloud_auth.auth_failed.connect(_on_auth_failed)
		else:
			print("ERROR: CloudAuthSystem failed to initialize after %.1f seconds" % timeout)
			print("DEBUG: is_ready = %s" % cloud_auth.get("is_ready"))
			is_cloud_auth_ready = false
	else:
		print("ERROR: cloud_auth is null")


func _on_username_submitted(_new_text: String) -> void:
	"""Focus to password field when username submitted"""
	password_input.grab_focus()

func _on_password_submitted(_new_text: String) -> void:
	"""Login when password submitted"""
	_on_login_pressed()

func _on_login_pressed() -> void:
	"""Handle login button press"""
	# Wait for CloudAuthSystem to be ready
	if not is_cloud_auth_ready:
		print("⏳ Waiting for CloudAuthSystem to initialize...")
		show_error("Initializing authentication system...")
		
		# Wait up to 5 seconds for initialization
		var wait_time = 0.0
		while not is_cloud_auth_ready and wait_time < 5.0:
			await get_tree().create_timer(0.1).timeout
			wait_time += 0.1
		
		if not is_cloud_auth_ready:
			show_error("CloudAuthSystem not initialized!")
			print("ERROR: CloudAuthSystem failed to initialize after 5 seconds")
			return
	
	# Double-check cloud_auth is not null
	if not cloud_auth:
		print("ERROR: cloud_auth is null in _on_login_pressed()")
		# Try one more time to find it
		cloud_auth = get_node_or_null("/root/CloudAuthSystem")
		if not cloud_auth:
			show_error("CloudAuthSystem not found!")
			return
		else:
			print("⚠️ CloudAuthSystem was null but found in tree now")
	
	var username = username_input.text.strip_edges()
	var password = password_input.text
	
	if username.is_empty():
		show_error("Please enter a username")
		return
	
	if password.is_empty():
		show_error("Please enter a password")
		return
	
	# Show loading status
	show_error("Logging in...")
	login_button.disabled = true
	register_button.disabled = true
	
	# Try to login with backend
	print("🔐 Attempting login for: ", username)
	cloud_auth.login_user(username, password)
	
	# Signal handlers will be called automatically by CloudAuthSystem
	# Just wait a bit to let the request complete (with timeout safety)
	await get_tree().create_timer(10.0).timeout
	
	# If we get here without response, show timeout error
	if login_button.disabled:
		show_error("Login timeout - backend not responding")
		login_button.disabled = false
		register_button.disabled = false
		password_input.grab_focus()

func _on_register_pressed() -> void:
	"""Handle register button press"""
	# Wait for CloudAuthSystem to be ready
	if not is_cloud_auth_ready:
		print("⏳ Waiting for CloudAuthSystem to initialize...")
		show_error("Initializing authentication system...")
		
		# Wait up to 5 seconds for initialization
		var wait_time = 0.0
		while not is_cloud_auth_ready and wait_time < 5.0:
			await get_tree().create_timer(0.1).timeout
			wait_time += 0.1
		
		if not is_cloud_auth_ready:
			show_error("CloudAuthSystem not initialized!")
			print("ERROR: CloudAuthSystem failed to initialize after 5 seconds")
			return
	
	if not cloud_auth:
		show_error("CloudAuthSystem not available!")
		return
	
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
	
	if password.length() < 4:
		show_error("Password must be at least 4 characters")
		return
	
	# Generate fake email (user can update later if needed)
	var email = username + "@classroom.local"
	
	# Show loading status
	show_error("Creating account...")
	login_button.disabled = true
	register_button.disabled = true
	
	# Try to register with backend
	print("📝 Attempting registration for: ", username)
	cloud_auth.register_user(username, password, email)
	
	# Signal handlers will be called automatically by CloudAuthSystem
	# Just wait a bit to let the request complete (with timeout safety)
	await get_tree().create_timer(10.0).timeout
	
	# If we get here without response, show timeout error
	if register_button.disabled:
		show_error("Registration timeout - backend not responding")
		login_button.disabled = false
		register_button.disabled = false
		username_input.grab_focus()

func _on_auth_success(token: String, user_data: Dictionary) -> void:
	"""Called when authentication is successful"""
	print("✓ Authentication successful!")
	print("  Username: ", user_data.get("username", "unknown"))
	print("  Token: ", token.substr(0, 20), "...")
	
	current_user = user_data.get("username", "")
	
	# Store token and user data in CloudAuthSystem
	if cloud_auth:
		cloud_auth.auth_token = token
		cloud_auth.current_username = user_data.get("username", "")
		cloud_auth.current_user_id = user_data.get("id", "")
		cloud_auth.current_user_data = user_data
	
	show_error("")  # Clear error
	login_button.disabled = false
	register_button.disabled = false
	
	# Navigate to next scene
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _on_auth_failed(error: String) -> void:
	"""Called when authentication fails"""
	print("❌ Authentication failed: ", error)
	
	# Parse error and show user-friendly message
	var user_message = _parse_error_message(error)
	show_error(user_message)
	
	login_button.disabled = false
	register_button.disabled = false
	
	# Clear password and focus for retry
	password_input.text = ""
	password_input.grab_focus()

func _parse_error_message(error: String) -> String:
	"""Convert backend error to user-friendly message"""
	var lower_error = error.to_lower()
	
	# ✅ NEW: Check for duplicate login
	if "already logged in" in lower_error:
		return "This account is already logged in from another device.\nPlease logout there first, or wait 24 hours for auto-logout."
	
	if "already exists" in lower_error:
		return "Username or email already taken. Please choose another."
	
	if "invalid" in lower_error or "not found" in lower_error:
		return "Invalid username or password. Please check and try again."
	
	if "password" in lower_error:
		return "Password is too weak. Use at least 4 characters."
	
	if "timeout" in lower_error or "connection" in lower_error:
		return "Connection lost. Is the backend running on port 8080?"
	
	return error

func show_error(message: String) -> void:
	"""Display error message"""
	error_label.text = message
	if not message.is_empty() and message != "Logging in..." and message != "Creating account...":
		error_label.add_theme_color_override("font_color", Color.RED)
	else:
		error_label.add_theme_color_override("font_color", Color.WHITE)

func _attempt_auto_login() -> void:
	"""Auto-login with debug credentials"""
	if not cloud_auth:
		print("ERROR: CloudAuthSystem not initialized for auto-login!")
		return
	
	print("🔐 DEBUG: Auto-login attempt for: ", DEBUG_AUTO_LOGIN_USERNAME)
	
	# Try to login
	cloud_auth.login_user(DEBUG_AUTO_LOGIN_USERNAME, DEBUG_AUTO_LOGIN_PASSWORD)
	
	# Wait for response
	await get_tree().create_timer(5.0).timeout
