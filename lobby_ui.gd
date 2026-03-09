extends Control

# Preload scenes for faster transitions
const STUDY_SCENE = preload("res://StudyScene/StudyScene.tscn")

@onready var status_label: Label = $VBox/StatusLabel
@onready var start_button: Button = $VBox/StartButton
@onready var room_list: ItemList = $VBox/RoomList
@onready var join_button: Button = $VBox/ButtonContainer/JoinButton
@onready var refresh_button: Button = $VBox/ButtonContainer/RefreshButton
@onready var back_button: Button = $VBox/ButtonContainer/BackButton
@onready var friends_button: Button = $VBox/ButtonContainer/FriendsButton
@onready var chat_button: Button = $VBox/ButtonContainer/ChatButton
@onready var ip_input: LineEdit = $VBox/ManualIPContainer/IPInput
@onready var join_ip_button: Button = $VBox/ManualIPContainer/JoinIPButton
@onready var port_input: LineEdit = $VBox/PortContainer/PortInput
@onready var friends_panel_container: CenterContainer = $FriendsPanelContainer
@onready var private_chat_panel_container: CenterContainer = $PrivateChatPanelContainer

var selected_server_ip: String = ""
var available_ips = []  # Start with empty list, discover servers dynamically
var server_status_indicator: ColorRect
var is_connecting: bool = false

func _ready() -> void:
	print("\n" + "=".repeat(60))
	print("LOBBY UI: Starting _ready()")
	print("=".repeat(60))
	print("Peer Status on Lobby Load:")
	print("  - NetworkController.server_active: ", NetworkController.server_active)
	print("  - multiplayer.is_server(): ", multiplayer.is_server())
	print("  - multiplayer.get_unique_id(): ", multiplayer.get_unique_id())
	print("  - multiplayer.get_peers(): ", multiplayer.get_peers())
	print("=".repeat(60))
	
	# Add visible background to make UI visible on dark themes
	_add_visible_background()
	
	# Verify all UI elements are accessible
	_verify_ui_elements()
	
	# Create status indicator dynamically to avoid scene loading issues
	_create_status_indicator()
	
	# Small delay to ensure UI is ready
	await get_tree().process_frame
	
	# IMPORTANT: Use NetworkController.server_active to decide server/client UI.
	# When no peer is set, multiplayer.is_server() may return true by default.
	if NetworkController.server_active:
		print("Lobby UI: Setting up server view")
		_setup_server_view()
	else:
		print("Lobby UI: Setting up client view")
		_setup_client_view()

func _add_visible_background() -> void:
	"""Add a visible background panel to make UI visible"""
	var bg = ColorRect.new()
	bg.name = "Background"
	bg.color = Color(0.15, 0.15, 0.2, 1.0)  # Dark blue-gray background
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	move_child(bg, 0)  # Move to back
	
	# Make sure VBox is visible and has proper z-index
	var vbox = $VBox
	if vbox:
		vbox.z_index = 1
	
	# Ensure labels and buttons have visible colors
	if status_label:
		status_label.add_theme_color_override("font_color", Color.WHITE)
	
	for btn in [start_button, join_button, refresh_button, back_button]:
		if btn:
			btn.add_theme_color_override("font_color", Color.WHITE)
	
	if room_list:
		room_list.add_theme_color_override("font_color", Color.WHITE)
	
	print("✓ Added visible background and colors")

func _verify_ui_elements() -> void:
	"""Verify all UI elements are properly loaded"""
	print("Verifying UI elements...")
	print("  Peer Status During Verification:")
	print("    - server_active (NetworkController): ", NetworkController.server_active)
	print("    - is_server() (SceneMultiplayer): ", multiplayer.is_server())
	print("    - get_unique_id(): ", multiplayer.get_unique_id())
	
	var elements = {
		"status_label": status_label,
		"start_button": start_button,
		"room_list": room_list,
		"join_button": join_button,
		"refresh_button": refresh_button,
		"back_button": back_button
	}
	
	for name in elements.keys():
		if elements[name] == null:
			print("❌ ERROR: ", name, " is NULL!")
		else:
			print("✓ ", name, " loaded successfully")

