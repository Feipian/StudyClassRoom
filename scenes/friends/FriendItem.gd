extends PanelContainer

signal remove_requested

@onready var username_label = $HBoxContainer/UsernameLabel
@onready var points_label = $HBoxContainer/PointsLabel
@onready var sessions_label = $HBoxContainer/SessionsLabel
@onready var remove_button = $HBoxContainer/RemoveButton

var username = ""

func _ready() -> void:
	remove_button.pressed.connect(_on_remove_pressed)

func setup(friend_username: String, points: int, sessions: int) -> void:
	"""Setup the friend item with data"""
	username = friend_username
	username_label.text = friend_username
	points_label.text = "⭐ " + str(points) + " points"
	sessions_label.text = "📚 " + str(sessions) + " sessions"

func _on_remove_pressed() -> void:
	"""Emit signal when remove button is pressed"""
	remove_requested.emit()
