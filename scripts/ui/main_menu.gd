extends Node2D

const CLICK_SOUND = preload("res://asset/music/mixkit-camera-shutter-click-1133.wav")

@onready var selector_one = $CenterContainer/HBoxContainer/Selecter_Start
@onready var selector_two = $CenterContainer2/HBoxContainer/Selecter_Options
@onready var selector_three = $CenterContainer3/HBoxContainer/Selecter_Exit
@onready var selector_Four = $CenterContainer4/HBoxContainer/Selecter_LaunchServer
@onready var status_label: Label = $StatusLabel

var current_selection := 0
var is_connecting := false





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_current_selection(0)
	_update_button_labels()


func _notification(what: int) -> void:
	"""Handle system notifications including window close"""
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		print("🚪 Game closing - logging out user...")
		# Set the window to accept close request later
		get_tree().set_auto_accept_quit(false)
		_logout_on_exit()
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		print("🚪 Back button pressed - logging out user...")
		get_tree().set_auto_accept_quit(false)
		_logout_on_exit()


func _logout_on_exit() -> void:
	"""Logout the current user when the game closes - async wait for response"""
	# Find the CloudAuthSystem in the scene
	var cloud_auth = get_tree().root.find_child("CloudAuthSystem", true, false)
	if cloud_auth == null:
		# Try to get it from autoload
		cloud_auth = get_node_or_null("/root/CloudAuthSystem")
	
	if cloud_auth and cloud_auth.has_method("logout_user_async"):
		print("🔐 Calling logout_user_async() and waiting...")
		
		# Simply await the logout with a reasonable timeout
		await cloud_auth.logout_user_async()
		
		print("✅ Logout finalized before exit")
	else:
		print("⚠️ CloudAuthSystem not found, manual cleanup...")
		# Fallback: just delete the token file
		var token_file = "user://auth_token.save"
		if FileAccess.file_exists(token_file):
			DirAccess.remove_absolute(token_file)
			print("✓ Token file deleted on exit")
	
	# NOW quit the game after logout is complete
	print("🚪 Quitting game after logout complete...")
	get_tree().quit()


func _update_button_labels() -> void:
	# Update button text based on whether this is a host or client
	if NetworkController.server_active:
		selector_one.text = "IN LOBBY"  # Host: already in lobby (this shouldn't show in main menu)
	else:
		selector_one.text = ">"   # Client: join a server



func set_current_selection(idx):
	selector_one.text = ''
	selector_two.text = ''
	selector_three.text = ''
	selector_Four.text = ''
	
	if idx==0:
		selector_one.text = ">"
	elif idx ==1:
		selector_two.text = ">"
	elif idx ==2:
		selector_three.text = ">"
	elif idx ==3:
		selector_Four.text = ">"
func _process(_delta: float) -> void:
	if is_connecting:
		return  # ignore input while connecting
	if Input.is_action_just_pressed("ui_down"):
		current_selection = (current_selection + 1) % 4
		set_current_selection(current_selection)
	if Input.is_action_just_pressed("ui_up"):
		current_selection = (current_selection -1 + 4 ) % 4
		set_current_selection(current_selection)
	if Input.is_action_just_pressed("ui_accept"):
		if CLICK_SOUND:
			SoundManager.play_sound(CLICK_SOUND)
		match current_selection:
			0:
				_on_start_pressed()
			1:
				_on_options_pressed()
			2:
				_on_quit_pressed()
			3: 
				_on_launchServer_pressed()


func _on_launchServer_pressed() -> void:
	print("Host: creating server")
	var error = NetworkController.create_game()
	if error != OK:
		print("Failed to create server: ", error)
		return
	print("Server created! Transitioning to lobby...")
	
func _on_start_pressed() -> void:
	# If this instance is the server (host), pressing Start should begin the game.
	# Otherwise, show room list or attempt to join the default server.
	if NetworkController.server_active:
		print("Host detected: host button should not be available on main menu")
		# Host should be in Lobby scene, not main menu
		return
	else:
		# Client flow: DO NOT create a client peer yet.
		# Start discovery and go to lobby; we'll create the client peer on Join.
		print("Client: starting server discovery and entering lobby...")
		NetworkController.start_server_discovery()
		get_tree().change_scene_to_file("res://Lobby.tscn")

func _set_connecting(value: bool) -> void:
	is_connecting = value
	if status_label:
		status_label.text = "Connecting... Waiting for server." if value else ""

func _on_options_pressed() -> void:
	# Options is no longer used for join; reserve for settings later.
	pass


func _on_quit_pressed() -> void:
	get_tree().quit();
