extends Control

# UI references
@onready var friends_panel = $FriendsPanel
@onready var friends_list = $FriendsPanel/VBoxContainer/FriendsList
@onready var search_input = $FriendsPanel/VBoxContainer/SearchInput
@onready var add_button = $FriendsPanel/VBoxContainer/AddButton
@onready var friend_requests_label = $FriendsPanel/VBoxContainer/RequestsLabel
@onready var requests_list = $FriendsPanel/VBoxContainer/RequestsList

var user_system: Node = null
var current_user = ""
var friend_item_scene = preload("res://FriendItem.tscn")

func _ready() -> void:
	user_system = get_node_or_null("/root/UserSystem")
	
	current_user = user_system.get_current_user()
	
	# Connect signals
	add_button.pressed.connect(_on_add_friend_pressed)
	search_input.text_submitted.connect(_on_search_submitted)
	
	# Initial setup
	refresh_ui()

func refresh_ui() -> void:
	"""Refresh the friends list display"""
	_update_friends_list()
	_update_friend_requests()

func _update_friends_list() -> void:
	"""Update the displayed friends list"""
	# Clear existing items
	for child in friends_list.get_children():
		child.queue_free()
	
	var friends = user_system.get_friends_with_stats(current_user)
	
	if friends.is_empty():
		var label = Label.new()
		label.text = "No friends yet. Search and add friends!"
		friends_list.add_child(label)
		return
	
	for friend in friends:
		var item = friend_item_scene.instantiate()
		item.setup(friend["username"], friend["total_points"], friend["total_sessions"])
		item.remove_requested.connect(_on_remove_friend.bindv([friend["username"]]))
		friends_list.add_child(item)
	
	print("✓ Updated friends list: ", friends.size(), " friends")

func _update_friend_requests() -> void:
	"""Update the friend requests display"""
	# Clear existing items
	for child in requests_list.get_children():
		child.queue_free()
	
	var requests = user_system.get_friend_requests(current_user)
	
	friend_requests_label.text = "Friend Requests (" + str(requests.size()) + ")"
	
	if requests.is_empty():
		var label = Label.new()
		label.text = "No pending requests"
		requests_list.add_child(label)
		return
	
	for from_user in requests:
		var stats = user_system.get_user_stats(from_user)
		var hbox = HBoxContainer.new()
		
		# Username and stats
		var info_label = Label.new()
		info_label.text = from_user + " (" + str(stats["total_points"]) + " points)"
		hbox.add_child(info_label)
		
		# Accept button
		var accept_btn = Button.new()
		accept_btn.text = "✓ Accept"
		accept_btn.pressed.connect(_on_accept_request.bindv([from_user]))
		hbox.add_child(accept_btn)
		
		# Decline button
		var decline_btn = Button.new()
		decline_btn.text = "✗ Decline"
		decline_btn.pressed.connect(_on_decline_request.bindv([from_user]))
		hbox.add_child(decline_btn)
		
		requests_list.add_child(hbox)

func _on_search_submitted(new_text: String) -> void:
	"""Handle search input submission"""
	if new_text.is_empty():
		return
	
	var results = user_system.search_users(new_text)
	
	# Clear existing items
	for child in friends_list.get_children():
		child.queue_free()
	
	if results.is_empty():
		var label = Label.new()
		label.text = "No users found"
		friends_list.add_child(label)
		return
	
	for user in results:
		var hbox = HBoxContainer.new()
		
		# Username and stats
		var info_label = Label.new()
		info_label.text = user["username"] + " (" + str(user["points"]) + " points)"
		hbox.add_child(info_label)
		
		# Send request button
		var send_btn = Button.new()
		send_btn.text = "➕ Add"
		send_btn.pressed.connect(_on_send_request.bindv([user["username"]]))
		hbox.add_child(send_btn)
		
		friends_list.add_child(hbox)
	
	print("Found ", results.size(), " users matching '", new_text, "'")

func _on_add_friend_pressed() -> void:
	"""Handle add friend button"""
	if search_input.text.is_empty():
		print("Please enter a username to search")
		return
	
	_on_search_submitted(search_input.text)

func _on_send_request(to_user: String) -> void:
	"""Send friend request to a user"""
	if user_system.send_friend_request(current_user, to_user):
		print("✓ Friend request sent!")
		search_input.clear()
		refresh_ui()

func _on_remove_friend(friend_username: String) -> void:
	"""Remove a friend"""
	if user_system.remove_friend(current_user, friend_username):
		refresh_ui()

func _on_accept_request(from_user: String) -> void:
	"""Accept a friend request"""
	if user_system.accept_friend_request(current_user, from_user):
		refresh_ui()

func _on_decline_request(from_user: String) -> void:
	"""Decline a friend request"""
	if user_system.decline_friend_request(current_user, from_user):
		refresh_ui()
