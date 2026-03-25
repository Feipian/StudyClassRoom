extends PanelContainer

signal friend_selected(friend: Dictionary)  # emitted when a friend entry is clicked

# ============ UI REFERENCES ============
@onready var search_input = $VBoxContainer/SearchBox/SearchInput
@onready var search_button = $VBoxContainer/SearchBox/SearchButton
@onready var tab_container = $VBoxContainer/TabContainer
@onready var friends_vbox = $VBoxContainer/TabContainer/FriendsTab/FriendsList/FriendsVBox
@onready var requests_vbox = $VBoxContainer/TabContainer/RequestsTab/RequestsList/RequestsVBox
@onready var results_vbox = $VBoxContainer/TabContainer/SearchResultsTab/ResultsList/ResultsVBox
@onready var all_users_vbox = $VBoxContainer/TabContainer/AllUsersTab/AllUsersList/AllUsersVBox
@onready var requests_label = $VBoxContainer/TabContainer/RequestsTab/RequestsLabel
@onready var search_label = $VBoxContainer/TabContainer/SearchResultsTab/SearchLabel
@onready var all_users_label = $VBoxContainer/TabContainer/AllUsersTab/AllUsersLabel
@onready var refresh_button = $VBoxContainer/BottomButtons/RefreshButton
@onready var close_button = $VBoxContainer/BottomButtons/CloseButton

# ============ BACKEND REFERENCES ============
var cloud_auth: Node = null
var http_request: HTTPRequest = null

# ============ DATA STORAGE ============
var current_user_id: String = ""
var current_username: String = ""
var friends_list: Array = []
var all_users: Array = []
var friend_requests: Array = []
var search_results: Array = []

# ============ REQUEST TRACKING ============
var pending_requests: Dictionary = {}  # Track pending API requests

func _ready() -> void:
	# Get reference to CloudAuthSystem
	cloud_auth = CloudAuthSystem
	
	if cloud_auth == null:
		print("❌ ERROR: CloudAuthSystem not found!")
		return
	
	# Note: We don't require authentication for viewing all users during development
	# if not cloud_auth.is_authenticated():
	# 	print("❌ ERROR: Not authenticated! Please login first.")
	# 	return
	
	current_user_id = cloud_auth.get_user_id()
	current_username = cloud_auth.get_username()
	print("✓ FriendsPanel ready for user: ", current_username)
	print("✓ Current user ID: ", current_user_id)
	print("✓ CloudAuth authenticated: ", cloud_auth.is_authenticated())
	print("✓ Token present: ", cloud_auth.get_token() != "")
	print("✓ Token length: ", len(cloud_auth.get_token()) if cloud_auth.get_token() else 0)
	print("✓ Current user ID: ", current_user_id)
	print("✓ CloudAuth authenticated: ", cloud_auth.is_authenticated())
	print("✓ Token present: ", cloud_auth.get_token() != "")
	print("✓ Token length: ", len(cloud_auth.get_token()) if cloud_auth.get_token() else 0)
	
	# Connect signals
	search_button.pressed.connect(_on_search_pressed)
	search_input.text_submitted.connect(_on_search_submitted)
	refresh_button.pressed.connect(_on_refresh_pressed)
	close_button.pressed.connect(_on_close_pressed)
	
	# Create HTTP request node for API calls
	http_request = HTTPRequest.new()
	add_child(http_request)
	
	# Initial load
	refresh_ui()

func refresh_ui() -> void:
	"""Refresh all UI displays from backend"""
	print("\n=== FriendsPanel.refresh_ui() - Fetching from backend ===")
	
	# Verify connection
	if cloud_auth == null:
		print("❌ ERROR: CloudAuthSystem not found!")
		return
	
	# Note: We don't require authentication for development
	# if not cloud_auth.is_authenticated():
	# 	print("❌ ERROR: Not authenticated!")
	# 	return
	
	# Fetch friends, requests, and all users from backend
	_fetch_friends()
	_fetch_friend_requests()
	_fetch_all_users()


