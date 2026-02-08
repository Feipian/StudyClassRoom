extends CharacterBody2D

@export var speed = 150.0
var target_position = Vector2.ZERO

func _ready():
	# Start by staying where you are
	target_position = position

func _input(event):
	# If the screen is tapped or mouse is clicked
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