func _create_status_indicator() -> void:
	"""Create the server status indicator programmatically"""
	print("Creating status indicator...")
	server_status_indicator = ColorRect.new()
	server_status_indicator.custom_minimum_size = Vector2(15, 15)
	server_status_indicator.color = Color.DARK_GRAY
	
	# Simply add to VBox at the top
	var vbox = $VBox
	if vbox:
		vbox.add_child(server_status_indicator)
		vbox.move_child(server_status_indicator, 0)  # Move to first position
		print("✓ Status indicator added to VBox")
	else:
		print("ERROR: VBox not found!")

func _setup_server_view() -> void:
	"""Configure UI for server/host"""
	status_label.text = "Server starting..."
	server_status_indicator.color = Color.YELLOW
	
	start_button.visible = true
	room_list.visible = false
	join_button.visible = false
	refresh_button.visible = false
	back_button.visible = true
	
	start_button.pressed.connect(_on_start_pressed)
	
	if not back_button.pressed.is_connected(_on_back_pressed):
		back_button.pressed.connect(_on_back_pressed)
		print("✓ Connected back_button.pressed for server view")
	
	# Connect to multiplayer signals to update player count
	if not multiplayer.peer_connected.is_connected(_on_player_connected):
		multiplayer.peer_connected.connect(_on_player_connected)
	if not multiplayer.peer_disconnected.is_connected(_on_player_disconnected):
		multiplayer.peer_disconnected.connect(_on_player_disconnected)
	
	# Mark server as ready after brief delay
	await get_tree().create_timer(0.5).timeout
	_set_server_ready()

func _setup_client_view() -> void:
	"""Configure UI for client"""
	print("Client view setup starting...")
	status_label.text = "Searching for servers..."
	server_status_indicator.color = Color.YELLOW
	
	# Hide server elements, show client elements
	start_button.visible = false
	room_list.visible = true
	join_button.visible = true
	join_button.disabled = true  # Disable until server is selected
	refresh_button.visible = true
	back_button.visible = true
	
	print("UI elements visibility set")

	# Fallback: force show client controls if something is hidden unexpectedly
	_force_show_client_controls()
	
	# Connect button signals
	if not join_button.pressed.is_connected(_on_join_pressed):
		join_button.pressed.connect(_on_join_pressed)
		print("✓ Connected join_button.pressed")
	
	if not refresh_button.pressed.is_connected(_on_refresh_pressed):
		refresh_button.pressed.connect(_on_refresh_pressed)
		print("✓ Connected refresh_button.pressed")
	
	if not back_button.pressed.is_connected(_on_back_pressed):
		back_button.pressed.connect(_on_back_pressed)
		print("✓ Connected back_button.pressed")
	
	if not friends_button.pressed.is_connected(_on_friends_pressed):
		friends_button.pressed.connect(_on_friends_pressed)
		print("✓ Connected friends_button.pressed")
	
	if not chat_button.pressed.is_connected(_on_chat_pressed):
		chat_button.pressed.connect(_on_chat_pressed)
		print("✓ Connected chat_button.pressed")
	
	if not room_list.item_clicked.is_connected(_on_room_selected):
		room_list.item_clicked.connect(_on_room_selected)
		print("✓ Connected room_list.item_clicked")
	
	print("Button signals connected")

	# Connect manual IP join button
	if not join_ip_button.pressed.is_connected(_on_join_ip_pressed):
		join_ip_button.pressed.connect(_on_join_ip_pressed)
		print("✓ Connected join_ip_button.pressed")
	
	# Start server discovery
	print("Starting server discovery...")
	NetworkController.start_server_discovery()
	
	if not NetworkController.server_discovered.is_connected(_on_server_discovered):
		NetworkController.server_discovered.connect(_on_server_discovered)
		print("✓ Connected to server_discovered signal")
	
	_refresh_server_list()
	print("Client view setup complete")
	
	# Auto-refresh periodically
	var refresh_timer = Timer.new()
	refresh_timer.name = "LobbyRefreshTimer"
	add_child(refresh_timer)
	refresh_timer.wait_time = 2.0
	refresh_timer.timeout.connect(_refresh_server_list)
	refresh_timer.start()
	print("✓ Auto-refresh timer started (every 2 seconds)")

