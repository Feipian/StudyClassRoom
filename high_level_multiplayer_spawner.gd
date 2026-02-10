extends MultiplayerSpawner

@export var network_player: PackedScene
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	multiplayer.peer_connected.connect(spawn_player)


func spawn_player(id: int) -> void:
	print("spawn_player() called with id:", id, ", is_server:", multiplayer.is_server())
	if !multiplayer.is_server(): 
		print("ERROR: spawn_player called on non-server (id=", multiplayer.get_unique_id(), "), ignoring. This player node will NOT be created!")
		print("HINT: Make sure the SERVER instance calls NetworkController.create_game() BEFORE any clients join.")
		return
	
	print("Server: Spawning player for id:", id)
	var player: Node = network_player.instantiate()
	player.name = str(id)
	
	print("Spawn path: ", spawn_path)
	var spawn_parent = get_node(spawn_path)
	print("Spawn parent found: ", spawn_parent)
	
	# Add child immediately (not deferred) so the node is in the scene tree
	spawn_parent.add_child(player)
	print("Player ", id, " added to scene tree")
	
	# Set authority immediately after adding to scene
	player.set_multiplayer_authority(id)
	print("Authority set on server for player ", id)
	
	# Tell the client to confirm/set its own authority
	if id != 1:  # Don't send RPC to server itself
		player.rpc_id(id, "set_authority", id)
		print("RPC sent to client ", id, " to set authority")
