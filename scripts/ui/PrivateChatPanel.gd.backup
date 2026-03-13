extends PanelContainer

## PrivateChatPanel - UI for private messaging

# Signals
signal panel_closed

@onready var conversation_list = $VBoxContainer/HBoxContainer/ConversationList/ItemList
@onready var message_scroll = $VBoxContainer/HBoxContainer/ChatArea/VBoxContainer/ScrollContainer
@onready var message_container = $VBoxContainer/HBoxContainer/ChatArea/VBoxContainer/ScrollContainer/MessagesVBox
@onready var message_input = $VBoxContainer/HBoxContainer/ChatArea/VBoxContainer/HBoxContainer/MessageInput
@onready var send_button = $VBoxContainer/HBoxContainer/ChatArea/VBoxContainer/HBoxContainer/SendButton
@onready var unread_label = $VBoxContainer/UnreadLabel
@onready var close_button = $VBoxContainer/HBoxContainer/ChatArea/CloseButton

var private_chat_system: Node
var current_selected_user: Dictionary = {}
var conversations: Array = []

# Preload message bubble scene for reusability
var message_bubble_scene = preload("res://scenes/chat/MessageBubble.tscn")


func _ready() -> void:
	print("💬 ChatPanel initialized")
	
	# Verify UI nodes exist (debug the hierarchy)
	print("DEBUG: send_button = ", send_button)
	print("DEBUG: message_input = ", message_input)
	print("DEBUG: conversation_list = ", conversation_list)
	print("DEBUG: message_scroll = ", message_scroll)
	print("DEBUG: unread_label = ", unread_label)
	print("DEBUG: close_button = ", close_button)
	
	# Find the PrivateChatSystem
	private_chat_system = get_tree().root.find_child("PrivateChatSystem", true, false)
	if not private_chat_system:
		print("⚠️ PrivateChatSystem not found, creating from script...")
		private_chat_system = Node.new()
		private_chat_system.script = preload("res://scripts/systems/PrivateChatSystem.gd")
		private_chat_system.name = "PrivateChatSystem"
		get_tree().root.add_child(private_chat_system)
	
	# Connect signals
	if private_chat_system.has_signal("conversations_loaded"):
		private_chat_system.conversations_loaded.connect(_on_conversations_loaded)
	if private_chat_system.has_signal("messages_loaded"):
		private_chat_system.messages_loaded.connect(_on_messages_loaded)
	if private_chat_system.has_signal("message_sent_successfully"):
		private_chat_system.message_sent_successfully.connect(_on_message_sent)
	if private_chat_system.has_signal("unread_count_updated"):
		private_chat_system.unread_count_updated.connect(_on_unread_count_updated)
	
	# Connect UI signals (with null checks)
	if send_button:
		send_button.pressed.connect(_on_send_pressed)
	else:
		print("⚠️ WARNING: send_button is null!")
	
	if close_button:
		close_button.pressed.connect(_on_close_pressed)
		print("✓ Connected close button")
	else:
		print("⚠️ WARNING: close_button is null!")
	
	if message_input:
		message_input.text_submitted.connect(_on_message_input_submitted)
	else:
		print("⚠️ WARNING: message_input is null!")
	
	if conversation_list:
		conversation_list.item_selected.connect(_on_conversation_selected)
	else:
		print("⚠️ WARNING: conversation_list is null!")
	
	# Load conversations on startup
	await get_tree().process_frame
	_load_conversations()


## Load and display conversations
func _load_conversations() -> void:
	print("🔄 Loading conversations...")
	private_chat_system.load_conversations()


## Helper: Set current user and load messages (called from FriendsPanel)
func set_current_user(friend: Dictionary) -> void:
	"""Set current selected user and load their messages"""
	if friend.is_empty():
		print("⚠️ Empty friend dictionary")
		return
	
	current_selected_user = friend
	# Try both "user_id" and "id" keys since different sources use different names
	var friend_user_id = friend.get("user_id", friend.get("id", ""))
	var friend_username = friend.get("username", "Unknown")
	
	print("💬 Chat with: ", friend_username, " (ID: ", friend_user_id, ")")
	
	# Clear messages (with null check)
	if message_container:
		for child in message_container.get_children():
			child.queue_free()
	else:
		print("⚠️ WARNING: message_container is null!")
	
	# Clear input (with null check)
	if message_input:
		message_input.clear()
	else:
		print("⚠️ WARNING: message_input is null!")
	
	# Load messages for this friend
	if friend_user_id != "":
		if private_chat_system:
			private_chat_system.load_messages(friend_user_id)
			print("✓ Loading messages for user ID: ", friend_user_id)
		else:
			print("⚠️ private_chat_system is null!")
	else:
		print("⚠️ Friend user_id is empty! Dict keys: ", friend.keys())


