extends CanvasLayer
# Handles chat UI display and interaction

@onready var chat_input: LineEdit = %ChatInput
@onready var send_button: Button = %SendButton
@onready var chat_messages: VBoxContainer = %ChatMessages
@onready var chat_log: ScrollContainer = %ChatLog
@onready var chat_panel: PanelContainer = %ChatPanel
@onready var chat_toggle_button: Button = %ChatToggleButton
@onready var friend_toggle_button: Button = %FriendToggleButton  # new button reference
var private_chat_panel: PanelContainer = null  # instantiated at runtime like FriendsPanel
var private_chat_toggle_button: Button = null
var private_chat_panel_container: CenterContainer = null

var chat_manager: Node
var chat_visible: bool = true
var friends_panel: PanelContainer = null
var friends_visible: bool = false
var private_chat_panel_active: bool = false  # Track if private chat panel is open (blocks player input)

func _ready() -> void:
	print("=== ChatUI _ready() ===")
	
	# Verify UI elements exist
	print("chat_input: ", chat_input)
	print("send_button: ", send_button)
	print("chat_messages: ", chat_messages)
	print("chat_log: ", chat_log)
	print("chat_panel: ", chat_panel)
	print("chat_toggle_button: ", chat_toggle_button)
	print("friend_toggle_button: ", friend_toggle_button)
	print("private_chat_panel (from scene): ", private_chat_panel)
	
	# DEBUG: Compare ChatPanel (visible white box) vs PrivateChatPanel
	if chat_panel:
		print("=== ChatPanel DEBUG ===")
		print("  size=", chat_panel.size, " pos=", chat_panel.position)
		print("  visible=", chat_panel.visible)
		print("  get_rect()=", chat_panel.get_rect())
		print("  anchors=", chat_panel.anchor_left, ",", chat_panel.anchor_top, ",", chat_panel.anchor_right, ",", chat_panel.anchor_bottom)
		print("  modulate=", chat_panel.modulate, " self_modulate=", chat_panel.self_modulate)
		print("  mouse_filter=", chat_panel.mouse_filter)
	
	# Find private chat nodes using direct paths
	private_chat_toggle_button = get_node_or_null("PrivateChatToggleButton")
	print("private_chat_toggle_button: ", private_chat_toggle_button)
	print("private_chat_panel_container: ", private_chat_panel_container)

	# fallback in case the % shortcut failed (scene may have been edited)
	if not friend_toggle_button:
		friend_toggle_button = get_node_or_null("/root/StudyScene/CanvasLayer/FriendToggleButton")
		print("fallback found friend_toggle_button: ", friend_toggle_button)
	
	# Connect toggle buttons
	if chat_toggle_button and not chat_toggle_button.pressed.is_connected(_on_chat_toggle_pressed):
		chat_toggle_button.pressed.connect(_on_chat_toggle_pressed)
		print("✓ Connected chat toggle button")
	if friend_toggle_button and not friend_toggle_button.pressed.is_connected(_on_friend_toggle_pressed):
		friend_toggle_button.pressed.connect(_on_friend_toggle_pressed)
		print("✓ Connected friend toggle button")
	if private_chat_toggle_button and not private_chat_toggle_button.pressed.is_connected(_on_private_chat_toggle_pressed):
		private_chat_toggle_button.pressed.connect(_on_private_chat_toggle_pressed)
		print("✓ Connected private chat toggle button")
	
	# Connect PrivateChatPanel close signal - done inside _load_private_chat_panel()

	# Find or create ChatManager from scene
	chat_manager = get_tree().root.get_node_or_null("ChatManager")
	print("Initial ChatManager search: ", chat_manager)
	
	if not chat_manager:
		print("ChatManager not found at root, creating...")
		# Try loading from res://core/ChatManager.tscn first
		var chat_manager_scene = load("res://core/ChatManager.tscn")
		if chat_manager_scene:
			print("✓ ChatManager.tscn loaded, instantiating...")
			chat_manager = chat_manager_scene.instantiate()
			if chat_manager:
				chat_manager.name = "ChatManager"
				get_tree().root.add_child(chat_manager)
				await get_tree().process_frame  # Wait one frame for _ready()
				print("✓ ChatManager created from tscn and added to root")
			else:
				print("❌ ERROR: ChatManager.tscn.instantiate() failed")
		else:
			print("❌ ERROR: ChatManager.tscn not found at res://core/ChatManager.tscn")
		
		# If still null, try fallback
		if not chat_manager:
			print("Trying fallback: manual ChatManager creation...")
			var manual = Node.new()
			var script = load("res://scenes/chat/ChatManager.gd")
			if script:
				manual.set_script(script)
				manual.name = "ChatManager"
				get_tree().root.add_child(manual)
				chat_manager = manual
				await get_tree().process_frame  # Wait for _ready()
				print("✓ ChatManager created manually and added to root")
			else:
				print("❌ ERROR: ChatManager.gd script not found at res://scenes/chat/ChatManager.gd")
	else:
		print("✓ Found existing ChatManager at root")

	# Connect chat signals (now ChatManager script is properly loaded)
	if chat_manager and chat_manager.has_signal("message_received"):
		if not chat_manager.message_received.is_connected(_on_message_received):
			chat_manager.message_received.connect(_on_message_received)
			print("✓ Connected to chat_manager.message_received")
	else:
		print("❌ ERROR: ChatManager does not have 'message_received' signal!")

	# Connect input signals
	if send_button and not send_button.pressed.is_connected(_on_send_pressed):
		send_button.pressed.connect(_on_send_pressed)
		print("✓ Connected send button")
	
	if chat_input and not chat_input.text_submitted.is_connected(_on_input_submitted):
		chat_input.text_submitted.connect(_on_input_submitted)
		print("✓ Connected chat input")

	# Display chat history
	if chat_manager:
		print("Loading chat history...")
		var history = chat_manager.get_history()
		print("History size: ", history.size())
		for msg in history:
			_display_message(msg["id"], msg["name"], msg["text"])

	# After chat_manager created, load friends panel (always run)
	_load_friends_panel()
	_load_private_chat_panel()
	
	print("=== ChatUI ready complete ===")

