extends CanvasLayer
# Handles chat UI display and interaction

@onready var chat_input: LineEdit = %ChatInput
@onready var send_button: Button = %SendButton
@onready var chat_messages: VBoxContainer = %ChatMessages
@onready var chat_log: ScrollContainer = %ChatLog
@onready var chat_panel: PanelContainer = %ChatPanel
@onready var chat_toggle_button: Button = %ChatToggleButton

var chat_manager: Node
var chat_visible: bool = true

func _ready() -> void:
	print("=== ChatUI _ready() ===")
	
	# Verify UI elements exist
	print("chat_input: ", chat_input)
	print("send_button: ", send_button)
	print("chat_messages: ", chat_messages)
	print("chat_log: ", chat_log)
	print("chat_panel: ", chat_panel)
	print("chat_toggle_button: ", chat_toggle_button)
	
	# Connect toggle button
	if chat_toggle_button and not chat_toggle_button.pressed.is_connected(_on_chat_toggle_pressed):
		chat_toggle_button.pressed.connect(_on_chat_toggle_pressed)
		print("✓ Connected chat toggle button")
	
	# Find or create ChatManager from scene
	chat_manager = get_tree().root.get_node_or_null("ChatManager")
	if not chat_manager:
		print("Creating ChatManager from scene...")
		var chat_manager_scene = load("res://core/ChatManager.tscn")
		if chat_manager_scene:
			chat_manager = chat_manager_scene.instantiate()
			chat_manager.name = "ChatManager"
			get_tree().root.add_child(chat_manager)
			print("✓ ChatManager created from scene")
		else:
			print("❌ ERROR: Could not load ChatManager.tscn")
			return
	else:
		print("✓ Found existing ChatManager")
	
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
	
	print("=== ChatUI ready complete ===")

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

func _on_send_pressed() -> void:
	"""Send button clicked"""
	if chat_input:
		_send_message()

func _on_input_submitted(new_text: String) -> void:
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
