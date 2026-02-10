extends CharacterBody2D

@export var speed = 150.0
var target_position = Vector2.ZERO

func _enter_tree() -> void:
	# Don't set authority here; let the spawner or _ready() handle it.
	# Early authority setting can be overridden by the spawner's deferred calls.
	pass

func _ready() -> void:
	target_position = position
	# Ensure this peer controls its own character.
	# If the name is a valid peer ID and matches our ID, set authority.
	var peer_id = multiplayer.get_unique_id()
	print("Player._ready() - Node name: ", name, ", My peer ID: ", peer_id)
	if name.is_valid_int():
		var node_peer_id = int(name)
		print("Player._ready() - Node peer ID: ", node_peer_id, ", is_multiplayer_authority: ", is_multiplayer_authority())
		if node_peer_id == peer_id:
			print("Player._ready() - Setting authority for my own player")
			set_multiplayer_authority(peer_id)

func _input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	if event is InputEventMouseButton and event.pressed:
		target_position = get_global_mouse_position()

# This variable should be synced via MultiplayerSynchronizer
@export var is_studying: bool = false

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


@rpc("call_local")
func set_authority(id: int) -> void:
	# RPC target: called on the client to set local authority for this node
	print("Player.set_authority called with id:", id, ", my peer id: ", multiplayer.get_unique_id())
	set_multiplayer_authority(id)
	print("Authority now set. is_multiplayer_authority():", is_multiplayer_authority())
