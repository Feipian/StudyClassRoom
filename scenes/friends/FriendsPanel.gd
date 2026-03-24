extends PanelContainer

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

var user_system: Node = null
var current_user = ""

func _ready() -> void:
	user_system = get_node_or_null("/root/UserSystem")
	if user_system == null:
		print("ERROR: UserSystem not found!")
		return
	
	current_user = user_system.get_current_user()
	print("✓ FriendsPanel ready for user: ", current_user)
	
	# Connect signals
	search_button.pressed.connect(_on_search_pressed)
	search_input.text_submitted.connect(_on_search_submitted)
	refresh_button.pressed.connect(_on_refresh_pressed)
	close_button.pressed.connect(_on_close_pressed)
	
	# Initial load
	refresh_ui()

func refresh_ui() -> void:
	"""Refresh all UI displays"""
	print("\n=== FriendsPanel.refresh_ui() ===")
	
	# Make sure we have UserSystem
	if user_system == null:
		user_system = get_node_or_null("/root/UserSystem")
		if user_system == null:
			print("ERROR: UserSystem not found!")
			return
	
	# Reload data from file
	user_system.load_all_users()
	print("DEBUG: UserSystem users after load: ", user_system.users.size())
	print("DEBUG: User keys: ", user_system.users.keys())
	
	_update_friends_list()
	_update_friend_requests()
	_update_all_users()

func _update_friends_list() -> void:
	"""Update the friends list display"""
	# Clear existing items
	for child in friends_vbox.get_children():
		child.queue_free()
	
	var friends = user_system.get_friends_with_stats(current_user)
	
	if friends.is_empty():
		var label = Label.new()
		label.text = "No friends yet. Search and add friends!"
		label.add_theme_color_override("font_color", Color.GRAY)
		friends_vbox.add_child(label)
		return
	
	for friend in friends:
		var item = _create_friend_item(friend)
		friends_vbox.add_child(item)
	
	print("✓ Updated friends list: ", friends.size(), " friends")

func _create_friend_item(friend: Dictionary) -> PanelContainer:
	"""Create a friend display item"""
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 60)
	
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.15, 1)
	style.border_color = Color(0.3, 0.3, 0.3, 1)
	style.set_border_enabled_all(true)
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
	username_label.text = "👤 " + friend["username"]
	username_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hbox.add_child(username_label)
	
	# Points
	var points_label = Label.new()
	points_label.text = "⭐ " + str(friend["total_points"])
	hbox.add_child(points_label)
	
	# Sessions
	var sessions_label = Label.new()
	sessions_label.text = "📚 " + str(friend["total_sessions"])
	hbox.add_child(sessions_label)
	
	# Message button (NEW - for private chat)
	var message_btn = Button.new()
	message_btn.text = "💬"
	message_btn.custom_minimum_size = Vector2(40, 0)
	message_btn.pressed.connect(_on_message_friend.bindv([friend]))
	hbox.add_child(message_btn)
	
	# Remove button
	var remove_btn = Button.new()
	remove_btn.text = "✗"
	remove_btn.custom_minimum_size = Vector2(40, 0)
	remove_btn.pressed.connect(_on_remove_friend.bindv([friend["username"]]))
	hbox.add_child(remove_btn)
	
	return panel

