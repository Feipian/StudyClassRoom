extends Node

# Autoload named Lobby

# These signals can be connected to by a UI lobby scene or the game scene.
signal player_connected(peer_id, player_info)
signal player_disconnected(peer_id)
signal server_disconnected

var peer : ENetMultiplayerPeer
const PORT = 7000
const DEFAULT_SERVER_IP = "127.0.0.1" # IPv4 localhost
const MAX_CONNECTIONS = 20

# This will contain player info for every player,
# with the keys being each player's unique IDs.
var players = {}

# This is the local player info. This should be modified locally
# before the connection is made. It will be passed to every other peer.
# For example, the value of "name" can be set to something the player
# entered in a UI scene.
var player_info = {"name": "Name"}

var players_loaded = 0
var server_active = false # Tracks whether the server is active
# When true, the server will instruct newly connected clients to generate their
# own local character on scene load. When false, the server will remain
# authoritative and spawn clients' characters instead.
var client_generate_role_on_connect: bool = false
# Pending spawn requests when the server receives player_loaded before the
# spawner is present in the current scene.
var _pending_spawn_requests: Array = []
# Track connection state for client
var _connection_failed: bool = false

@onready var status_label: Label = $StatusLabel # Reference to the status label in the scene


func _ready():
	multiplayer.peer_connected.connect(_on_player_connected)
	multiplayer.peer_disconnected.connect(_on_player_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

func set_client_generate_role_on_connect(enabled: bool) -> void:
	client_generate_role_on_connect = enabled
	print("client_generate_role_on_connect set to", enabled)


func create_game():
	print("Creating game server on port: ", PORT)
	peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT)
	if error:
		print("ERROR: Failed to create server: ", error)
		return error
	multiplayer.multiplayer_peer = peer
	server_active = true
	print("Server created successfully. Server ID: ", multiplayer.get_unique_id())
	
func join_game(address = ""):
	if address.is_empty():
		address = DEFAULT_SERVER_IP

	# If user didn't provide an address and there's no local server active,
	# refuse to join. This prevents joining a game when no server exists.
	if address == DEFAULT_SERVER_IP and not server_active:
		print("Join blocked: no local server is active and no remote address was provided.")
		print("HINT: Start a server with NetworkController.create_game() before joining, or pass the server IP to join_game(address).")
		_show_connection_error()
		return -1
	
	print("Attempting to join server at " + address + ":" + str(PORT))
	_connection_failed = false
	var client_peer = ENetMultiplayerPeer.new()
	var error = client_peer.create_client(address, PORT)
	if error:
		print("Failed to create client peer: " + str(error))
		return error

	multiplayer.multiplayer_peer = client_peer
	print("Client peer created. Waiting for connection to server...")
	
	# Wait for connection confirmation from the server (with timeout)
	var connection_timeout = 5.0  # 5 second timeout
	var elapsed = 0.0
	while elapsed < connection_timeout and multiplayer.get_unique_id() == 0 and not _connection_failed:
		await get_tree().create_timer(0.1).timeout
		elapsed += 0.1
		if elapsed < connection_timeout:
			print("Waiting for server connection... (" + str(int(elapsed)) + "s)")
	
	if _connection_failed or multiplayer.get_unique_id() == 0:
		print("ERROR: Failed to connect to server at ", address, ":", PORT)
		print("HINT: Make sure a server is running. Call NetworkController.create_game() in the server instance first!")
		remove_multiplayer_peer()
		# Show error message to user
		_show_connection_error()
		return -1
	
	print("Successfully connected to server. Your unique ID: " + str(multiplayer.get_unique_id()))

	# Stay in the lobby. The server/host will call start_game() to load the scene for everyone.
	print("Joined lobby. Waiting for host to start the game.")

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
	if generate_local:
		print("Client: generate_local requested, creating local character.")
		generate_character()
	# Notify the server that this peer has loaded the scene
	# This RPC goes to the server (peer id 1)
	if multiplayer.get_unique_id() != 1:
		# Only clients need to notify server; server already knows
		player_loaded.rpc_id(1)

func generate_character():
	# Logic to generate a character for the player
	print("Generating character for player: " + str(multiplayer.get_unique_id()))
	# Add your character generation logic here


# Every peer will call this on the server when they have loaded the game scene.
@rpc("any_peer", "call_local", "reliable")
func player_loaded():
	var sender_id = multiplayer.get_remote_sender_id()
	# If called locally by the server, remote sender id can be 0; use server id
	if sender_id == 0:
		sender_id = multiplayer.get_unique_id()
	print("player_loaded() called for sender:", sender_id)

	if multiplayer.is_server():
		# Server should spawn the player for the sending peer.
		var scene = get_tree().get_current_scene()
		var spawner: Node = null
		if scene:
			if scene.has_node("MultiplayerSpawner"):
				spawner = scene.get_node("MultiplayerSpawner")
			elif scene.has_method("get_spawner"):
				spawner = scene.call("get_spawner")

			if spawner:
				print("Server spawning player for id:", sender_id)
				spawner.spawn_player(sender_id)
			else:
				print("Server: spawner not found; queueing spawn for id:", sender_id)
				_pending_spawn_requests.append(sender_id)
		else:
			print("Server: no current scene when player_loaded received; queueing spawn.")
			_pending_spawn_requests.append(sender_id)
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
	_connection_failed = true
	remove_multiplayer_peer()


func _on_server_disconnected():
	print("_on_server_disconnected called - lost connection to server")
	remove_multiplayer_peer()
	players.clear()
	server_disconnected.emit()
