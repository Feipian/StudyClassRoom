extends Node

@export var player_scene: PackedScene = preload("res://Player.tscn")
@export var study_duration := 25 * 60  # 25 minutes


var time_left := 0.0
var studying := false
var total_sessions := 0
var total_points := 0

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
	
	studying = true
	update_label()
	
	# Play study start sound if available
	var sound_manager = get_node_or_null("/root/SoundManager")
	if sound_manager and sound_manager.has_method("play_study_start"):
		sound_manager.play_study_start()
	
	print("Study session started for ", int(study_duration / 60), " minutes")
	
	# Optional: Show study start message
	if reward_label:
		reward_label.text = "📚 Study session started! Focus time: " + str(int(study_duration / 60)) + "min"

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
	var points_earned: int = maxi(1, session_minutes / 5)
	total_sessions += 1
	total_points += points_earned
	save_settings()
	update_reward_label()
	
	# Notify study area manager that session ended
	var study_area_manager = get_node_or_null("../StudyAreaManager")
	if study_area_manager and study_area_manager.has_method("on_study_session_ended"):
		study_area_manager.on_study_session_ended()
	
	# Show completion message
	print("🎉 Study session completed! Earned ", points_earned, " points")
	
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
		reward_label.text = "Stars: %d" % total_points

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err != OK: return
	var focus_minutes := int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_FOCUS_MINUTES, int(study_duration / 60)))
	study_duration = clamp(focus_minutes, 1, 180) * 60
	total_sessions = int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_SESSIONS, 0))
	total_points = int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_POINTS, 0))

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_FOCUS_MINUTES, int(study_duration / 60))
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_SESSIONS, total_sessions)
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_POINTS, total_points)
	cfg.save(SETTINGS_PATH)

func apply_focus_minutes(value: float) -> void:
	study_duration = clamp(int(value), 1, 180) * 60
	time_left = study_duration
	save_settings()
	update_label()

func _on_study_time_spin_box_value_changed(value: float) -> void:
	apply_focus_minutes(value)