func _load_friends_panel() -> void:
	# Instantiate the FriendsPanel scene and hide by default
	var tried_paths = ["res://FriendsPanel.tscn", "res://scenes/friends/FriendsPanel.tscn", "res://StudyScene/FriendsPanel.tscn"]
	var panel_scene = null
	for p in tried_paths:
		panel_scene = load(p)
		print("_load_friends_panel: tried path=", p, " -> type=", typeof(panel_scene))
		if panel_scene:
			break
	print("_load_friends_panel: selected panel_scene =", panel_scene)
	
	if panel_scene is PackedScene:
		friends_panel = panel_scene.instantiate() as PanelContainer
		if friends_panel:
			friends_panel.visible = false
			friends_panel.custom_minimum_size = Vector2(400, 600) # ensure reasonable size
			# give it a reasonable position/size on the canvas
			friends_panel.position = Vector2(100, 60)
			# ensure it draws above everything else
			friends_panel.z_index = 200
			# add to the same parent as chat_panel (CanvasLayer)
			var parent_node: Node = null
			if chat_panel and chat_panel.get_parent():
				parent_node = chat_panel.get_parent()
			else:
				parent_node = self
			parent_node.add_child(friends_panel)
			print("✓ FriendsPanel instantiated under", parent_node, " (name=", friends_panel.name, ")")

			# DEBUG: Force visible and position on screen so we can confirm it appears
			var vs = get_viewport().get_visible_rect().size
			var panel_w = friends_panel.custom_minimum_size.x
			friends_panel.position = Vector2(max(20, vs.x - panel_w - 20), 60)
			friends_panel.visible = true
			friends_panel.z_index = 201  # ensure it's on top
			print("⚠️ Debug: friends_panel forced visible at position", friends_panel.position)

			# connect selection signal for chatting
			if friends_panel.has_signal("friend_selected"):
				friends_panel.friend_selected.connect(_on_friend_selected)
				print("✓ Connected friends_panel.friend_selected")
			else:
				print("⚠️ FriendsPanel has no friend_selected signal")

			# For quick manual testing while debugging, show it briefly if an env flag is set
			if OS.has_feature("editor") == false and ProjectSettings.has_setting("debug/show_friends_on_start") and ProjectSettings.get_setting("debug/show_friends_on_start"):
				friends_panel.visible = true
				friends_panel.raise()
				print("⚠️ Debug: friends_panel forced visible on start")
		else:
			print("❌ Failed to instantiate FriendsPanel from PackedScene")
	else:
		print("❌ panel_scene not a PackedScene (got", typeof(panel_scene), ") - looked in:", tried_paths)

