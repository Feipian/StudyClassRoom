extends CharacterBody2D

@export var speed = 150.0
var target_position = Vector2.ZERO

# Player data - will be synced across network
@export var peer_id: int = 0
var player_name: String = "Player"

@export var is_studying: bool = false

func _enter_tree() -> void:
	# Authority should be set BEFORE _ready by spawn_character_for_peer
	# But verify it's correct
	if name.is_valid_int():
		var node_peer_id = int(name)
		var current_authority = get_multiplayer_authority()
		print("Player._enter_tree() - name: ", name, ", authority: ", current_authority, ", expected: ", node_peer_id)
		if current_authority != node_peer_id:
			print("  WARNING: Authority mismatch! Setting to: ", node_peer_id)
			set_multiplayer_authority(node_peer_id)

func _ready() -> void:
	target_position = position
	var current_peer_id = multiplayer.get_unique_id()
	print("Player._ready() - Node name: ", name, ", My peer ID: ", current_peer_id)
	
	if name.is_valid_int():
		var node_peer_id = int(name)
		peer_id = node_peer_id
		print("Player._ready() - Node peer ID: ", node_peer_id, ", is_multiplayer_authority: ", is_multiplayer_authority())
		
		# Only set player name if this is my player
		if node_peer_id == current_peer_id:
			print("Player._ready() - This is my player!")
			# Authority should already be set by spawn function
			if not is_multiplayer_authority():
				print("WARNING: Authority not set correctly, setting now")
				set_multiplayer_authority(current_peer_id)
			# Set player name from NetworkController
			player_name = NetworkController.player_info.get("name", "Player")
			print("Player name set to: ", player_name)
		else:
			print("Player._ready() - This is another player, authority: ", get_multiplayer_authority())

func _input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	if event is InputEventMouseButton and event.pressed:
		target_position = get_global_mouse_position()

func _physics_process(_delta):
	var is_auth = is_multiplayer_authority()
	if not is_auth:
		return

	if is_studying:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Calculate how far we are from the target
	var direction = position.direction_to(target_position)
	var distance = position.distance_to(target_position)

	# Only move if we aren't already there (prevents jittering)
	if distance > 5:
		velocity = direction * speed

		# Flip sprite based on target direction
		$Sprite2D.flip_h = direction.x < 0

		move_and_slide()
	else:
		velocity = Vector2.ZERO

## Get player display name
func get_player_name() -> String:
	return player_name

## Get player peer ID
func get_peer_id() -> int:
	return peer_id

@rpc("call_local")
func set_authority(id: int) -> void:
	print("Player.set_authority called with id:", id, ", my peer id: ", multiplayer.get_unique_id())
	set_multiplayer_authority(id)
	print("Authority now set. is_multiplayer_authority():", is_multiplayer_authority())
