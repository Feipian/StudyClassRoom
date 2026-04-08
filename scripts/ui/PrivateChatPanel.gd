extends PanelContainer

## PrivateChatPanel - UI for private messaging

# Signals
signal panel_closed

@onready var friends_vbox = $VBoxContainer/HBoxContainer/ConversationList/ScrollContainer/FriendsVBox
@onready var message_scroll = $VBoxContainer/HBoxContainer/ChatArea/VBoxContainer/ScrollContainer
@onready var message_container = $VBoxContainer/HBoxContainer/ChatArea/VBoxContainer/ScrollContainer/MessagesVBox
@onready var message_input = $VBoxContainer/HBoxContainer/ChatArea/VBoxContainer/HBoxContainer/MessageInput
@onready var send_button = $VBoxContainer/HBoxContainer/ChatArea/VBoxContainer/HBoxContainer/SendButton
@onready var unread_label = $VBoxContainer/UnreadLabel
@onready var close_button = $VBoxContainer/HBoxContainer/ChatArea/CloseButton
@onready var chat_header = $VBoxContainer/HBoxContainer/ChatArea/ChatHeader

var private_chat_system: Node
var avatar_manager: Node
var current_selected_user: Dictionary = {}
var conversations: Array = []
#var _refresh_timer: Timer = null
# For receive the message
#var socket = WebSocketPeer.new()
#var url = "ws://studyRoom:25537"

# Preload message bubble scene for reusability
var message_bubble_scene = preload("res://scenes/chat/MessageBubble.tscn")
var friend_item_scene = preload("res://scenes/chat/FriendChatItem.tscn")

# signals
signal messages_loaded(messages: Array)

# Track toggle state
var is_conversation_visible: bool = false
var last_clicked_friend_id: String = ""
var current_chat_is_friend: Variant = null  # unknown until checked
# record Non friend message count in the current conversation to avoid unnecessary checks
var non_friend_sent_counts: Dictionary = {}  # friend_id -> sent count

var NON_FRIEND_MESSAGE_LIMIT: int = 3 # Max messages allowed to non-friends
var make_friend_button: Button = null

func _ready() -> void:
	# Connect to message receive websocket
	#socket.connect_to_url(url)
	print("💬 ChatPanel initialized")
	
	# Initialize avatar manager
	avatar_manager = AvatarManager.new()
	
	# Verify UI nodes exist (debug the hierarchy)
	print("DEBUG: send_button = ", send_button)
	print("DEBUG: message_input = ", message_input)
	print("DEBUG: friends_vbox = ", friends_vbox)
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
	if private_chat_system.has_signal("message_received"):
		private_chat_system.message_received.connect(_on_message_received)
		print("✓ Connected to private_chat_system.message_received")
	if private_chat_system.has_signal("friendship_updated"):
		private_chat_system.friendship_updated.connect(_on_friendship_updated)
		print("✓ Connected to private_chat_system.friendship_updated")
	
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
	
	# Load conversations on startup
	await get_tree().process_frame
	_load_conversations()

	# Add a button in chat area for non-friend conversations
	var chat_vbox = $VBoxContainer/HBoxContainer/ChatArea/VBoxContainer
	if chat_vbox:
		make_friend_button = Button.new()
		make_friend_button.text = "Make Friend"
		make_friend_button.visible = false
		make_friend_button.pressed.connect(_on_make_friend_pressed)
		chat_vbox.add_child(make_friend_button)

	## Start refresh timer (polling every 2 seconds)
	#_refresh_timer = Timer.new()
	#_refresh_timer.wait_time = 2.0
	#_refresh_timer.one_shot = false
	#_refresh_timer.autostart = true
	#_refresh_timer.timeout.connect(_on_refresh_timer_timeout)
	#add_child(_refresh_timer)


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
	
	# Get friend ID for toggle tracking
	var friend_user_id = friend.get("user_id", friend.get("id", ""))
	
	# Reset toggle state when called from external source
	last_clicked_friend_id = friend_user_id
	is_conversation_visible = true
	
	current_selected_user = friend
	# Try both "user_id" and "id" keys since different sources use different names
	var friend_username = friend.get("username", "Unknown")
	
	
	# Update chat header to show the friend's name with avatar
	if chat_header:
		chat_header.text = "👤 💬 Chat with " + friend_username
		print("✓ Updated chat header: ", chat_header.text)
	else:
		print("⚠️ WARNING: chat_header is null!")
	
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

	print("💬 Chat with: ", friend_username, " (ID: ", friend_user_id, ")")
	# Switch to the conversation channel for this friend
	if private_chat_system and friend_user_id != "":
		private_chat_system.switch_conversation(friend_user_id, friend_username)
		print("✓ Switched to conversation channel for: ", friend_username)
	
	
	# Limit messages for non-friends
	_resolve_friendship_and_apply(friend_user_id, friend_username)
	# Note: switch_conversation() already calls load_messages() internally
	# so we don't need to call it again here


