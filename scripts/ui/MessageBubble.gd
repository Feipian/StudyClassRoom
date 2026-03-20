extends PanelContainer

## MessageBubble - Individual message display with left/right positioning and avatars

@onready var message_label = $MarginContainer/VBoxContainer/MessageText
@onready var timestamp_label = $MarginContainer/VBoxContainer/TimestampText

var is_from_you: bool = false
var avatar_manager: Node = null


func _enter_tree() -> void:
	# Try to get avatar manager from root
	if avatar_manager == null:
		avatar_manager = get_tree().root.find_child("AvatarManager", true, false)
		if avatar_manager == null:
			avatar_manager = AvatarManager.new()
			print("⚠️ AvatarManager not in tree, created new instance")


func setup_message(content: String, timestamp: String, from_you: bool, username: String = "") -> void:
	# Set this FIRST before waiting for ready
	is_from_you = from_you
	
	# Now wait for _ready to be called (but it may have already been called)
	if not is_node_ready():
		await ready
	
	# Apply styling now that we know is_from_you
	_apply_styling()
	
	# Set content
	if message_label:
		message_label.text = content
	if timestamp_label:
		timestamp_label.text = timestamp
	
	# Set alignment in labels
	if from_you:
		if message_label:
			message_label.horizontal_alignment = 2  # RIGHT
		if timestamp_label:
			timestamp_label.horizontal_alignment = 2  # RIGHT
	else:
		if message_label:
			message_label.horizontal_alignment = 0  # LEFT
		if timestamp_label:
			timestamp_label.horizontal_alignment = 0  # LEFT
	
	# Add avatar if username provided and not from current user
	if username and not from_you and avatar_manager:
		_add_avatar(username)


func _add_avatar(username: String) -> void:
	"""Add avatar to the message bubble"""
	if not avatar_manager:
		return
	
	# Get the VBoxContainer inside MarginContainer
	var margin_container = get_node_or_null("MarginContainer")
	if not margin_container:
		return
	
	var vbox = margin_container.get_node_or_null("VBoxContainer")
	if not vbox:
		return
	
	# Create avatar
	var avatar = avatar_manager.get_avatar_label(username, 30)
	
	# Create HBox to hold avatar and messages
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 8)
	
	# Add avatar
	hbox.add_child(avatar)
	
	# Move text content to hbox
	var temp_vbox = VBoxContainer.new()
	for child in vbox.get_children():
		temp_vbox.add_child(child)
	
	hbox.add_child(temp_vbox)
	
	# Replace vbox with hbox
	vbox.queue_free()
	margin_container.add_child(hbox)


func _apply_styling() -> void:
	"""Apply theme and sizing based on is_from_you"""
	if is_from_you:
		# Right-aligned messages
		size_flags_horizontal = Control.SIZE_SHRINK_END  # Align to right
		add_theme_color_override("panel_bg_color", Color(0.1, 0.4, 0.6, 0.8))  # Dark cyan
		add_theme_color_override("border_color", Color(0, 0.8, 1, 1))  # Bright cyan border
	else:
		# Left-aligned messages
		size_flags_horizontal = Control.SIZE_SHRINK_CENTER  # Center/left alignment
		add_theme_color_override("panel_bg_color", Color(0.3, 0.3, 0.3, 0.8))  # Dark gray
		add_theme_color_override("border_color", Color(0.5, 0.5, 0.5, 1))  # Gray border
	
	custom_minimum_size = Vector2(300, 0)  # Reasonable width


func _ready() -> void:
	# Only apply styling if setup_message hasn't been called yet
	# setup_message will call _apply_styling() if it's called after ready
	if not is_node_ready():
		_apply_styling()


func _process(_delta: float) -> void:
	# No longer needed - layout is handled by _ready
	pass
