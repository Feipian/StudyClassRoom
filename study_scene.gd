extends Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("StudyScene loaded on peer id:", multiplayer.get_unique_id())
	
	# Initialize ChatManager for this scene
	setup_chat_manager()
	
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

func setup_chat_manager():
	"""Initialize ChatManager as an autoload for this scene"""
	# Check if ChatManager already exists
	if has_node("/root/ChatManager"):
		print("✓ ChatManager already exists")
		return
	
	# Create new ChatManager instance
	var chat_manager = ChatManager.new()
	chat_manager.name = "ChatManager"
	add_child(chat_manager)
	print("✓ ChatManager created and added to StudyScene")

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
		var players_node = get_node_or_null("Players")
		if players_node:
			# Send server's character to the client
			if not players_node.get_node_or_null("1"):
				print("Server: Server character doesn't exist yet, spawning...")
				spawn_character_for_peer(1, players_node)
			
			# Send all other connected peers' characters
			for peer_id in multiplayer.get_peers():
				print("Server: Sending character spawn for peer ", peer_id, " to client ", requesting_client_id)
				if not players_node.get_node_or_null(str(peer_id)):
					spawn_character_for_peer(peer_id, players_node)

func _on_peer_connected(peer_id: int):
	"""Called when a new peer connects to the multiplayer session"""
	print("StudyScene: Peer connected: ", peer_id)
	
	if multiplayer.is_server():
		print("Server: Spawning character for newly connected peer: ", peer_id)
		var players_node = get_node_or_null("Players")
		if players_node:
			spawn_character_for_peer(peer_id, players_node)
		else:
			print("ERROR: Players node not found!")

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
		# Server spawns its own character immediately
		print("Server: Spawning server character")
		spawn_character_for_peer(my_id, players_node)
		
		# Also spawn characters for any existing connected peers
		print("Server: Checking for existing connected peers")
		for peer_id in multiplayer.get_peers():
			print("Server: Found existing peer: ", peer_id)
			spawn_character_for_peer(peer_id, players_node)
	else:
		# Client requests server to spawn its character
		print("Client: Requesting server to spawn my character")
		request_character_spawn.rpc_id(1, my_id)

@rpc("any_peer", "reliable")
func request_character_spawn(client_id: int):
	"""RPC: Client requests server to spawn their character"""
	if multiplayer.is_server():
		print("Server: Received character spawn request from client: ", client_id)
		var players_node = get_node_or_null("Players")
		if players_node:
			# Check if client already has a character
			if players_node.get_node_or_null(str(client_id)):
				print("Client ", client_id, " already has a character, skipping spawn")
			else:
				spawn_character_for_peer(client_id, players_node)
				print("✓ Successfully spawned character for client: ", client_id)
		else:
			print("ERROR: Players node not found for client spawn request")
	else:
		print("ERROR: request_character_spawn should only be called on server")

func spawn_character_for_peer(peer_id: int, players_node: Node2D):
	"""Spawn a character for a specific peer"""
	# Check if player already exists
	if players_node.get_node_or_null(str(peer_id)):
		print("Player ", peer_id, " already exists, skipping")
		return
	
	print("Spawning character for peer: ", peer_id)
	
	# Load and instantiate player scene
	var player_scene = load("res://Player.tscn")
	var player = player_scene.instantiate()
	player.name = str(peer_id)
	
	# Set multiplayer authority BEFORE adding to tree
	player.set_multiplayer_authority(peer_id)
	print("Set authority for player ", peer_id)
	
	# Add to Players node
	players_node.add_child(player)
	print("✓ Player ", peer_id, " spawned and added to scene")
	
	# Small delay to ensure replication happens
	await get_tree().process_frame

# Called only on the server.	
func start_game():
	# All peers are ready to receive RPCs in this scene.
	pass
