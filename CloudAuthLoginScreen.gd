extends Control

## CloudAuthLoginScreen.gd - Login with Go Backend Integration
## Drop-in replacement for your current LoginScreen.gd

# Backend configuration
const BACKEND_URL = "http://localhost:8080/api"
const USE_CLOUD = true  # Set to false to use local UserSystem

# UI References
@onready var username_input = $CenterContainer/VBoxContainer/UsernameInput
@onready var password_input = $CenterContainer/VBoxContainer/PasswordInput
@onready var login_button = $CenterContainer/VBoxContainer/LoginButton
@onready var register_button = $CenterContainer/VBoxContainer/RegisterButton
@onready var error_label = $CenterContainer/VBoxContainer/ErrorLabel
@onready var title_label = $CenterContainer/VBoxContainer/TitleLabel
@onready var loading_label = $CenterContainer/VBoxContainer/LoadingLabel

# Auth system
var cloud_auth: Node = null
var user_system: Node = null  # Fallback to local

# Mode tracking
var mode = "login"  # "login" or "register"
var is_loading = false


func _ready() -> void:
	# Setup UI
	_setup_ui()
	
	# Initialize auth system
	if USE_CLOUD:
		_init_cloud_auth()
	else:
		_init_local_auth()
	
	print("✅ LoginScreen ready")


func _setup_ui() -> void:
	"""Configure all UI elements"""
	username_input.placeholder_text = "Enter username"
	password_input.placeholder_text = "Enter password"
	password_input.secret = true
	
	# Connect signals
	login_button.pressed.connect(_on_login_button_pressed)
	register_button.pressed.connect(_on_register_button_pressed)
	username_input.text_submitted.connect(_on_username_submitted)
	password_input.text_submitted.connect(_on_password_submitted)
	
	# Hide loading indicator initially
	if loading_label:
		loading_label.hide()


func _init_cloud_auth() -> void:
	"""Initialize cloud authentication system"""
	print("☁️ Initializing Cloud Auth...")
	
	cloud_auth = load("res://core/CloudAuthSystem.gd").new()
	if cloud_auth == null:
		print("❌ Failed to load CloudAuthSystem!")
		show_error("System error: Cloud auth unavailable")
		return
	
	add_child(cloud_auth)
	
	# Connect signals
	cloud_auth.auth_success.connect(_on_auth_success)
	cloud_auth.auth_failed.connect(_on_auth_failed)
	
	print("✅ Cloud Auth initialized")


func _init_local_auth() -> void:
	"""Initialize local user system (fallback)"""
	print("📂 Initializing Local Auth...")
	
	user_system = get_node_or_null("/root/UserSystem")
	
	if user_system == null:
		user_system = load("res://core/UserSystem.gd").new()
		if user_system:
			get_tree().root.add_child(user_system)
			print("✓ UserSystem created")
		else:
			print("ERROR: Could not load UserSystem!")
			show_error("System error: UserSystem not available")
			return
	
	print("✅ Local Auth initialized")


# ============ INPUT HANDLERS ============

func _on_username_submitted(_new_text: String) -> void:
	"""Tab to password field when username submitted"""
	password_input.grab_focus()


func _on_password_submitted(_new_text: String) -> void:
	"""Submit form when password submitted"""
	if mode == "login":
		_on_login_button_pressed()
	else:
		_on_register_button_pressed()


func _on_login_button_pressed() -> void:
	"""Handle login button press"""
	print("🔐 Login attempt...")
	
	var username = username_input.text.strip_edges()
	var password = password_input.text
	
	# Validate input
	if not _validate_input(username, password):
		return
	
	# Start loading
	_set_loading(true)
	
	# Attempt login
	if USE_CLOUD:
		cloud_auth.login_user(username, password)
	else:
		_local_login(username, password)


func _on_register_button_pressed() -> void:
	"""Handle register button press"""
	print("📝 Register attempt...")
	
	var username = username_input.text.strip_edges()
	var password = password_input.text
	
	# Validate input
	if not _validate_input(username, password):
		return
	
	if username.length() < 3:
		show_error("Username must be at least 3 characters")
		return
	
	if password.length() < 6:
		show_error("Password must be at least 6 characters")
		return
	
	# Start loading
	_set_loading(true)
	
	# Attempt registration
	if USE_CLOUD:
		cloud_auth.register_user(username, password, username + "@classroom.local")
	else:
		_local_register(username, password)


