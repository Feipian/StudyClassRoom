extends Node

## PrivateChatSystem - Handles private messaging via backend API
## Integrates with CloudAuthSystem for authentication

signal messages_loaded(messages: Array)
signal conversations_loaded(conversations: Array)
signal unread_count_updated(count: int)
signal message_sent_successfully
signal message_send_failed(error_message: String)
# use this signal to notify UI of new incoming messages in real-time (if implemented)
signal message_received(new_message: Dictionary)

# Backend connection
const BACKEND_URL = "http://localhost/api/v1"

# Current conversation
var current_conversation_user_id: String = ""
var current_conversation_username: String = ""
var current_messages: Array = []
var current_chat_partner_id: String = ""
# Store messages for all conversations: {user_id: [messages]}
var all_conversation_messages: Dictionary = {}
# Track the last seen message ID for real-time updates (if needed)
var last_seen_message_id: String = ""
# record current channel id for WebSocket subscription (if using WebSocket for real-time updates)
var current_channel_id: String = ""

# Active requests tracker (prevent garbage collection)
var active_requests: Array = []

var is_ready: bool = false
# Use WebSocketClient to match NetworkController.socket (concrete client instance)
var socket = null

# defined the user system for getting current user ID
var user_system: Node = preload("res://scripts/systems/UserSystem.gd").new()
#var socket = WebSocketPeer.new()
func _ready() -> void:
	print("💬 PrivateChatSystem initialized")
	await get_tree().process_frame
	is_ready = true
	socket = NetworkController.socket
	
	# Enable WebSocket polling in PrivateChatSystem
	set_process(true)

func _process(_delta: float) -> void:
	if socket:
		socket.poll()  # Poll the WebSocket for new messages
		var state = socket.get_ready_state()
		
		# Debug: Log state changes (but not every frame to avoid spam)
		# avoiding logging every frame to prevent spamming the console, especially if the connection is unstable
		if Engine.get_frames_drawn() % 1200 == 0:  # Log every ~20 seconds at 60 FPS
			print("🔍 WebSocket state: ", state, " (0=Connecting, 1=Open, 2=Closing, 3=Closed)")
		
		if state == WebSocketPeer.STATE_OPEN:
			while socket.get_available_packet_count() > 0:
				var packet = socket.get_packet()
				if socket.was_string_packet():
					_on_data_received(packet.get_string_from_utf8())
				else:
					print("📦 Received binary packet of size: %d bytes" % packet.size())
		elif state == WebSocketPeer.STATE_CLOSED:
			# Log when connection is lost
			if Engine.get_frames_drawn() % 120 == 0:  # Log less frequently
				print("⚠️ WebSocket is closed - NetworkController should handle reconnection")

func switch_conversation(friend_id: String, username: String) -> void:
	# create a consistent channel ID for WebSocket subscription (if using WebSocket for real-time updates)
	var auth = _get_cloud_auth()
	var current_user_id = auth.get_user_id() if auth else user_system.get_current_user_id()
	var ids = [current_user_id, friend_id]
	ids.sort()
	var channel_id = "private_chat_" + ids[0] + "_" + ids[1]
	print("🔄 Switching conversation to user %s (%s), channel: %s" % [friend_id, username, channel_id])
	#if current_channel_id == channel_id:
		#print("⚠️ Already viewing this conversation")
		#return

	# Store old conversation info for reference
	var old_conversation_user_id = current_conversation_user_id

	# Set current conversation info
	current_conversation_user_id = friend_id
	current_conversation_username = username
	current_channel_id = channel_id

	# Load messages for this conversation
	if all_conversation_messages.has(friend_id):
		# Use cached messages
		current_messages = all_conversation_messages[friend_id].duplicate()
		print("✅ Loaded %d cached messages for conversation with %s" % [current_messages.size(), username])
		messages_loaded.emit(current_messages)
	else:
		# Load from server
		load_messages(friend_id)
	
	# Note: We don't unsubscribe from other channels anymore
	# All conversation channels remain active for real-time updates
	print("✅ Switched to conversation with %s (keeping all subscriptions active)" % username)