func _update_friend_requests() -> void:
	"""Update friend requests display"""
	# Clear existing items
	for child in requests_vbox.get_children():
		child.queue_free()
	
	var requests = user_system.get_friend_requests(current_user)
	
	requests_label.text = "Friend Requests (" + str(requests.size()) + ")"
	
	if requests.is_empty():
		var label = Label.new()
		label.text = "No pending requests"
		label.add_theme_color_override("font_color", Color.GRAY)
		requests_vbox.add_child(label)
		return
	
	for from_user in requests:
		var stats = user_system.get_user_stats(from_user)
		var panel = PanelContainer.new()
		panel.custom_minimum_size = Vector2(0, 70)
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.2, 0.15, 0.1, 1)
		style.border_color = Color(0.5, 0.4, 0.2, 1)
		style.set_border_enabled_all(true)
		style.border_width_left = 1
		style.border_width_top = 1
		style.border_width_right = 1
		style.border_width_bottom = 1
		panel.add_theme_stylebox_override("panel", style)
		
		var vbox = VBoxContainer.new()
		panel.add_child(vbox)
		
		# Info
		var info_label = Label.new()
		info_label.text = from_user + " (" + str(stats["total_points"]) + " points)"
		vbox.add_child(info_label)
		
		# Buttons
		var hbox = HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 5)
		vbox.add_child(hbox)
		
		var accept_btn = Button.new()
		accept_btn.text = "✓ Accept"
		accept_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		accept_btn.pressed.connect(_on_accept_request.bindv([from_user]))
		hbox.add_child(accept_btn)
		
		var decline_btn = Button.new()
		decline_btn.text = "✗ Decline"
		decline_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		decline_btn.pressed.connect(_on_decline_request.bindv([from_user]))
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
		style.set_border_enabled_all(true)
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
		username_label.text = "👤 " + user["username"]
		username_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(username_label)
		
		# Points
		var points_label = Label.new()
		points_label.text = "⭐ " + str(user["points"])
		hbox.add_child(points_label)
		
		# Add button
		var add_btn = Button.new()
		add_btn.text = "➕ Add"
		add_btn.custom_minimum_size = Vector2(60, 0)
		add_btn.pressed.connect(_on_send_request.bindv([user["username"]]))
		hbox.add_child(add_btn)
		
		results_vbox.add_child(panel)
	
	# Switch to search results tab
	tab_container.current_tab = 2

func _on_search_pressed() -> void:
	"""Handle search button press"""
	_on_search_submitted(search_input.text)

func _on_search_submitted(query: String) -> void:
	"""Handle search submission"""
	if query.is_empty():
		print("Please enter a search query")
		return
	
	var results = user_system.search_users(query)
	_update_search_results(results)
	print("Found ", results.size(), " users matching '", query, "'")

func _on_send_request(to_user: String) -> void:
	"""Send friend request"""
	if to_user == current_user:
		print("ERROR: Cannot add yourself!")
		return
	
	# Check if already friends
	if user_system.are_friends(current_user, to_user):
		print("Already friends with ", to_user)
		search_input.clear()
		return
	
	if user_system.send_friend_request(current_user, to_user):
		print("✓ Friend request sent to ", to_user)
		search_input.clear()
		_update_search_results([])
		tab_container.current_tab = 1  # Switch to requests tab

func _on_remove_friend(friend_username: String) -> void:
	"""Remove a friend"""
	if user_system.remove_friend(current_user, friend_username):
		_update_friends_list()

func _on_accept_request(from_user: String) -> void:
	"""Accept a friend request"""
	if user_system.accept_friend_request(current_user, from_user):
		refresh_ui()
		print("✓ Accepted friend request from ", from_user)

func _on_decline_request(from_user: String) -> void:
	"""Decline a friend request"""
	if user_system.decline_friend_request(current_user, from_user):
		_update_friend_requests()
		print("✓ Declined friend request from ", from_user)

#func _on_message_friend(friend: Dictionary) -> void:
	#"""Open chat with a friend"""
	#var friend_username = friend.get("username", "Unknown")
	#var friend_user_id = friend.get("user_id", "")
	#
	#print("💬 Opening chat with friend: ", friend_username)
	#
	## Find or create PrivateChatPanel
	#var chat_panel = get_tree().root.find_child("PrivateChatPanel", true, false)
	#var chat
	#if not chat_panel:
		#print("⚠️ PrivateChatPanel not found in scene!")
		## Could instantiate it here if needed
		#return
	#
	## Make sure it's visible
	#chat_panel.show()
	#
	## Load the friend's conversation
	#var private_chat_system = get_tree().root.find_child("PrivateChatSystem", true, false)
	#if private_chat_system:
		#print("🔄 Loading messages with: ", friend_username)
		#private_chat_system.load_messages(friend_user_id)
		#
		## Store current selected user for UI purposes
		#if chat_panel.has_method("set_current_user"):
			#chat_panel.set_current_user(friend)

