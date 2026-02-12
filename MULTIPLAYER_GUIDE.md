# Low-Level Multiplayer in Godot 4.4 - Complete Guide

## Overview
Low-level multiplayer in Godot means directly using the `MultiplayerAPI` and network peers (`ENetMultiplayerPeer`) instead of high-level abstractions. This gives you complete control over networking.

---

## Part 1: Understanding the Network Architecture

### Core Components

1. **ENetMultiplayerPeer**: The network backend that handles connections
2. **MultiplayerAPI**: The system that manages networked nodes and RPCs
3. **Peer IDs**: Unique identifiers for each connected player
   - Server always has peer ID `1`
   - Clients get dynamic IDs (e.g., 12345, 67890)
4. **Authority**: Who owns and controls a node

### Network Flow

```
Server (Peer ID: 1)          Client 1 (Peer ID: 12345)       Client 2 (Peer ID: 67890)
    |                               |                              |
    |------- ENetMultiplayerPeer ---|------- ENetMultiplayerPeer ---|
    |                               |                              |
    Connected                    Connected                      Connected
```

---

## Part 2: Step-by-Step Implementation

### Step 1: Create the Server

This code creates a server that listens for connections:

```gdscript
extends Node

var peer: ENetMultiplayerPeer
const PORT = 7000
const MAX_CONNECTIONS = 20

func create_server():
	# Create a new network peer for server mode
	peer = ENetMultiplayerPeer.new()
	
	# Create server on specified port
	var error = peer.create_server(PORT, MAX_CONNECTIONS)
	
	if error != OK:
		print("Failed to create server: ", error)
		return
	
	# Assign the peer to the multiplayer system
	multiplayer.multiplayer_peer = peer
	
	# Now the server can connect to signals
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	
	print("Server created on port ", PORT)
	print("My peer ID (server): ", multiplayer.get_unique_id())

func _on_peer_connected(peer_id):
	print("Peer connected: ", peer_id)
	# Server is notified when a client connects

func _on_peer_disconnected(peer_id):
	print("Peer disconnected: ", peer_id)
	# Server is notified when a client disconnects
```

**Key Concepts**:
- `ENetMultiplayerPeer.new()` creates a new network peer
- `create_server(port, max_connections)` starts listening for connections
- `multiplayer.multiplayer_peer = peer` activates the network
- `multiplayer.get_unique_id()` returns your peer ID (1 for server)

---

### Step 2: Create a Client

This code connects a client to the server:

```gdscript
extends Node

var peer: ENetMultiplayerPeer
const SERVER_IP = "127.0.0.1"  # localhost
const PORT = 7000

func join_server():
	# Create a new network peer for client mode
	peer = ENetMultiplayerPeer.new()
	
	# Create client and connect to server
	var error = peer.create_client(SERVER_IP, PORT)
	
	if error != OK:
		print("Failed to create client: ", error)
		return
	
	# Assign the peer to the multiplayer system
	multiplayer.multiplayer_peer = peer
	
	# Connect to server signals
	multiplayer.connected_to_server.connect(_on_connected_ok)
	multiplayer.connection_failed.connect(_on_connected_fail)
	multiplayer.server_disconnected.connect(_on_server_disconnected)
	
	print("Attempting to connect to server at ", SERVER_IP, ":", PORT)

func _on_connected_ok():
	print("Successfully connected to server!")
	print("My peer ID (client): ", multiplayer.get_unique_id())

func _on_connected_fail():
	print("Failed to connect to server")

func _on_server_disconnected():
	print("Server disconnected")
```

**Key Concepts**:
- `create_client(ip, port)` connects to a server
- `connected_to_server` signal fires when connection succeeds
- `connection_failed` signal fires when connection fails
- Clients also get unique peer IDs from the server

---

### Step 3: Understanding RPC (Remote Procedure Calls)

RPCs let you call functions on remote peers. This is how you send information across the network.