# ============ BACKEND API METHODS ============

## Fetch current user's friends from backend
func _fetch_friends() -> void:
	"""Fetch friends list from backend"""
	# Create a new HTTPRequest for this specific request
	var http = HTTPRequest.new()
	add_child(http)
	
	var url = "http://localhost/api/v1/friends"
	var token = cloud_auth.get_token()
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + token
	]
	
	pending_requests["friends"] = true
	print("📡 Fetching friends from backend...")
	
	var callback = func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_on_friends_fetched(result, response_code, body)
		http.queue_free()  # Clean up
	
	http.request_completed.connect(callback, CONNECT_ONE_SHOT)
	http.request(url, headers, HTTPClient.METHOD_GET)


func _on_friends_fetched(_result: int, response_code: int, body: PackedByteArray) -> void:
	"""Handle friends response"""
	var response_text = body.get_string_from_utf8()
	print("DEBUG: _on_friends_fetched - Response code: ", response_code)
	print("DEBUG: _on_friends_fetched - Response body: ", response_text)
	
	if response_code == 200:
		if response_text.is_empty():
			print("⚠️  Empty response body")
			friends_list = []
		else:
			var json = JSON.new()
			var parse_error = json.parse(response_text)
			if parse_error != OK:
				print("❌ JSON Parse error: ", parse_error)
				friends_list = []
			else:
				var parsed = json.data
				if parsed == null:
					print("❌ Parsed JSON is null")
					friends_list = []
				elif parsed is Dictionary:
					var data = parsed.get("data", [])
					print("DEBUG: data type = ", typeof(data), " value = ", data)
					if data is Array:
						friends_list = data
					else:
						print("⚠️  'data' field is not an array, got: ", typeof(data))
						friends_list = []
					print("✅ Friends fetched: ", friends_list.size(), " friends")
					for friend in friends_list:
						if friend is Dictionary:
							print("   - ", friend.get("username", "unknown"), " (", friend.get("points", 0), " pts)")
				elif parsed is Array:
					friends_list = parsed
					print("✅ Friends fetched: ", friends_list.size(), " friends")
				else:
					print("❌ Unexpected response type: ", typeof(parsed))
					friends_list = []
	else:
		print("❌ Failed to fetch friends: HTTP ", response_code)
		print("Response: ", response_text)
		friends_list = []
	
	pending_requests["friends"] = false
	_update_friends_list()


## Fetch friend requests from backend
func _fetch_friend_requests() -> void:
	"""Fetch pending friend requests from backend"""
	# Create a new HTTPRequest for this specific request
	var http = HTTPRequest.new()
	add_child(http)
	
	var url = "http://localhost/api/v1/friends/requests"
	var token = cloud_auth.get_token()
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + token
	]
	
	pending_requests["requests"] = true
	print("📡 Fetching friend requests from backend...")
	
	var callback = func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_on_requests_fetched(result, response_code, body)
		http.queue_free()  # Clean up
	
	http.request_completed.connect(callback, CONNECT_ONE_SHOT)
	http.request(url, headers, HTTPClient.METHOD_GET)


func _on_requests_fetched(_result: int, response_code: int, body: PackedByteArray) -> void:
	"""Handle friend requests response"""
	var response_text = body.get_string_from_utf8()
	print("DEBUG: _on_requests_fetched - Response code: ", response_code)
	print("DEBUG: _on_requests_fetched - Response body: ", response_text)
	
	if response_code == 200:
		if response_text.is_empty():
			print("⚠️  Empty response body")
			friend_requests = []
		else:
			var json = JSON.new()
			var parse_error = json.parse(response_text)
			if parse_error != OK:
				print("❌ JSON Parse error: ", parse_error)
				friend_requests = []
			else:
				var parsed = json.data
				if parsed == null:
					print("❌ Parsed JSON is null")
					friend_requests = []
				elif parsed is Dictionary:
					var data = parsed.get("data", [])
					print("DEBUG: data type = ", typeof(data), " value = ", data)
					if data is Array:
						friend_requests = data
					else:
						print("⚠️  'data' field is not an array, got: ", typeof(data))
						friend_requests = []
					print("✅ Friend requests fetched: ", friend_requests.size(), " requests")
				elif parsed is Array:
					friend_requests = parsed
					print("✅ Friend requests fetched: ", friend_requests.size(), " requests")
				else:
					print("❌ Unexpected response type: ", typeof(parsed))
					friend_requests = []
	else:
		print("❌ Failed to fetch friend requests: HTTP ", response_code)
		print("Response: ", response_text)
		friend_requests = []
	
	pending_requests["requests"] = false
	_update_friend_requests()


