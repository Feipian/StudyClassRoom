extends Node2D

const CLICK_SOUND = preload("res://asset/music/mixkit-camera-shutter-click-1133.wav")

@onready var selector_one = $CenterContainer/HBoxContainer/Selecter_Start
@onready var selector_two = $CenterContainer2/HBoxContainer/Selecter_Options
@onready var selector_three = $CenterContainer3/HBoxContainer/Selecter_Exit

var current_selection = 0





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_current_selection(0)

	
	pass # Replace with function body.



func set_current_selection(current_selection):
	selector_one.text = ''
	selector_two.text = ''
	selector_three.text = ''
	
	if current_selection==0:
		selector_one.text = ">"
	elif current_selection ==1:
		selector_two.text = ">"
	elif current_selection ==2:
		selector_three.text = ">"
	
	pass
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	# press the arrow down 
	if Input.is_action_just_pressed("ui_down"):
		current_selection = (current_selection+1)%3	
		set_current_selection(current_selection)
		
	# press arrow up
	if Input.is_action_just_pressed("ui_up"):
		current_selection -= 1
		
		if current_selection <0:
			current_selection = 2
		
		set_current_selection(current_selection)
		
	# press enter
	if Input.is_action_just_pressed("ui_accept"):
		# play the click sound
		SoundManager.play_sound(CLICK_SOUND)
		match current_selection:
			0: 
				_on_start_pressed()
			1:
				_on_options_pressed()
			2: 
				_on_quit_pressed()
	
	pass


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://StudyScene.tscn")


func _on_options_pressed() -> void:
	pass # Replace with function body.


func _on_quit_pressed() -> void:
	get_tree().quit();