func _resolve_friendship_and_apply(friend_user_id: String, friend_username: String) -> void:
	var cloud_auth = get_tree().root.get_node_or_null("CloudAuthSystem")
	if not cloud_auth:
		current_chat_is_friend = null
		return

	var my_user_id = cloud_auth.get_user_id()
	current_chat_is_friend = await cloud_auth.check_friendship(my_user_id, friend_user_id)

	if not non_friend_sent_counts.has(friend_user_id):
		non_friend_sent_counts[friend_user_id] = 0

	_update_chat_restriction_ui(friend_user_id, friend_username)

func refresh_current_chat_restrictions(force_reload_messages: bool = false) -> void:
	if current_selected_user.is_empty():
		return

	var friend_user_id = current_selected_user.get("other_user_id",
		current_selected_user.get("user_id",
		current_selected_user.get("id", "")))
	var friend_username = current_selected_user.get("username", "Unknown")
	if friend_username == "Unknown":
		friend_username = current_selected_user.get("other_username",
			current_selected_user.get("name", "Unknown"))

	if friend_user_id.is_empty():
		return

	await _resolve_friendship_and_apply(friend_user_id, friend_username)

	if force_reload_messages and private_chat_system:
		private_chat_system.load_messages(friend_user_id)

func _on_friendship_updated(event_data: Dictionary) -> void:
	if current_selected_user.is_empty():
		return

	var updated_friend_user_id = event_data.get("friend_user_id", "")
	if updated_friend_user_id == "":
		return

	var cloud_auth = get_tree().root.get_node_or_null("CloudAuthSystem")
	if cloud_auth and cloud_auth.has_method("invalidate_friendship_cache"):
		var my_user_id = cloud_auth.get_user_id()
		cloud_auth.invalidate_friendship_cache(my_user_id, updated_friend_user_id)

	var current_friend_user_id = current_selected_user.get("other_user_id",
		current_selected_user.get("user_id",
		current_selected_user.get("id", "")))

	if updated_friend_user_id != current_friend_user_id:
		return

	print("🔄 Friendship update matches active chat user. Refreshing restrictions now...")
	await refresh_current_chat_restrictions(false)

func _on_conversations_loaded(convs: Array) -> void:
	"""Display list of friends to chat with"""
	print("📋 Conversations loaded: ", convs.size())
	if convs.size() == 0:
		print("⚠️ No conversations found!")
		return
	
	conversations = convs
	
	# Clear existing friend items
	for child in friends_vbox.get_children():
		child.queue_free()
	
	# Add each conversation as a friend item
	for conv in conversations:
		print("  DEBUG Conv: ", conv)
		var username = conv.get("username", "Unknown")
		var unread = conv.get("unread_count", 0)
		var last_msg = conv.get("last_message", "No messages")
		var other_user_id = conv.get("other_user_id", "")
		
		print("    - Username: %s, Unread: %d, UserID: %s" % [username, unread, other_user_id])
		
		# Create and add friend item
		var friend_item = _create_friend_item(username, last_msg, unread, conv)
		friends_vbox.add_child(friend_item)


