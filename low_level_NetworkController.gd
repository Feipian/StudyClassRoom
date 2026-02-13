# extends Node

# # Handle the server signal
# signal on_peer_connected(peerid: int)
# signal on_peer_disconnected(peerid: int)
# signal on_server_packet(peerid: int, data:PackedByteArray)

# # Client signal
# signal on_connected_to_server(peerid: int)
# signal on_disconnected_to_server(peerid: int)
# signal on_client_packet(peerid: int)

# # server variable
# var available_peer_ids: Array = range(255, -1, -1)
# var client_peers: Dictionary[int, ENetPacketPeer]

# var server_peer: ENetPacketPeer

# var connection: ENetConnection
# var is_server: bool = false

# func start_server(ip_address: String = "localhost", PORT: int = 25536) -> void:
# 	connection = ENetConnection.new()
# 	var error: Error = connection.create_host_bound(ip_address, PORT)
# 	if error:
# 		print("server start failed" + error_string(error))
# 		connection = null
# 		return
# 	print("server start!")
# 	is_server = true
	
# func start_client(ip_address: String = "localhost", PORT: int = 25536) -> void:
# 	connection = ENetConnection.new()
# 	var error: Error = connection.create_host(1)
# 	if error:
# 		print("server start failed" + error_string(error))
# 		connection = null
# 		return
# 	print("client start!")
# 	server_peer = connection.connect_to_host(ip_address, PORT)
	
# # Called when the node enters the scene tree for the first time.
# func _ready() -> void:
# 	pass # Replace with function body.


# # Called every frame. 'delta' is the elapsed time since the previous frame.
# func _process(delta: float) -> void:
# 	if connection == null:return
	
# 	handle_event()
	
# func handle_event() -> void:
# 	var packet_event : Array = connection.service()
# 	var event_type: ENetConnection.EventType = packet_event[0]
	
# 	while event_type != ENetConnection.EventType.EVENT_NONE:
# 		var peer: ENetPacketPeer = packet_event[1]
		
# 		match event_type:
# 			ENetConnection.EVENT_ERROR:
# 				push_warning("Package resulted in a unknow error")
# 				return
# 			ENetConnection.EVENT_CONNECT:
# 				if is_server:
# 					peer_connected(peer)
# 				else:
# 					connected_to_server()
# 			ENetConnection.EVENT_DISCONNECT:
# 				if is_server:
# 					peer_disconnected(peer)
# 				else:
# 					disconnected_from_server()
# 					return
# 					# return because disconneted_from_server set connectino to null
# 			ENetConnection.EVENT_RECEIVE:
# 				if is_server:
# 					on_server_packet.emit(peer.get_meta("id"), peer.get_packet())
# 				else:
# 					on_client_packet.emit(peer.get_meta("id"), peer.get_packet())
		
# 		# call service again to handle remain packet
# 		packet_event = connection.service()
# 		event_type = packet_event[0]
		
# func disconnected_client() -> void:
# 	if is_server: return
# 	server_peer.peer_disconnect()
		
# func disconnected_from_server() -> void:
# 	print("Successfully disconnected from server! ")
# 	on_disconnected_to_server.emit()
# 	connection = null
	
				
# func peer_disconnected(peer: ENetPacketPeer) -> void:
# 	var peer_id: int = peer.get_meta("id")
# 	available_peer_ids.push_back(peer_id)
# 	client_peers.erase(peer_id)
	
# 	print("Successfuly disconnected disconnect ", peer_id, "from server")
# 	on_peer_disconnected.emit(peer_id)

# func peer_connected(peer: ENetPacketPeer) -> void:
# 	var peer_id: int = available_peer_ids.pop_back()
# 	peer.set_meta("id", peer_id)
# 	client_peers[peer_id] = peer
	
# 	print("peer connect with assign id:", peer_id)
# 	on_peer_connected.emit(peer_id)
# func connected_to_server() -> void:
# 	print("Successfully connected to server!")
# 	on_connected_to_server.emit()
	
