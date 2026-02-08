extends Node2D

const CLICK_SOUND = preload("res://asset/music/mixkit-camera-shutter-click-1133.wav")

@onready var selector_one = $CenterContainer/HBoxContainer/Selecter_Start
@onready var selector_two = $CenterContainer2/HBoxContainer/Selecter_Options
@onready var selector_three = $CenterContainer3/HBoxContainer/Selecter_Exit
@onready var status_label: Label = $StatusLabel

var current_selection := 0
var peer := ENetMultiplayerPeer.new()
var is_connecting := false  # true while waiting for server (client)





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	set_current_selection(0)

	
	pass # Replace with function body.



func set_current_selection(current_selection):
	selector_one.text = ''
	selector_two.text = ''
	selector_three.text = ''
	
	if current_selection==0:
		selector_one.text = ">"
	elif current_selection ==1:
		selector_two.text = ">"
	elif current_selection ==2:
		selector_three.text = ">"
	
	pass
func _process(_delta: float) -> void:
	if is_connecting:
		return  # ignore input while connecting
	if Input.is_action_just_pressed("ui_down"):
		current_selection = (current_selection + 1) % 3
		set_current_selection(current_selection)
	if Input.is_action_just_pressed("ui_up"):
		current_selection -= 1
		if current_selection < 0:
			current_selection = 2
		set_current_selection(current_selection)
	if Input.is_action_just_pressed("ui_accept"):
		SoundManager.play_sound(CLICK_SOUND)
		match current_selection:
			0:
				_on_start_pressed()
			1:
				_on_options_pressed()
			2:
				_on_quit_pressed()


const PORT := 1234
const DEFAULT_HOST := "127.0.0.1"

func _on_start_pressed() -> void:
	# Start = Host or Join: try to host first; if port in use, join and wait for server.
	var err: int = peer.create_server(PORT, 4)
	if err == OK:
		# We are the host
		multiplayer.multiplayer_peer = peer
		get_tree().change_scene_to_file("res://Lobby.tscn")
		print("Host started. In Lobby.")
		return
	# Port in use or other error -> assume server exists, join as client
	_set_connecting(true)
	peer = ENetMultiplayerPeer.new()
	err = peer.create_client(DEFAULT_HOST, PORT)
	if err != OK:
		_set_connecting(false)
		status_label.text = "Cannot connect (err: %d). Is host running?" % err
		print("Cannot connect: ", err)
		return
	multiplayer.multiplayer_peer = peer
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)

func _set_connecting(value: bool) -> void:
	is_connecting = value
	if status_label:
		status_label.text = "Connecting... Waiting for server." if value else ""

func _on_connected_to_server() -> void:
	multiplayer.connected_to_server.disconnect(_on_connected_to_server)
	multiplayer.connection_failed.disconnect(_on_connection_failed)
	_set_connecting(false)
	if status_label:
		status_label.text = "Joined! Loading..."
	# Server will send us which scene to load (Lobby or StudyScene) via GameManager RPC.

func _on_connection_failed() -> void:
	multiplayer.connected_to_server.disconnect(_on_connected_to_server)
	multiplayer.connection_failed.disconnect(_on_connection_failed)
	_set_connecting(false)
	if status_label:
		status_label.text = "Connection failed. Try again or start as host."
	print("Connection failed.")

func _on_options_pressed() -> void:
	# Options is no longer used for join; reserve for settings later.
	pass


func _on_quit_pressed() -> void:
	get_tree().quit();