## Fetch all users from backend
func _fetch_all_users() -> void:
	"""Fetch all users from backend"""
	# Create a new HTTPRequest for this specific request
	var http = HTTPRequest.new()
	add_child(http)
	
	var url = "http://localhost/api/v1/users?limit=100"
	var token = cloud_auth.get_token()
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + token
	]
	
	pending_requests["users"] = true
	print("📡 Fetching all users from backend...")
	print("   URL: ", url)
	print("   Token present: ", token != "")
	print("   Token length: ", len(token))
	print("   Headers: ", headers)
	
	var callback = func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_on_users_fetched(result, response_code, body)
		http.queue_free()  # Clean up
	
	http.request_completed.connect(callback, CONNECT_ONE_SHOT)
	var error = http.request(url, headers, HTTPClient.METHOD_GET)
	if error != OK:
		print("   ❌ Request error: ", error)
		pending_requests["users"] = false
	else:
		print("   ✅ Request sent successfully")


func _on_users_fetched(_result: int, response_code: int, body: PackedByteArray) -> void:
	"""Handle all users response"""
	var response_text = body.get_string_from_utf8()
	print("DEBUG: _on_users_fetched - Response code: ", response_code)
	print("DEBUG: _on_users_fetched - Response body length: ", len(response_text))
	print("DEBUG: _on_users_fetched - Response body: ", response_text)
	
	
	if response_code == 200:
		if response_text.is_empty():
			print("⚠️  Empty response body from /api/v1/users")
			all_users = []
		else:
			var json = JSON.new()
			var parse_error = json.parse(response_text)
			if parse_error != OK:
				print("❌ JSON Parse error: ", parse_error)
				print("Response text: ", response_text)
				all_users = []
			else:
				var parsed = json.data
				if parsed == null:
					print("❌ Parsed JSON is null")
					all_users = []
				elif parsed is Dictionary:
					# Backend returns {"data": [...]} format
					var data = parsed.get("data", [])
					print("DEBUG: data type = ", typeof(data), " value length = ", data if data is Array else "N/A")
					if data is Array:
						all_users = data
					else:
						print("⚠️  'data' field is not an array, got: ", typeof(data))
						all_users = []
					print("✅ All users fetched: ", all_users.size(), " users")
					for user in all_users:
						if user is Dictionary:
							print("   - ", user.get("username", "unknown"), " (ID: ", user.get("id", "?"), ")")
				elif parsed is Array:
					# In case backend returns array directly
					all_users = parsed
					print("✅ All users fetched: ", all_users.size(), " users")
				else:
					print("❌ Unexpected response type: ", typeof(parsed), " - ", parsed)
					all_users = []
	else:
		print("❌ Failed to fetch users: HTTP ", response_code)
		print("Response: ", response_text)
		all_users = []
	
	pending_requests["users"] = false
	_update_all_users()


## Send friend request to backend
func _send_friend_request(currentUserName ,to_user_id: String, to_username: String) -> void:
	"""Send friend request to backend"""
	if http_request == null:
		http_request = HTTPRequest.new()
		add_child(http_request)
	
	var url = "http://localhost/api/v1/friends/request"
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + cloud_auth.get_token()
	]
	
	var request_data = {
		"recipient_id": to_user_id,
		"from_user_name": currentUserName
	}
	
	var body_str = JSON.stringify(request_data)
	print("📡 Sending friend request to ", to_username, "...")
	
	var callback = func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_on_request_sent(result, response_code, body, to_username)
	
	http_request.request_completed.connect(callback, CONNECT_ONE_SHOT)
	http_request.request(url, headers, HTTPClient.METHOD_POST, body_str)