func _load_private_chat_panel() -> void:
	# Instantiate PrivateChatPanel at runtime — added directly to self (the CanvasLayer)
	var panel_scene = load("res://scenes/chat/PrivateChatPanel.tscn")
	if not panel_scene:
		print("❌ Could not load res://scenes/chat/PrivateChatPanel.tscn")
		return
	
	private_chat_panel = panel_scene.instantiate() as PanelContainer
	if not private_chat_panel:
		print("❌ Failed to instantiate PrivateChatPanel")
		return
	
	# Use anchors to fill most of the screen — this works regardless of layout timing
	# Anchors are in 0.0-1.0 range relative to the CanvasLayer viewport
	private_chat_panel.set_anchors_preset(Control.PRESET_CENTER)
	private_chat_panel.custom_minimum_size = Vector2(900, 600)
	private_chat_panel.z_index = 202
	private_chat_panel.visible = true
	
	# Add directly to self (the CanvasLayer)
	add_child(private_chat_panel)
	
	# After adding to tree, force the size and position via offset
	# CENTER preset sets anchor to 0.5/0.5 — then offset by half the size
	private_chat_panel.offset_left = -450.0
	private_chat_panel.offset_top = -300.0
	private_chat_panel.offset_right = 450.0
	private_chat_panel.offset_bottom = 300.0
	
	private_chat_panel.move_to_front()
	print("✓ PrivateChatPanel added to CanvasLayer, anchor=CENTER, size=900x600, z_index=202")
	
	# Connect close signal
	if private_chat_panel.has_signal("panel_closed"):
		private_chat_panel.panel_closed.connect(_on_private_chat_panel_closed)
		print("✓ Connected private_chat_panel.panel_closed")

func _on_chat_toggle_pressed() -> void:
	"""Toggle chat visibility"""
	chat_visible = not chat_visible
	if chat_panel:
		chat_panel.visible = chat_visible
		if chat_visible:
			print("✓ Chat shown")
			chat_toggle_button.text = "💬"
		else:
			print("✓ Chat hidden")
			chat_toggle_button.text = "💬"
	else:
		print("ERROR: chat_panel is null!")

func _on_friend_toggle_pressed() -> void:
	print("_on_friend_toggle_pressed called, friends_panel=", friends_panel)
	friends_visible = not friends_visible
	if friends_panel:
		friends_panel.visible = friends_visible
		if friends_visible:
			print("✓ Friends panel shown")
			friend_toggle_button.text = "👥"
			# bring to front
			friends_panel.z_index = 201
		else:
			print("✓ Friends panel hidden")
			friend_toggle_button.text = "👥"
	else:
		print("ERROR: friends_panel is null!")

func _on_private_chat_toggle_pressed() -> void:
	"""Toggle private chat panel visibility"""
	if private_chat_panel:
		private_chat_panel.visible = !private_chat_panel.visible
		if private_chat_panel.visible:
			print("✓ Private chat panel shown")
		else:
			print("✓ Private chat panel hidden")
	else:
		print("⚠️ WARNING: private_chat_panel is null!")

func _on_send_pressed() -> void:
	"""Send button clicked"""
	if chat_input:
		_send_message()

func _on_input_submitted(_new_text: String) -> void:
	"""Enter key pressed in input field"""
	_send_message()

func _send_message() -> void:
	"""Send the message and clear input"""
	if not chat_input:
		print("ERROR: chat_input is null!")
		return
	
	var message = chat_input.text.strip_edges()
	if message == "":
		print("Chat: Empty message, not sending")
		return
	
	print("Sending message: '%s'" % message)
	
	# Send via ChatManager
	if chat_manager:
		chat_manager.send_message(message)
		print("✓ Message sent via ChatManager")
	else:
		print("ERROR: chat_manager is null!")
	
	# Clear input
	chat_input.clear()
	chat_input.grab_focus()
	print("✓ Input cleared, focus grabbed")