func _on_conversations_loaded(convs: Array) -> void:
	print("📋 Conversations loaded: ", convs.size())
	if convs.size() == 0:
		print("⚠️ No conversations found!")
		return
	
	conversations = convs
	conversation_list.clear()
	
	# Add each conversation to the list
	for conv in conversations:
		print("  DEBUG Conv: ", conv)
		var username = conv.get("username", "Unknown")
		var unread = conv.get("unread_count", 0)
		var last_msg = conv.get("last_message", "No messages")
		var other_user_id = conv.get("other_user_id", "")
		
		print("    - Username: %s, Unread: %d, UserID: %s" % [username, unread, other_user_id])
		
		# Create display text
		var display_text = username
		if unread > 0:
			display_text += " 🔴 (%d)" % unread
		
		conversation_list.add_item(display_text)
		# Store user_id in metadata
		conversation_list.set_item_metadata(conversation_list.item_count - 1, other_user_id)


## Load messages when conversation selected
func _on_conversation_selected(index: int) -> void:
	if index < 0 or index >= conversations.size():
		return
	
	var conv = conversations[index]
	current_selected_user = conv
	
	var user_id = conv.get("other_user_id")
	var username = conv.get("username", "Unknown")
	
	print("💬 Loading chat with: ", username)
	
	# Clear previous messages
	for child in message_container.get_children():
		child.queue_free()
	
	message_input.clear()
	
	# Load messages for this conversation
	private_chat_system.load_messages(user_id)


func _on_messages_loaded(messages: Array) -> void:
	print("📧 Messages loaded: ", messages.size())
	
	# Clear existing messages
	for child in message_container.get_children():
		child.queue_free()
	
	var cloud_auth = get_tree().root.get_node_or_null("CloudAuthSystem")
	var current_user_id = cloud_auth.get_user_id() if cloud_auth else ""
	
	# Display each message
	for msg in messages:
		var from_user_id = msg.get("from_user_id", "")
		var content = msg.get("content", "")
		var timestamp = msg.get("created_at", "")
		var is_from_you = (from_user_id == current_user_id)
		
		# Format timestamp
		var time_text = ""
		if timestamp != "":
			# Extract time from ISO format (2026-03-07T12:34:56Z)
			var time_parts = timestamp.split("T")
			if time_parts.size() > 1:
				time_text = time_parts[1].split(".")[0]  # Get HH:MM:SS
		
		# Create message bubble
		var bubble = message_bubble_scene.instantiate()
		bubble.setup_message(content, time_text, is_from_you)
		message_container.add_child(bubble)
	
	# Scroll to bottom
	await get_tree().process_frame
	var scroll_bar = message_scroll.get_v_scroll_bar()
	if scroll_bar:
		message_scroll.scroll_vertical = int(scroll_bar.max_value)


## Send message when button pressed
func _on_send_pressed() -> void:
	_send_message()


## Send message when Enter key pressed
func _on_message_input_submitted(new_text: String) -> void:
	_send_message()


func _send_message() -> void:
	var message_text = message_input.text.strip_edges()
	
	if message_text == "":
		print("⚠️ Cannot send empty message")
		return
	
	if current_selected_user.is_empty():
		print("⚠️ No conversation selected")
		return
	
	var to_user_id = current_selected_user.get("other_user_id", "")
	print("📤 Sending message: ", message_text)
	
	# Send via private chat system
	private_chat_system.send_message(to_user_id, message_text)
	message_input.clear()


func _on_message_sent() -> void:
	print("✅ Message sent! Reloading...")
	# Reload conversation to show sent message
	if not current_selected_user.is_empty():
		private_chat_system.load_messages(current_selected_user.get("other_user_id"))


func _on_unread_count_updated(count: int) -> void:
	if count > 0:
		unread_label.text = "📬 Unread: %d" % count
		unread_label.show()
	else:
		unread_label.hide()


func _on_close_pressed() -> void:
	"""Close button pressed - hide the panel and emit signal"""
	print("🔚 Close button pressed")
	visible = false
	panel_closed.emit()

## Auto-refresh conversations every 5 seconds
func _process(_delta: float) -> void:
	# Could add auto-refresh here if desired
	pass
