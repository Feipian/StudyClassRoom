extends Area2D

@onready var study_logic := $"../StudyLogic"
@export var study_area_name := "Desk"
@export var hover_color := Color.LIGHT_BLUE
@export var normal_color := Color.WHITE

var is_hovered := false
var original_modulate: Color

func _ready() -> void:
	# Store original color
	original_modulate = modulate
	
	# Connect mouse hover signals
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	
	print("Study area '", study_area_name, "' ready for interaction")

func _process(delta: float) -> void:
	# Optional: Add subtle pulsing effect when hovered
	if is_hovered and not get_study_status():
		var time = Time.get_ticks_msec() / 1000.0  # Convert to seconds
		var pulse = (sin(time * 3.0) + 1.0) * 0.1 + 0.9
		modulate = hover_color * pulse
	elif not is_hovered:
		modulate = original_modulate

func get_study_status() -> bool:
	"""Check if currently studying"""
	if study_logic and study_logic.has_method("is_studying"):
		return study_logic.studying
	return false

func _on_mouse_entered() -> void:
	is_hovered = true
	if not get_study_status():
		print("Hovering over study area: ", study_area_name)

func _on_mouse_exited() -> void:
	is_hovered = false
	modulate = original_modulate

# Click the study area to start studying
func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		print(study_area_name, " clicked!")
		
		if get_study_status():
			print("Already studying - cannot start new session")
			return
		
		if study_logic and study_logic.has_method("start_study"):
			print("Starting study session at: ", study_area_name)
			study_logic.start_study()
			
			# Visual feedback - flash effect
			var tween = create_tween()
			tween.tween_property(self, "modulate", Color.GREEN, 0.2)
			tween.tween_property(self, "modulate", original_modulate, 0.2)
		else:
			print("Error: start_study method not found on StudyLogic!")
