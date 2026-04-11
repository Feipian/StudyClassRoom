extends Control

# UI elements
@onready var popup_dialog = $PopupDialog
@onready var annotation_text_edit = $PopupDialog/PanelContainer/VBoxContainer/TextEdit
@onready var save_button = $PopupDialog/PanelContainer/VBoxContainer/HBoxContainer/SaveButton
@onready var cancel_button = $PopupDialog/PanelContainer/VBoxContainer/HBoxContainer/CancelButton
@onready var annotation_button = $AnnotationButton
@onready var title_label = $PopupDialog/PanelContainer/VBoxContainer/TitleLabel

# Annotation storage
var annotations = {}  # Dictionary to store annotations per study session
var current_session_id = 0

# Movement warning state
var is_warning_mode = false
var penalty_points = 0
var expected_reward = 0

func _ready() -> void:
	# Connect button signals
	annotation_button.pressed.connect(_on_annotation_button_pressed)
	save_button.pressed.connect(_on_save_pressed)
	cancel_button.pressed.connect(_on_cancel_pressed)
	
	# Hide button by default (only show warnings auto-popup)
	annotation_button.hide()
	
	# Start a new session
	current_session_id = randi()
	print("✓ AnnotationPopup ready. Session ID: ", current_session_id)

func _on_annotation_button_pressed() -> void:
	"""Open the annotation popup"""
	print("Opening annotation popup...")
	_show_notes_mode()

func show_movement_warning(penalty: int, expected: int) -> void:
	"""Show warning when player moves during study"""
	is_warning_mode = true
	penalty_points = penalty
	expected_reward = expected
	
	# Update title and text to show warning
	title_label.text = "⚠️ WARNING - Movement Detected!"
	annotation_text_edit.clear()
	annotation_text_edit.text = "You moved during study!\n\n💰 Reward Cost: -%d points\n📊 Expected Reward: %d points\n\n✓ Continue moving and cost the reward\n✕ Stop moving to save points" % [penalty, expected]
	annotation_text_edit.editable = false
	
	# Update button text
	save_button.text = "Continue (Cost Reward)"
	cancel_button.text = "Stop Moving"
	
	# Show the popup dialog
	popup_dialog.popup_centered_ratio(0.6)
	print("⚠️ Movement warning shown - Penalty: ", penalty, " points")

func _show_notes_mode() -> void:
	"""Switch to notes mode (normal annotation)"""
	is_warning_mode = false
	
	# Restore normal UI
	title_label.text = "Study Notes & Annotations"
	annotation_text_edit.editable = true
	save_button.text = "💾 Save"
	cancel_button.text = "✕ Close"
	
	# Load any existing annotation for this session
	annotation_text_edit.clear()
	if annotations.has(current_session_id):
		annotation_text_edit.text = annotations[current_session_id]
	else:
		annotation_text_edit.text = ""
	
	# Show the popup dialog
	popup_dialog.popup_centered_ratio(0.6)
	annotation_text_edit.grab_focus()

func _on_save_pressed() -> void:
	"""Save button pressed"""
	if is_warning_mode:
		# In warning mode, player chose to continue moving (cost reward)
		print("⚠️ Player chose to continue moving - reward will be reduced")
		popup_dialog.hide()
		is_warning_mode = false
	else:
		# In notes mode, save the annotation
		var annotation_text = annotation_text_edit.text
		annotations[current_session_id] = annotation_text
		print("💾 Annotation saved: ", annotation_text.substr(0, 50), "..." if annotation_text.length() > 50 else "")
		popup_dialog.hide()

func _on_cancel_pressed() -> void:
	"""Close button pressed"""
	if is_warning_mode:
		# In warning mode, player chose to stop moving
		print("✓ Player chose to stop moving - reward will be saved")
		popup_dialog.hide()
		is_warning_mode = false
	else:
		# In notes mode, just close
		popup_dialog.hide()

func get_current_annotation() -> String:
	"""Get the current session's annotation"""
	return annotations.get(current_session_id, "")

func start_new_session() -> void:
	"""Start a new study session"""
	current_session_id = randi()
	print("📝 New annotation session started. ID: ", current_session_id)

func export_annotations() -> void:
	"""Export all annotations to a file"""
	var export_text = ""
	for session_id in annotations:
		export_text += "Session %d:\n%s\n\n" % [session_id, annotations[session_id]]
	
	print("📋 Exported annotations:\n", export_text)
