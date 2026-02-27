extends Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("StudyScene loaded on peer id:", multiplayer.get_unique_id())
	
	# Check if players have been spawned
	var children = get_children()
	print("StudyScene children count: ", children.size())
	for child in children:
		print("  - Child: ", child.name, " (type: ", child.get_class(), ")")
	
	# Check Players container
	var players_node = get_node_or_null("Players")
	if players_node:
		print("✓ Players node found with ", players_node.get_children().size(), " children:")
		for player in players_node.get_children():
			print("    - Player: ", player.name, " (type: ", player.get_class(), ")")
	else:
		print("✗ Players node NOT found!")
	
	# SETUP MULTIPLAYER PEER CONNECTION HANDLERS
	setup_multiplayer_handlers()
	
	# SPAWN CHARACTER FOR THIS PEER IMMEDIATELY
	spawn_my_character()
	
	# Tell the server that this peer has loaded the scene
	NetworkController.player_loaded.rpc_id(1)

func setup_multiplayer_handlers():
	"""Setup handlers for peer connections/disconnections in this scene"""
	print("StudyScene: Setting up multiplayer peer handlers")
	
	# Connect to multiplayer signals
	if not multiplayer.peer_connected.is_connected(_on_peer_connected):
		multiplayer.peer_connected.connect(_on_peer_connected)
		print("✓ Connected to peer_connected signal")
	
	if not multiplayer.peer_disconnected.is_connected(_on_peer_disconnected):
		multiplayer.peer_disconnected.connect(_on_peer_disconnected)
		print("✓ Connected to peer_disconnected signal")
	
	# Spawn characters for all already-connected peers (important for clients joining late)
	var players_node = get_node_or_null("Players")
	if players_node:
		print("StudyScene: Spawning characters for already-connected peers")
		
		# Get server peer ID (always 1)
		if multiplayer.is_server():
			print("Server: Already spawning for itself")
		else:
			# Client: spawn for server if not already there
			print("Client: Requesting characters for all connected peers")
			request_all_peers_characters.rpc_id(1, multiplayer.get_unique_id())
	else:
		print("ERROR: Players node not found during setup!")

@rpc("any_peer", "reliable")
func request_all_peers_characters(requesting_client_id: int):
	"""RPC: Client requests server to send all connected peer characters"""
	if multiplayer.is_server():
		print("Server: Received request from client ", requesting_client_id, " for all peers")
		# Send server's character to the requesting client via RPC
		print("Server: Sending server character (peer 1) to client ", requesting_client_id)
		spawn_character_for_peer_rpc.rpc(1, 100.0, 100.0)
		
		# Send all other connected peers' characters
		for peer_id in multiplayer.get_peers():
			print("Server: Sending character spawn for peer ", peer_id, " to client ", requesting_client_id)
			# Calculate position based on spawn index
			var spawn_index = peer_id % 5
			spawn_character_for_peer_rpc.rpc(peer_id, float(100 + spawn_index * 150), 100.0)

func _on_peer_connected(peer_id: int):
	"""Called when a new peer connects to the multiplayer session"""
	print("StudyScene: Peer connected: ", peer_id)
	
	if multiplayer.is_server():
		print("Server: Broadcasting character for newly connected peer: ", peer_id)
		var spawn_index = peer_id % 5
		spawn_character_for_peer_rpc.rpc(peer_id, float(100 + spawn_index * 150), 100.0)

func _on_peer_disconnected(peer_id: int):
	"""Called when a peer disconnects from the multiplayer session"""
	print("StudyScene: Peer disconnected: ", peer_id)
	
	if multiplayer.is_server():
		print("Server: Removing character for disconnected peer: ", peer_id)
		var players_node = get_node_or_null("Players")
		if players_node:
			var player_node = players_node.get_node_or_null(str(peer_id))
			if player_node:
				player_node.queue_free()
				print("✓ Removed character for peer: ", peer_id)

func spawn_my_character():
	"""Spawn character for the current peer"""
	var my_id = multiplayer.get_unique_id()
	print("StudyScene: Spawning character for myself: ", my_id)
	
	var players_node = get_node_or_null("Players")
	if not players_node:
		print("ERROR: Players node not found!")
		return
	
	if multiplayer.is_server():
		# Server spawns its own character via RPC (broadcasts to all)
		print("Server: Broadcasting server character spawn to all clients")
		spawn_character_for_peer_rpc.rpc(my_id, 100.0, 100.0)
		
		# Also broadcast any existing connected peers
		print("Server: Checking for existing connected peers")
		for peer_id in multiplayer.get_peers():
			print("Server: Broadcasting character for existing peer: ", peer_id)
			var spawn_index = peer_id % 5
			spawn_character_for_peer_rpc.rpc(peer_id, float(100 + spawn_index * 150), 100.0)
	else:
		# Client requests server to spawn its character
		print("Client: Requesting server to spawn my character")
		request_character_spawn.rpc_id(1, my_id)

@rpc("any_peer", "reliable")
func request_character_spawn(client_id: int):
	"""RPC: Client requests server to spawn their character"""
	if multiplayer.is_server():
		print("Server: Received character spawn request from client: ", client_id)
		# Broadcast the character spawn to all clients
		var spawn_index = client_id % 5
		spawn_character_for_peer_rpc.rpc(client_id, float(100 + spawn_index * 150), 100.0)
	else:
		print("ERROR: request_character_spawn should only be called on server")

@rpc("authority", "reliable", "call_local")
func spawn_character_for_peer_rpc(peer_id: int, pos_x: float, pos_y: float):
	"""RPC: Spawn character on all clients including server (called by server)"""
	var players_node = get_node_or_null("Players")
	if not players_node:
		print("ERROR: Players node not found!")
		return
	
	# Check if player already exists locally
	if players_node.get_node_or_null(str(peer_id)):
		print("Player ", peer_id, " already exists on this client, skipping")
		return
	
	print("Spawning character for peer: ", peer_id, " (via RPC) at position (", pos_x, ", ", pos_y, ")")
	
	# Load the player scene template
	var player_scene = load("res://Player.tscn")
	if not player_scene:
		print("ERROR: Could not load Player.tscn")
		return
	
	# Instantiate the player
	var player = player_scene.instantiate()
	player.name = str(peer_id)
	
	# Set authority BEFORE adding to tree (important for ownership)
	player.set_multiplayer_authority(peer_id)
	print("Set authority for player ", peer_id)
	
	# Set position before adding to tree so it's correct from the start
	player.position = Vector2(pos_x, pos_y)
	
	# Add the child to the scene tree
	players_node.add_child(player)
	
	print("✓ Player ", peer_id, " spawned on this client")
	print("  Position: ", player.position)
	print("  Authority: ", player.get_multiplayer_authority())
	
	# Enable the MultiplayerSynchronizer
	var synchronizer = player.get_node_or_null("MultiplayerSynchronizer")
	if synchronizer:
		print("  ✓ MultiplayerSynchronizer found and enabled")
	else:
		print("  ⚠️ MultiplayerSynchronizer not found in Player node!")
	
	print("  Position sync: will sync via MultiplayerSynchronizer with mode=1 (always)")


# Called only on the server.	
func start_game():
	# All peers are ready to receive RPCs in this scene.
	pass