## Create a visual friend item for the conversation list
func _create_friend_item(username: String, last_message: String, unread: int, conversation: Dictionary) -> PanelContainer:
	var item = friend_item_scene.instantiate()
	
	# Set the labels
	var username_label = item.get_node("HBoxContainer/VBoxContainer/UsernameLabel")
	var last_msg_label = item.get_node("HBoxContainer/VBoxContainer/LastMessageLabel")
	var unread_badge = item.get_node("HBoxContainer/UnreadBadge")
	
	username_label.text = username
	last_msg_label.text = last_message if last_message else "No messages yet"
	
	# Add avatar
	var avatar = avatar_manager.get_avatar_label(username, 40)
	var hbox = item.get_node("HBoxContainer")
	hbox.add_child(avatar)
	hbox.move_child(avatar, 0)  # Move to front
	
	# Show unread badge if there are unread messages
	if unread > 0:
		unread_badge.text = "🔴 " + str(unread)
	else:
		unread_badge.visible = false
	
	# Make it clickable - create an invisible button overlay
	var button = Button.new()
	button.modulate = Color.TRANSPARENT
	button.custom_minimum_size = Vector2(230, 50)
	item.add_child(button)
	
	# Connect button press to open this conversation
	button.pressed.connect(func():
		_open_conversation(conversation)
	)
	
	return item


## Open a conversation with a friend from the list
func _open_conversation(conversation: Dictionary) -> void:
	var friend_user_id = conversation.get("other_user_id",
		conversation.get("user_id",
		conversation.get("id", "")))
	var friend_username = conversation.get("username", "Unknown")

	var cloud_auth = get_tree().root.get_node_or_null("CloudAuthSystem")
	if not cloud_auth:
		print("⚠️ CloudAuthSystem not found")
		return

	var my_user_id = cloud_auth.get_user_id()
	current_chat_is_friend = await cloud_auth.check_friendship(my_user_id, friend_user_id)

	if not non_friend_sent_counts.has(friend_user_id):
		non_friend_sent_counts[friend_user_id] = 0

	_update_chat_restriction_ui(friend_user_id, friend_username)

	if not current_chat_is_friend:
		print("⚠️ You are not friends with ", friend_username, ". Only 3 messages allowed.")
	
	# existing open conversation logic continues here...
	
	print("💬 Opening chat with: ", friend_username, " (ID: ", friend_user_id, ")")
	
	# Check if this is the same friend being clicked (toggle behavior)
	if last_clicked_friend_id == friend_user_id:
		# Same friend clicked again - toggle visibility
		is_conversation_visible = !is_conversation_visible
		print("🔄 Toggle conversation visibility: ", is_conversation_visible)
		
		if is_conversation_visible:
			# Show messages (reload them)
			print("📂 Showing messages for: ", friend_username)
			current_selected_user = conversation
			if private_chat_system and friend_user_id != "":
				private_chat_system.switch_conversation(friend_user_id, friend_username)
				print("✓ Reloaded conversation channel for: ", friend_username)
				chat_header.text = "👤 💬 Chat with " + friend_username
		else:
			# Hide messages
			print("📂 Hiding messages for: ", friend_username)
			if message_container:
				for child in message_container.get_children():
					child.queue_free()
			if message_input:
				message_input.clear()
			if chat_header:
				chat_header.text = "👤 💬 (Collapsed)"
		return
	
	# Different friend clicked - load new conversation
	last_clicked_friend_id = friend_user_id
	is_conversation_visible = true
	current_selected_user = conversation
	
	print("✨ Loading new conversation with: ", friend_username, " (ID: ", friend_user_id, ")")
	
	
	# Update chat header
	if chat_header:
		chat_header.text = "👤 💬 Chat with " + friend_username
	
	# Clear messages
	if message_container:
		for child in message_container.get_children():
			child.queue_free()
	
	# Clear input
	if message_input:
		message_input.clear()

	# Switch to the conversation channel for this friend
	if private_chat_system and friend_user_id != "":
		private_chat_system.switch_conversation(friend_user_id, friend_username)
		print("✓ Switched to conversation channel for: ", friend_username)
	
	
	# Note: switch_conversation() already calls load_messages() internally
	# so we don't need to call it again here

