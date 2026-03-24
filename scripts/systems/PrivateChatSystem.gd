extends Node

## PrivateChatSystem - Handles private messaging via backend API
## Integrates with CloudAuthSystem for authentication

signal messages_loaded(messages: Array)
signal conversations_loaded(conversations: Array)
signal unread_count_updated(count: int)
signal message_sent_successfully
# use this signal to notify UI of new incoming messages in real-time (if implemented)
signal message_received(new_message: Dictionary)

# Backend connection
const BACKEND_URL = "http://localhost/api/v1"

# Current conversation
var current_conversation_user_id: String = ""
var current_conversation_username: String = ""
var current_messages: Array = []
var current_chat_partner_id: String = ""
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
		if Engine.get_frames_drawn() % 60 == 0:  # Log every ~1 second at 60 FPS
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
func _fetch_history_for_channel(channel_id: String) -> void:
	# This is a placeholder for fetching message history for a specific channel if using WebSocket for real-time updates
	# In a real implementation, you might send a request to the server to get recent messages for this channel
	print("📜 Fetching message history for channel: ", channel_id)
	# Example: _send_to_server("fetch_history", {"channel": channel_id})

func switch_conversation(friend_id: String, username: String) -> void:
	# create a consistent channel ID for WebSocket subscription (if using WebSocket for real-time updates)
	var ids = [user_system.get_current_user_id(), friend_id]
	ids.sort()
	var channel_id = "private_chat_" + ids[0] + "_" + ids[1]
	print("🔄 Switching conversation to user %s (%s), subscribing to channel: %s" % [friend_id, username, channel_id])
	if current_channel_id == channel_id:
		print("⚠️ Already subscribed to this conversation channel, no action taken")
		return

	# unsubscribe from previous channel if needed (if using WebSocket for real-time updates)
	if current_channel_id != "":
		_send_to_server("unsubscribe", {"channel": current_channel_id})
	current_channel_id = channel_id

	# fetch history message from pub/sub system if needed (if using WebSocket for real-time updates)
	_fetch_history_for_channel(channel_id)

	# subscribe to new channel for real-time updates (if using WebSocket for real-time updates)
	_send_to_server("subscribe", {"channel": channel_id})

func _send_to_server(action: String, data: Dictionary) -> void:
	var payload = {"action": action}
	payload.merge(data)  # Merge the data dictionary into payload
	var json_str = JSON.stringify(payload)
	socket.send_text(json_str)
	print("📡 Sent to server: ", json_str)

func _on_data_received(data: String) -> void:
	# format WebSocket message
	var parse_data = JSON.parse_string(data)
	if parse_data is Dictionary and parse_data.has("message"):
		var message = parse_data["message"]
		print("📩 New message received via WebSocket: ", message)
		message_received.emit(message)
	else:
		print("⚠️ Received unrecognized data via WebSocket: ", data)
	

## Get cloud auth system
func _get_cloud_auth() -> Node:
	var cloud_auth = get_node_or_null("/root/CloudAuthSystem")
	if not cloud_auth:
		cloud_auth = get_tree().root.find_child("CloudAuthSystem", true, false)
	return cloud_auth


## Send a private message
func send_message(to_user_id: String, content: String) -> void:
	
	var cloud_auth = _get_cloud_auth()
	if not cloud_auth or cloud_auth.get_token() == "":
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
		var payload = {
			"action": "send_message",
			"to_user_id": to_user_id,
			"content": content
		}
		var json_str = JSON.stringify(payload)
		_send_to_server("send_message", payload)
		print("📡 Sent via WebSocket: ", json_str)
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
		message_sent_successfully.emit()
		# Reload messages to show the sent message
		if current_conversation_user_id != "":
			load_messages(current_conversation_user_id)
	else:
		var parsed = _parse_json(response_text)
		var error_msg = parsed.get("error", "Failed to send message") if parsed else response_text
		print("❌ Failed to send message: ", error_msg)


## Load messages with a specific user
func load_messages(user_id: String, limit: int = 50) -> void:
	var cloud_auth = _get_cloud_auth()
	if not cloud_auth or cloud_auth.get_token() == "":
		print("❌ Not authenticated - cannot load messages")
		return
	
	current_conversation_user_id = user_id
	print("📧 Loading messages with user %s..." % user_id)
	
	var url = BACKEND_URL + "/chat/messages/" + user_id + "?limit=" + str(limit)
	_make_request(url, HTTPClient.METHOD_GET, {}, "_on_messages_loaded", true)


func _on_messages_loaded(_result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	var response_text = body.get_string_from_utf8()
	
	if response_code == 200:
		var parsed = _parse_json(response_text)
		var messages_data = parsed.get("data", []) if parsed else []
		
		# Convert to local format
		current_messages.clear()
		for msg in messages_data:
			# Preserve nested from_user object if the backend provides it so the UI
			# can show the sender's username without extra lookups.
			var from_user_obj = msg.get("from_user", null)
			var from_username = ""
			if from_user_obj and typeof(from_user_obj) == TYPE_DICTIONARY:
				from_username = from_user_obj.get("username", "")

			current_messages.append({
				"id": msg.get("id", ""),
				"from_user_id": msg.get("from_user_id", ""),
				"to_user_id": msg.get("to_user_id", ""),
				"content": msg.get("content", ""),
				"is_read": msg.get("is_read", false),
				"created_at": msg.get("created_at", ""),
				"from_user": from_user_obj,
				"from_username": from_username
			})
		
		print("✅ Loaded %d messages" % current_messages.size())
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
