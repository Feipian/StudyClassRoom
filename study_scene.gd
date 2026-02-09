extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	NetworkController.player_loaded.rpc_id(1) # Tell the server that this peer has loaded.


# Called only on the server.	
func start_game():
	# All peers are ready to receive RPCs in this scene.
	pass
