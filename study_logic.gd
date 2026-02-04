extends Node

@export var study_duration := 25 * 60  # 25 minutes
# label of remainder time
var time_left := 0.0
var studying := false

@onready var timer_label := $"../CanvasLayer/TimerLabel"
@onready var studyTimeSpinBox := $"../CanvasLayer/StudyTimeSpinBox"

const SETTINGS_PATH := "user://settings.cfg"
const SETTINGS_SECTION := "study"
const SETTINGS_KEY_FOCUS_MINUTES := "focus_minutes"

func _ready() -> void:
	load_settings()
	if studyTimeSpinBox:
		studyTimeSpinBox.value = max(1, int(study_duration / 60))
		time_left = study_duration
	update_label()

func load_settings() -> void:
	var cfg := ConfigFile.new()
	var err := cfg.load(SETTINGS_PATH)
	if err != OK:
		return

	var focus_minutes := int(cfg.get_value(SETTINGS_SECTION, SETTINGS_KEY_FOCUS_MINUTES, int(study_duration / 60)))
	focus_minutes = clamp(focus_minutes, 1, 180)
	study_duration = focus_minutes * 60

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value(SETTINGS_SECTION, SETTINGS_KEY_FOCUS_MINUTES, int(study_duration / 60))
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
	else:
		update_label()

func update_label():
	var minutes = int(time_left) / 60
	var seconds = int(time_left) % 60
	timer_label.text = "%02d:%02d" % [minutes, seconds]

#func _on_apply_focus_minutes_pressed() -> void:
	#if not studyTimeSpinBox:
		#return
	#apply_focus_minutes(int(focus_minutes_spinbox.value))


func _on_study_time_spin_box_value_changed(value: float) -> void:
	apply_focus_minutes(value)