func _subscribe_to_all_conversations(conversations: Array) -> void:
	"""Subscribe to all conversation channels for real-time updates"""
	if not socket or socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		print("⚠️ WebSocket not available for subscribing to conversations")
		return
	
	var auth = _get_cloud_auth()
	var current_user_id = auth.get_user_id() if auth else user_system.get_current_user_id()
	print("🔄 Subscribing to all conversation channels for user: %s" % current_user_id)
	
	for conversation in conversations:
		var friend_id = conversation.get("other_user_id", 
			conversation.get("user_id", 
			conversation.get("id", "")))
		
		if friend_id != "":
			# Subscribe to this conversation channel
			_send_to_server("subscribe", {
				"friend_id": friend_id,
				"current_user_id": current_user_id
			})
			print("✅ Subscribed to conversation with: %s" % friend_id)

func _unsubscribe_from_all_conversations(conversations: Array) -> void:
	"""Unsubscribe from all conversation channels"""
	if not socket or socket.get_ready_state() != WebSocketPeer.STATE_OPEN:
		print("⚠️ WebSocket not available for unsubscribing from conversations")
		return
	
	var current_user_id = user_system.get_current_user_id()
	print("🔄 Unsubscribing from all conversation channels for user: %s" % current_user_id)
	
	for conversation in conversations:
		var friend_id = conversation.get("other_user_id", 
			conversation.get("user_id", 
			conversation.get("id", "")))
		
		if friend_id != "":
			_send_to_server("unsubscribe", {
				"friend_id": friend_id,
				"current_user_id": current_user_id
			})
			print("✅ Unsubscribed from conversation with: %s" % friend_id)

func _send_to_server(action: String, data: Dictionary) -> void:
	var payload = {"action": action}
	payload.merge(data)  # Merge the data dictionary into payload
	var json_str = JSON.stringify(payload)
	socket.send_text(json_str)
	print("📡 Sent to server: ", json_str)

func _add_message_to_local(message_data: Dictionary) -> bool:
	# Add a message to the appropriate conversation's message array
	# Returns true if message was added, false if it was a duplicate
	var from_user_id = message_data.get("from_user_id", "")
	var to_user_id = message_data.get("to_user_id", "")
	var current_user_id = user_system.get_current_user_id()
	
	# Determine which conversation this message belongs to
	var conversation_partner = from_user_id if from_user_id != current_user_id else to_user_id
	
	# Initialize array if it doesn't exist
	if not all_conversation_messages.has(conversation_partner):
		all_conversation_messages[conversation_partner] = []
	
	# Check if message already exists (avoid duplicates)
	var message_id = message_data.get("id", "")
	var already_exists = false
	for existing_msg in all_conversation_messages[conversation_partner]:
		if existing_msg.get("id", "") == message_id:
			already_exists = true
			break
	
	if not already_exists:
		all_conversation_messages[conversation_partner].append({
			"id": message_id,
			"from_user_id": from_user_id,
			"to_user_id": to_user_id,
			"content": message_data.get("content", ""),
			"is_read": message_data.get("is_read", false),
			"created_at": message_data.get("created_at", ""),
			"from_user": null,
			"from_username": message_data.get("from_username", "")
		})
		print("📝 Added message to conversation %s: %s" % [conversation_partner, message_data.get("content", "")])
		
		# Don't emit messages_loaded here - let message_received signal handle UI updates
		# This prevents the message from being added twice to the UI
		
		return true
	else:
		print("⚠️ Duplicate message ignored: %s" % message_data.get("content", ""))
		return false

