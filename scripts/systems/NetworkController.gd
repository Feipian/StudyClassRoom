extends Node

# Autoload named Lobby

# These signals can be connected to by a UI lobby scene or the game scene.
signal player_connected(peer_id, player_info)
signal player_disconnected(peer_id)
signal server_disconnected
signal server_ready  # Signal when server is ready to accept connections

var peer : ENetMultiplayerPeer
const PORT = 7000
const DEFAULT_SERVER_IP = "127.0.0.1" # IPv4 localhost
const MAX_CONNECTIONS = 20

# This will contain player info for every player,
# with the keys being each player's unique IDs.
var players = {}

# define a websocket client for server discovery
var socket = WebSocketPeer.new()  # WebSocketPeer is the correct class for client connections in Godot 4
var backend_url = "ws://127.0.0.1/ws"  # Updated for Docker: nginx proxies / to backend:8080

func connect_to_backend():
	# Check current state before attempting connection
	var current_state = socket.get_ready_state()
	if current_state == WebSocketPeer.STATE_CONNECTING:
		print("⚠️ Already connecting to backend, skipping...")
		return
	elif current_state == WebSocketPeer.STATE_OPEN:
		print("✅ Already connected to backend")
		return
	
	var err = socket.connect_to_url(backend_url)
	if err != OK:
		print("❌ Failed to connect to backend: ", err)
		return
	print("🔌 Connecting to backend at ", backend_url)

# This is the local player info. This should be modified locally
# before the connection is made. It will be passed to every other peer.
# For example, the value of "name" can be set to something the player
# entered in a UI scene.
var player_info = {"name": "Name"}

var players_loaded = 0
var server_active = false # Tracks whether the server is active
var server_port = 7000 # Tracks the server port being used
var server_initialized = false # Tracks if server initialization is complete
# When true, the server will instruct newly connected clients to generate their
# own local character on scene load. When false, the server will remain
# authoritative and spawn clients' characters instead.
var client_generate_role_on_connect: bool = false
# Pending spawn requests when the server receives player_loaded before the
# spawner is present in the current scene.
var _pending_spawn_requests: Array = []
# Track connection state for client
var _connection_failed: bool = false

# Server discovery system
signal server_discovered(server_info)  # Signal when a new server is found
var available_servers = {}  # Dictionary of {ip: server_info}
var discovery_socket: PacketPeerUDP
const DISCOVERY_PORT = 7001
var discovering_servers: bool = false



func _ready():
	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

	# initialize websocket connection to backend for server discovery
	var err = socket.connect_to_url(backend_url)
	if err != OK:
		print("Failed to connect to backend: ", err)
	else:
		var timeOutMax = 5.0
		var timeOutStart = 0.0
		
		print("Connecting to backend at ", backend_url)
		# Wait for connection to establish (STATE_OPEN) or fail (STATE_CLOSED)
		while socket.get_ready_state() == WebSocketPeer.STATE_CONNECTING and timeOutStart < timeOutMax:
			socket.poll()
			print("WebSocket state: ", socket.get_ready_state())  # Debug: print state each poll
			await get_tree().process_frame
			timeOutStart += get_process_delta_time()
		
		var final_state = socket.get_ready_state()
		if final_state == WebSocketPeer.STATE_OPEN:
			#send data
			print("Sending test message to backend...")
			socket.send_text("Hello from NetworkController!")
		else:
			print("❌ Connection failed. Final state: ", final_state, " (0=Connecting, 1=Open, 2=Closing, 3=Closed)")
			if final_state == WebSocketPeer.STATE_CLOSED:
				print("Close code: ", socket.get_close_code(), " Reason: ", socket.get_close_reason())
			

func handle_backend_message(_msg: String) -> void:
	# Handle incoming messages from the backend if needed
	# Currently just logging, but can be extended for server responses
	print("📨 Backend message: ", _msg)

var reconnect_timmer : float = 0.0
const reconnect_Delay : float = 5.0 # try reconnect every 5 seconds

