extends Node

@export var player_scene: PackedScene = preload("res://Player.tscn")
@export var study_duration := 25 * 60  # 25 minutes

var time_left := 0.0
var studying := false
var total_sessions := 0
var total_points := 0  # Global total (sum of all players)

# Per-player tracking
var player_points = {}  # Dictionary to track individual player points {peer_id: points}
var player_sessions = {}  # Dictionary to track individual player sessions {peer_id: count}
var player_names = {}  # Dictionary to map peer_id to username {peer_id: username}

# Movement penalty tracking
var movement_penalties = {}  # Dictionary to track penalties per player
const MOVEMENT_PENALTY = 1  # Points deducted per movement (reduced from 2)

@onready var timer_label := $"../CanvasLayer/TimerLabel"
@onready var studyTimeSpinBox := $"../CanvasLayer/StudyTimeSpinBox"
@onready var reward_label := $"../CanvasLayer/RewardLabel"

const SETTINGS_PATH := "user://settings.cfg"
const SETTINGS_SECTION := "study"
const SETTINGS_KEY_FOCUS_MINUTES := "focus_minutes"
const SETTINGS_KEY_TOTAL_SESSIONS := "total_sessions"
const SETTINGS_KEY_TOTAL_POINTS := "total_points"

func _ready() -> void:
	# Setup local UI and data FIRST (doesn't require network)
	load_settings()
	if studyTimeSpinBox:
		studyTimeSpinBox.value = max(1, int(study_duration / 60))
		time_left = study_duration
	update_label()
	update_reward_label()
	
	# IMPORTANT: Wait for scene tree to finish initializing
	# This ensures StudyScene and all its children are fully ready
	await tree_entered
	print("✓ StudyLogic is fully in the scene tree")
	
	# NOW it's safe to call RPCs and request player data
	await get_tree().process_frame
	print("✓ Process frame passed, scene is fully initialized")
	
	# Tell the server this peer has fully loaded the scene
	NetworkController.player_loaded.rpc_id(1)

# --- STUDY LOGIC ---

func start_study():
	if studying:
		print("Already studying! Cannot start another session.")
		return
	
	print("Starting study session...")
	
	# Get study duration from spinner (convert minutes to seconds)
	if studyTimeSpinBox:
		study_duration = studyTimeSpinBox.value * 60
		time_left = study_duration
		studyTimeSpinBox.editable = false  # Lock during study session
	else:
		time_left = study_duration  # Use default 25 minutes
	
	# Reset movement penalties for new session
	movement_penalties.clear()
	
	studying = true
	update_label()
	
	# Set is_studying = true on all players and initialize their movement tracking
	var study_scene = get_parent()
	if study_scene:
		var players_node = study_scene.get_node_or_null("Players")
		if players_node:
			for player in players_node.get_children():
				# Only set on actual Player nodes (not MultiplayerSpawner)
				if player.is_in_group("players") or player.script and "is_studying" in player:
					var peer_id = player.peer_id
					var player_username = player.get_player_name() if player.has_method("get_player_name") else "Player%d" % peer_id
					
					print("Setting is_studying = true for player: ", player.name, " (peer_id: ", peer_id, ", username: ", player_username, ")")
					player.is_studying = true  # This will be synced via MultiplayerSynchronizer
					
					# Map peer_id to username for later
					player_names[peer_id] = player_username
					
					# Initialize movement tracking for this player
					if not movement_penalties.has(peer_id):
						movement_penalties[peer_id] = 0
					
					# Also reset movement flags
					if player.has_method("reset_movement_flag"):
						player.reset_movement_flag()
	
	# Play study start sound if available
	var sound_manager = get_node_or_null("/root/SoundManager")
	if sound_manager and sound_manager.has_method("play_study_start"):
		sound_manager.play_study_start()
	
	print("Study session started for ", int(study_duration / 60), " minutes")
	
	# Keep showing reward points during study (don't hide them)
	update_reward_label()

# Called only on the server.
func start_game():
	# All peers are ready to receive RPCs in this scene.
	pass
	
func _process(delta):
	if not studying:
		return

	time_left -= delta
	if time_left <= 0:
		time_left = 0
		studying = false
		timer_label.text = "Finished!"
		grant_reward()
		if studyTimeSpinBox:
			studyTimeSpinBox.editable = true
	else:
		update_label()

# --- DATA & UI HELPERS ---

func update_label():
	var minutes = int(time_left) / 60
	var seconds = int(time_left) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]