func _on_data_received(data: String) -> void:
	# Handle WebSocket message from backend
	print("🔄 _on_data_received called with data: ", data)
	var parse_data = JSON.parse_string(data)
	if parse_data is Dictionary:
		var msg_type = parse_data.get("type", "")
		print("📨 Message type: ", msg_type)
		if msg_type == "new_message":
			var message = parse_data.get("message", {})
			if message is Dictionary:
				print("📩 New message received via WebSocket: ", message.get("content", ""))
				print("   Message ID: ", message.get("id", "no-id"))
				print("   From: ", message.get("from_user_id", ""), " To: ", message.get("to_user_id", ""))
				print("   Current conversation: ", current_conversation_user_id)
				print("   Current user: ", user_system.get_current_user_id())
				
				# Add the received message to local messages if it's for current conversation
				var from_user_id = message.get("from_user_id", "")
				var to_user_id = message.get("to_user_id", "")
				
				# Always add the received message to local messages for persistence
				# This ensures messages are available when switching conversations
				var message_added = _add_message_to_local(message)
				print("✅ Added message to local array: ", message_added)
				
				# Only emit signal if message was actually added (not a duplicate)
				if message_added:
					message_received.emit(message)
					print("📢 Emitted message_received signal")
				else:
					print("🔇 Skipped emitting signal for duplicate message")
			else:
				print("⚠️ Invalid message format in WebSocket data")
		elif msg_type == "error":
			var error_msg = parse_data.get("message", "Unknown error")
			print("❌ WebSocket error received: ", error_msg)
			message_send_failed.emit(error_msg)
		else:
			print("⚠️ Unknown message type: ", msg_type)
	else:
		print("⚠️ Failed to parse WebSocket data as JSON")


## Get cloud auth system
func _get_cloud_auth() -> Node:
	var cloud_auth = get_node_or_null("/root/CloudAuthSystem")
	if not cloud_auth:
		cloud_auth = get_tree().root.find_child("CloudAuthSystem", true, false)
	return cloud_auth


## Send a private message
func send_message(to_user_id: String, content: String) -> void:
	
	var auth = _get_cloud_auth()
	if not auth or auth.get_token() == "":
		print("❌ Not authenticated - cannot send message")
		return
	
	if content.strip_edges() == "":
		print("⚠️ Cannot send empty message")
		return
	
	print("📤 Sending message to user %s..." % to_user_id)

	# Check socket state for debugging
	var socket_state = socket.get_ready_state() if socket else -1
	print("🔍 Socket state: ", socket_state, " (0=Connecting, 1=Open, 2=Closing, 3=Closed)")

	# Try WebSocket first for real-time updates
	if socket and socket.get_ready_state() == WebSocketPeer.STATE_OPEN:
		var auth_system = _get_cloud_auth()
		var from_user_id = ""
		if auth_system:
			from_user_id = auth_system.get_user_id() if auth_system.has_method("get_user_id") else user_system.get_current_user_id()
		
		var payload = {
			"action": "send_message",
			"from_user_id": from_user_id,
			"to_user_id": to_user_id,
			"content": content
		}
		var json_str = JSON.stringify(payload)
		_send_to_server("send_message", payload)
		print("📡 Sent via WebSocket: ", json_str)
		
		# For WebSocket sends, don't add optimistically - wait for the real-time message to come back
		# This prevents duplicates since the message will come back via WebSocket with the real ID
		print("✅ Message sent via WebSocket, waiting for real-time confirmation")
	else:
		print("⚠️ WebSocket not available (state: ", socket_state, "), falling back to HTTP")
		# Fallback to HTTP API
		var url = BACKEND_URL + "/chat/send"
		var request_data = {
			"to_user_id": to_user_id,
			"content": content
		}
		_make_request(url, HTTPClient.METHOD_POST, request_data, "_on_message_sent", true)