#### Types of RPCs:

1. **Broadcast to all peers** (including yourself):
```gdscript
@rpc("any_peer", "call_local")
func broadcast_message(message: String):
	print("Message from peer: ", message)

# Usage:
broadcast_message.rpc("Hello everyone!")
```

2. **Send to specific peer**:
```gdscript
@rpc("any_peer")
func send_to_server():
	print("Message received by server")

# Usage (call on server only):
send_to_server.rpc_id(1)  # Send to peer ID 1 (server)
```

3. **Only execute on server**:
```gdscript
@rpc("authority")
func server_only_function():
	print("Only server executes this")
```

#### RPC Attributes Explained:

```gdscript
@rpc(call_mode, transfer_mode)

# call_mode options:
# - "any_peer"    : Any peer can call this RPC
# - "authority"   : Only the node's authority can call
# - "call_local"  : Also execute on calling peer (not just remote)

# transfer_mode options:
# - "unreliable"  : Faster but might lose packets (default)
# - "reliable"    : Slower but guaranteed delivery
```

#### Example Usage:

```gdscript
extends Node

@rpc("any_peer", "call_local", "reliable")
func player_joined(player_name: String):
	print(player_name, " joined the game!")
	
	if multiplayer.is_server():
		print("Server notified!")

# Call it:
player_joined.rpc("Alice")  # Broadcast to all
player_joined.rpc_id(1, "Bob")  # Send to server
```

---

### Step 4: Node Authority and Ownership

Authority determines who controls a networked node.

#### Setting Authority:

```gdscript
extends CharacterBody2D

var my_peer_id: int

func _ready():
	my_peer_id = multiplayer.get_unique_id()
	
	# Set who owns this node
	set_multiplayer_authority(my_peer_id)
	
	# Check if I'm the authority
	if is_multiplayer_authority():
		print("I control this player!")
	else:
		print("Someone else controls this player")

func _input(event):
	# Only process input if I'm the authority
	if not is_multiplayer_authority():
		return
	
	if event is InputEventMouseButton:
		if event.pressed:
			move_to(get_global_mouse_position())

@rpc("authority")
func move_to(position: Vector2):
	global_position = position
	# Automatically replicated to all peers
```

**Key Concepts**:
- `set_multiplayer_authority(peer_id)` sets who owns the node
- `is_multiplayer_authority()` checks if you own the node
- Only the authority should handle input
- Use `@rpc("authority")` to ensure only the owner can call RPC

---

### Step 5: Replicating Node Properties

Properties like position and rotation need to be synchronized. Use `MultiplayerSynchronizer`:

```gdscript
# In your Player.tscn scene file:
# Add this component as a child of your player node

[node name="MultiplayerSynchronizer" type="MultiplayerSynchronizer" parent="."]
replication_config = SubResource("SceneReplicationConfig_xyz")

# The SceneReplicationConfig specifies which properties replicate:
[sub_resource type="SceneReplicationConfig" id="SceneReplicationConfig_xyz"]
properties/0/path = NodePath(".:position")
properties/0/replication_mode = 1  # Always replicate
properties/1/path = NodePath(".:rotation")
properties/1/replication_mode = 1
properties/2/path = NodePath(".:scale")
properties/2/replication_mode = 1
```

Or in GDScript:

```gdscript
extends MultiplayerSynchronizer

func _ready():
	replication_config = SceneReplicationConfig.new()
	replication_config.add_replication_property(NodePath("../Character:position"))
	replication_config.add_replication_property(NodePath("../Character:rotation"))
```

**What it does**: Automatically sends position/rotation changes to all peers without writing RPC code!

---

### Step 6: Spawning Networked Objects

When you spawn objects (like players), they need to appear on all peers.

#### Option A: Using MultiplayerSpawner (Recommended)

