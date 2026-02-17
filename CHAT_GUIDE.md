# 💬 Chat System - Quick Guide

## What Was Added

A complete chat system for StudyScene where players can talk to each other in real-time.

### Components

1. **ChatManager.gd** - Handles RPC messaging
   - Broadcasts messages to all peers
   - Stores chat history (max 100 messages)
   - Emits signals when messages arrive

2. **ChatUI.gd** - Handles UI display
   - Displays messages in scrollable log
   - Input field for typing
   - Send button or Enter key to send
   - Unique node references with `%` syntax

3. **StudyScene.tscn** - Chat UI elements
   - ChatPanel at bottom-left (35% width, 65%-100% height)
   - Message log with auto-scroll
   - Input field with Send button
   - Dark styled appearance

---

## How to Use

### 1. Start Game with Multiple Players

**Terminal 1:**
```bash
cd c:\Users\HongMingWang\Documents\learning_classroom
godot --path . --scene Lobby.tscn
# Click "Host"
```

**Terminal 2:**
```bash
cd c:\Users\HongMingWang\Documents\learning_classroom
godot --path . --scene Lobby.tscn
# Click "Join by IP" → 127.0.0.1:7000
```

### 2. In StudyScene

- **Type** message in the input field at bottom-left
- **Press Enter** or **click Send** button
- Message appears for all players with format: `[PlayerName] Your message`
- Chat history is preserved (up to 100 messages)

---

## Chat Features

✅ **Real-time messaging** - Messages sent via RPC to all peers
✅ **Player identification** - Shows who sent each message
✅ **Auto-scroll** - Latest messages always visible
✅ **Message history** - Shows recent messages
✅ **Network synchronized** - Works across all connected players
✅ **Clean UI** - Dark panel at bottom-left

---

## Technical Details

### ChatManager.gd

```gdscript
# Send a message
ChatManager.send_message("Hello everyone!")

# Get chat history
var messages = ChatManager.get_history()

# Listen for new messages
if not ChatManager.message_received.is_connected(callback):
    ChatManager.message_received.connect(callback)
```

### Chat Flow

```
Player types message
  ↓
Clicks Send or presses Enter
  ↓
ChatUI._send_message() called
  ↓
ChatManager.send_message(text)
  ↓
ChatManager.broadcast_message.rpc()
  ↓
All peers receive: broadcast_message()
  ↓
message_received signal emitted
  ↓
ChatUI._on_message_received() updates display
  ↓
Message appears for all players
```

---

## Console Output

When chat is working:

```
ChatManager initialized
ChatUI ready
✓ Connected to chat_manager.message_received
✓ Connected send button
✓ Connected chat input

[Player1 sends message]
Chat: [Player1] Hello!
→ broadcast_message RPC sent

[Player2 receives]
Chat: [Player1] Hello!
→ Message displayed
```

---

## Testing

### Test 1: Single Message
1. Player 1 types: "Hello"
2. Player 2 types: "Hi there!"
3. Both see both messages

### Test 2: Multiple Messages
1. Keep chat open during study session
2. Multiple messages accumulate
3. Auto-scroll works as new messages arrive
4. History preserved

### Test 3: Three+ Players
1. Start host
2. Connect client 1
3. Connect client 2
4. All three can chat
5. Messages appear for all simultaneously

---

## If Chat Doesn't Work

### Check 1: Is ChatManager created?
```gdscript
var chat_mgr = get_tree().root.get_node_or_null("ChatManager")
print("ChatManager exists: ", chat_mgr != null)
```

### Check 2: Are nodes found?
Look for in console:
```
✓ Connected to chat_manager.message_received
✓ Connected send button
✓ Connected chat input
```

### Check 3: Network connected?
```gdscript
print("Is multiplayer connected: ", multiplayer.is_connected_to_server())
print("My peer ID: ", multiplayer.get_unique_id())
```

### Check 4: Player names set?
```gdscript
print("NetworkController.players: ", NetworkController.players)
```

---

## Customization

### Change Chat Position
Edit StudyScene.tscn ChatPanel anchors:
```gdscene
anchor_left = 0.0      # Left edge
anchor_top = 0.65      # 65% down
anchor_right = 0.35    # 35% width
anchor_bottom = 1.0    # Bottom edge
```

### Change Chat Style
Edit ChatPanelStyle in StudyScene.tscn:
```gdscene
bg_color = Color(0.1, 0.1, 0.1, 0.85)  # Dark gray
border_color = Color(0.3, 0.3, 0.3, 1.0)  # Light gray border
```

### Increase Message History
Edit ChatManager.gd:
```gdscript
const MAX_MESSAGES = 100  # Change to larger number
```

---

## Files Created/Modified

### Created
- **ChatManager.gd** - Core chat RPC logic
- **StudyScene/ChatUI.gd** - UI handling
- **StudyScene/StudyScene.tscn** - Chat UI elements

### Modified
- **StudyScene/StudyScene.tscn** - Added chat panel

---

## Next Steps

1. **Test** with 2+ players
2. **Verify** messages appear correctly
3. **Check** formatting and styling
4. **Deploy** when confident

---

**Chat system is ready to use! 💬**
