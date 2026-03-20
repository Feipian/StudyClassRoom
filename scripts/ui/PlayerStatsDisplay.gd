extends Control

# Reference to study logic for getting player stats
var study_logic: Node = null

@onready var stats_label = $StatsLabel

func _ready() -> void:
	# Find the StudyLogic node
	var study_scene = get_tree().root.get_node_or_null("StudyScene")
	if study_scene:
		study_logic = study_scene.get_node_or_null("StudyLogic")
	
	if not study_logic:
		print("ERROR: Could not find StudyLogic node!")
		return
	
	print("✓ PlayerStatsDisplay connected to StudyLogic")
	
	# Update display every second
	var timer = Timer.new()
	add_child(timer)
	timer.timeout.connect(_update_stats_display)
	timer.start(1.0)
	
	_update_stats_display()

func _update_stats_display() -> void:
	"""Update the stats label with current player information"""
	if not study_logic:
		return
	
	var current_peer_id = multiplayer.get_unique_id()
	var my_points = study_logic.get_player_points(current_peer_id)
	var my_sessions = study_logic.get_player_sessions(current_peer_id)
	
	# Display current player's stats
	stats_label.text = "📊 Your Stats\nPoints: %d ⭐\nSessions: %d" % [my_points, my_sessions]

func display_all_stats() -> void:
	"""Display all players' stats"""
	if not study_logic:
		return
	
	var all_stats = study_logic.get_all_player_stats()
	var display_text = "📊 Player Statistics:\n\n"
	
	for player_id in all_stats:
		var stats = all_stats[player_id]
		display_text += "Player %d: %d points, %d sessions\n" % [player_id, stats["points"], stats["sessions"]]
	
	print(display_text)
	stats_label.text = display_text