func _process(_delta: float) -> void:
	socket.poll()
	var state = socket.get_ready_state()
	match state:
		WebSocketPeer.STATE_OPEN:
			reconnect_timmer = 0.0
			while socket.get_available_packet_count():
				var packet = socket.get_packet()
				if socket.was_string_packet():
					# Handle incoming messages from the backend if needed
					var packet_text = packet.get_string_from_utf8()
					print("Received from backend: ", packet_text)
					handle_backend_message(packet_text)
				else:
					print("get binary packet of size: %d bytes" % packet.size())
		WebSocketPeer.STATE_CONNECTING:
			print("WebSocket connecting...")
		WebSocketPeer.STATE_CLOSED:
			var code = socket.get_close_code()
			print("WebSocket closed with code: ", code)
			print("WebSocket connection closed")
			
			# handle reconnect logic
			reconnect_timmer += _delta
			if reconnect_timmer >= reconnect_Delay:
				print("🔄 Attempting to reconnect to backend...")
				reconnect_timmer = 0.0
				connect_to_backend()
		WebSocketPeer.STATE_CLOSING:
			print("WebSocket closing...")
				
			

func set_client_generate_role_on_connect(enabled: bool) -> void:
	client_generate_role_on_connect = enabled
	print("client_generate_role_on_connect set to", enabled)

# ========== SERVER DISCOVERY ==========

func start_server_discovery() -> void:
	"""Start listening for server broadcasts using PacketPeerUDP"""
	if discovering_servers:
		print("Already discovering servers")
		return
	
	discovering_servers = true
	available_servers.clear()
	
	print("Starting server discovery on port ", DISCOVERY_PORT)
	
	# Use PacketPeerUDP directly instead of UDPServer for receiving broadcasts
	discovery_socket = PacketPeerUDP.new()
	var error = discovery_socket.bind(DISCOVERY_PORT)
	
	if error != OK:
		print("ERROR: Failed to bind discovery socket on port ", DISCOVERY_PORT, " - Error: ", error)
		discovering_servers = false
		discovery_socket = null
		return
	
	print("✓ Discovery socket bound to port ", DISCOVERY_PORT)
	
	# Update UI periodically to check for packets
	var discovery_timer = Timer.new()
	add_child(discovery_timer)
	discovery_timer.name = "DiscoveryTimer"
	discovery_timer.wait_time = 0.1
	discovery_timer.timeout.connect(_on_discovery_timer_timeout)
	discovery_timer.start()

func stop_server_discovery() -> void:
	"""Stop listening for server broadcasts"""
	discovering_servers = false
	if discovery_socket:
		discovery_socket = null
	
	# Stop the discovery timer
	var timer = get_node_or_null("DiscoveryTimer")
	if timer: 
		timer.queue_free()
	
	print("Stopped server discovery")

func _on_discovery_timer_timeout() -> void:
	"""Check for incoming server discovery packets via UDP"""
	if not discovery_socket or not discovering_servers:
		return
	
	# PacketPeerUDP - check for available packets
	if discovery_socket.get_available_packet_count() > 0:
		var packet_data = discovery_socket.get_packet()
		var packet_string = packet_data.get_string_from_utf8()
		var sender_ip = discovery_socket.get_packet_ip()
		
		print("✓ Received discovery packet from ", sender_ip, ": ", packet_string)
		
		# Parse server info: "SERVER_INFO:name:player_count:port"
		if packet_string.begins_with("SERVER_INFO:"):
			print("  → Valid server info format")
			var parts = packet_string.split(":")
			if parts.size() >= 4:
				var server_name = parts[1]
				var player_count = int(parts[2]) if parts[2].is_valid_int() else 0
				var server_port = int(parts[3]) if parts[3].is_valid_int() else 7000
				
				# Use the sender IP from the packet
				var server_ip = sender_ip if sender_ip != "" else "127.0.0.1"
				
				var server_info = {
					"ip": server_ip,
					"name": server_name,
					"player_count": player_count,
					"port": server_port,
					"last_seen": Time.get_ticks_msec()
				}
				
				available_servers[server_ip] = server_info
				print("  ✓ Server info stored: ", server_info)
				print("  → Emitting server_discovered signal")
				server_discovered.emit(server_info)
			else:
				print("  ERROR: Invalid packet format. Parts: ", parts)
		else:
			print("  ERROR: Packet doesn't start with SERVER_INFO: - ", packet_string)