func _on_request_sent(_result: int, response_code: int, body: PackedByteArray, to_username: String) -> void:
	"""Handle friend request send response"""
	var response_text = body.get_string_from_utf8()
	
	if response_code == 201 or response_code == 200:
		print("✅ Friend request sent to ", to_username)
		search_input.clear()
		_update_search_results([])
	else:
		var error_msg = "HTTP " + str(response_code)
		if response_text:
			var json = JSON.new()
			json.parse(response_text)
			var parsed = json.data
			error_msg = parsed.get("error", error_msg) if parsed else response_text
		print("❌ Failed to send friend request: ", error_msg)


## Remove friend from backend
func _remove_friend_from_backend(friend_id: String, friend_username: String) -> void:
	"""Remove friend via backend API"""
	if http_request == null:
		http_request = HTTPRequest.new()
		add_child(http_request)
	
	var url = "http://localhost/api/v1/friends/" + friend_id
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + cloud_auth.get_token()
	]
	
	print("📡 Removing friend: ", friend_username)
	
	var callback = func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_on_friend_removed(result, response_code, body, friend_username)
	
	http_request.request_completed.connect(callback, CONNECT_ONE_SHOT)
	http_request.request(url, headers, HTTPClient.METHOD_DELETE)


func _on_friend_removed(_result: int, response_code: int, _body: PackedByteArray, friend_username: String) -> void:
	"""Handle friend removal response"""
	if response_code == 200:
		print("✅ Friend removed: ", friend_username)
		_fetch_friends()  # Refresh friends list
	else:
		print("❌ Failed to remove friend: HTTP ", response_code)


## Accept friend request on backend
func _accept_friend_request_on_backend(request_id: String, from_username: String) -> void:
	"""Accept friend request via backend"""
	if http_request == null:
		http_request = HTTPRequest.new()
		add_child(http_request)
	
	var url = "http://localhost/api/v1/friends/request/" + request_id + "/accept"
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + cloud_auth.get_token()
	]
	
	print("📡 Accepting friend request from ", from_username)
	
	var callback = func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_on_request_accepted(result, response_code, body, from_username)
	
	http_request.request_completed.connect(callback, CONNECT_ONE_SHOT)
	http_request.request(url, headers, HTTPClient.METHOD_POST)


func _on_request_accepted(_result: int, response_code: int, _body: PackedByteArray, from_username: String) -> void:
	"""Handle friend request accept response"""
	if response_code == 200:
		print("✅ Friend request from ", from_username, " accepted!")
		refresh_ui()  # Refresh all data
	else:
		print("❌ Failed to accept friend request: HTTP ", response_code)


## Decline friend request on backend
func _decline_friend_request_on_backend(request_id: String, from_username: String) -> void:
	"""Decline friend request via backend"""
	if http_request == null:
		http_request = HTTPRequest.new()
		add_child(http_request)
	
	var url = "http://localhost/api/v1/friends/request/" + request_id + "/decline"
	var headers = [
		"Content-Type: application/json",
		"Authorization: Bearer " + cloud_auth.get_token()
	]
	
	print("📡 Declining friend request from ", from_username)
	
	var callback = func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_on_request_declined(result, response_code, body, from_username)
	
	http_request.request_completed.connect(callback, CONNECT_ONE_SHOT)
	http_request.request(url, headers, HTTPClient.METHOD_POST)


func _on_request_declined(_result: int, response_code: int, _body: PackedByteArray, from_username: String) -> void:
	"""Handle friend request decline response"""
	if response_code == 200:
		print("✅ Friend request from ", from_username, " declined!")
		_fetch_friend_requests()  # Refresh requests
	else:
		print("❌ Failed to decline friend request: HTTP ", response_code)


