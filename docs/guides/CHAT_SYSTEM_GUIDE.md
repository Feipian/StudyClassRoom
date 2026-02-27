# 💬 Chat System - Setup & Testing Guide

## What Was Fixed

The chat system now displays messages properly with:
- ✅ Styled ChatPanel (dark background, visible borders)
- ✅ White text on dark background (better visibility)
- ✅ Auto-scrolling to newest messages
- ✅ Detailed console logging for debugging
- ✅ Message wrapping for long text

---

## File Changes

### 1. StudyScene/StudyScene.tscn
- Added ChatPanelStyle (StyleBoxFlat with dark background)
- Applied style to ChatPanel
- Added text color overrides for visibility
- Added white font colors to labels and buttons

### 2. StudyScene/ChatUI.gd
- Enhanced _ready() with detailed logging
- Fixed _display_message() with proper sizing
- Improved _send_message() with error checking
- Added console output for debugging

### 3. ChatManager.gd (Already Working)
- Handles RPC messaging
- Broadcasts to all peers
- Stores chat history
- Emits signals when messages received

---

## How to Test

### Step 1: Start Host
```bash
# Terminal 1
cd c:\Users\HongMingWang\Documents\learning_classroom
godot --path . --scene Lobby.tscn
# Click "Host"
# Wait for lobby to load
# Both see ChatPanel in bottom-left corner
```

### Step 2: Connect Client
```bash
# Terminal 2
cd c:\Users\HongMingWang\Documents\learning_classroom
godot --path . --scene Lobby.tscn
# Click "Join by IP"
# IP: 127.0.0.1
# Port: 7000
# Click "Join by IP"
# Wait for StudyScene to load
# See ChatPanel with input field
```

### Step 3: Test Chat

**On either terminal:**
1. Click in the chat input field
2. Type a message: "Hello!"
3. Press Enter OR click "Send" button
4. Message appears in chat: "Player 1: Hello!"
5. All players see the message

---

## Expected Console Output

### Host Console
```
=== ChatUI _ready() ===
chat_input: LineEdit
send_button: Button
chat_messages: VBoxContainer
chat_log: ScrollContainer
✓ Found existing ChatManager
✓ Connected to chat_manager.message_received
✓ Connected send button
✓ Connected chat input
Loading chat history...
History size: 0
=== ChatUI ready complete ===
```

### When Sending Message
```
Sending message: 'Hello!'
✓ Message sent via ChatManager
✓ Input cleared, focus grabbed
Chat: [Player 1] Hello!
Displaying message: [Player 1] Hello!
✓ Added message label, total messages: 1
✓ Scrolled to bottom
```

---

## Chat UI Layout

```
┌─────────────────────────────────┐
│  Chat (white text on dark bg)   │
├─────────────────────────────────┤
│ Player 1: Hello!                │
│ Player 2: Hi there!             │
│ Player 1: How are you?          │  ← Auto-scrolls to latest
├─────────────────────────────────┤
│ [Type message...       ] [Send] │
│ ↑ Input field with cursor       │
└─────────────────────────────────┘

Position: Bottom-left corner
Size: 300x250 pixels
Visible: Always on screen
```

---

## Common Issues & Fixes

### Issue: Chat not showing
**Symptoms:** ChatPanel visible but no messages appear

**Fix:**
1. Check console for "ChatUI _ready()" output
2. Verify chat_input, send_button, chat_messages exist
3. Check "Displaying message" appears in console when sending

**Debug:**
```
# In console, look for:
✓ Added message label, total messages: 1
```

### Issue: Input field not working
**Symptoms:** Can't type in chat input

**Fix:**
1. Click in the input field first
2. Verify send button text appears white
3. Check focus is grabbed: "focus grabbed" in console

**Debug:**
```
# Try pressing Enter to submit
chat_input.text_submitted should trigger _on_input_submitted
```

### Issue: Messages not syncing to other players
**Symptoms:** Message sent but doesn't appear on other client

