extends Area2D

@onready var study_logic := $"../StudyLogic"

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

# Click the start block, start record time
func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print("Desk clicked!!")
		if study_logic.has_method("start_study"):
			study_logic.start_study()
		else:
			print("Error: start_study method not found on StudyLogic!")
