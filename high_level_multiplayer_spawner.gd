extends MultiplayerSpawner

@export var network_player: PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("Spawner._ready() called on peer id: ", multiplayer.get_unique_id())
	
	# Each peer spawns their own player
	var my_id = multiplayer.get_unique_id()
	print("Attempting to spawn player for self (id=", my_id, ")")
	
	if multiplayer.is_server():
		# Server spawns all connected players
		print("Server: spawning self (id=", my_id, ")")
		spawn_player(my_id)
		
		# And listen for new clients connecting
		multiplayer.peer_connected.connect(spawn_player)
	else:
		# Client spawns only themselves (server will see it replicate)
		print("Client: spawning self (id=", my_id, ")")
		spawn_player(my_id)


func spawn_player(id: int) -> void:
	print("spawn_player() called with id:", id, ", is_server:", multiplayer.is_server(), ", my_id:", multiplayer.get_unique_id())
	
	# Server spawns all players
	if multiplayer.is_server():
		print("Server: Spawning player for id:", id)
		
		if network_player == null:
			print("ERROR: network_player is NULL! Cannot spawn player!")
			return
		
		var player: Node = network_player.instantiate()
		if player == null:
			print("ERROR: Failed to instantiate player scene!")
			return
			
		player.name = str(id)
		print("Player instance created with name: ", player.name)
		
		print("Spawn path: ", spawn_path)
		var spawn_parent = get_node(spawn_path)
		print("Spawn parent found: ", spawn_parent, " (name: ", spawn_parent.name, ")")
		
		# Use call_deferred to add child after the scene tree is ready
		# This fixes the issue where add_child() fails silently when called too early
		spawn_parent.call_deferred("add_child", player)
		print("Player ", id, " will be added to scene tree (deferred)")
		
		# Set authority after a frame to ensure the node is in the tree
		player.call_deferred("set_multiplayer_authority", id)
		print("Authority will be set on server for player ", id, " (deferred)")
		
		# Tell the client to confirm/set its own authority
		if id != 1:  # Don't send RPC to server itself
			player.call_deferred("rpc_id", id, "set_authority", id)
			print("RPC will be sent to client ", id, " (deferred)")
	else:
		# Client should NOT call spawn_player - server handles all spawning
		# This prevents duplicate spawning
		print("Client: spawn_player() ignored - server handles spawning")
		return
