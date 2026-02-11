extends Node2D

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	print("StudyScene loaded on peer id:", multiplayer.get_unique_id())
	
	# Check if players have been spawned
	var children = get_children()
	print("StudyScene children count: ", children.size())
	for child in children:
		print("  - Child: ", child.name, " (type: ", child.get_class(), ")")
	
	# Tell the server that this peer has loaded the scene
	NetworkController.player_loaded.rpc_id(1)


# Called only on the server.	
func start_game():
	# All peers are ready to receive RPCs in this scene.
	pass