func _force_show_client_controls() -> void:
	"""Guarantee client controls are visible even if server/client detection is off."""
	if start_button:
		start_button.visible = false
	if room_list:
		room_list.visible = true
	if join_button:
		join_button.visible = true
		join_button.disabled = true
	if refresh_button:
		refresh_button.visible = true
	if back_button:
		back_button.visible = true
	print("✓ Forced client controls to be visible")

func _on_server_discovered(server_info: Dictionary) -> void:
	"""Called when a server is discovered"""
	print("\n=== SERVER DISCOVERED ===")
	print("Server info: ", server_info)
	var server_ip = server_info.get("ip", "")
	print("Server IP: ", server_ip)
	
	if server_ip != "":
		if not available_ips.has(server_ip):
			print("✓ Adding new server to list: ", server_ip)
			available_ips.append(server_ip)
		else:
			print("Server already in list: ", server_ip)
		
		_refresh_server_list()
		status_label.text = "✓ Found server: " + server_ip
		print("available_ips after discovery: ", available_ips)
	else:
		print("ERROR: Server IP is empty!")

func _on_join_ip_pressed() -> void:
	"""Join server using IP from input field"""
	if is_connecting:
		status_label.text = "Already connecting..."
		print("❌ VALIDATION FAILED: Already connecting (manual IP)")
		return

	var ip = ""
	if ip_input:
		ip = ip_input.text.strip_edges()

	if ip == "":
		# set default 127.0.0.1
		ip = "127.0.0.1"

	# Get port from input, default to 7000
	var port = 7000
	if port_input:
		var port_text = port_input.text.strip_edges()
		if port_text != "":
			port = int(port_text)
			if port < 1 or port > 65535:
				status_label.text = "❌ Invalid port (must be 1-65535)"
				server_status_indicator.color = Color.RED
				print("❌ VALIDATION FAILED: Port out of range: ", port)
				return
	print("→ Attempting manual join to: ", ip, ":", port)
	is_connecting = true
	server_status_indicator.color = Color.YELLOW
	status_label.text = "Connecting to " + ip + ":" + str(port) + "..."

	var error = await NetworkController.join_game(ip, port)
	print("→ join_game(manual) returned error code: ", error, " (OK=0)")

	if error != OK:
		server_status_indicator.color = Color.RED
		status_label.text = "Failed to connect: " + str(error)
		is_connecting = false
		print("❌ ERROR: Failed to join via IP with code: ", error)
	else:
		print("✓ join_game(manual) succeeded!")
		server_status_indicator.color = Color.GREEN
		status_label.text = "✓ Connected! Transitioning to study scene..."
		
		# NetworkController.join_game() handles the scene transition
		print("✓ Successfully joined server, NetworkController will change scene")
		
		is_connecting = false


func _set_server_ready() -> void:
	"""Update server status to ready"""
	server_status_indicator.color = Color.GREEN
	_update_server_status()
	print("Server is ready for connections")

func _update_server_status() -> void:
	"""Update server status with connected player count"""
	var connected_peers = multiplayer.get_peers()
	var player_count = connected_peers.size() + 1  # +1 for server
	
	status_label.text = "🟢 Server ready! Players connected: " + str(player_count)
	
	# Enable start button only when there are players (optional - can remove this check)
	# start_button.disabled = player_count < 2
	start_button.disabled = false

func _on_player_connected(peer_id: int) -> void:
	"""Called when a player connects to the server"""
	print("Player connected:", peer_id)
	_update_server_status()