```gdscript
# In your scene (.tscn):
[node name="MultiplayerSpawner" type="MultiplayerSpawner" parent="."]
_spawnable_scenes = PackedStringArray("uid://player_scene_id")
spawn_path = NodePath("..")

# In your spawner script:
extends MultiplayerSpawner

func spawn_player(peer_id: int):
	if not multiplayer.is_server():
		return
	
	# This spawns and replicates automatically!
	var player = spawn()
	player.name = str(peer_id)
	player.set_multiplayer_authority(peer_id)
```

**Advantages**:
- Automatically replicates to all peers
- Handles scene instantiation
- Manages lifecycle (destroy on all peers)

#### Option B: Manual Spawning (Low-level)

```gdscript
func spawn_player_manual(peer_id: int):
	if not multiplayer.is_server():
		return
	
	# Instantiate scene
	var player_scene = load("res://Player.tscn")
	var player = player_scene.instantiate()
	
	# Add to scene
	add_child(player)
	
	# Set authority
	player.set_multiplayer_authority(peer_id)
	
	# The MultiplayerSynchronizer component handles replication
	# (Make sure it's in your Player scene!)
```

**Important**: Your player scene MUST have `MultiplayerSynchronizer` for replication to work!

---

## Part 7: Putting It All Together - Complete Example

### Server-Client Game Flow

```gdscript
# NetworkManager.gd (Autoload singleton)

extends Node

var peer: ENetMultiplayerPeer
var players = {}  # Track all players

const PORT = 7000
const SERVER_IP = "127.0.0.1"

func _ready():
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_ok)

# ===== SERVER FUNCTIONS =====

func create_game():
	peer = ENetMultiplayerPeer.new()
	peer.create_server(PORT, 20)
	multiplayer.multiplayer_peer = peer
	
	# Register server as player
	var my_id = multiplayer.get_unique_id()
	players[my_id] = {"name": "Server", "position": Vector2.ZERO}
	
	print("Server created! ID: ", my_id)

func _on_peer_connected(peer_id):
	print("Peer ", peer_id, " connected!")
	
	if multiplayer.is_server():
		# Tell new client to join the game
		join_game.rpc_id(peer_id)

# ===== CLIENT FUNCTIONS =====

func join_game_server():
	peer = ENetMultiplayerPeer.new()
	peer.create_client(SERVER_IP, PORT)
	multiplayer.multiplayer_peer = peer
	
	print("Connecting to server...")

func _on_connected_ok():
	print("Connected! My ID: ", multiplayer.get_unique_id())
	
	# Register self on server
	var my_id = multiplayer.get_unique_id()
	register_player.rpc_id(1, my_id, {"name": "Player"})

# ===== SHARED FUNCTIONS =====

@rpc("any_peer", "reliable")
func join_game():
	print("Joining game on peer: ", multiplayer.get_unique_id())
	get_tree().change_scene_to_file("res://Game.tscn")

@rpc("any_peer", "reliable")
func register_player(peer_id: int, player_info: Dictionary):
	if multiplayer.is_server():
		players[peer_id] = player_info
		print("Player registered: ", peer_id, " - ", player_info)
		
		# Broadcast to all players
		notify_player_joined.rpc(peer_id, player_info)

@rpc("any_peer", "call_local", "reliable")
func notify_player_joined(peer_id: int, player_info: Dictionary):
	print("Player joined: ", player_info.get("name", "Unknown"))
	# Spawn player visuals here
	spawn_player_visual(peer_id, player_info)

func spawn_player_visual(peer_id: int, player_info: Dictionary):
	if not multiplayer.is_server():
		return
	
	var player = preload("res://Player.tscn").instantiate()
	player.name = str(peer_id)
	player.set_multiplayer_authority(peer_id)
	get_tree().root.add_child(player)

func _on_peer_disconnected(peer_id):
	print("Peer ", peer_id, " disconnected")
	players.erase(peer_id)
	
	# Remove player from scene
	var player_node = get_tree().root.find_child(str(peer_id), true, false)
	if player_node:
		player_node.queue_free()
```

