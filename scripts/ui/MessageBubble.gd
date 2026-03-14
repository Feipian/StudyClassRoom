extends PanelContainer

## MessageBubble - Individual message display with left/right positioning

@onready var message_label = $MarginContainer/VBoxContainer/MessageText
@onready var timestamp_label = $MarginContainer/VBoxContainer/TimestampText

var is_from_you: bool = false


func setup_message(content: String, timestamp: String, from_you: bool) -> void:
	is_from_you = from_you
	
	# Wait for @onready to initialize if needed
	await ready
	
	# Set content
	if message_label:
		message_label.text = content
	if timestamp_label:
		timestamp_label.text = timestamp
	# Style and align based on sender
	if from_you:
		# Right-aligned for "You" messages
		if message_label:
			message_label.horizontal_alignment = 2  # RIGHT
		if timestamp_label:
			timestamp_label.horizontal_alignment = 2  # RIGHT
		
		# Use theme for "You" style (cyan background)
		add_theme_color_override("panel_bg_color", Color(0.1, 0.4, 0.6, 0.8))  # Dark cyan
		add_theme_color_override("border_color", Color(0, 0.8, 1, 1))  # Bright cyan border
	else:
		# Left-aligned for other user messages
		if message_label:
			message_label.horizontal_alignment = 0  # LEFT
		if timestamp_label:
			timestamp_label.horizontal_alignment = 0  # LEFT
		
		# Use theme for other user style (gray background)
		add_theme_color_override("panel_bg_color", Color(0.3, 0.3, 0.3, 0.8))  # Dark gray
		add_theme_color_override("border_color", Color(0.5, 0.5, 0.5, 1))  # Gray border
	
	# Limit width to 60% of screen
	custom_minimum_size = Vector2(400, 0)


func _ready() -> void:
	# Set padding
	set_anchors_preset(Control.PRESET_CENTER)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	if is_from_you:
		# Right-side alignment
		anchor_left = 0.4
		anchor_right = 1.0
	else:
		# Left-side alignment
		anchor_left = 0.0
		anchor_right = 0.6


func _process(_delta: float) -> void:
	# Update alignment on process if needed
	if is_from_you:
		anchor_left = 0.4
		anchor_right = 1.0
	else:
		anchor_left = 0.0
		anchor_right = 0.6
