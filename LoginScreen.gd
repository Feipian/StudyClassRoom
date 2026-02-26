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
	
	# Initialize CloudAuthSystem (now async)
	await _initialize_cloud_auth()
	
	# DEBUG: Try auto-login if credentials are set
	if DEBUG_AUTO_LOGIN_USERNAME != "" and DEBUG_AUTO_LOGIN_PASSWORD != "":
		print("🔐 DEBUG: Attempting auto-login with username: ", DEBUG_AUTO_LOGIN_USERNAME)
		_attempt_auto_login()
	else:
		print("✓ LoginScreen ready (auto-login disabled)")


func _initialize_cloud_auth() -> void:
	"""Initialize CloudAuthSystem - handles backend communication"""
	cloud_auth = get_node_or_null("/root/CloudAuthSystem")
	
	if cloud_auth == null:
		print("CloudAuthSystem not found in root, creating new instance...")
		cloud_auth = load("res://core/CloudAuthSystem.gd").new()
		if cloud_auth:
			# Use call_deferred to add child after parent setup is complete
			get_tree().root.add_child.call_deferred(cloud_auth)
			print("✓ CloudAuthSystem created and will be added to root")
		else:
			print("ERROR: Could not load CloudAuthSystem!")
			show_error("System error: CloudAuthSystem not available")
			return
	else:
		print("✓ Found existing CloudAuthSystem")
	
	# Connect to auth signals - defer this too to ensure CloudAuthSystem is ready
	if cloud_auth:
		# Wait for the next frame to ensure the node is added
		await get_tree().process_frame
		if cloud_auth.has_signal("auth_success"):
			cloud_auth.auth_success.connect(_on_auth_success)
		if cloud_auth.has_signal("auth_failed"):
			cloud_auth.auth_failed.connect(_on_auth_failed)

func _on_username_submitted(_new_text: String) -> void:
	"""Focus to password field when username submitted"""
	password_input.grab_focus()

func _on_password_submitted(_new_text: String) -> void:
	"""Login when password submitted"""
	_on_login_pressed()

func _on_login_pressed() -> void:
	"""Handle login button press"""
	if not cloud_auth:
		show_error("CloudAuthSystem not initialized!")
		return
	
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
	if not cloud_auth:
		show_error("CloudAuthSystem not initialized!")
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
	
	# Check for specific error types
	if "already exists" in lower_error:
		return "Username or email already taken. Please choose another."
	
	if "invalid" in lower_error or "not found" in lower_error:
		return "Invalid username or password. Please check and try again."
	
	if "password" in lower_error:
		return "Password is too weak. Use at least 4 characters."
	
	if "email" in lower_error:
		return "Invalid email address."
	
	if "timeout" in lower_error or "connection" in lower_error:
		return "Connection lost. Is the backend running on port 8080?"
	
	# Default message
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