func _on_player_disconnected(peer_id: int) -> void:
	"""Called when a player disconnects from the server"""
	print("Player disconnected:", peer_id)
	_update_server_status()

func _on_room_selected(index: int) -> void:
	"""Called when a room is selected"""
	print("\n=== ROOM SELECTED ===")
	print("Selected index: ", index)
	print("available_ips: ", available_ips)
	print("available_ips.size(): ", available_ips.size())
	
	if index < available_ips.size():
		selected_server_ip = available_ips[index]
		print("✓ Selected server IP: ", selected_server_ip)
		server_status_indicator.color = Color.BLUE
		status_label.text = "✓ Ready to connect to: " + selected_server_ip
		join_button.disabled = false  # Enable join button
		print("✓ Join button enabled")
	else:
		print("ERROR: Index ", index, " out of range. Size: ", available_ips.size())
		selected_server_ip = ""
		join_button.disabled = true  # Disable if invalid selection

func _refresh_server_list() -> void:
	"""Update the room list with available server IPs"""
	print("\n=== REFRESHING SERVER LIST ===")
	print("available_ips: ", available_ips)
	print("NetworkController.available_servers: ", NetworkController.available_servers)
	
	room_list.clear()
	
	# Remove stale servers (not discovered recently)
	var current_time = Time.get_ticks_msec()
	var stale_ips = []
	for ip in available_ips:
		if NetworkController.available_servers.has(ip):
			var server_info = NetworkController.available_servers[ip]
			var last_seen = server_info.get("last_seen", 0)
			# If server hasn't been seen in 10 seconds, consider it offline
			if (current_time - last_seen) > 10000:
				stale_ips.append(ip)
				print("Removing stale server: ", ip)
	
	# Remove stale servers from the list
	for ip in stale_ips:
		available_ips.erase(ip)
		# If the stale server was selected, deselect it
		if selected_server_ip == ip:
			selected_server_ip = ""
			join_button.disabled = true
	
	if available_ips.size() == 0:
		print("No servers available")
		room_list.add_item("No servers found")
		server_status_indicator.color = Color.RED
		status_label.text = "❌ No servers available. Launch a server to play!"
		join_button.disabled = true
	else:
		print("Found ", available_ips.size(), " servers")
		for ip in available_ips:
			var display_name = ip
			# Check if we have server info for this IP
			if NetworkController.available_servers.has(ip):
				var server_info = NetworkController.available_servers[ip]
				var player_count = server_info.get("player_count", 0)
				display_name = "%s (%d players)" % [ip, player_count]
				print("Adding server to list: ", display_name)
			room_list.add_item(display_name)
		
		server_status_indicator.color = Color.GREEN
		status_label.text = "✓ Found %d server(s). Select one to join." % available_ips.size()
	
	print("Server list refresh complete")

func _on_refresh_pressed() -> void:
	"""Refresh server list"""
	_refresh_server_list()

