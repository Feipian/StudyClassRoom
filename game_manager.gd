extends Node
## Autoload: server tells late-joining clients which scene to load so they can join anytime.

## Current scene path on the server (Lobby or StudyScene). Updated when server changes scene.
var current_scene_path: String = "res://Lobby.tscn"

## Called by server via RPC to make the client load the same scene (Lobby or StudyScene).
@rpc("authority", "call_remote")
func request_switch_scene(scene_path: String) -> void:
	if scene_path.is_empty():
		return
	get_tree().change_scene_to_file(scene_path)
