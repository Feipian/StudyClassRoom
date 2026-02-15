extends Control
class_name ChatUI

## UI for displaying chat messages in the game scene

@onready var chat_log = VBoxContainer.new()
@onready var input_field = LineEdit.new()
@onready var send_button = Button.new()

const MESSAGE_TEMPLATE = "[%s] %s: %s"
const MAX_VISIBLE_MESSAGES = 20

func _ready() -> void:
	# Create UI structure
	var main_container = VBoxContainer.new()
	main_container.anchor_left = 0.0
	main_container.anchor_top = 0.0
	main_container.anchor_right = 0.3
	main_container.anchor_bottom = 0.4
	main_container.offset_left = 10
	main_container.offset_top = 60
	main_container.offset_right = -10
	main_container.offset_bottom = -10
	add_child(main_container)
	
	# Chat log (scrollable)
	var scroll_container = ScrollContainer.new()
	scroll_container.custom_minimum_size = Vector2(300, 200)
	main_container.add_child(scroll_container)
	
	chat_log.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_container.add_child(chat_log)
	
	# Input area
	var input_container = HBoxContainer.new()
	input_container.custom_minimum_size = Vector2(0, 30)
	main_container.add_child(input_container)
	
	input_field.placeholder_text = "Type message..."
	input_field.custom_minimum_size = Vector2(250, 0)
	input_container.add_child(input_field)
	
	send_button.text = "Send"
	send_button.custom_minimum_size = Vector2(50, 0)
	input_container.add_child(send_button)
	
	# Connect signals
	send_button.pressed.connect(_on_send_button_pressed)
	input_field.text_submitted.connect(_on_input_submitted)
	
	# Connect to ChatManager
	# Wait a frame for ChatManager to be created
	await get_tree().process_frame
	
	var chat_manager = get_tree().root.get_node_or_null("StudyScene/ChatManager")
	if not chat_manager:
		chat_manager = get_node_or_null("../../ChatManager")  # Relative path from CanvasLayer/ChatUI
	
	if chat_manager:
		chat_manager.message_received.connect(_on_message_received)
		print("✓ Connected to ChatManager")
	else:
		print("⚠ ChatManager not found in scene tree")
	
	print("ChatUI initialized")

func _on_send_button_pressed() -> void:
	var message = input_field.text.strip_edges()
	if message.is_empty():
		return
	
	_send_message(message)

func _on_input_submitted(new_text: String) -> void:
	_send_message(new_text)

func _send_message(message: String) -> void:
	if message.strip_edges().is_empty():
		return
	
	var chat_manager = get_tree().root.get_node_or_null("StudyScene/ChatManager")
	if not chat_manager:
		chat_manager = get_node_or_null("../../ChatManager")  # Relative path from CanvasLayer/ChatUI
	
	if chat_manager:
		chat_manager.send_message(message)
		input_field.clear()
	else:
		print("ChatManager not available")

func _on_message_received(sender_id: int, sender_name: String, message: String) -> void:
	var time = Time.get_ticks_msec() % 100000  # Last 5 digits for brevity
	var label = Label.new()
	label.text = MESSAGE_TEMPLATE % [sender_id, sender_name, message]
	label.custom_minimum_size = Vector2(300, 0)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	chat_log.add_child(label)
	
	# Remove oldest messages if too many
	if chat_log.get_child_count() > MAX_VISIBLE_MESSAGES:
		chat_log.get_child(0).queue_free()
	
	print("Message displayed: ", label.text)