func _on_message_received(sender_id: int, sender_name: String, message: String) -> void:
	"""Message received - display it"""
	_display_message(sender_id, sender_name, message)

func _display_message(sender_id: int, sender_name: String, message: String) -> void:
	"""Display a message in the chat log"""
	if not chat_messages:
		print("ERROR: chat_messages is null!")
		return
	
	if not chat_log:
		print("ERROR: chat_log is null!")
		return
	
	print("Displaying message: [%d] %s: %s" % [sender_id, sender_name, message])
	
	# Create label for message
	var label = Label.new()
	label.text = "#%d - %s: %s" % [sender_id, sender_name, message]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.custom_minimum_size = Vector2(280, 0)  # Slightly wider for better wrapping
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_font_size_override("font_size", 12)
	
	# Add padding for better readability
	var margin_container = MarginContainer.new()
	margin_container.add_child(label)
	margin_container.add_theme_constant_override("margin_left", 4)
	margin_container.add_theme_constant_override("margin_right", 4)
	margin_container.add_theme_constant_override("margin_top", 2)
	margin_container.add_theme_constant_override("margin_bottom", 2)
	
	# Add to chat display
	chat_messages.add_child(margin_container)
	print("✓ Added message label, total messages: ", chat_messages.get_child_count())
	
	# Auto-scroll to newest message
	await get_tree().process_frame
	var scroll_bar = chat_log.get_v_scroll_bar()
	if scroll_bar:
		chat_log.scroll_vertical = int(scroll_bar.max_value)
		print("✓ Scrolled to bottom")


func _on_friend_selected(friend: Dictionary) -> void:
	
	# Called when a friend item is clicked in the friends panel
	var friend_name = friend.get("username", "")
	print("💬 Friend selected: %s" % friend_name)

	if not private_chat_panel:
		print("❌ private_chat_panel is null! Check StudyScene.tscn has PrivateChatPanel node")
		return

	# Show the private chat panel — z_index=202 ensures it's above everything
	private_chat_panel.z_index = 202
	private_chat_panel.visible = true
	private_chat_panel.move_to_front()
	print("✓ Private chat panel shown at pos: ", private_chat_panel.position, " size: ", private_chat_panel.size)
	print("  visible=", private_chat_panel.visible, " z_index=", private_chat_panel.z_index)
	print("  parent=", private_chat_panel.get_parent(), " in_tree=", private_chat_panel.is_inside_tree())

	# Load the conversation with this friend
	if private_chat_panel.has_method("set_current_user"):
		private_chat_panel.set_current_user(friend)
		print("✓ Conversation loaded for: ", friend_name)
	else:
		print("⚠️ Could not load conversation (no set_current_user method)")

	# Block all player input while chat panel is open (Issue #35)
	private_chat_panel_active = true
	get_tree().root.set_input_as_handled()  # Consume the click event
	print("⏸️ Player input blocked - private chat panel active")

	# Hide the friends panel and chat panel (and toggle buttons)
	_hide_toggle_buttons()
	
	friends_visible = false
	if friends_panel:
		friends_panel.visible = false
		print("✓ Friends panel hidden")

	# Hide chat panel so it doesn't overlap
	if chat_panel:
		chat_panel.visible = false
		print("✓ Chat panel hidden")
	


func _on_private_chat_panel_closed() -> void:
	"""Called when PrivateChatPanel closes"""
	print("🔚 Private chat panel closed")
	
	# Re-enable player input (Issue #35)
	private_chat_panel_active = false
	print("▶️ Player input re-enabled")
	
	# Show toggle buttons again
	_show_toggle_buttons()
	
	# Show chat panel and friends panel if they were visible before
	if chat_visible and chat_panel:
		chat_panel.visible = true
		print("✓ Chat panel shown")
	
	if friends_visible and friends_panel:
		friends_panel.visible = true
		print("✓ Friends panel shown")


func _hide_toggle_buttons() -> void:
	"""Hide the chat and friends toggle buttons"""
	if chat_toggle_button:
		chat_toggle_button.visible = false
	if friend_toggle_button:
		friend_toggle_button.visible = false


func _show_toggle_buttons() -> void:
	"""Show the chat and friends toggle buttons"""
	if chat_toggle_button:
		chat_toggle_button.visible = true
	if friend_toggle_button:
		friend_toggle_button.visible = true
