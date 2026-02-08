extends Node

@export var player_scene: PackedScene = preload("res://Player.tscn")
@export var study_duration := 25 * 60  # 25 minutes
# label of remainder time
var time_left := 0.0
var studying := false

@onready var timer_label := $"../CanvasLayer/TimerLabel"
@onready var studyTimeSpinBox := $"../CanvasLayer/StudyTimeSpinBox"
@onready var reward_label := $"../CanvasLayer/RewardLabel"

var total_sessions := 0
var total_points := 0

const SETTINGS_PATH := "user://settings.cfg"
const SETTINGS_SECTION := "study"
const SETTINGS_KEY_FOCUS_MINUTES := "focus_minutes"
const SETTINGS_KEY_TOTAL_SESSIONS := "total_sessions"
const SETTINGS_KEY_TOTAL_POINTS := "total_points"

func _ready() -> void:
	GameManager.current_scene_path = "res://StudyScene.tscn"
	# Only server spawns players. Spawn one for every connected peer (host + all clients).
	if multiplayer.is_server():
		var peer_ids: Array = []
		peer_ids.assign(multiplayer.get_peers())
		peer_ids.append(multiplayer.get_unique_id())
		for pid in peer_ids:
			add_player(int(pid))
		multiplayer.peer_connected.connect(_on_peer_connected)
		print("Spawned players for peers: ", peer_ids)
	load_settings()
	if studyTimeSpinBox:
		studyTimeSpinBox.value = max(1, int(study_duration / 60))
		time_left = study_duration
	update_label()
	update_reward_label()
	
func add_player(id: int) -> void:
	var player: Node = player_scene.instantiate()
	player.name = str(id)
	player.set_multiplayer_authority(id)
	player.add_to_group("players")
	add_child(player)

func _on_peer_connected(peer_id: int) -> void:
	add_player(peer_id)
	GameManager.request_switch_scene.rpc_id(peer_id, GameManager.current_scene_path)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err != OK:
		return

	var focus_minutes := int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_FOCUS_MINUTES, int(study_duration / 60)))
	focus_minutes = clamp(focus_minutes, 1, 180)
	study_duration = focus_minutes * 60

	total_sessions = int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_SESSIONS, 0))
	total_points = int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_POINTS, 0))

func save_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	# If file does not exist yet, we just start fresh.
	if err != OK:
		pass

	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_FOCUS_MINUTES, int(study_duration / 60))
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_SESSIONS, total_sessions)
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_TOTAL_POINTS, total_points)
	cfg.save(SETTINGS_PATH)

func apply_focus_minutes(focus_minutes: int) -> void:
	focus_minutes = clamp(focus_minutes, 1, 180)
	study_duration = focus_minutes * 60
	# change the time label
	time_left = study_duration
	
	save_settings()

	# If player changes time mid-session, restart the timer with new duration.
	if studying:
		time_left = study_duration
	update_label()

func start_study():
	if studying:
		return
		
	# Find the specific player instance that THIS client controls
	var my_player = get_tree().get_nodes_in_group("players").filter(
		func(p): return p.is_multiplayer_authority()
		).front()
	if my_player:
		my_player.is_studying = true # This only stops YOU
		studying = true

	time_left = study_duration
	studying = true
	# prevent player change the time
	if studyTimeSpinBox:
		studyTimeSpinBox.editable = false
	update_label()
	

func _process(delta):
	if not studying:
		return

	time_left -= delta

	if time_left <= 0:
		time_left = 0
		studying = false
		timer_label.text = "Finished!"
		grant_reward()
		# allow player to change time again
		if studyTimeSpinBox:
			studyTimeSpinBox.editable = true
	else:
		update_label()

func update_label():
	var minutes = int(time_left) / 60
	var seconds = int(time_left) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]

func grant_reward() -> void:
	# Example reward rule: 1 point per 5 minutes of planned focus time, minimum 1.
	var session_minutes :int = int(study_duration / 60)
	var points_earned :int = maxi(1, session_minutes / 5)
	total_sessions += 1
	total_points += points_earned
	save_settings()
	update_reward_label()

func update_reward_label() -> void:
	if reward_label:
		reward_label.text = "Stars: %d" % total_points

#func _on_apply_focus_minutes_pressed() -> void:
	#if not studyTimeSpinBox:
		#return
	#apply_focus_minutes(int(focus_minutes_spinbox.value))


func _on_study_time_spin_box_value_changed(value: float) -> void:
	apply_focus_minutes(value)
