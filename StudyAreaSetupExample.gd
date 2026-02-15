# Example setup script for adding multiple study areas to StudyScene
# This shows how to implement "Click some where can study" functionality

# Add this to your StudyScene.tscn or create areas programmatically:

extends Node2D

@export var enable_multiple_study_spots := true

func _ready() -> void:
	if enable_multiple_study_spots:
		setup_study_areas()

func setup_study_areas() -> void:
	"""Set up multiple clickable study areas in the scene"""
	
	# Create StudyAreaManager
	var manager = preload("res://StudyAreaManager.gd").new()
	manager.name = "StudyAreaManager"
	add_child(manager)
	
	# Example: Create different types of study areas
	create_study_area("Desk", Vector2(200, 300), "focus", "🪑 Focused study desk")
	create_study_area("Library Corner", Vector2(500, 200), "reading", "📚 Quiet reading spot") 
	create_study_area("Writing Table", Vector2(300, 500), "writing", "✍️ Creative writing area")
	create_study_area("Collaboration Area", Vector2(600, 400), "group", "👥 Group study space")

func create_study_area(area_name: String, position: Vector2, study_type: String, tooltip: String = "") -> StudyArea:
	"""Create a new clickable study area"""
	
	# Create the StudyArea node
	var study_area = preload("res://StudyArea.gd").new()
	study_area.name = area_name.replace(" ", "_")
	study_area.area_name = area_name
	study_area.study_type = study_type
	study_area.position = position
	
	# Add visual representation (CollisionShape2D + Sprite2D/ColorRect)
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(80, 60)  # Adjust size as needed
	collision.shape = shape
	study_area.add_child(collision)
	
	# Add visual indicator
	var visual = ColorRect.new()
	visual.size = Vector2(80, 60)
	visual.position = Vector2(-40, -30)  # Center the rect
	visual.color = Color(0.8, 0.9, 1.0, 0.3)  # Light blue, semi-transparent
	study_area.add_child(visual)
	
	# Add label
	var label = Label.new()
	label.text = area_name
	label.position = Vector2(-25, -45)
	label.add_theme_color_override("font_color", Color.BLACK)
	study_area.add_child(label)
	
	# Add to scene
	add_child(study_area)
	
	print("✓ Created study area: ", area_name, " at ", position)
	return study_area

# Example of how to use in your existing StudyScene:
# 1. Add this script to your StudyScene
# 2. Set enable_multiple_study_spots = true
# 3. Run the scene - you'll have multiple clickable study areas
# 4. Each area will have hover effects and click functionality
# 5. All areas connect to the same StudyLogic for timer management