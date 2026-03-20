extends Area2D
class_name StudyArea

## A clickable study area that players can interact with to start study sessions
## Can be used for desks, chairs, library spots, etc.

@export_group("Study Area Settings")
@export var area_name := "Study Spot"
@export var study_type := "focus"  # focus, reading, writing, etc.
@export var efficiency_bonus := 1.0  # Multiplier for points earned

@export_group("Visual Feedback")
@export var hover_color := Color(0.7, 0.9, 1.0, 0.8)  # Light blue
@export var click_color := Color(0.5, 1.0, 0.5, 1.0)  # Green
@export var occupied_color := Color(1.0, 0.5, 0.5, 0.8)  # Red
@export var enable_hover_effect := true
@export var enable_click_feedback := true

@onready var study_logic: Node
var is_hovered := false
var is_occupied := false
var original_modulate: Color

signal study_area_clicked(area_name: String, study_type: String)
signal area_hovered(area_name: String)
signal area_unhovered(area_name: String)

func _ready() -> void:
	# Find StudyLogic node
	study_logic = get_node_or_null("../StudyLogic")
	if not study_logic:
		study_logic = get_node_or_null("/root/StudyScene/StudyLogic")
	
	# Store original appearance
	original_modulate = modulate
	
	# Connect signals
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	input_event.connect(_on_input_event)
	
	print("StudyArea '", area_name, "' (", study_type, ") initialized")

func _process(delta: float) -> void:
	if not enable_hover_effect:
		return
		
	# Update visual state based on study status
	update_visual_state()

func update_visual_state() -> void:
	"""Update the visual appearance based on current state"""
	var target_color = original_modulate
	
	if is_studying():
		target_color = occupied_color
	elif is_hovered and not is_studying():
		# Subtle pulsing effect when hovered
		var time = Time.get_ticks_msec() / 1000.0  # Convert to seconds
		var pulse = (sin(time * 2.0) + 1.0) * 0.15 + 0.85
		target_color = hover_color * pulse
	
	# Smooth color transition
	modulate = modulate.lerp(target_color, 0.1)

func is_studying() -> bool:
	"""Check if someone is currently studying"""
	if study_logic and study_logic.has_method("is_studying"):
		return study_logic.studying
	return false

func can_start_studying() -> bool:
	"""Check if this area can start a new study session"""
	return not is_studying()

func _on_mouse_entered() -> void:
	is_hovered = true
	area_hovered.emit(area_name)
	
	if can_start_studying():
		print("📚 Hover: ", area_name, " - Click to start ", study_type, " session")

func _on_mouse_exited() -> void:
	is_hovered = false
	area_unhovered.emit(area_name)

func _on_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		handle_click()

func handle_click() -> void:
	"""Handle click interaction"""
	print("🖱️ Clicked: ", area_name)
	
	if not can_start_studying():
		print("⚠️ Cannot start studying - already in session or area occupied")
		show_feedback_message("Already studying!", occupied_color)
		return
	
	# Emit signal for other systems to handle
	study_area_clicked.emit(area_name, study_type)
	
	# Start study session
	if study_logic and study_logic.has_method("start_study"):
		print("✨ Starting ", study_type, " session at: ", area_name)
		study_logic.start_study()
		
		# Visual click feedback
		if enable_click_feedback:
			show_click_feedback()
		
		show_feedback_message("Study session started at " + area_name + "!", click_color)
	else:
		print("❌ Error: StudyLogic not found or start_study method missing")
		show_feedback_message("Error: Cannot start study session", occupied_color)

func show_click_feedback() -> void:
	"""Show visual feedback when clicked"""
	var tween = create_tween()
	tween.set_parallel(true)
	
	# Flash effect
	tween.tween_property(self, "modulate", click_color, 0.15)
	tween.tween_property(self, "scale", original_modulate * 1.1, 0.15)
	
	# Return to normal
	tween.tween_property(self, "modulate", original_modulate, 0.3)
	tween.tween_property(self, "scale", Vector2.ONE, 0.3)

func show_feedback_message(message: String, color: Color) -> void:
	"""Show a temporary feedback message (implement in UI layer)"""
	print("💬 Feedback: ", message)
	# TODO: Implement UI notification system if desired

func get_area_info() -> Dictionary:
	"""Get information about this study area"""
	return {
		"name": area_name,
		"type": study_type,
		"efficiency_bonus": efficiency_bonus,
		"available": can_start_studying(),
		"currently_studying": is_studying()
	}