func grant_reward() -> void:
	var session_minutes: int = int(study_duration / 60)
	# More generous reward: 2 points per 5 minutes (was 1 point per 5 minutes)
	var base_points: int = maxi(5, (session_minutes / 5) * 2)
	
	# Get UserSystem reference
	var user_system = get_node_or_null("/root/UserSystem")
	
	# Award points to each player individually based on their movement penalties
	for player_id in movement_penalties:
		var penalty_count = movement_penalties[player_id]
		var penalty_amount = penalty_count * MOVEMENT_PENALTY
		var points_earned: int = maxi(0, base_points - penalty_amount)
		var had_perfect_focus = (penalty_count == 0)
		
		# Initialize player stats if first time
		if not player_points.has(player_id):
			player_points[player_id] = 0
			player_sessions[player_id] = 0
		
		# Award points to this player
		player_points[player_id] += points_earned
		player_sessions[player_id] += 1
		
		# Save to UserSystem if available
		var username = player_names.get(player_id, "Player%d" % player_id)
		if user_system:
			# Register/get user
			user_system.register_user(username, player_id)
			# Add points
			user_system.add_user_points(username, points_earned)
			# Increment sessions
			user_system.increment_user_sessions(username, had_perfect_focus)
			print("💾 Saved to UserSystem - ", username, ": +", points_earned, " points")
		
		print("🎯 Player ", player_id, " (", username, ") earned ", points_earned, " points (base: ", base_points, ", penalty: ", penalty_amount, ")")
		print("   Total points: ", player_points[player_id], " | Sessions: ", player_sessions[player_id])
	
	# Update global totals for statistics
	total_sessions += 1
	total_points = 0
	for player_id in player_points:
		total_points += player_points[player_id]
	
	save_settings()
	update_reward_label()
	
	# Set is_studying = false on all players (session complete)
	var study_scene = get_tree().root.get_node_or_null("StudyScene")
	if study_scene:
		var players_node = study_scene.get_node_or_null("Players")
		if players_node:
			for player in players_node.get_children():
				# Only set on actual Player nodes (not MultiplayerSpawner)
				if player.is_in_group("players") or player.script and "is_studying" in player:
					print("Setting is_studying = false for player: ", player.name)
					player.is_studying = false  # This will be synced via MultiplayerSynchronizer
	
	# Notify study area manager that session ended
	var study_area_manager = get_node_or_null("../StudyAreaManager")
	if study_area_manager and study_area_manager.has_method("on_study_session_ended"):
		study_area_manager.on_study_session_ended()
	
	# Show completion message with per-player rewards
	print("🎉 Study session completed!")
	for player_id in movement_penalties:
		var penalty_count = movement_penalties[player_id]
		if penalty_count > 0:
			print("   Player ", player_id, ": Had ", penalty_count, " movement(s)")
		else:
			print("   Player ", player_id, ": Perfect focus! 🌟")
	
	# Play completion sound if available
	var sound_manager = get_node_or_null("/root/SoundManager")
	if sound_manager and sound_manager.has_method("play_study_complete"):
		sound_manager.play_study_complete()

func stop_study() -> void:
	"""Manually stop the current study session"""
	if not studying:
		return
	
	print("⏹️ Study session stopped manually")
	studying = false
	timer_label.text = "Stopped"
	
	if studyTimeSpinBox:
		studyTimeSpinBox.editable = true
	
	# Set is_studying = false on all players
	var study_scene = get_parent()
	if study_scene:
		var players_node = study_scene.get_node_or_null("Players")
		if players_node:
			for player in players_node.get_children():
				# Only set on actual Player nodes (not MultiplayerSpawner)
				if player.is_in_group("players") or player.script and "is_studying" in player:
					print("Setting is_studying = false for player: ", player.name)
					player.is_studying = false  # This will be synced via MultiplayerSynchronizer
	
	# Notify study area manager
	var study_area_manager = get_node_or_null("../StudyAreaManager")
	if study_area_manager and study_area_manager.has_method("on_study_session_ended"):
		study_area_manager.on_study_session_ended()

func is_studying() -> bool:
	"""Check if currently in a study session"""
	return studying

func get_study_progress() -> float:
	"""Get current study progress as a percentage (0.0 to 1.0)"""
	if study_duration <= 0:
		return 0.0
	return 1.0 - (time_left / study_duration)

func get_time_remaining() -> float:
	"""Get remaining time in seconds"""
	return time_left

func update_reward_label() -> void:
	if reward_label:
		# Get current player's peer ID
		var current_peer_id = multiplayer.get_unique_id()
		var player_reward = get_player_points(current_peer_id)
		reward_label.text = "⭐ Stars: %d" % player_reward