func broadcast_server_info() -> void:
	"""Server broadcasts its presence (call this periodically on server)"""
	if not server_active or not multiplayer.is_server():
		return
	
	# Broadcast using UDP to the discovery port
	var server_info_str = "SERVER_INFO:%s:%d:%d" % [player_info.get("name", "Server"), len(players), server_port]
	print("Server broadcasting: ", server_info_str)
	
	# Create UDP socket to broadcast
	var udp = PacketPeerUDP.new()
	# 1) Broadcast to the network (helps LAN clients)
	udp.connect_to_host("255.255.255.255", DISCOVERY_PORT)
	udp.put_packet(server_info_str.to_utf8_buffer())
	udp.close()

	# 2) Also send directly to localhost for same-machine testing
	var loopback = PacketPeerUDP.new()
	loopback.connect_to_host(DEFAULT_SERVER_IP, DISCOVERY_PORT)
	loopback.put_packet(server_info_str.to_utf8_buffer())
	loopback.close()

# ========== GAME FUNCTIONS ==========

func create_game(port := 7000):
	print("Creating game server on port: ", port)
	server_port = port
	peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(port)
	if error:
		print("ERROR: Failed to create server: ", error)
		return error
	multiplayer.multiplayer_peer = peer
	server_active = true
	print("Server created successfully. Server ID: ", multiplayer.get_unique_id())
	
	# Register the server/host as a player
	var playerId = multiplayer.get_unique_id()
	players[playerId] = player_info
	print("Host registered as player with ID: ", playerId)
	
	# Start broadcasting server presence for discovery
	_start_broadcasting_server()
	
	# Mark server as initialized
	server_initialized = true
	server_ready.emit()
	print("Server initialized and ready for connections")
	
	# Use call_deferred to ensure scene change happens after current frame
	print("Host: queuing Lobby scene load")
	call_deferred("_load_lobby_scene")
	
	return OK

func _load_lobby_scene() -> void:
	"""Load lobby scene with proper error handling"""
	var lobby_scene_path = "res://Lobby.tscn"
	print("Loading lobby scene: ", lobby_scene_path)
	
	var scene_result = get_tree().change_scene_to_file(lobby_scene_path)
	if scene_result != OK:
		print("ERROR: Failed to load lobby scene, error code: ", scene_result)
		# Fallback - try to stay in current scene
		print("Staying in current scene as fallback")
	else:
		print("Successfully loaded lobby scene")

func _start_broadcasting_server() -> void:
	"""Periodically broadcast server info for client discovery"""
	var broadcast_timer = Timer.new()
	add_child(broadcast_timer)
	broadcast_timer.name = "ServerBroadcastTimer"
	broadcast_timer.wait_time = 1.0  # Broadcast every second
	broadcast_timer.timeout.connect(broadcast_server_info)
	broadcast_timer.start()
	print("Server started broadcasting presence")
	