func _update_friends_list() -> void:
	"""Update the friends list display with backend data"""
	# Clear existing items
	for child in friends_vbox.get_children():
		child.queue_free()
	
	if friends_list.is_empty():
		var label = Label.new()
		label.text = "No friends yet. Search and add friends!"
		label.add_theme_color_override("font_color", Color.GRAY)
		friends_vbox.add_child(label)
		print("ℹ️ No friends found")
		return
	
	for friend in friends_list:
		var item = _create_friend_item(friend)
		friends_vbox.add_child(item)
	
	print("✓ Updated friends list: ", friends_list.size(), " friends")

func _create_friend_item(friend: Dictionary) -> PanelContainer:
	"""Create a friend display item from backend data"""
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 60)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.15, 1)
	style.border_color = Color(0.3, 0.3, 0.3, 1)
	style.border_width_left = 1
	style.border_width_top = 1
	style.border_width_right = 1
	style.border_width_bottom = 1
	panel.add_theme_stylebox_override("panel", style)
	
	# make whole panel clickable by listening for gui_input
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.connect("gui_input", Callable(self, "_on_friend_item_gui_input").bind(friend))
	
	var hbox = HBoxContainer.new()
	hbox.add_theme_constant_override("separation", 10)
	panel.add_child(hbox)
	
	# Username
	var username_label = Label.new()
	username_label.text = "👤 " + friend.get("username", "unknown")
	username_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(username_label)
	
	# Points
	var points_label = Label.new()
	points_label.text = "⭐ " + str(friend.get("points", 0))
	hbox.add_child(points_label)
	
	# Sessions
	var sessions_label = Label.new()
	sessions_label.text = "📚 " + str(friend.get("sessions", 0))
	hbox.add_child(sessions_label)
	
	# Chat button
	var chat_btn = Button.new()
	chat_btn.text = "💬"
	chat_btn.custom_minimum_size = Vector2(40, 0)
	var friend_id = friend.get("id", "")
	var friend_username = friend.get("username", "")
	chat_btn.pressed.connect(_on_chat_friend.bindv([friend]))
	hbox.add_child(chat_btn)
	
	# Remove button
	var remove_btn = Button.new()
	remove_btn.text = "✗"
	remove_btn.custom_minimum_size = Vector2(40, 0)
	remove_btn.pressed.connect(_on_remove_friend.bindv([friend_id, friend_username]))
	hbox.add_child(remove_btn)
	
	return panel

func _on_friend_item_gui_input(friend: Dictionary, event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		print("Friend item clicked: ", friend.get("username", ""))
		emit_signal("friend_selected", friend)

func _on_chat_friend(friend: Dictionary) -> void:
	"""Handle chat button click for a friend"""
	print("💬 Chat button clicked for friend: ", friend.get("username", ""))
	# Emit signal to open private chat with this friend
	emit_signal("friend_selected", friend)
	# Close the friends panel
	#if get_parent():
		#if get_parent().has_method("hide"):
			#get_parent().hide()
		#elif get_parent().has_method("queue_free"):
			#pass  # Don't delete, just let it be

func _update_friend_requests() -> void:
	"""Update friend requests display with backend data"""
	# Clear existing items
	for child in requests_vbox.get_children():
		child.queue_free()
	
	requests_label.text = "Friend Requests (" + str(friend_requests.size()) + ")"
	
	if friend_requests.is_empty():
		var label = Label.new()
		label.text = "No pending requests"
		label.add_theme_color_override("font_color", Color.GRAY)
		requests_vbox.add_child(label)
		return
	
	for request in friend_requests:
		var from_user_data = request.get("from_user", {})
		var from_username = from_user_data.get("username", "unknown")
		var from_points = from_user_data.get("points", 0)
		var request_id = request.get("id", "")
		
		var panel = PanelContainer.new()
		panel.custom_minimum_size = Vector2(0, 70)
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.2, 0.15, 0.1, 1)
		style.border_color = Color(0.5, 0.4, 0.2, 1)
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		panel.add_theme_stylebox_override("panel", style)
		
		var vbox = VBoxContainer.new()
		panel.add_child(vbox)
		
		# Info
		var info_label = Label.new()
		info_label.text = from_username + " (" + str(from_points) + " points)"
		vbox.add_child(info_label)
		
		# Buttons
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 5)
		vbox.add_child(hbox)
		
		var accept_btn = Button.new()
		accept_btn.text = "✓ Accept"
		accept_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		accept_btn.pressed.connect(_on_accept_request.bindv([request_id, from_username]))
		hbox.add_child(accept_btn)
		
		var decline_btn = Button.new()
		decline_btn.text = "✗ Decline"
		decline_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		decline_btn.pressed.connect(_on_decline_request.bindv([request_id, from_username]))
		hbox.add_child(decline_btn)
		
		requests_vbox.add_child(panel)

