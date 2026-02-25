extends Control

# UI elements
@onready var username_input = $CenterContainer/VBoxContainer/UsernameInput
@onready var password_input = $CenterContainer/VBoxContainer/PasswordInput
@onready var login_button = $CenterContainer/VBoxContainer/LoginButton
@onready var register_button = $CenterContainer/VBoxContainer/RegisterButton
@onready var error_label = $CenterContainer/VBoxContainer/ErrorLabel
@onready var title_label = $CenterContainer/VBoxContainer/TitleLabel

# UserSystem instance
var user_system: Node = null

# Mode: "login" or "register"
var mode = "login"
var current_user = ""

# DEBUG: Auto-login credentials (set to empty strings to disable)
const DEBUG_AUTO_LOGIN_USERNAME = "ming"  # Change this to auto-login
const DEBUG_AUTO_LOGIN_PASSWORD = "123456"  # Change this to auto-login

func _ready() -> void:
	username_input.placeholder_text = "Enter username"
	password_input.placeholder_text = "Enter password"
	password_input.secret = true
	
	login_button.pressed.connect(_on_login_pressed)
	register_button.pressed.connect(_on_register_pressed)
	
	# Allow Enter key to login
	username_input.text_submitted.connect(_on_username_submitted)
	password_input.text_submitted.connect(_on_password_submitted)
	
	# Initialize UserSystem
	_initialize_user_system()
	
	# DEBUG: Try auto-login if credentials are set
	if DEBUG_AUTO_LOGIN_USERNAME != "" and DEBUG_AUTO_LOGIN_PASSWORD != "":
		print("🔐 DEBUG: Attempting auto-login with username: ", DEBUG_AUTO_LOGIN_USERNAME)
		await get_tree().process_frame  # Wait one frame for UserSystem to initialize
		_attempt_auto_login()
	else:
		print("✓ LoginScreen ready (auto-login disabled)")


func _initialize_user_system() -> void:
	"""Initialize UserSystem - try to get it from root first, then create it"""
	user_system = get_node_or_null("/root/UserSystem")
	
	if user_system == null:
		print("UserSystem not found in root, creating new instance...")
		user_system = load("res://core/UserSystem.gd").new()
		if user_system:
			get_tree().root.add_child(user_system)
			print("✓ UserSystem created and added to root")
		else:
			print("ERROR: Could not load UserSystem!")
			show_error("System error: UserSystem not available")
			return
	else:
		print("✓ Found existing UserSystem")
	
	if user_system and user_system.has_method("_ready"):
		if not user_system.is_node_ready():
			await user_system.tree_entered
			print("✓ UserSystem initialized")

func _on_username_submitted(new_text: String) -> void:
	"""Focus to password field when username submitted"""
	password_input.grab_focus()

func _on_password_submitted(new_text: String) -> void:
	"""Login when password submitted"""
	_on_login_pressed()

func _on_login_pressed() -> void:
	"""Handle login button press"""
	if not user_system:
		show_error("UserSystem not initialized!")
		return
	
	var username = username_input.text.strip_edges()
	var password = password_input.text
	
	if username.is_empty():
		show_error("Please enter a username")
		return
	
	if password.is_empty():
		show_error("Please enter a password")
		return
	
	# Try to login
	if user_system.login_user(username, password):
		current_user = username
		show_error("")  # Clear error
		print("✓ Login successful: ", username)
		get_tree().change_scene_to_file("res://main_menu.tscn")
		
	else:
		show_error("Invalid username or password!")
		password_input.text = ""
		password_input.grab_focus()

func _on_register_pressed() -> void:
	"""Handle register button press"""
	if not user_system:
		show_error("UserSystem not initialized!")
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
	
	# Try to register
	if user_system.register_user_with_password(username, password):
		current_user = username
		show_error("")  # Clear error
		print("✓ Registration successful: ", username)
		_proceed_to_lobby()
	else:
		show_error("Username already exists!")
		username_input.text = ""
		password_input.text = ""
		username_input.grab_focus()

func show_error(message: String) -> void:
	"""Display error message"""
	error_label.text = message
	if not message.is_empty():
		error_label.add_theme_color_override("font_color", Color.RED)
	else:
		error_label.add_theme_color_override("font_color", Color.WHITE)

func _attempt_auto_login() -> void:
	"""Auto-login with debug credentials"""
	if not user_system:
		print("ERROR: UserSystem not initialized for auto-login!")
		return
	
	print("🔐 DEBUG: Auto-login attempt for: ", DEBUG_AUTO_LOGIN_USERNAME)
	
	# Try to login
	if user_system.login_user(DEBUG_AUTO_LOGIN_USERNAME, DEBUG_AUTO_LOGIN_PASSWORD):
		current_user = DEBUG_AUTO_LOGIN_USERNAME
		show_error("")  # Clear error
		print("✓ AUTO-LOGIN successful: ", DEBUG_AUTO_LOGIN_USERNAME)
		# Give time for UI to update before transitioning
		await get_tree().create_timer(0.5).timeout
		get_tree().change_scene_to_file("res://main_menu.tscn")
	else:
		print("❌ AUTO-LOGIN failed for: ", DEBUG_AUTO_LOGIN_USERNAME)
		show_error("Auto-login failed. Please login manually.")
		password_input.grab_focus()

func _proceed_to_lobby() -> void:
	"""Navigate to lobby after successful login"""
	# Store current user in UserSystem
	if user_system:
		user_system.set_current_user(current_user)
	
	# Change scene to lobby
	await get_tree().process_frame  # Wait one frame before changing scene
	get_tree().change_scene_to_file("res://Lobby.tscn")