# ============ CLOUD AUTH CALLBACKS ============

func _on_auth_success(_token: String, user_data: Dictionary) -> void:
	"""Called when login/register succeeds"""
	print("✅ Authentication successful!")
	print("   User: ", user_data.get("username", "unknown"))
	print("   Points: ", user_data.get("points", 0))
	
	_set_loading(false)
	show_error("")  # Clear error
	
	# Store token and user data if needed
	# GlobalData.auth_token = token
	# GlobalData.current_user = user_data
	
	# Navigate to next scene
	await get_tree().process_frame
	get_tree().change_scene_to_file("res://Lobby.tscn")


func _on_auth_failed(error: String) -> void:
	"""Called when login/register fails"""
	print("❌ Authentication failed: ", error)
	_set_loading(false)
	show_error(str(error))


# ============ LOCAL AUTH FALLBACK ============

func _local_login(username: String, password: String) -> void:
	"""Login using local UserSystem"""
	if user_system.login_user(username, password):
		_set_loading(false)
		show_error("")
		await get_tree().process_frame
		get_tree().change_scene_to_file("res://Lobby.tscn")
	else:
		_set_loading(false)
		show_error("Invalid username or password")


func _local_register(username: String, password: String) -> void:
	"""Register using local UserSystem"""
	if user_system.register_user_with_password(username, password):
		_set_loading(false)
		show_error("Registration successful! You can now login.")
		username_input.clear()
		password_input.clear()
	else:
		_set_loading(false)
		show_error("Registration failed. User may already exist.")


# ============ UI HELPERS ============

func show_error(message: String) -> void:
	"""Display error message"""
	error_label.text = message
	if message != "":
		print("⚠️ ", message)


func _validate_input(username: String, password: String) -> bool:
	"""Validate username and password input"""
	if username.is_empty():
		show_error("Please enter a username")
		return false
	
	if password.is_empty():
		show_error("Please enter a password")
		return false
	
	if username.length() < 2:
		show_error("Username must be at least 2 characters")
		return false
	
	return true


func _set_loading(loading: bool) -> void:
	"""Show/hide loading state"""
	is_loading = loading
	
	login_button.disabled = loading
	register_button.disabled = loading
	username_input.editable = not loading
	password_input.editable = not loading
	
	if loading_label:
		if loading:
			loading_label.show()
			loading_label.text = "Loading..."
		else:
			loading_label.hide()


# ============ MODE TOGGLE ============

func toggle_auth_mode() -> void:
	"""Switch between login and register modes"""
	if mode == "login":
		mode = "register"
		title_label.text = "CREATE ACCOUNT"
		login_button.text = "Register"
		register_button.text = "Back to Login"
	else:
		mode = "login"
		title_label.text = "LOGIN"
		login_button.text = "Login"
		register_button.text = "Register"
	
	# Clear inputs
	username_input.clear()
	password_input.clear()
	show_error("")
	username_input.grab_focus()


# ============ DEBUG HELPERS ============

func _on_debug_login() -> void:
	"""DEBUG: Quick login with hardcoded credentials"""
	username_input.text = "testuser"
	password_input.text = "password123"
	_on_login_button_pressed()


func _on_debug_register() -> void:
	"""DEBUG: Quick register with hardcoded credentials"""
	username_input.text = "newuser" + str(randi() % 10000)
	password_input.text = "password123"
	_on_register_button_pressed()


# ============ SYSTEM CHECKS ============

func check_backend_connection() -> void:
	"""Verify backend is running"""
	if not USE_CLOUD:
		print("✅ Using local authentication")
		return
	
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_backend_check)
	
	var error = http.request(BACKEND_URL + "/v1/leaderboard")
	if error != OK:
		print("⚠️ Failed to check backend connection")


func _on_backend_check(_result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray) -> void:
	"""Check if backend responded"""
	if response_code == 200:
		print("✅ Backend is running and responding")
	else:
		print("⚠️ Backend returned status code: ", response_code)
		print("⚠️ Make sure Go backend is running: go run cmd/server/main.go")
