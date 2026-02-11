extends Control

@onready var status_label: Label = $VBox/StatusLabel
@onready var start_button: Button = $VBox/StartButton
@onready var room_list: ItemList = $VBox/RoomList
@onready var join_button: Button = $VBox/ButtonHBox/JoinButton
@onready var refresh_button: Button = $VBox/ButtonHBox/RefreshButton
@onready var back_button: Button = $VBox/ButtonHBox/BackButton

var selected_server_ip: String = ""
var available_ips = ["127.0.0.1", "localhost"]  # Manual list of IPs to try

func _ready() -> void:
	if multiplayer.is_server():
		# Show host view
		status_label.text = "Hosting. Others can join anytime, then start."
		start_button.visible = true
		room_list.visible = false
		join_button.visible = false
		refresh_button.visible = false
		back_button.visible = false
		
		start_button.pressed.connect(_on_start_pressed)
	else:
		# Show client view - list available servers
		status_label.text = "Choose a server IP to join:"
		start_button.visible = false
		room_list.visible = true
		join_button.visible = true
		refresh_button.visible = true
		back_button.visible = true
		
		join_button.pressed.connect(_on_join_pressed)
		refresh_button.pressed.connect(_on_refresh_pressed)
		back_button.pressed.connect(_on_back_pressed)
		room_list.item_clicked.connect(_on_room_selected)
		
		# Populate with known IPs
		_refresh_server_list()

func _on_room_selected(index: int) -> void:
	"""Called when a room is selected from the list"""
	if index < available_ips.size():
		selected_server_ip = available_ips[index]
		print("Selected server IP: ", selected_server_ip)

func _refresh_server_list() -> void:
	"""Update the room list with available server IPs"""
	room_list.clear()
	
	print("Refreshing server list with IPs: ", available_ips)
	
	for ip in available_ips:
		room_list.add_item(ip)
	
	status_label.text = "Select a server IP and click 'Join Server' (or enter custom IP)"

func _on_refresh_pressed() -> void:
	"""Manually refresh the server list"""
	print("Refreshing server list...")
	_refresh_server_list()

func _on_join_pressed() -> void:
	"""Join the selected server"""
	if selected_server_ip == "":
		# Try to get custom IP from input
		var result = _prompt_for_ip()
		if result == "":
			status_label.text = "Please select or enter a server IP"
			return
		selected_server_ip = result
	
	print("Joining server at: ", selected_server_ip)
	status_label.text = "Connecting..."
	
	# Try to join
	var error = NetworkController.join_game(selected_server_ip)
	if error != OK:
		print("ERROR: Failed to join game: ", error)
		status_label.text = "Failed to connect to " + selected_server_ip
		await get_tree().create_timer(2.0).timeout
		status_label.text = "Choose a server IP to join:"
	else:
		print("Attempting to join: ", selected_server_ip)
		# Wait for connection result
		await get_tree().create_timer(1.0).timeout
		if multiplayer.is_connected_to_server():
			print("Successfully connected!")
			status_label.text = "Connected! Waiting for game..."
		else:
			print("Connection timeout or failed")
			status_label.text = "Connection failed, try again"
			await get_tree().create_timer(1.5).timeout
			status_label.text = "Choose a server IP to join:"

func _prompt_for_ip() -> String:
	"""Show a dialog to enter custom server IP"""
	# For now, just return empty - you could extend this with a LineEdit
	# This is a simplified version
	return ""

func _on_back_pressed() -> void:
	"""Go back to main menu"""
	get_tree().change_scene_to_file("res://main_menu.tscn")

@rpc("any_peer", "call_local")
func request_start_game() -> void:
	# Only the server should process this request
	if not multiplayer.is_server():
		print("Client requested game start, forwarding to server...")
		request_start_game.rpc_id(1)  # Send to server (peer 1)
		return
	
	print("Server: Broadcasting scene change to all peers")
	# Server tells everyone to change scene
	NetworkController.change_scene_to_study.rpc()

func _on_start_pressed() -> void:
	request_start_game.rpc()