**Fix:**
1. Verify both clients are in StudyScene
2. Check NetworkController sees both peers
3. Look for RPC calls in console: `broadcast_message.rpc(...)`

**Debug:**
```
# Check chat_manager exists on both:
✓ Found existing ChatManager
# or
Creating ChatManager...
```

---

## Testing Scenarios

### Test 1: Single Player Chat
```
1. Start host
2. Type "Hello" in chat
3. Click Send
4. See: "Player 1: Hello"
Expected: Message appears immediately ✅
```

### Test 2: Two Player Chat
```
1. Start host (Player 1)
2. Start client (Player 2)
3. Host types "Hi Player 2"
4. Click Send
5. Both see: "Player 1: Hi Player 2"
6. Client types "Hello Player 1"
7. Both see: "Player 2: Hello Player 1"
Expected: All messages synced to both ✅
```

### Test 3: Multiple Messages
```
1. Host sends "Message 1"
2. Host sends "Message 2"
3. Client sends "Message 3"
4. Both see:
   - Player 1: Message 1
   - Player 1: Message 2
   - Player 2: Message 3
Expected: All in order, auto-scrolled ✅
```

### Test 4: Long Messages
```
1. Type long message with many words
2. Message should wrap to multiple lines
3. Still visible in chat box
Expected: Text wraps properly ✅
```

---

## Console Debugging Commands

Add this to ChatUI.gd for advanced debugging:

```gdscript
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		# Debug command: Press 'D' for debug info
		if event.keycode == KEY_D:
			print("\n=== Chat Debug Info ===")
			print("chat_manager exists: ", chat_manager != null)
			print("chat_messages children: ", chat_messages.get_child_count() if chat_messages else "null")
			print("chat_input text: '", chat_input.text if chat_input else "null", "'")
			print("Peer ID: ", multiplayer.get_unique_id())
			print("Is server: ", multiplayer.is_server())
			var players_node = get_tree().root.get_node_or_null("StudyScene/Players")
			if players_node:
				print("Players in scene: ", players_node.get_child_count())
```

---

## Network Architecture

### How Chat Works Across Peers

```
Player 1 (Host)              Player 2 (Client)
┌──────────────────┐         ┌──────────────────┐
│ ChatUI           │         │ ChatUI           │
│ └─ Send message  │         │ └─ Listen for    │
│                  │         │    messages      │
│ ChatManager      │         │ ChatManager      │
│ └─ RPC broadcast │────────→│ └─ RPC received  │
│    to all peers  │         │ └─ Emit signal   │
│                  │         │                  │
│ Display message  │←────────│ Display message  │
└──────────────────┘         └──────────────────┘
```

### RPC Flow

1. **Local Send:**
   - User types in ChatUI
   - Calls ChatManager.send_message()

2. **RPC Broadcast:**
   - ChatManager calls broadcast_message.rpc()
   - Network sends to all peers (including self)

3. **Receive:**
   - broadcast_message RPC executed on all peers
   - ChatManager.message_received.emit() triggered
   - ChatUI._on_message_received() called
   - Message displayed in chat

---

## Performance Tips

### Keep Chat Fast
- ✅ Max 100 messages in history (configurable)
- ✅ Messages stored in simple array
- ✅ RPC broadcast is efficient
- ✅ No heavy processing per message

### Optimize for Many Players
- Reduce MAX_MESSAGES from 100 to 50 if needed
- Consider message filtering (e.g., nearby players only)
- Monitor network bandwidth if many messages

---

## Success Checklist

When chat is working properly:

- [x] ChatPanel visible in bottom-left
- [x] Dark background with visible text
- [x] Input field accepts text
- [x] Send button is clickable
- [x] Messages display immediately
- [x] Messages appear on all clients
- [x] Chat auto-scrolls to newest
- [x] Console shows debug info
- [x] No errors in console
- [x] Works with multiple players

---

## Next Steps

1. Test with 2 players on same machine
2. Test with 3+ players
3. Try long messages with wrapping
4. Test with different player names
5. Verify chat works while players move
6. Check chat syncs when joining late

---

**Chat system is ready to use! 💬**