func _update_search_results(results: Array) -> void:
	"""Update search results display"""
	# Clear existing items
	for child in results_vbox.get_children():
		child.queue_free()
	
	search_label.text = "Search Results (" + str(results.size()) + ")"
	
	if results.is_empty():
		var label = Label.new()
		label.text = "No users found"
		label.add_theme_color_override("font_color", Color.GRAY)
		results_vbox.add_child(label)
		return
	
	for user in results:
		var panel = PanelContainer.new()
		panel.custom_minimum_size = Vector2(0, 60)
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.1, 0.15, 0.2, 1)
		style.border_color = Color(0.2, 0.4, 0.5, 1)
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		panel.add_theme_stylebox_override("panel", style)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		panel.add_child(hbox)
		
		# Username
		var username_label = Label.new()
		username_label.text = "👤 " + user.get("username", "unknown")
		username_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(username_label)
		
		# Points
		var points_label = Label.new()
		points_label.text = "⭐ " + str(user.get("points", 0))
		hbox.add_child(points_label)
		
		# Chat button
		var chat_btn = Button.new()
		chat_btn.text = "💬"
		chat_btn.custom_minimum_size = Vector2(40, 0)
		chat_btn.pressed.connect(_on_chat_user.bindv([user]))
		hbox.add_child(chat_btn)
		
		# Add button
		var add_btn = Button.new()
		add_btn.text = "➕ Add"
		add_btn.custom_minimum_size = Vector2(60, 0)
		var user_id = user.get("id", "")
		var username = user.get("username", "")
		add_btn.pressed.connect(_on_send_request.bindv([user_id, username]))
		hbox.add_child(add_btn)
		
		results_vbox.add_child(panel)
	
	# Switch to search results tab
	tab_container.current_tab = 2

func _on_search_pressed() -> void:
	"""Handle search button press"""
	_on_search_submitted(search_input.text)

func _on_search_submitted(query: String) -> void:
	"""Handle search submission - search in fetched all_users"""
	if query.is_empty():
		print("Please enter a search query")
		return
	
	# Search in all_users array locally (already fetched from backend)
	var results = []
	var query_lower = query.to_lower()
	
	for user in all_users:
		var username = user.get("username", "").to_lower()
		if username.contains(query_lower) and user.get("id", "") != current_user_id:
			results.append(user)
	
	_update_search_results(results)
	print("Found ", results.size(), " users matching '", query, "'")

func _on_send_request(to_user_id: String, to_username: String) -> void:
	"""Send friend request"""
	if to_user_id == current_user_id:
		print("❌ ERROR: Cannot add yourself!")
		return
	
	# Check if already friends
	for friend in friends_list:
		if friend.get("id", "") == to_user_id:
			print("⚠️ Already friends with ", to_username)
			search_input.clear()
			return
	
	_send_friend_request(current_username, to_user_id, to_username)

