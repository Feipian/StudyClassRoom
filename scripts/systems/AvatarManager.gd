extends Node

## AvatarManager - Generates colored avatars with initials for users

class_name AvatarManager

# Color palette for avatars
var avatar_colors = [
	Color(0.9, 0.2, 0.2),  # Red
	Color(0.9, 0.5, 0.2),  # Orange
	Color(0.9, 0.8, 0.2),  # Yellow
	Color(0.2, 0.9, 0.2),  # Green
	Color(0.2, 0.9, 0.9),  # Cyan
	Color(0.2, 0.5, 0.9),  # Blue
	Color(0.8, 0.2, 0.9),  # Magenta
	Color(0.9, 0.4, 0.6),  # Pink
]

# Cache avatars to avoid regenerating
var avatar_cache: Dictionary = {}


func _init() -> void:
	print("✅ AvatarManager initialized")


## Generate or retrieve cached avatar
func get_avatar(username: String, size: int = 64) -> TextureRect:
	"""Create a TextureRect with an avatar for the given username"""
	var cache_key = username + "_" + str(size)
	
	# Check if we already have this avatar
	if cache_key in avatar_cache:
		return avatar_cache[cache_key].duplicate()
	
	# Create new avatar
	var avatar = _create_avatar_texture(username, size)
	avatar_cache[cache_key] = avatar
	
	return avatar.duplicate()


## Create avatar as a TextureRect with initials
func _create_avatar_texture(username: String, size: int) -> TextureRect:
	"""Create a TextureRect with colored background and user initials"""
	
	# Get initials
	var initials = _get_initials(username)
	
	# Get color based on username
	var color = _get_color_for_username(username)
	
	# Create TextureRect
	var avatar_rect = TextureRect.new()
	avatar_rect.custom_minimum_size = Vector2(size, size)
	avatar_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	avatar_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	
	# Create image with colored background
	var image = Image.create(size, size, false, Image.FORMAT_RGBA8)
	
	# Fill with color
	for x in range(size):
		for y in range(size):
			image.set_pixel(x, y, color)
	
	# Create texture from image
	var texture = ImageTexture.create_from_image(image)
	avatar_rect.texture = texture
	
	# Add text label with initials on top
	var label = Label.new()
	label.text = initials
	label.add_theme_font_size_override("font_size", max(12, size / 3))
	label.add_theme_color_override("font_color", Color.WHITE)
	label.anchors_preset = Control.PRESET_CENTER
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	# Create a container to hold both
	var container = PanelContainer.new()
	container.custom_minimum_size = Vector2(size, size)
	
	# Add background
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = size / 2
	style.corner_radius_top_right = size / 2
	style.corner_radius_bottom_left = size / 2
	style.corner_radius_bottom_right = size / 2
	container.add_theme_stylebox_override("panel", style)
	
	# Add label inside
	container.add_child(label)
	
	# Store the container as the visual element
	avatar_rect.modulate = Color.TRANSPARENT
	avatar_rect.add_child(container)
	
	return avatar_rect


## Get initials from username
func _get_initials(username: String) -> String:
	"""Extract initials from username"""
	if username.is_empty():
		return "?"
	
	var words = username.split("_")
	var initials = ""
	
	# Get first letter of each word (up to 2 letters)
	for i in range(min(2, words.size())):
		if words[i].length() > 0:
			initials += words[i][0].to_upper()
	
	return initials if initials else username[0].to_upper()


## Get consistent color for username
func _get_color_for_username(username: String) -> Color:
	"""Get a consistent color based on username hash"""
	var hash = hash(username)
	var index = abs(hash) % avatar_colors.size()
	return avatar_colors[index]


## Create a simple avatar label (lightweight alternative)
func get_avatar_label(username: String, size: int = 40) -> PanelContainer:
	"""Create a lightweight PanelContainer-based avatar"""
	var initials = _get_initials(username)
	var color = _get_color_for_username(username)
	
	var label = Label.new()
	label.text = initials
	label.add_theme_font_size_override("font_size", size - 10)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.custom_minimum_size = Vector2(size, size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	
	# Add background panel
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = size / 2
	style.corner_radius_top_right = size / 2
	style.corner_radius_bottom_left = size / 2
	style.corner_radius_bottom_right = size / 2
	
	var panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", style)
	panel.custom_minimum_size = Vector2(size, size)
	panel.add_child(label)
	
	return panel


## Get color for username as Color (for direct use)
func get_color(username: String) -> Color:
	"""Get color for a username"""
	return _get_color_for_username(username)


## Get initials for username as String
func get_initials_string(username: String) -> String:
	"""Get initials for a username"""
	return _get_initials(username)