func _on_message_sent(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 201:
		print("✅ Message sent successfully!")
		# Don't emit signal - WebSocket real-time handling is sufficient
		# Emitting this causes _on_message_sent to reload via HTTP which creates duplicates
	else:
		var parsed = _parse_json(response_text)
		var error_msg = parsed.get("error", "Failed to send message") if parsed else response_text
		print("❌ Failed to send message: ", error_msg)
		message_send_failed.emit(error_msg)


## Load messages with a specific user
func load_messages(user_id: String, limit: int = 50) -> void:
	var cloud_auth = _get_cloud_auth()
	if not cloud_auth or cloud_auth.get_token() == "":
		print("❌ Not authenticated - cannot load messages")
		return
	
	current_conversation_user_id = user_id
	print("📧 Loading messages with user %s..." % user_id)
	
	# Check if we have cached messages for this conversation
	if all_conversation_messages.has(user_id) and all_conversation_messages[user_id].size() > 0:
		# Use cached messages (from WebSocket or previous loads)
		current_messages = all_conversation_messages[user_id].duplicate()
		print("✅ Using %d cached messages for user %s" % [current_messages.size(), user_id])
		messages_loaded.emit(current_messages)
		
		# Mark messages as read
		mark_messages_as_read(user_id)
	else:
		# No cached messages yet - request initial history from backend
		print("📝 No cached messages, requesting initial history from backend...")
		var url = BACKEND_URL + "/chat/messages/" + user_id + "?limit=" + str(limit)
		_make_request(url, HTTPClient.METHOD_GET, {}, "_on_messages_loaded", true)


func _on_messages_loaded(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 200:
		var parsed = _parse_json(response_text)
		var messages_data = parsed.get("data", []) if parsed else []
		
		# Get existing messages for this conversation (from WebSocket or cache)
		var existing_messages = all_conversation_messages.get(current_conversation_user_id, [])
		var existing_ids = {}

		# handle existing_message is null case
		if existing_messages == null:
			existing_messages = []

		for msg in existing_messages:
			existing_ids[msg.get("id", "")] = true
		
		# Merge new messages from HTTP, skipping duplicates
		var merged_messages = existing_messages.duplicate()

		if messages_data == null:
			messages_data = []

		for msg in messages_data:
			var msg_id = msg.get("id", "")
			
			# Skip if we already have this message (from WebSocket real-time)
			if msg_id in existing_ids:
				print("⏭️ Skipping duplicate message from HTTP: %s" % msg.get("content", ""))
				continue
			
			# Preserve nested from_user object if the backend provides it
			var from_user_obj = msg.get("from_user", null)
			var from_username = ""
			if from_user_obj and typeof(from_user_obj) == TYPE_DICTIONARY:
				from_username = from_user_obj.get("username", "")

			var message_dict = {
				"id": msg_id,
				"from_user_id": msg.get("from_user_id", ""),
				"to_user_id": msg.get("to_user_id", ""),
				"content": msg.get("content", ""),
				"is_read": msg.get("is_read", false),
				"created_at": msg.get("created_at", ""),
				"from_user": from_user_obj,
				"from_username": from_username
			}
			merged_messages.append(message_dict)
			print("✅ Added new message from HTTP: %s" % msg.get("content", ""))
		
		# Sort messages by creation time
		merged_messages.sort_custom(func(a, b): return a.get("created_at", "") < b.get("created_at", ""))
		
		# Store merged messages
		all_conversation_messages[current_conversation_user_id] = merged_messages
		
		# Update current_messages
		current_messages = merged_messages.duplicate()
		
		print("✅ Loaded %d messages (merged with %d existing) for conversation %s" % [messages_data.size(), existing_messages.size(), current_conversation_user_id])
		messages_loaded.emit(current_messages)
		
		# Mark messages as read
		mark_messages_as_read(current_conversation_user_id)
	else:
		var parsed = _parse_json(response_text)
		var error_msg = parsed.get("error", "Failed to load messages") if parsed else response_text
		print("❌ Failed to load messages: ", error_msg)


## Get all conversations
func load_conversations() -> void:
	var cloud_auth = _get_cloud_auth()
	if not cloud_auth or cloud_auth.get_token() == "":
		print("❌ Not authenticated - cannot load conversations")
		return
	
	print("📋 Loading conversations...")
	
	var url = BACKEND_URL + "/chat/conversations"
	_make_request(url, HTTPClient.METHOD_GET, {}, "_on_conversations_loaded", true)


func _on_conversations_loaded(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 200:
		var parsed = _parse_json(response_text)
		var conversations = parsed.get("data", []) if parsed else []
		
		print("✅ Loaded %d conversations" % conversations.size())
		
		# Subscribe to all conversation channels for real-time updates
		_subscribe_to_all_conversations(conversations)
		
		conversations_loaded.emit(conversations)
	else:
		var parsed = _parse_json(response_text)
		var error_msg = parsed.get("error", "Failed to load conversations") if parsed else response_text
		print("❌ Failed to load conversations: ", error_msg)


## Mark messages as read
func mark_messages_as_read(from_user_id: String) -> void:
	var cloud_auth = _get_cloud_auth()
	if not cloud_auth or cloud_auth.get_token() == "":
		print("❌ Not authenticated - cannot mark messages as read")
		return
	
	print("✓ Marking messages from %s as read..." % from_user_id)
	
	var url = BACKEND_URL + "/chat/messages/" + from_user_id + "/read"
	_make_request(url, HTTPClient.METHOD_PUT, {}, "_on_messages_marked_read", true)


func _on_messages_marked_read(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if response_code == 200:
		print("✅ Messages marked as read")
	else:
		var response_text = body.get_string_from_utf8()
		print("⚠️ Failed to mark messages as read: ", response_text)


## Get unread message count
func get_unread_count() -> void:
	var cloud_auth = _get_cloud_auth()
	if not cloud_auth or cloud_auth.get_token() == "":
		print("❌ Not authenticated - cannot get unread count")
		return
	
	print("📬 Checking unread messages...")
	
	var url = BACKEND_URL + "/chat/unread"
	_make_request(url, HTTPClient.METHOD_GET, {}, "_on_unread_count_received", true)


func _on_unread_count_received(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 200:
		var parsed = _parse_json(response_text)
		var count = parsed.get("unread_count", 0) if parsed else 0
		print("📬 You have %d unread messages" % count)
		unread_count_updated.emit(count)
	else:
		print("❌ Failed to get unread count")


## Make HTTP request with proper headers
func _make_request(url: String, method: int, data: Dictionary, callback: String, requires_auth: bool = false) -> void:
	var http = HTTPRequest.new()
	add_child(http)
	
	# Keep reference to prevent garbage collection
	active_requests.append(http)
	
	print("🔗 HTTP Request: ", url)
	
	# Connect callback with cleanup
	http.request_completed.connect(func(result: int, response_code: int, resp_headers: PackedStringArray, body: PackedByteArray):
		print("   ✅ Callback handler triggered for: ", callback)
		# Call the actual callback
		call(callback, result, response_code, resp_headers, body)
		# Remove from active requests
		active_requests.erase(http)
		print("   🧹 Cleaned up request, remaining: ", active_requests.size())
		# Queue node for deletion
		http.queue_free()
	)
	
	var headers = ["Content-Type: application/json"]
	
	# Add authorization header if required
	if requires_auth:
		var cloud_auth = _get_cloud_auth()
		if cloud_auth:
			var token = cloud_auth.get_token()
			if token != "":
				headers.append("Authorization: Bearer " + token)
			else:
				print("❌ No token available for authentication")
				active_requests.erase(http)
				http.queue_free()
				return
	
	# Send request
	var body_str = "" if data.is_empty() else JSON.stringify(data)
	var error = http.request(url, headers, method, body_str)
	
	if error != OK:
		print("❌ Failed to send request: ", error)
		active_requests.erase(http)
		http.queue_free()
		return
	
	print("📡 Request sent")


## Parse JSON response safely
func _parse_json(json_string: String) -> Variant:
	if json_string.is_empty():
		return null
	
	var json = JSON.new()
	var error = json.parse(json_string)
	
	if error != OK:
		print("⚠️ Failed to parse JSON: ", json_string)
		return null
	
	return json.data


## Get current messages
func get_messages() -> Array:
	return current_messages.duplicate()


## Get current conversation info
func get_current_conversation() -> Dictionary:
	return {
		"user_id": current_conversation_user_id,
		"username": current_conversation_username
	}