func join_game(ip := "127.0.0.1", port := 7000) -> int:
	print("\n" + "=".repeat(60))
	print("CLIENT: join_game() called with IP: ", ip, " Port: ", port)
	print("=".repeat(60))
	
	# Clean up any existing peer before creating a new one
	if peer:
		print("Cleaning up existing peer before joining...")
		multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
		peer = null
	
	# Create client peer
	peer = ENetMultiplayerPeer.new()
	print("Created new ENetMultiplayerPeer")
	
	var error = peer.create_client(ip, port)
	print("peer.create_client() returned error: ", error, " (OK=0)")
	
	if error != OK:
		print("❌ Failed to create client: ", error)
		print("  - Error details: IP=", ip, " Port=", port)
		return error

	# Set as the multiplayer peer
	multiplayer.multiplayer_peer = peer
	print("✓ multiplayer.multiplayer_peer set")
	
	# Check peer status immediately
	print("Immediately after setting peer:")
	print("  - multiplayer.is_server(): ", multiplayer.is_server())
	print("  - peer.get_connection_status(): ", peer.get_connection_status())
	print("  - multiplayer.get_unique_id(): ", multiplayer.get_unique_id())
	
	# Register the client as a player locally
	var playerId = multiplayer.get_unique_id()
	players[playerId] = player_info
	print("✓ Client registered as player with ID: ", playerId)
	
	# Wait for connection to establish with timeout
	print("CLIENT: Waiting for server connection at ", ip, ":", port, "...")
	
	# Reset connection failed flag
	_connection_failed = false
	
	# Use a timeout to prevent hanging indefinitely
	var timeout = false
	var timeout_timer = Timer.new()
	timeout_timer.one_shot = true
	timeout_timer.timeout.connect(func(): timeout = true)
	add_child(timeout_timer)
	timeout_timer.start(5.0)  # 5 second timeout
	
	# Wait for either connection to succeed, connection to fail, or timeout
	# Connection status: 0=Disconnected, 1=Connecting, 2=Connected
	# Connected = unique_id > 0 AND connection_status == 2
	while (multiplayer.get_unique_id() <= 0 or peer.get_connection_status() != 2) and not _connection_failed and not timeout:
		await get_tree().process_frame
	
	timeout_timer.queue_free()
	
	# Check what happened
	if timeout:
		print("❌ CONNECTION TIMEOUT: Failed to connect within 5 seconds")
		print("  - Attempted IP: ", ip, ":", port)
		print("  - multiplayer.get_unique_id(): ", multiplayer.get_unique_id())
		print("  - peer.get_connection_status(): ", peer.get_connection_status(), " (0=Disconnected, 1=Connecting, 2=Connected)")
		print("  - multiplayer.is_server(): ", multiplayer.is_server())
		print("  - _connection_failed flag: ", _connection_failed)
		print("HINT: Verify server is running at ", ip, ":", port)
		return FAILED
	
	if _connection_failed:
		print("❌ Connection failed: Server rejected connection or network error")
		print("  - Attempted IP: ", ip, ":", port)
		print("  - multiplayer.get_unique_id(): ", multiplayer.get_unique_id())
		print("  - peer.get_connection_status(): ", peer.get_connection_status(), " (0=Disconnected, 1=Connecting, 2=Connected)")
		return FAILED
	
	print("✓ CLIENT: Connected to server!")
	print("  - multiplayer.is_server(): ", multiplayer.is_server())
	print("  - peer.get_connection_status(): ", peer.get_connection_status(), " (should be 2=Connected)")
	print("  - multiplayer.get_unique_id(): ", multiplayer.get_unique_id())
	
	# Add a small delay to ensure connection is stable before scene change
	await get_tree().create_timer(0.2).timeout
	
	print("CLIENT: loading StudyScene directly")
	get_tree().change_scene_to_file("res://StudyScene/StudyScene.tscn")
	
	print("=".repeat(60))
	return OK


@rpc("any_peer", "call_local", "reliable")
func change_scene_to_study():
	print("\n" + "=".repeat(50))
	print("CHANGE_SCENE_TO_STUDY RPC CALLED")
	print("Peer ID:", multiplayer.get_unique_id())
	print("Is server:", multiplayer.is_server())
	print("Current scene:", get_tree().current_scene.scene_file_path if get_tree().current_scene else "None")
	print("=".repeat(50))
	
	# Stop server broadcasting when game starts
	if multiplayer.is_server():
		_stop_broadcasting_server()
	
	print("Attempting to change scene to StudyScene...")
	var result = get_tree().change_scene_to_file("res://StudyScene/StudyScene.tscn")
	print("Scene change result:", result)

