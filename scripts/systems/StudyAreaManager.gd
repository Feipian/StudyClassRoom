extends Node
class_name StudyAreaManager

## Manages multiple study areas in the scene
## Provides coordination between different study spots

signal study_session_started(area_name: String, study_type: String)
signal study_session_ended(area_name: String)

var study_areas: Array[StudyArea] = []
var active_study_area: StudyArea = null

@onready var study_logic: Node

func _ready() -> void:
	# Find StudyLogic
	study_logic = get_node_or_null("../StudyLogic") or get_node_or_null("/root/StudyScene/StudyLogic")
	
	# Wait for scene to be ready
	await get_tree().process_frame
	
	# Find and register all StudyArea nodes
	register_study_areas()
	
	print("StudyAreaManager: Found ", study_areas.size(), " study areas")

func register_study_areas() -> void:
	"""Find and register all StudyArea nodes in the scene"""
	var all_study_areas = find_children("", "StudyArea", true, false)
	
	for area in all_study_areas:
		if area is StudyArea:
			add_study_area(area)
	
	# Also check for Area2D nodes with desk_area.gd script (legacy support)
	var legacy_areas = find_children("", "Area2D", true, false)
	for area in legacy_areas:
		if area.get_script() and area.get_script().get_path().ends_with("desk_area.gd"):
			print("Found legacy desk area: ", area.name)

func add_study_area(area: StudyArea) -> void:
	"""Register a new study area"""
	if area in study_areas:
		return
	
	study_areas.append(area)
	
	# Connect signals
	area.study_area_clicked.connect(_on_study_area_clicked)
	area.area_hovered.connect(_on_area_hovered)
	area.area_unhovered.connect(_on_area_unhovered)
	
	print("✓ Registered study area: ", area.area_name, " (", area.study_type, ")")

func remove_study_area(area: StudyArea) -> void:
	"""Unregister a study area"""
	if area in study_areas:
		study_areas.erase(area)
		
		# Disconnect signals
		if area.study_area_clicked.is_connected(_on_study_area_clicked):
			area.study_area_clicked.disconnect(_on_study_area_clicked)
		if area.area_hovered.is_connected(_on_area_hovered):
			area.area_hovered.disconnect(_on_area_hovered)
		if area.area_unhovered.is_connected(_on_area_unhovered):
			area.area_unhovered.disconnect(_on_area_unhovered)

func _on_study_area_clicked(area_name: String, study_type: String) -> void:
	"""Handle when a study area is clicked"""
	print("StudyAreaManager: Study area clicked - ", area_name, " (", study_type, ")")
	
	# Find the clicked area
	var clicked_area = get_study_area_by_name(area_name)
	if clicked_area:
		active_study_area = clicked_area
		study_session_started.emit(area_name, study_type)

func _on_area_hovered(area_name: String) -> void:
	"""Handle area hover"""
	# Could show tooltip or highlight other UI elements
	pass

func _on_area_unhovered(area_name: String) -> void:
	"""Handle area unhover"""
	pass

func get_study_area_by_name(area_name: String) -> StudyArea:
	"""Find a study area by name"""
	for area in study_areas:
		if area.area_name == area_name:
			return area
	return null

func get_available_study_areas() -> Array[StudyArea]:
	"""Get all available (not occupied) study areas"""
	var available: Array[StudyArea] = []
	for area in study_areas:
		if area.can_start_studying():
			available.append(area)
	return available

func get_study_areas_by_type(study_type: String) -> Array[StudyArea]:
	"""Get all study areas of a specific type"""
	var filtered: Array[StudyArea] = []
	for area in study_areas:
		if area.study_type == study_type:
			filtered.append(area)
	return filtered

func get_all_study_areas_info() -> Array[Dictionary]:
	"""Get info about all study areas"""
	var info: Array[Dictionary] = []
	for area in study_areas:
		info.append(area.get_area_info())
	return info

func on_study_session_ended() -> void:
	"""Called when the current study session ends"""
	if active_study_area:
		study_session_ended.emit(active_study_area.area_name)
		active_study_area = null