func _update_chat_restriction_ui(friend_user_id: String, friend_username: String) -> void:
	if current_chat_is_friend == null:
		print("⚠️ Friendship status unknown for ", friend_username)
		send_button.disabled = true
		message_input.editable = false
		message_input.placeholder_text = "Checking friendship status..."
		if make_friend_button:
			make_friend_button.visible = false
		return
	
	if current_chat_is_friend:
		send_button.disabled = false
		message_input.editable = true
		message_input.placeholder_text = "Type a message..."
		if make_friend_button:
			make_friend_button.visible = false
		return

	if make_friend_button:
		make_friend_button.visible = true
		make_friend_button.disabled = false
		make_friend_button.text = "Make Friend"

	# avoid send message if not friend when 3 messages already sent
	var sent_count = non_friend_sent_counts.get(friend_user_id, 0)
	if sent_count >= NON_FRIEND_MESSAGE_LIMIT:
		send_button.disabled = true
		message_input.editable = false
		message_input.placeholder_text = "You are not friends with %s. Only %d messages allowed." % [friend_username, NON_FRIEND_MESSAGE_LIMIT]
		return

	send_button.disabled = false
	message_input.editable = true
	message_input.placeholder_text = "Type a message... (%d/%d for non-friends)" % [sent_count, NON_FRIEND_MESSAGE_LIMIT]

func _on_make_friend_pressed() -> void:
	if current_selected_user.is_empty():
		return

	var cloud_auth = get_tree().root.get_node_or_null("CloudAuthSystem")
	if not cloud_auth:
		return

	var friend_user_id = current_selected_user.get("other_user_id",
		current_selected_user.get("user_id",
		current_selected_user.get("id", "")))
	if friend_user_id.is_empty():
		return

	if make_friend_button:
		make_friend_button.disabled = true
		make_friend_button.text = "Sending..."

	var result = await cloud_auth.send_friend_request(friend_user_id)
	match result:
		"ok":
			if make_friend_button:
				make_friend_button.text = "Request Sent"
		"already_pending":
			if make_friend_button:
				make_friend_button.text = "Request Pending"
		"already_friends":
			await refresh_current_chat_restrictions(false)
		_:
			if make_friend_button:
				make_friend_button.text = "Try Again"
				make_friend_button.disabled = false

func _on_messages_loaded(messages: Array) -> void:
	print("📧 Messages loaded: ", messages.size())
	if messages.size() == 0:
		print("⚠️ No messages found!")
		return
	
	# Clear previous messages
	for child in message_container.get_children():
		child.queue_free()
	
	var cloud_auth = get_tree().root.get_node_or_null("CloudAuthSystem")
	var current_user_id = cloud_auth.get_user_id() if cloud_auth else ""
	
	# Get the friend's username from current_selected_user
	var friend_username = current_selected_user.get("username", "Unknown")
	if friend_username == "Unknown":
		# Try fallback paths
		friend_username = current_selected_user.get("other_username", 
			current_selected_user.get("name", "Unknown"))
	var friend_user_id = current_selected_user.get("other_user_id", 
		current_selected_user.get("user_id", 
		current_selected_user.get("id", "")))

	# Non-friend message restriction check
	if not current_chat_is_friend:
		var sent_count =0
		for msg in messages:
			var from_user_id = msg.get("from_user_id", "")
			if from_user_id == current_user_id:
				sent_count += 1
			if sent_count >= NON_FRIEND_MESSAGE_LIMIT:
				break
		non_friend_sent_counts[friend_user_id] = sent_count
	_update_chat_restriction_ui(friend_user_id, friend_username)
	# Display each message
	for msg in messages:
		var from_user_id = msg.get("from_user_id", "")
		var content = msg.get("content", "")
		var timestamp = msg.get("created_at", "")
		# Prefer the convenience field `from_username` if present (added by PrivateChatSystem),
		# otherwise look for a nested from_user object.
		var from_username = msg.get("from_username", "")
		if from_username == "":
			if msg.has("from_user") and msg.get("from_user"):
				from_username = msg.get("from_user", {}).get("username", "")
			# If still empty and message is from friend, use friend's username
			if from_username == "" and from_user_id != current_user_id:
				from_username = friend_username
			# Final fallback to Unknown
			if from_username == "":
				from_username = "Unknown"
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
		bubble.setup_message(content, time_text, is_from_you, from_username)
		message_container.add_child(bubble)
	
	# Scroll to bottom
	await get_tree().process_frame
	var scroll_bar = message_scroll.get_v_scroll_bar()
	if scroll_bar:
		message_scroll.scroll_vertical = int(scroll_bar.max_value)


