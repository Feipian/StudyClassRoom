extends Control

@onready var status_label: Label = $VBox/StatusLabel
@onready var start_button: Button = $VBox/StartButton

func _ready() -> void:
	GameManager.current_scene_path = "res://Lobby.tscn"
	if multiplayer.is_server():
		status_label.text = "Hosting. Others can join anytime, then start."
		start_button.visible = true
		start_button.pressed.connect(_on_start_pressed)
		multiplayer.peer_connected.connect(_on_peer_connected)
	else:
		status_label.text = "Waiting for host to start..."
		start_button.visible = false

func _on_peer_connected(peer_id: int) -> void:
	GameManager.request_switch_scene.rpc_id(peer_id, GameManager.current_scene_path)

@rpc("authority", "call_local")
func request_start_game() -> void:
	GameManager.current_scene_path = "res://StudyScene.tscn"
	get_tree().change_scene_to_file("res://StudyScene.tscn")

func _on_start_pressed() -> void:
	request_start_game.rpc()