func _stop_broadcasting_server() -> void:
	"""Stop broadcasting server presence"""
	var broadcast_timer = get_node_or_null("ServerBroadcastTimer")
	if broadcast_timer:
		broadcast_timer.queue_free()
		print("Server stopped broadcasting presence")



func _show_connection_error() -> void:
	# Visual feedback that connection failed
	print("\n" + "=".repeat(60))
	print("CONNECTION FAILED!")
	print("=".repeat(60))
	print("Could not connect to server at ", DEFAULT_SERVER_IP, ":", PORT)
	print("Please ensure:")
	print("  1. A server instance is running")
	print("  2. Call NetworkController.create_game() on the server FIRST")
	print("  3. Then call NetworkController.join_game() on the client")
	print("=".repeat(60) + "\n")

# The host will manually start the game when ready
@rpc("call_local", "reliable")
func start_game():
	# Only the server/host may start the game. When starting, the server
	# instructs each connected client to load the game scene. Clients remain
	# in the lobby until the server calls this.
	if not multiplayer.is_server():
		print("start_game called on a non-server instance. Ignoring.")
		return

	var game_scene = "res://StudyScene.tscn"
	print("Server starting the game. Instructing connected peers to load: ", game_scene)
	# Instruct all registered players to load the scene.
	for peer_id in players.keys():
		# guard: skip the server itself (will load locally below)
		if peer_id == multiplayer.get_unique_id():
			continue
		print("Instructing peer", peer_id, "to load scene")
		load_game.rpc_id(peer_id, game_scene, client_generate_role_on_connect)

	# Finally, load locally on the server as well
	load_game(game_scene, client_generate_role_on_connect)


func remove_multiplayer_peer():
	multiplayer.multiplayer_peer = OfflineMultiplayerPeer.new()
	players.clear()

	# If the server was stopped, mark it inactive
	server_active = false


# When the server decides to start the game from a UI scene,
# do Lobby.load_game.rpc(filepath)
@rpc("call_local", "reliable")
func load_game(game_scene_path: String, generate_local: bool = false) -> void:
	# Load and switch to the specified scene
	get_tree().change_scene_to_file(game_scene_path)
	# Small delay to allow the scene nodes to initialize
	await get_tree().create_timer(0.05).timeout
	# Character generation is now handled by StudyScene._ready()
	# Notify the server that this peer has loaded the scene
	# This RPC goes to the server (peer id 1)
	if multiplayer.get_unique_id() != 1:
		# Only clients need to notify server; server already knows
		player_loaded.rpc_id(1)

# func generate_character():
# 	"""Debug automatic spawning and check connected peers"""
# 	print("NetworkController.generate_character() called for peer: ", multiplayer.get_unique_id())
# 	print("Connected peers in players dict: ", players.keys())
# 	print("Multiplayer peer count: ", multiplayer.get_peers().size())
# 	print("Multiplayer unique ID: ", multiplayer.get_unique_id())
	
# 	# Check if MultiplayerSpawner is working
# 	var spawner = get_node_or_null("/root/StudyScene/Players/MultiplayerSpawner")
# 	if spawner:
# 		print("MultiplayerSpawner found. Auto-spawn enabled: ", spawner.auto_spawn)
# 		print("Spawnable scenes: ", spawner.get_spawnable_scenes())
# 		print("Spawn path: ", spawner.spawn_path)
# 	else:
# 		print("ERROR: MultiplayerSpawner not found!")

# func generate_character_for_peer(peer_id: int):
# 	"""Debug and manually spawn if auto-spawn fails"""
# 	print("generate_character_for_peer called for peer: ", peer_id)
# 	print("Is server: ", multiplayer.is_server())
# 	print("Current peer ID: ", multiplayer.get_unique_id())
	