## Handle real-time message received via WebSocket
func _on_message_received(message: Dictionary) -> void:
	print("📨 Real-time message received: ", message.get("content", ""))
	
	# Check if this message is for the currently selected conversation
	var from_user_id = message.get("from_user_id", "")
	var to_user_id = message.get("to_user_id", "")
	
	if current_selected_user.is_empty():
		print("⚠️ No conversation selected, ignoring real-time message")
		return
	
	print("🔍 DEBUG: current_selected_user keys: ", current_selected_user.keys())
	print("🔍 DEBUG: current_selected_user data: ", current_selected_user)
	
	var cloud_auth = get_tree().root.get_node_or_null("CloudAuthSystem")
	var current_user_db_id = cloud_auth.get_user_id() if cloud_auth else ""
	var friend_user_id = current_selected_user.get("other_user_id", 
		current_selected_user.get("user_id", 
		current_selected_user.get("id", "")))
	
	print("🔍 DEBUG: current_user_db_id: ", current_user_db_id)
	print("🔍 DEBUG: friend_user_id from current_selected_user: ", friend_user_id)
	print("🔍 DEBUG: message from_user_id: ", from_user_id, ", to_user_id: ", to_user_id)
	
	if not ((from_user_id == friend_user_id and to_user_id == current_user_db_id) or \
			(from_user_id == current_user_db_id and to_user_id == friend_user_id)):
		print("⚠️ Message not for current conversation, ignoring")
		return
	
	# Add the message to the UI
	var content = message.get("content", "")
	var timestamp = message.get("created_at", "")
	var from_username = message.get("from_username", "")
	
	# Fallback to nested from_user object if present
	if from_username == "":
		if message.has("from_user") and message.get("from_user"):
			from_username = message.get("from_user", {}).get("username", "")
	
	# If still empty, try to get from current conversation data
	if from_username == "":
		from_username = current_selected_user.get("username", "")
		if from_username == "":
			# Try fallback paths
			from_username = current_selected_user.get("other_username", 
				current_selected_user.get("name", "Unknown"))
	
	# Final fallback
	if from_username == "":
		from_username = "Unknown"
	
	print("🔍 DEBUG: from_username resolved to: ", from_username)
	

	var current_user_id_check = cloud_auth.get_user_id() if cloud_auth else ""
	var is_from_you = (from_user_id == current_user_id_check)
	
	# Format timestamp
	var time_text = ""
	if timestamp != "":
		var time_parts = timestamp.split("T")
		if time_parts.size() > 1:
			time_text = time_parts[1].split(".")[0]  # Get HH:MM:SS
	
	# Create message bubble
	var bubble = message_bubble_scene.instantiate()
	bubble.setup_message(content, time_text, is_from_you, from_username)
	message_container.add_child(bubble)
	
	# Scroll to bottom
	await get_tree().process_frame
	var scroll_bar = message_scroll.get_v_scroll_bar()
	if scroll_bar:
		message_scroll.scroll_vertical = int(scroll_bar.max_value)
	
	print("✅ Real-time message added to UI")


## Send message when button pressed
func _on_send_pressed() -> void:
	_send_message()


