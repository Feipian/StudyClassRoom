extends Node
class_name ChatManager

## Chat manager for handling multiplayer chat messages
## Handles sending and receiving messages across all players

signal message_sent(sender_id: int, sender_name: String, message: String)
signal message_received(sender_id: int, sender_name: String, message: String)

var chat_history: Array = []
const MAX_CHAT_HISTORY = 100

func _ready() -> void:
	print("ChatManager initialized")

## Send a message to all peers
func send_message(message: String) -> void:
	if message.strip_edges().is_empty():
		print("Cannot send empty message")
		return
	
	var sender_id = multiplayer.get_unique_id()
	var sender_name = NetworkController.player_info.get("name", "Player")
	
	print("Sending message: ", message, " from ", sender_name)
	broadcast_message.rpc(sender_id, sender_name, message)

## RPC: Broadcast message to all peers
@rpc("any_peer", "reliable", "call_local")
func broadcast_message(sender_id: int, sender_name: String, message: String) -> void:
	print("[%s] %s: %s" % [sender_id, sender_name, message])
	
	# Add to chat history
	var chat_entry = {
		"sender_id": sender_id,
		"sender_name": sender_name,
		"message": message,
		"timestamp": Time.get_ticks_msec()
	}
	chat_history.append(chat_entry)
	
	# Keep history size manageable
	if chat_history.size() > MAX_CHAT_HISTORY:
		chat_history.pop_front()
	
	# Emit signal so UI can update
	message_received.emit(sender_id, sender_name, message)

## Get all chat history
func get_chat_history() -> Array:
	return chat_history.duplicate()

## Clear chat history
func clear_chat_history() -> void:
	chat_history.clear()
	print("Chat history cleared")
