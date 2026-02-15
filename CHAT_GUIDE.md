# Chat Feature Integration for StudyScene

## Overview

The chat system allows players to communicate in real-time while studying in the multiplayer StudyScene. Messages are synchronized across all connected peers.

## What's New

### Files Created/Modified

1. **ChatManager.gd** - Handles chat logic (NEW)
   - Manages sending and receiving messages
   - Stores chat history
   - Uses RPC for multiplayer synchronization

2. **ChatUI.gd** - Displays chat interface (NEW)
   - Shows message log
   - Text input field
   - Send button
   - Automatically updates when messages are received

3. **StudyScene/StudyScene.tscn** - Updated scene
   - Added ChatUI node to CanvasLayer
   - ChatUI will display in the study scene

4. **study_scene.gd** - Updated script
   - Initializes ChatManager in _ready()
   - New setup_chat_manager() function

## How to Use

### For Players (In-Game)

1. **Type a message** in the chat input field at the bottom-left of the screen
2. **Press Enter** or click the **Send** button
3. Your message will appear in the chat log with your player ID and name
4. **View chat history** - All messages are displayed in the scrollable log

### For Developers

#### Sending a Message Programmatically

```gdscript
# Access ChatManager and send a message
var chat_manager = get_node("/root/StudyScene/ChatManager")
chat_manager.send_message("Hello everyone!")
```

#### Listening to Chat Events

```gdscript
var chat_manager = get_node("/root/StudyScene/ChatManager")

# Connect to message received signal
chat_manager.message_received.connect(_on_chat_message_received)

func _on_chat_message_received(sender_id: int, sender_name: String, message: String):
    print("%s (%d): %s" % [sender_name, sender_id, message])
```

#### Getting Chat History

```gdscript
var chat_manager = get_node("/root/StudyScene/ChatManager")
var history = chat_manager.get_chat_history()

for entry in history:
    print("[%s] %s: %s" % [entry.sender_id, entry.sender_name, entry.message])
```

## Architecture

### ChatManager (Server-Client)

- **Message Broadcasting**: Uses RPC with `"any_peer", "reliable", "call_local"`
- **Authority**: Any peer can send messages (no special permissions)
- **Synchronization**: All peers receive all messages
- **History**: Stored locally on each peer (limited to 100 messages)

### ChatUI (Local UI)

- **Input Handling**: Listens to input field and send button
- **Display**: Shows messages as they arrive
- **Scrolling**: Auto-scrolls to newest messages
- **Formatting**: Displays sender ID, name, and message content

## Technical Details

### RPC Configuration

```gdscript
@rpc("any_peer", "reliable", "call_local")
func broadcast_message(sender_id: int, sender_name: String, message: String) -> void:
    # Called on all peers when any peer sends a message
```

- **any_peer**: Any connected player can call this RPC
- **reliable**: Message delivery is guaranteed (no message loss)
- **call_local**: The sender also receives their own message

### Message Format

Each message is stored as a dictionary:

```gdscript
{
    "sender_id": 123456,
    "sender_name": "Alice",
    "message": "Hello!",
    "timestamp": 1234567890
}
```

## Customization Options

### Change Chat UI Position/Size

Edit **ChatUI.gd** in `_ready()`:

```gdscript
main_container.anchor_left = 0.0      # Change to reposition horizontally
main_container.anchor_top = 0.0       # Change to reposition vertically
main_container.anchor_right = 0.3     # Change to resize width
main_container.anchor_bottom = 0.4    # Change to resize height
```

### Change Maximum Chat History

Edit **ChatManager.gd**:

```gdscript
const MAX_CHAT_HISTORY = 100  # Change this number
```

### Change Maximum Visible Messages

Edit **ChatUI.gd**:

```gdscript
const MAX_VISIBLE_MESSAGES = 20  # Change this number
```

### Customize Message Format

Edit the MESSAGE_TEMPLATE in **ChatUI.gd**:

```gdscript
const MESSAGE_TEMPLATE = "[%s] %s: %s"  # [ID] Name: Message
# Or change to: "%s: %s" to hide ID: "Name: Message"
```

## Troubleshooting

### Chat not appearing

1. Ensure ChatManager was initialized:
   ```gdscript
   print(has_node("/root/StudyScene/ChatManager"))  # Should be true
   ```

2. Check that ChatUI is a child of CanvasLayer:
   ```gdscript
   print(get_node("CanvasLayer/ChatUI"))  # Should exist
   ```

### Messages not reaching other players

1. Verify multiplayer is connected:
   ```gdscript
   print(multiplayer.is_connected_to_server())
   ```

2. Check network debug output for RPC calls:
   ```gdscript
   # Messages should print to debug console
   ```

### Missing player names

- Ensure `NetworkController.player_info` is set before joining:
  ```gdscript
  NetworkController.player_info = {"name": "Your Name"}
  ```

## Future Enhancements

Possible improvements to consider:

- [ ] Filter messages by player
- [ ] Emojis/special formatting
- [ ] Sound notifications
- [ ] Mute/unmute players
- [ ] Private messages
- [ ] Message timestamps in HH:MM:SS format
- [ ] Admin commands (e.g., /clear, /mute)
- [ ] Chat persistence (save to file)
- [ ] Word filtering/profanity detection