## Send message when Enter key pressed
func _on_message_input_submitted(_new_text: String) -> void:
	_send_message()


func _send_message() -> void:
	var message_text = message_input.text.strip_edges()
	
	if message_text == "":
		print("⚠️ Cannot send empty message")
		return
	
	if current_selected_user.is_empty():
		print("⚠️ No conversation selected")
		return
	
	# Try multiple key names since different sources use different names
	var to_user_id = current_selected_user.get("other_user_id", 
		current_selected_user.get("user_id", 
		current_selected_user.get("id", "")))
	
	if to_user_id.is_empty():
		print("⚠️ ERROR: Could not find user ID in current_selected_user!")
		print("   Available keys: ", current_selected_user.keys())
		return
	
	print("📤 Sending message to user ID: ", to_user_id, " - ", message_text)
	
	# Send via private chat system
	private_chat_system.send_message(to_user_id, message_text)
	message_input.clear()


func _on_message_sent() -> void:
	print("✅ Message sent!")
	# Don't reload messages here - WebSocket real-time updates handle displaying the message
	# Reloading would cause duplicates since the message already appeared via WebSocket
	pass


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

func _handle_socket_data(data_string: String) -> void:
	var json = JSON.parse_string(data_string)
	if json == null or not json.has("type"):
		print("⚠️ Received invalid socket data: ", data_string)
		return
	match json.type:
		"new_message":
			_on_data_received(data_string)
		"user_status":
			pass  # Handle user status updates if needed
		_:
			print("⚠️ Received unknown socket message type: ", json.type)

func _on_data_received(msg_data_string: String) -> void:
	var msg_data = JSON.parse_string(msg_data_string)
	if msg_data == null:
		print("⚠️ Failed to parse message data: ", msg_data)
		return
	
	var from_id = msg_data.get("from_user_id", "")
	var current_friend_id = current_selected_user.get("other_user_id", 
		current_selected_user.get("user_id", 
		current_selected_user.get("id", "")))
	if from_id == current_friend_id or from_id == get_tree().root.get_node_or_null("CloudAuthSystem").get_user_id():
		_add_single_message_to_ui(msg_data)
	else:
		# It's from someone else! Update the unread badge in the list
		_load_conversations()


func _add_single_message_to_ui(msg_data: Dictionary) -> void:
	"""Add a single new message to the UI without reloading the entire conversation"""
	var content = msg_data.get("content", "")
	var timestamp = msg_data.get("created_at", "")
	var from_user_id = msg_data.get("from_user_id", "")
	var from_username = msg_data.get("from_username", "Unknown")
	var cloud_auth = get_tree().root.get_node_or_null("CloudAuthSystem")
	var current_user_id = cloud_auth.get_user_id() if cloud_auth else ""

	var is_from_you = (from_user_id == current_user_id)
	# Format timestamp
	var time_text = ""
	if timestamp != "":
		var time_parts = timestamp.split("T")
		if time_parts.size() > 1:
			time_text = time_parts[1].split(".")[0]  # Get HH:MM:SS

	# Create message bubble
	var bubble = message_bubble_scene.instantiate()
	message_container.add_child(bubble)
	bubble.setup_message(content, time_text, is_from_you, from_username)

	# Auto-scroll to bottom for new message
	await get_tree().process_frame
	var scroll_bar = message_scroll.get_v_scroll_bar()
	if scroll_bar:
		message_scroll.scroll_vertical = int(scroll_bar.max_value)

## Auto-refresh conversations every 5 seconds
func _process(_delta: float) -> void:
	#socket.poll()
	#var state = socket.get_ready_state()
	#if state == WebSocketPeer.STATE_OPEN:
		#while socket.get_available_packet_count() > 0:
			#var data = socket.get_packet().get_string_from_utf8()
			#_handle_socket_data(data)
	#elif state == WebSocketPeer.STATE_CLOSING:
		#pass  # Handle disconnection if needed
	## Could add auto-refresh here if desired
	pass
