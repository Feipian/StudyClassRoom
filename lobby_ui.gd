extends Control

@onready var status_label: Label = $VBox/StatusLabel
@onready var start_button: Button = $VBox/StartButton
@onready var room_list: ItemList = $VBox/RoomList
@onready var join_button: Button = $VBox/ButtonContainer/JoinButton
@onready var refresh_button: Button = $VBox/ButtonContainer/RefreshButton
@onready var back_button: Button = $VBox/ButtonContainer/BackButton

var selected_server_ip: String = ""
var available_ips = []  # Start with empty list, discover servers dynamically
var server_status_indicator: ColorRect
var is_connecting: bool = false

func _ready() -> void:
	print("Lobby UI: Starting _ready()")
	
	# Create status indicator dynamically to avoid scene loading issues
	_create_status_indicator()
	
	if multiplayer.is_server():
		print("Lobby UI: Setting up server view")
		_setup_server_view()
	else:
		print("Lobby UI: Setting up client view")
		_setup_client_view()

func _create_status_indicator() -> void:
	"""Create the server status indicator programmatically"""
	server_status_indicator = ColorRect.new()
	server_status_indicator.custom_minimum_size = Vector2(15, 15)
	server_status_indicator.color = Color.DARK_GRAY
	
	# Add it next to the status label
	var hbox = HBoxContainer.new()
	var vbox = $VBox
	vbox.move_child(status_label, -1)  # Move to end temporarily
	vbox.add_child(hbox)
	vbox.move_child(hbox, 1)  # Put it after title, before room list
	
	hbox.add_child(server_status_indicator)
	hbox.add_child(status_label)

func _setup_server_view() -> void:
	"""Configure UI for server/host"""
	status_label.text = "Server starting..."
	server_status_indicator.color = Color.YELLOW
	
	start_button.visible = true
	room_list.visible = false
	join_button.visible = false
	refresh_button.visible = false
	back_button.visible = false
	
	start_button.pressed.connect(_on_start_pressed)
	
	# Mark server as ready after brief delay
	await get_tree().create_timer(0.5).timeout
	_set_server_ready()

func _setup_client_view() -> void:
	"""Configure UI for client"""
	status_label.text = "Searching for servers..."
	server_status_indicator.color = Color.YELLOW
	
	start_button.visible = false
	room_list.visible = true
	join_button.visible = true
	refresh_button.visible = true
	back_button.visible = true
	
	join_button.pressed.connect(_on_join_pressed)
	refresh_button.pressed.connect(_on_refresh_pressed)
	back_button.pressed.connect(_on_back_pressed)
	room_list.item_clicked.connect(_on_room_selected)
	
	# Start server discovery
	NetworkController.start_server_discovery()
	NetworkController.server_discovered.connect(_on_server_discovered)
	
	_refresh_server_list()
	
	# Auto-refresh periodically
	var refresh_timer = Timer.new()
	add_child(refresh_timer)
	refresh_timer.wait_time = 2.0
	refresh_timer.timeout.connect(_refresh_server_list)
	refresh_timer.start()

func _on_server_discovered(server_info: Dictionary) -> void:
	"""Called when a server is discovered"""
	print("Server discovered: ", server_info)
	var server_ip = server_info.get("ip", "")
	if server_ip != "" and not available_ips.has(server_ip):
		available_ips.append(server_ip)
		_refresh_server_list()
		status_label.text = "Found server: " + server_ip

func _set_server_ready() -> void:
	"""Update server status to ready"""
	server_status_indicator.color = Color.GREEN
	status_label.text = "🟢 Server ready! Waiting for players to join."
	print("Server is ready for connections")

func _on_room_selected(index: int) -> void:
	"""Called when a room is selected"""
	if index < available_ips.size():
		selected_server_ip = available_ips[index]
		print("Selected server IP: ", selected_server_ip)
		server_status_indicator.color = Color.BLUE
		status_label.text = "Ready to connect to: " + selected_server_ip

func _refresh_server_list() -> void:
	"""Update the room list with available server IPs"""
	room_list.clear()
	
	if available_ips.size() == 0:
		room_list.add_item("No servers found")
		server_status_indicator.color = Color.RED
		status_label.text = "No servers available"
	else:
		for ip in available_ips:
			var display_name = ip
			# Check if we have server info for this IP
			if NetworkController.available_servers.has(ip):
				var server_info = NetworkController.available_servers[ip]
				var player_count = server_info.get("player_count", 0)
				display_name = "%s (%d players)" % [ip, player_count]
			room_list.add_item(display_name)
		
		server_status_indicator.color = Color.GREEN
		status_label.text = "Found %d server(s)" % available_ips.size()

func _on_refresh_pressed() -> void:
	"""Refresh server list"""
	_refresh_server_list()

func _on_join_pressed() -> void:
	"""Join selected server"""
	if is_connecting:
		status_label.text = "Already connecting..."
		return
	
	if selected_server_ip == "":
		status_label.text = "Please select a server IP"
		return
	
	is_connecting = true
	server_status_indicator.color = Color.YELLOW
	status_label.text = "Connecting to " + selected_server_ip + "..."
	
	var error = NetworkController.join_game(selected_server_ip)
	if error != OK:
		server_status_indicator.color = Color.RED
		status_label.text = "Failed to connect: " + str(error)
		is_connecting = false
	else:
		# Wait for connection
		await get_tree().create_timer(1.0).timeout
		if multiplayer.is_connected_to_server():
			server_status_indicator.color = Color.GREEN
			status_label.text = "Connected! Waiting to start..."
		else:
			server_status_indicator.color = Color.RED
			status_label.text = "Connection timeout"
		is_connecting = false

func _on_back_pressed() -> void:
	"""Go back to main menu"""
	# Stop server discovery if we were searching
	if not multiplayer.is_server():
		NetworkController.stop_server_discovery()
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _exit_tree() -> void:
	"""Clean up when leaving the scene"""
	if not multiplayer.is_server():
		NetworkController.stop_server_discovery()

func _on_start_pressed() -> void:
	"""Start the game (server only)"""
	if not multiplayer.is_server():
		print("ERROR: Only server can start the game!")
		return
	
	print("Server: Starting game...")
	NetworkController.change_scene_to_study.rpc()
