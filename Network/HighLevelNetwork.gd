extends Node

const IP_ADDRESS: String = "127.0.0.1"
## Use a high port to avoid conflicts with other apps. Change if something else uses this.
const PORT: int = 24690

var peer: ENetMultiplayerPeer

## Start the game as host: create server and go to Lobby. Returns true if server started.
func start_server() -> bool:
	peer = ENetMultiplayerPeer.new()
	var err: int = peer.create_server(PORT, 8)
	if err != OK:
		push_error("Server failed to start (code %d). Port %d may be in use." % [err, PORT])
		return false
	multiplayer.multiplayer_peer = peer
	get_tree().change_scene_to_file("res://Lobby.tscn")
	return true

## Start as client: connect to host. Caller must connect connected_to_server and connection_failed.
func start_client() -> bool:
	peer = ENetMultiplayerPeer.new()
	var err: int = peer.create_client(IP_ADDRESS, PORT)
	if err != OK:
		push_error("Client failed to connect (code %d)" % err)
		return false
	multiplayer.multiplayer_peer = peer
	return true