func _on_chat_user(user: Dictionary) -> void:
	"""Handle chat button click for a user"""
	print("💬 Chat button clicked for user: ", user.get("username", ""))
	# Emit signal to open private chat with this user
	emit_signal("friend_selected", user)
	# Hide the friends panel
	hide()

func _on_remove_friend(friend_id: String, friend_username: String) -> void:
	"""Remove a friend"""
	_remove_friend_from_backend(friend_id, friend_username)

func _on_accept_request(request_id: String, from_username: String) -> void:
	"""Accept a friend request"""
	_accept_friend_request_on_backend(request_id, from_username)

func _on_decline_request(request_id: String, from_username: String) -> void:
	"""Decline a friend request"""
	_decline_friend_request_on_backend(request_id, from_username)

func _on_refresh_pressed() -> void:
	"""Refresh all displays"""
	refresh_ui()
	print("✓ Friends list refreshed")

func _update_all_users() -> void:
	"""Update the browse all users display"""
	print("\n=== _update_all_users() ===")
	print("DEBUG: all_users.size() = ", all_users.size())
	print("DEBUG: current_user_id = ", current_user_id)
	print("DEBUG: friends_list.size() = ", friends_list.size())
	
	# Clear existing items
	for child in all_users_vbox.get_children():
		child.queue_free()
	
	# Filter out self and current friends
	var user_list = []
	var friend_ids = []
	
	for friend in friends_list:
		friend_ids.append(friend.get("id", ""))
	
	print("DEBUG: friend_ids = ", friend_ids)
	
	for user in all_users:
		var user_id = user.get("id", "")
		var username = user.get("username", "")
		
		print("DEBUG: Checking user - ID: ", user_id, ", Username: ", username)
		print("  Is self? ", user_id == current_user_id)
		print("  Is friend? ", user_id in friend_ids)
		
		# Skip self and current friends
		if user_id != current_user_id and user_id not in friend_ids:
			user_list.append(user)
			print("  ✓ Added to list")
		else:
			print("  ✗ Filtered out")
	
	# Sort by points descending
	user_list.sort_custom(func(a, b): return a.get("points", 0) > b.get("points", 0))
	
	all_users_label.text = "All Users (" + str(user_list.size()) + ")"
	print("DEBUG: user_list.size() after filtering = ", user_list.size())
	
	if user_list.is_empty():
		var label = Label.new()
		label.text = "No other users available"
		label.add_theme_color_override("font_color", Color.GRAY)
		all_users_vbox.add_child(label)
		print("⚠️ No users to display after filtering")
		return
	
	for user in user_list:
		var panel = PanelContainer.new()
		panel.custom_minimum_size = Vector2(0, 60)
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.1, 0.15, 0.2, 1)
		style.border_color = Color(0.2, 0.4, 0.5, 1)
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		panel.add_theme_stylebox_override("panel", style)
		
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 10)
		panel.add_child(hbox)
		
		# Username
		var username_label = Label.new()
		username_label.text = "👤 " + user.get("username", "unknown")
		username_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(username_label)
		
		# Points
		var points_label = Label.new()
		points_label.text = "⭐ " + str(user.get("points", 0))
		hbox.add_child(points_label)
		
		# Chat button
		var chat_btn = Button.new()
		chat_btn.text = "💬"
		chat_btn.custom_minimum_size = Vector2(40, 0)
		chat_btn.pressed.connect(_on_chat_user.bindv([user]))
		hbox.add_child(chat_btn)
		
		# Add button
		var add_btn = Button.new()
		add_btn.text = "➕ Add"
		add_btn.custom_minimum_size = Vector2(60, 0)
		var user_id = user.get("id", "")
		var username = user.get("username", "")
		add_btn.pressed.connect(_on_send_request.bindv([user_id, username]))
		hbox.add_child(add_btn)
		
		all_users_vbox.add_child(panel)
	
	print("✓ Updated all users list: ", user_list.size(), " users")
	print("===========================\n")

func _on_close_pressed() -> void:
	"""Close the friends panel"""
	hide()