---

## Part 8: Common Patterns

### Pattern 1: Player Input (Authority-based)

```gdscript
# Player.gd
extends CharacterBody2D

var speed = 100.0

func _ready():
	set_multiplayer_authority(name.to_int())  # Set authority from node name

func _physics_process(delta):
	# Only process input if I'm the authority
	if not is_multiplayer_authority():
		return
	
	# Get input
	var input_vector = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	velocity = input_vector * speed
	
	# Tell everyone about my new position
	move_locally.rpc(velocity)

@rpc("any_peer", "unreliable")
func move_locally(vel: Vector2):
	velocity = vel
	move_and_collide(velocity * get_physics_process_delta_time())
```

### Pattern 2: Sending Data from Client to Server

```gdscript
# Client requests something from server
@rpc("authority", "reliable")
func request_game_data():
	if multiplayer.is_server():
		# Server processes request
		var data = get_game_state()
		send_game_data.rpc_id(get_multiplayer_authority(), data)

@rpc("authority", "reliable")
func send_game_data(data: Dictionary):
	print("Received data: ", data)
```

### Pattern 3: Spawning Enemies

```gdscript
# GameManager.gd
extends Node

func spawn_enemy_wave():
	if not multiplayer.is_server():
		return
	
	for i in range(5):
		var enemy = preload("res://Enemy.tscn").instantiate()
		add_child(enemy)
		enemy.set_multiplayer_authority(1)  # Server controls all enemies
		
		# Notify all clients
		notify_enemy_spawned.rpc(enemy.name, enemy.global_position)

@rpc("any_peer", "call_local")
func notify_enemy_spawned(enemy_name: String, position: Vector2):
	print("Enemy spawned at: ", position)
	# Update UI or visuals
```

---

## Part 9: Debugging Tips

### Print Network Info

```gdscript
func print_network_info():
	print("=== Network Info ===")
	print("Unique ID: ", multiplayer.get_unique_id())
	print("Is Server: ", multiplayer.is_server())
	print("Connected Peers: ", multiplayer.get_peers())
	print("Max Connections: ", peer.get_max_channels())
	print("====================")
```

### Monitor RPC Calls

```gdscript
@rpc("any_peer", "call_local")
func debug_rpc(message: String):
	var sender = multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = multiplayer.get_unique_id()
	print("[RPC from ", sender, "] ", message)
```

### Check Authority

```gdscript
func check_authority():
	for child in get_children():
		print(child.name, " authority: ", child.get_multiplayer_authority())
```

---

## Part 10: Common Issues and Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| Clients don't see objects | No `MultiplayerSynchronizer` | Add synchronizer to your scene |
| RPCs not firing | Wrong RPC mode | Use `@rpc("any_peer")` for broadcast |
| Input not working | Not authority | Check `is_multiplayer_authority()` |
| Position not syncing | Properties not in config | Add to `SceneReplicationConfig` |
| Server crashes on disconnect | No cleanup | Use `queue_free()` on disconnect |

---

## Summary

**Low-level multiplayer workflow**:

1. **Create Server**: `ENetMultiplayerPeer.create_server()`
2. **Create Client**: `ENetMultiplayerPeer.create_client()`
3. **Set Authority**: `set_multiplayer_authority(peer_id)`
4. **Use RPCs**: `@rpc()` decorated functions
5. **Sync Properties**: `MultiplayerSynchronizer` component
6. **Spawn Objects**: Use `MultiplayerSpawner` or manual + synchronizer
7. **Handle Input**: Check `is_multiplayer_authority()`
8. **Debug**: Print network info and RPC calls

---

## Next Steps

Try implementing this step-by-step:
1. Create server/client connection ✓
2. Add basic RPC communication ✓
3. Spawn a networked player ✓
4. Sync player position ✓
5. Handle player input with authority ✓
6. Implement game logic (scoring, etc.)

Good luck! 🚀
