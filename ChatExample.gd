extends Node
## Quick Start Example for Chat Feature

# This example shows how to interact with the chat system in StudyScene

func _ready() -> void:
	# Wait for ChatManager to be created
	await get_tree().process_frame
	
	# Get reference to ChatManager
	var chat_manager = get_node_or_null("/root/StudyScene/ChatManager")
	if not chat_manager:
		print("❌ ChatManager not found!")
		return
	
	print("✅ ChatManager found!")
	
	# Example 1: Send a test message
	send_welcome_message(chat_manager)
	
	# Example 2: Listen to incoming messages
	connect_message_listener(chat_manager)
	
	# Example 3: View chat history after 5 seconds
	await get_tree().create_timer(5.0).timeout
	view_chat_history(chat_manager)

func send_welcome_message(chat_manager: ChatManager) -> void:
	"""Send a welcome message from this peer"""
	var peer_name = NetworkController.player_info.get("name", "Player")
	chat_manager.send_message("Hey everyone! %s has joined!" % peer_name)
	print("📤 Welcome message sent")

func connect_message_listener(chat_manager: ChatManager) -> void:
	"""Listen to all chat messages"""
	chat_manager.message_received.connect(_on_chat_message)
	print("🎧 Listening to chat messages...")

func _on_chat_message(sender_id: int, sender_name: String, message: String) -> void:
	"""Called whenever a message is received"""
	print("💬 [%d] %s: %s" % [sender_id, sender_name, message])

func view_chat_history(chat_manager: ChatManager) -> void:
	"""Display all messages from the chat history"""
	var history = chat_manager.get_chat_history()
	print("\n" + "=".repeat(50))
	print("📜 CHAT HISTORY (%d messages)" % history.size())
	print("=".repeat(50))
	
	for entry in history:
		var sender = entry.sender_name
		var msg = entry.message
		print("  [%s] %s" % [sender, msg])
	
	print("=".repeat(50) + "\n")

## INTERACTIVE EXAMPLES (uncomment to test)

# Example: Send message every 10 seconds
#func _on_timer_timeout(chat_manager: ChatManager) -> void:
#	var messages = [
#		"Still studying hard!",
#		"Making progress!",
#		"Focus time activated!",
#		"Let's keep it up!",
#		"Study buddy moment!"
#	]
#	var random_msg = messages[randi() % messages.size()]
#	chat_manager.send_message(random_msg)

# Example: React to specific messages
#func _on_chat_message(sender_id: int, sender_name: String, message: String) -> void:
#	if "break" in message.to_lower():
#		# Do something when break is mentioned
#		print("🎉 Break time was mentioned!")
#	elif "focus" in message.to_lower():
#		# React to focus mentions
#		print("💪 Focus power activated!")
