extends Node2D

const CLICK_SOUND = preload("res://asset/music/mixkit-camera-shutter-click-1133.wav")

@onready var selector_one = $CenterContainer/HBoxContainer/Selecter_Start
@onready var selector_two = $CenterContainer2/HBoxContainer/Selecter_Options
@onready var selector_three = $CenterContainer3/HBoxContainer/Selecter_Exit
@onready var selector_Four = $CenterContainer4/HBoxContainer/Selecter_LaunchServer
@onready var status_label: Label = $StatusLabel

var current_selection := 0
var is_connecting := false





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_current_selection(0)

	
	pass # Replace with function body.



func set_current_selection(current_selection):
	selector_one.text = ''
	selector_two.text = ''
	selector_three.text = ''
	selector_Four.text = ''
	
	if current_selection==0:
		selector_one.text = ">"
	elif current_selection ==1:
		selector_two.text = ">"
	elif current_selection ==2:
		selector_three.text = ">"
	elif current_selection ==3:
		selector_Four.text = ">"
	
	pass
func _process(_delta: float) -> void:
	if is_connecting:
		return  # ignore input while connecting
	if Input.is_action_just_pressed("ui_down"):
		current_selection = (current_selection + 1) % 4
		set_current_selection(current_selection)
	if Input.is_action_just_pressed("ui_up"):
		current_selection = (current_selection -1 + 4 ) % 4
		set_current_selection(current_selection)
	if Input.is_action_just_pressed("ui_accept"):
		SoundManager.play_sound(CLICK_SOUND)
		match current_selection:
			0:
				_on_start_pressed()
			1:
				_on_options_pressed()
			2:
				_on_quit_pressed()
			3: 
				_on_launchServer_pressed()


func _on_launchServer_pressed() -> void:
	NetworkController.create_game()
	
func _on_start_pressed() -> void:
	# If this instance is the server (host), pressing Start should begin the game.
	# Otherwise, attempt to join the server (lobby).
	if NetworkController.server_active:
		print("Host detected: starting the game")
		NetworkController.start_game()
	else:
		# Delegate joining the game to NetworkController
		NetworkController.join_game()

func _set_connecting(value: bool) -> void:
	is_connecting = value
	if status_label:
		status_label.text = "Connecting... Waiting for server." if value else ""

func _on_options_pressed() -> void:
	# Options is no longer used for join; reserve for settings later.
	pass


func _on_quit_pressed() -> void:
	get_tree().quit();