## Apply movement penalty to a player
func apply_movement_penalty(player_id: int) -> void:
	"""Called when a player moves during study session"""
	if not studying:
		return
	
	# Track how many times this player has moved
	if not movement_penalties.has(player_id):
		movement_penalties[player_id] = 0
	
	movement_penalties[player_id] += 1
	var penalty_count = movement_penalties[player_id]
	var penalty_points = penalty_count * MOVEMENT_PENALTY
	
	print("⚠️ Movement detected! Player ", player_id, " - Total movements: ", penalty_count, " (", penalty_points, " points penalty)")
	
	# Calculate current expected reward after penalties
	var session_minutes: int = int(study_duration / 60)
	var base_points: int = maxi(5, (session_minutes / 5) * 2)
	var expected_points: int = maxi(0, base_points - penalty_points)
	
	# Show movement warning popup
	var annotation_popup = get_node_or_null("../CanvasLayer/AnnotationPopup")
	if annotation_popup and annotation_popup.has_method("show_movement_warning"):
		annotation_popup.show_movement_warning(penalty_points, expected_points)
	
	# Update UI to show penalty with expected reward
	if reward_label:
		reward_label.text = "⚠️ Movement! Expected: %d (-%d points)" % [expected_points, penalty_points]
	
	# Reset display after 3 seconds to show current points again
	await get_tree().create_timer(3.0).timeout
	if studying:  # Only reset if still studying
		update_reward_label()

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err != OK: return
	
	var focus_minutes := int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_FOCUS_MINUTES, int(study_duration / 60)))
	study_duration = clamp(focus_minutes, 1, 180) * 60
	total_sessions = int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_SESSIONS, 0))
	total_points = int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_POINTS, 0))
	
	# Load per-player data
	var player_points_str = cfg.get_value(SETTINGS_SECTION, "player_points", "{}")
	var player_sessions_str = cfg.get_value(SETTINGS_SECTION, "player_sessions", "{}")
	
	# Parse JSON-like data
	player_points = str_to_dict(player_points_str)
	player_sessions = str_to_dict(player_sessions_str)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_FOCUS_MINUTES, int(study_duration / 60))
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_SESSIONS, total_sessions)
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_POINTS, total_points)
	
	# Save per-player data
	cfg.set_value(SETTINGS_SECTION, "player_points", dict_to_str(player_points))
	cfg.set_value(SETTINGS_SECTION, "player_sessions", dict_to_str(player_sessions))
	cfg.save(SETTINGS_PATH)

func apply_focus_minutes(value: float) -> void:
	study_duration = clamp(int(value), 1, 180) * 60
	time_left = study_duration
	save_settings()
	update_label()

func _on_study_time_spin_box_value_changed(value: float) -> void:
	apply_focus_minutes(value)

# Helper functions for dictionary serialization
func dict_to_str(d: Dictionary) -> String:
	"""Convert dictionary to string format for storage"""
	var result = ""
	for key in d:
		result += "%s:%s," % [key, d[key]]
	return result

func str_to_dict(s: String) -> Dictionary:
	"""Convert string format back to dictionary"""
	var result = {}
	if s.is_empty() or s == "{}":
		return result
	
	var pairs = s.split(",")
	for pair in pairs:
		if pair.is_empty():
			continue
		var kv = pair.split(":")
		if kv.size() == 2:
			var key = int(kv[0])
			var value = int(kv[1])
			result[key] = value
	
	return result

## Get player's total points
func get_player_points(player_id: int) -> int:
	return player_points.get(player_id, 0)

## Get player's session count
func get_player_sessions(player_id: int) -> int:
	return player_sessions.get(player_id, 0)

## Get all player stats
func get_all_player_stats() -> Dictionary:
	"""Return a dictionary with all player statistics"""
	var stats = {}
	for player_id in player_points:
		stats[player_id] = {
			"points": player_points[player_id],
			"sessions": player_sessions[player_id]
		}
	return stats

func _on_exit_study_pressed() -> void:
	"""Handle exit study button press - return to main menu"""
	print("📤 Exiting study session...")
	
	# Stop the study session if it's running
	if studying:
		print("⏹️ Stopping active study session")
		stop_study()
	
	# Small delay to ensure data is saved
	await get_tree().create_timer(0.5).timeout
	
	# Transition back to Main Menu scene
	print("🔄 Transitioning to Main Menu...")
	get_tree().change_scene_to_file("res://main_menu.tscn")
