extends CharacterBody2D

@export var speed = 150.0
var target_position = Vector2.ZERO

func _enter_tree() -> void:
	# Only set authority from name when name is a peer id (e.g. "2"); scene root may be "Character".
	if name.is_valid_int():
		set_multiplayer_authority(int(name))

func _ready() -> void:
	target_position = position
	# Ensure this peer controls its own character (replicated spawn may not sync authority).
	if name.is_valid_int() and int(name) == multiplayer.get_unique_id():
		set_multiplayer_authority(multiplayer.get_unique_id())

func _input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	if event is InputEventMouseButton and event.pressed:
		target_position = get_global_mouse_position()

# This variable should be synced via MultiplayerSynchronizer
@export var is_studying: bool = false

func _physics_process(_delta):
	
	if not is_multiplayer_authority():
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