# 	# Check if auto-spawn is working, if not, manually spawn
# 	var players_node = get_node_or_null("/root/StudyScene/Players")
# 	if players_node:
# 		print("Players node children count: ", players_node.get_child_count())
# 		for child in players_node.get_children():
# 			print("  - Child: ", child.name, " (type: ", child.get_class(), ")")
		
# 		# If no player character found, manually spawn
# 		var existing_player = players_node.get_node_or_null(str(peer_id))
# 		if not existing_player and multiplayer.is_server():
# 			print("No character found for peer ", peer_id, ", manually spawning...")
# 			manual_spawn_character(peer_id)

func manual_spawn_character(peer_id: int):
	"""Manual character spawning as fallback"""
	var players_node = get_node_or_null("/root/StudyScene/Players")
	if not players_node:
		print("ERROR: Players node not found!")
		return
	
	print("Manually spawning character for peer: ", peer_id)
	var player_scene = load("res://Player.tscn")
	var player = player_scene.instantiate()
	player.name = str(peer_id)
	player.set_multiplayer_authority(peer_id)
	players_node.add_child(player)
	print("✓ Manually spawned player ", peer_id)


# Every peer will call this on the server when they have loaded the game scene.
@rpc("any_peer", "call_local", "reliable")
func player_loaded():
	var sender_id = multiplayer.get_remote_sender_id()
	# If called locally by the server, remote sender id can be 0; use server id
	if sender_id == 0:
		sender_id = multiplayer.get_unique_id()
	print("player_loaded() called for sender:", sender_id)

	if multiplayer.is_server():
		print("Server: Peer ", sender_id, " has loaded the scene, ready to play")
		# Character generation is now handled by StudyScene._ready()
	else:
		# Clients don't spawn other players here.
		print("Client received player_loaded acknowledgement (no action). Sender:", sender_id)


# When a peer connects, send them my player info.
# This allows transfer of all desired data for each player, not only the unique ID.
func _on_player_connected(id):
	print("_on_player_connected called for peer id: ", id)
# The server sends its info to the new player
	_register_player.rpc_id(id, player_info)

	# If we're the server, instruct the new client to load the game scene.
	# Pass the `client_generate_role_on_connect` flag so the client knows whether
	# to locally generate its character or let the server spawn it.
	if multiplayer.is_server():
		print("Peer connected to lobby:", id)


@rpc("any_peer", "reliable")
func _register_player(new_player_info):
	var new_player_id = multiplayer.get_remote_sender_id()
	# If this is the server receiving info from a client
	if new_player_id == 0: 
		new_player_id = 1 # The sender is the server
	
	players[new_player_id] = new_player_info
	player_connected.emit(new_player_id, new_player_info)
	print("Player registered: id=", new_player_id, " info=", new_player_info)
	
	# If I am the server, I've just registered a new client. 
	# Now I tell everyone (including the new guy) to load the scene.
	#if multiplayer.is_server():
		#load_game.rpc("res://StudyScene.tscn")

func _on_player_disconnected(id):
	print("_on_player_disconnected called for peer id: ", id)
	players.erase(id)
	player_disconnected.emit(id)


func _on_connected_ok():
	print("_on_connected_ok called - client is now connected to server")
	var peer_id = multiplayer.get_unique_id()
	players[peer_id] = player_info
	player_connected.emit(peer_id, player_info)


func _on_connected_fail():
	print("_on_connected_fail called - failed to connect to server")
	print("  - peer: ", peer)
	print("  - peer.get_connection_status(): ", peer.get_connection_status() if peer else "N/A")
	print("  - multiplayer.get_unique_id(): ", multiplayer.get_unique_id())
	print("  - server_active: ", server_active)
	print("  - server_port: ", server_port)
	_connection_failed = true
	remove_multiplayer_peer()


func _on_server_disconnected():
	print("_on_server_disconnected called - lost connection to server")
	remove_multiplayer_peer()
	players.clear()
	server_disconnected.emit()