func _on_join_pressed() -> void:
	"""Join selected server"""
	print("\n" + "=".repeat(50))
	print("JOIN BUTTON CLICKED")
	print("=".repeat(50))
	print("is_connecting: ", is_connecting)
	print("selected_server_ip: ", selected_server_ip)
	print("available_ips: ", available_ips)
	print("available_servers keys: ", NetworkController.available_servers.keys())
	
	if is_connecting:
		status_label.text = "Already connecting..."
		print("❌ VALIDATION FAILED: Already connecting")
		return
	
	# VALIDATION: Must select a server from the list
	if selected_server_ip == "":
		status_label.text = "❌ No server selected! Please select from the list."
		server_status_indicator.color = Color.RED
		print("❌ VALIDATION FAILED: No server selected")
		return
	
	# VALIDATION: Server must be in the discovered list (not manually typed)
	if not available_ips.has(selected_server_ip):
		status_label.text = "❌ Selected server is not in discovered list!"
		server_status_indicator.color = Color.RED
		selected_server_ip = ""
		print("❌ VALIDATION FAILED: Selected server not in available_ips")
		return
	
	# VALIDATION: Ensure there are actually discovered servers
	if available_ips.is_empty():
		status_label.text = "❌ No servers available! Refresh to search again."
		server_status_indicator.color = Color.RED
		print("❌ VALIDATION FAILED: No servers available")
		return
	
	print("✓ ALL VALIDATIONS PASSED")
	print("→ Attempting to join: ", selected_server_ip)
	is_connecting = true
	server_status_indicator.color = Color.YELLOW
	
	# Get the port from discovered server info
	var server_port = 7000
	if selected_server_ip in NetworkController.available_servers:
		var server_info = NetworkController.available_servers[selected_server_ip]
		server_port = server_info.get("port", 7000)
		print("Found port from server info: ", server_port)
	
	status_label.text = "Connecting to " + selected_server_ip + ":" + str(server_port) + "..."
	
	var error = await NetworkController.join_game(selected_server_ip, server_port)
	print("→ join_game() returned error code: ", error, " (OK=0)")
	
	if error != OK:
		server_status_indicator.color = Color.RED
		status_label.text = "Failed to connect: " + str(error)
		is_connecting = false
		print("❌ ERROR: Failed to join with code: ", error)
	else:
		print("✓ join_game() succeeded!")
		server_status_indicator.color = Color.GREEN
		status_label.text = "✓ Connected! Transitioning to study scene..."
		
		# NetworkController.join_game() handles the scene transition
		print("✓ Successfully joined server, NetworkController will change scene")
		
		is_connecting = false

func _on_back_pressed() -> void:
	"""Go back to main menu and properly disconnect"""
	print("🔙 Going back to Main Menu...")
	
	# Stop server discovery if we were searching (client side)
	NetworkController.stop_server_discovery()
	
	# Disconnect and shutdown server if active (server side)
	if NetworkController.server_active:
		print("🔴 Shutting down server...")
		# Stop broadcasting server
		var broadcast_timer = get_node_or_null("/root/NetworkController/ServerBroadcastTimer")
		if broadcast_timer:
			broadcast_timer.queue_free()
		# Remove multiplayer peer and reset connection
		NetworkController.remove_multiplayer_peer()
	
	print("✓ Cleanup complete, transitioning to main menu...")
	get_tree().change_scene_to_file("res://main_menu.tscn")

func _exit_tree() -> void:
	"""Clean up when leaving the scene"""
	print("🧹 Cleaning up Lobby UI...")
	NetworkController.stop_server_discovery()
	
	# NOTE: Do NOT shutdown the server here!
	# The server should keep running when transitioning to StudyScene
	# Only shutdown happens in _on_back_pressed() when explicitly going back to menu

func _on_friends_pressed() -> void:
	"""Open friends panel"""
	print("Friends button pressed")
	if friends_panel_container:
		friends_panel_container.visible = !friends_panel_container.visible
		if friends_panel_container.visible:
			print("✓ Friends panel opened")
		else:
			print("✓ Friends panel closed")

func _on_chat_pressed() -> void:
	"""Open private chat panel"""
	print("Chat button pressed")
	if private_chat_panel_container:
		private_chat_panel_container.visible = !private_chat_panel_container.visible
		if private_chat_panel_container.visible:
			print("✓ Private chat panel opened")
		else:
			print("✓ Private chat panel closed")

func _on_start_pressed() -> void:
	"""Start the game (server only)"""
	print("\n" + "=".repeat(50))
	print("START BUTTON PRESSED")
	print("NetworkController.server_active:", NetworkController.server_active)
	print("multiplayer.is_server():", multiplayer.is_server())
	print("multiplayer.get_unique_id():", multiplayer.get_unique_id())
	print("multiplayer.get_peers():", multiplayer.get_peers())
	print("=".repeat(50))
	
	if not NetworkController.server_active:
		print("ERROR: Only server can start the game!")
		return
	
	print("Server: Starting game...")
	print("Calling NetworkController.change_scene_to_study.rpc()")
	NetworkController.change_scene_to_study.rpc()
	print("RPC call completed")
