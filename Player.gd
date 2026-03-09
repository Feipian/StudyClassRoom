extends CharacterBody2D

@export var speed = 150.0
var target_position = Vector2.ZERO
var last_position = Vector2.ZERO

# Player data - will be synced across network
@export var peer_id: int = 0
var player_name: String = "Player"

@export var is_studying: bool = false

# Movement penalty tracking
var has_moved_while_studying: bool = false
const MOVEMENT_THRESHOLD = 5.0  # Pixels of movement before penalty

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
	last_position = position  # Track initial position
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
	
	# Get reference to ChatUI to check if private chat panel is active
	var chat_ui = get_tree().root.get_node_or_null("StudyScene/CanvasLayer")
	var private_chat_active = false
	if chat_ui and chat_ui.has_meta("private_chat_panel_active"):
		private_chat_active = chat_ui.get_meta("private_chat_panel_active")
	elif chat_ui and "private_chat_panel_active" in chat_ui:
		private_chat_active = chat_ui.private_chat_panel_active
	
	# Block all input if private chat panel is open (Issue #35)
	if private_chat_active:
		print("🚫 Input blocked - private chat panel active")
		return
	
	if event is InputEventMouseButton and event.pressed:
		# Check if clicked on UI elements - if so, don't move
		var chat_button = get_tree().root.get_node_or_null("StudyScene/CanvasLayer/ChatToggleButton")
		var friend_button = get_tree().root.get_node_or_null("StudyScene/CanvasLayer/FriendToggleButton")
		var chat_panel = get_tree().root.get_node_or_null("StudyScene/CanvasLayer/ChatPanel")
		var mouse_pos = event.position
		
		# Don't move if clicking on buttons
		if (chat_button and chat_button.get_global_rect().has_point(mouse_pos)) or \
		   (friend_button and friend_button.get_global_rect().has_point(mouse_pos)):
			return
		
		# Don't move if clicking on chat panel (including input field)
		if chat_panel and chat_panel.get_global_rect().has_point(mouse_pos):
			return
		
		target_position = get_global_mouse_position()

func _physics_process(_delta):
	var is_auth = is_multiplayer_authority()
	if not is_auth:
		return

	var old_position = position

	if is_studying:
		# Allow normal movement, but track it for penalties
		var distance = position.distance_to(target_position)
		if distance > 5:  # Only move if we aren't already there
			velocity = position.direction_to(target_position) * speed
			# Flip sprite based on target direction
			$Sprite2D.flip_h = position.direction_to(target_position).x < 0
		else:
			velocity = Vector2.ZERO
		
		# Check if player moved while studying - continuous tracking
		var movement = position.distance_to(last_position)
		if movement > MOVEMENT_THRESHOLD:
			# Player moved while studying - apply penalty
			print("⚠️ Player moved while studying! Movement: ", movement, " pixels. Penalty applied.")
			# Notify server about the movement penalty (send every time threshold is exceeded)
	else:
		# Normal movement
		var distance = position.distance_to(target_position)
		if distance > 5:
			velocity = position.direction_to(target_position) * speed
			$Sprite2D.flip_h = position.direction_to(target_position).x < 0
		else:
			velocity = Vector2.ZERO
	
	move_and_slide()
	
	# Log position changes
	if position != old_position:
		print("📍 [Player ", peer_id, "] Position updated: ", old_position, " → ", position)
		# Explicitly sync position via RPC as backup to MultiplayerSynchronizer
		broadcast_position.rpc(position)
	
	last_position = position

@rpc("authority", "reliable", "call_local")
func broadcast_position(new_position: Vector2) -> void:
	"""Backup position sync via RPC to ensure all peers see movement"""
	if not is_multiplayer_authority():
		# Non-authority peers update their local position
		position = new_position

## Get player display name
func get_player_name() -> String:
	return player_name

## RPC: Notify server about movement penalty
@rpc("any_peer", "reliable", "call_local")
func notify_movement_penalty_rpc(calling_peer_id: int) -> void:
	"""Called when a player moves while studying"""
	# Only process on server
	if not multiplayer.is_server():
		print("Client received RPC, ignoring (not server)")
		return
	
	print("📡 notify_movement_penalty RPC received for player ", calling_peer_id)
	
	# Try multiple paths to find StudyLogic
	var study_logic = get_tree().root.get_node_or_null("StudyScene/StudyLogic")
	if not study_logic:
		study_logic = get_tree().current_scene.get_node_or_null("StudyLogic")
	if not study_logic:
		study_logic = get_parent().get_parent().get_node_or_null("StudyLogic")
	
	if study_logic:
		print("✓ Found StudyLogic, applying penalty for player ", calling_peer_id)
		if study_logic.has_method("apply_movement_penalty"):
			study_logic.apply_movement_penalty(calling_peer_id)
		else:
			print("ERROR: StudyLogic doesn't have apply_movement_penalty method!")
	else:
		print("ERROR: Could not find StudyLogic node!")

## Reset movement flag when study session ends
func reset_movement_flag() -> void:
	"""Called when study session ends"""
	has_moved_while_studying = false
	last_position = position
	print("✓ Movement penalty flag reset for player ", peer_id)

## Get player peer ID
func get_peer_id() -> int:
	return peer_id

@rpc("call_local")
func set_authority(id: int) -> void:
	print("Player.set_authority called with id:", id, ", my peer id: ", multiplayer.get_unique_id())
	set_multiplayer_authority(id)
	print("Authority now set. is_multiplayer_authority():", is_multiplayer_authority())
