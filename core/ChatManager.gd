extends Node
# Handles chat messaging via RPC across all peers

signal message_received(sender_id: int, sender_name: String, message: String)

var chat_history = []  # Store recent messages
const MAX_MESSAGES = 100

func _ready() -> void:
	print("ChatManager initialized")

## Send a chat message (RPC to all peers)
func send_message(message: String) -> void:
	if message.strip_edges() == "":
		return
	
	var sender_id = multiplayer.get_unique_id()
	var sender_name = _get_player_name(sender_id)
	
	print("Chat: [%s] %s" % [sender_name, message])
	
	# Add to local history immediately
	var msg_data = {
		"id": sender_id,
		"name": sender_name,
		"text": message,
		"time": Time.get_ticks_msec()
	}
	chat_history.append(msg_data)
	if chat_history.size() > MAX_MESSAGES:
		chat_history.pop_front()
	
	# Emit signal for local UI immediately
	message_received.emit(sender_id, sender_name, message)
	print("✓ Message displayed locally")
	
	# Broadcast to all peers (including self)
	broadcast_message.rpc(sender_id, sender_name, message)
	print("✓ Broadcast to all peers")

@rpc("any_peer", "reliable")
func broadcast_message(sender_id: int, sender_name: String, message: String) -> void:
	"""RPC: Broadcast message to all peers (remote clients only, sender already displayed locally)"""
	# Skip if we're the sender (already displayed in send_message())
	if multiplayer.is_server() or sender_id != multiplayer.get_unique_id():
		# Add to history
		var msg_data = {
			"id": sender_id,
			"name": sender_name,
			"text": message,
			"time": Time.get_ticks_msec()
		}
		chat_history.append(msg_data)
		
		# Keep history size manageable
		if chat_history.size() > MAX_MESSAGES:
			chat_history.pop_front()
		
		# Only emit for remote clients
		if sender_id != multiplayer.get_unique_id():
			message_received.emit(sender_id, sender_name, message)
			print("✓ Remote message received and displayed")

## Get player name by peer ID
func _get_player_name(peer_id: int) -> String:
	# Try to get from NetworkController
	if NetworkController and NetworkController.players.has(peer_id):
		return NetworkController.players[peer_id].get("name", "Player %d" % peer_id)
	
	# Try to get from Player node
	var scene_root = get_tree().root.get_node_or_null("StudyScene")
	if scene_root:
		var players_node = scene_root.get_node_or_null("Players")
		if players_node:
			var player = players_node.get_node_or_null(str(peer_id))
			if player and player.has_method("get_player_name"):
				return player.get_player_name()
	
	return "Player %d" % peer_id

## Get chat history
func get_history() -> Array:
	return chat_history.duplicate()

## Clear chat history
func clear_history() -> void:
	chat_history.clear()