func _on_message_friend(friend: Dictionary) -> void:
	var friend_username = friend.get("username", "Unknown")
	var friend_user_id = friend.get("user_id", "")
	
	# 1. Find the systems
	var chat_panel = get_tree().root.find_child("PrivateChatPanel", true, false)
	var chat_system = get_tree().root.find_child("PrivateChatSystem", true, false)
	
	if not chat_panel or not chat_system:
		print("⚠️ Chat components missing!")
		return

	# 2. Tell the system to STOP listening to the previous friend 
	# and START listening to the new one (Redis Pub/Sub)
	chat_system.switch_conversation(friend_user_id)
	
	# 3. Update the UI
	chat_panel.show()
	if chat_panel.has_method("set_current_chat_partner"):
		chat_panel.set_current_chat_partner(friend_username)

func _on_refresh_pressed() -> void:
	"""Refresh all displays"""
	refresh_ui()
	print("✓ Friends list refreshed")

func _update_all_users() -> void:
	"""Update the browse all users display"""
	# Clear existing items
	for child in all_users_vbox.get_children():
		child.queue_free()
	
	# Get all users from UserSystem (don't reload, already loaded in refresh_ui)
	var all_users = user_system.get_all_users()
	print("DEBUG: get_all_users returned: ", all_users.size(), " users")
	print("DEBUG: All users keys: ", all_users.keys())
	
	var user_list = []
	
	# Convert to array and filter out self and current friends
	var current_friends = user_system.get_friends(current_user)
	print("DEBUG: Current user: ", current_user)
	print("DEBUG: Current friends: ", current_friends)
	
	for username in all_users.keys():
		if username != current_user and username not in current_friends:
			var user_data = all_users[username]
			user_list.append({
				"username": username,
				"points": user_data.get("points", 0),
				"sessions": user_data.get("sessions", 0)
			})
	
	print("DEBUG: User list after filtering: ", user_list.size(), " users")
	
	# Sort by points descending
	user_list.sort_custom(func(a, b): return a["points"] > b["points"])
	
	all_users_label.text = "All Users (" + str(user_list.size()) + ")"
	
	if user_list.is_empty():
		var label = Label.new()
		label.text = "No other users available"
		label.add_theme_color_override("font_color", Color.GRAY)
		all_users_vbox.add_child(label)
		print("DEBUG: No users to display")
		return
	
	for user in user_list:
		var panel = PanelContainer.new()
		panel.custom_minimum_size = Vector2(0, 60)
		
		var style = StyleBoxFlat.new()
		style.bg_color = Color(0.1, 0.15, 0.2, 1)
		style.border_color = Color(0.2, 0.4, 0.5, 1)
		style.set_border_enabled_all(true)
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
		username_label.text = "👤 " + user["username"]
		username_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hbox.add_child(username_label)
		
		# Points
		var points_label = Label.new()
		points_label.text = "⭐ " + str(user["points"])
		hbox.add_child(points_label)
		
		# Add button
		var add_btn = Button.new()
		add_btn.text = "➕ Add"
		add_btn.custom_minimum_size = Vector2(60, 0)
		add_btn.pressed.connect(_on_send_request.bindv([user["username"]]))
		hbox.add_child(add_btn)
		
		all_users_vbox.add_child(panel)
	
	print("✓ Updated all users list: ", user_list.size(), " users")

func _on_close_pressed() -> void:
	"""Close the friends panel"""
	hide()
