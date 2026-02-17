extends CanvasLayer
# Handles chat UI display and interaction

@onready var chat_input: LineEdit = %ChatInput
@onready var send_button: Button = %SendButton
@onready var chat_messages: VBoxContainer = %ChatMessages
@onready var chat_log: ScrollContainer = %ChatLog

var chat_manager: Node

func _ready() -> void:
	print("ChatUI ready")
	
	# Find or create ChatManager
	chat_manager = get_tree().root.get_node_or_null("ChatManager")
	if not chat_manager:
		print("Creating ChatManager...")
		chat_manager = Node.new()
		chat_manager.set_script(load("res://ChatManager.gd"))
		chat_manager.name = "ChatManager"
		get_tree().root.add_child(chat_manager)
	
	# Connect chat signals
	if not chat_manager.message_received.is_connected(_on_message_received):
		chat_manager.message_received.connect(_on_message_received)
		print("✓ Connected to chat_manager.message_received")
	
	# Connect input signals
	if send_button and not send_button.pressed.is_connected(_on_send_pressed):
		send_button.pressed.connect(_on_send_pressed)
		print("✓ Connected send button")
	
	if chat_input and not chat_input.text_submitted.is_connected(_on_input_submitted):
		chat_input.text_submitted.connect(_on_input_submitted)
		print("✓ Connected chat input")
	
	# Display chat history
	if chat_manager:
		for msg in chat_manager.get_history():
			_display_message(msg["name"], msg["text"])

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
		return
	
	var message = chat_input.text.strip_edges()
	if message == "":
		return
	
	# Send via ChatManager
	if chat_manager:
		chat_manager.send_message(message)
	
	# Clear input
	chat_input.clear()
	chat_input.grab_focus()

func _on_message_received(sender_id: int, sender_name: String, message: String) -> void:
	"""Message received - display it"""
	_display_message(sender_name, message)

func _display_message(sender_name: String, message: String) -> void:
	"""Display a message in the chat log"""
	if not chat_messages:
		return
	
	# Create label for message
	var label = Label.new()
	label.text = "%s: %s" % [sender_name, message]
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.custom_minimum_size = Vector2(chat_log.size.x - 20, 0)
	label.add_theme_color_override("font_color", Color.WHITE)
	
	# Add to chat display
	chat_messages.add_child(label)
	
	# Auto-scroll to newest message
	if chat_log:
		await get_tree().process_frame
		chat_log.scroll_vertical = int(chat_log.get_v_scroll_bar().max_value)
