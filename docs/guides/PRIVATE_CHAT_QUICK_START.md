# 🚀 Private Chat - Quick Integration Guide

## What You Get

✅ **PrivateChatSystem.gd** - Handles all backend communication
✅ **PrivateChatPanel.gd** - UI controller for the chat interface
✅ **PrivateChatPanel.tscn** - Pre-built scene with proper layout
✅ Complete backend API support (5 endpoints)

---

## Quick Setup (3 Steps)

### Step 1: Add PrivateChatSystem as Autoload (Recommended)

Edit `project.godot` file:

```ini
[autoload]
PrivateChatSystem="*res://scripts/systems/PrivateChatSystem.gd"
```

This makes it available globally without creating instances.

### Step 2: Add ChatPanel to Your Scene

Open your game scene (e.g., Lobby.tscn) and add:

```gdscript
# In your scene script:
func _ready():
    # Instantiate the chat panel
    var chat_panel = preload("res://scenes/chat/PrivateChatPanel.tscn").instantiate()
    add_child(chat_panel)
```

Or manually:
1. Open the scene where you want chat
2. Right-click → Instance Child Scene
3. Select `res://scenes/chat/PrivateChatPanel.tscn`
4. Position and resize as needed

### Step 3: Test It!

1. Start Godot game
2. Login with two different accounts in two windows
3. Open the ChatPanel
4. Select a conversation
5. Type and send a message
6. The message should appear immediately

---

## Expected Console Output

When you send a message:
```
📤 Sending message to user ...
🔗 HTTP Request: http://localhost:8080/api/v1/chat/send
   ✅ Callback handler triggered for: _on_message_sent
   🧹 Cleaned up request, remaining: 0
✅ Message sent successfully!
📧 Loading messages with user ...
```

When you load messages:
```
📧 Loading messages with user ...
🔗 HTTP Request: http://localhost:8080/api/v1/chat/messages/...
   ✅ Callback handler triggered for: _on_messages_loaded
✅ Loaded 5 messages
✓ Marking messages from user-id as read...
```

---

## Using Programmatically

If you want to control chat from other scripts:

```gdscript
# Get reference to the system
var private_chat = PrivateChatSystem  # If using autoload

# Send a message
private_chat.send_message("recipient-user-id", "Hello!")

# Load conversations
private_chat.load_conversations()

# Load specific conversation
private_chat.load_messages("user-id-123")

# Get unread count
private_chat.get_unread_count()

# Listen for signals
private_chat.message_sent_successfully.connect(func():
    print("Message sent!")
)

private_chat.conversations_loaded.connect(func(convs):
    print("Conversations: ", convs)
)
```

---

## Backend Restart (if needed)

If you made changes to the backend:

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
docker-compose down
docker-compose up -d
```

---

## Troubleshooting Checklist

✅ **Docker running?**
```powershell
docker ps
```

✅ **Backend responsive?**
```powershell
curl http://localhost:8080/health
```

✅ **User logged in?**
Check Godot console for "✅ Login successful!"

✅ **PrivateChatSystem initialized?**
Check for "💬 PrivateChatSystem initialized" in console

✅ **ChatPanel script attached?**
Check that `PrivateChatPanel.gd` is attached to the ChatPanel node

✅ **All child nodes named correctly?**
- ConversationList (ItemList)
- MessageList (ItemList)
- MessageInput (LineEdit)
- SendButton (Button)
- UnreadLabel (Label)

---

## API Summary

| Endpoint | Method | Purpose | Auth |
|----------|--------|---------|------|
| `/chat/send` | POST | Send message | ✅ |
| `/chat/messages/:id` | GET | Get chat history | ✅ |
| `/chat/conversations` | GET | List conversations | ✅ |
| `/chat/messages/:id/read` | PUT | Mark as read | ✅ |
| `/chat/unread` | GET | Get unread count | ✅ |

---

## Next: Enhance The UI

Want to add more features?

```gdscript
# In PrivateChatPanel.gd, add:

# Auto-refresh every 5 seconds
func _process(delta: float):
    refresh_timer -= delta
    if refresh_timer <= 0:
        private_chat_system.load_conversations()
        refresh_timer = 5.0

# Add typing indicator
func _on_message_input_changed(new_text: String):
    # Send "typing" status to backend

# Add emoji picker
func _open_emoji_picker():
    # Show emoji selection popup

# Add message reactions
func _add_reaction_to_message(message_id: String, emoji: String):
    # Post reaction to backend
```

---

## File Locations

- Script: `res://scripts/systems/PrivateChatSystem.gd`
- UI Script: `res://scripts/ui/PrivateChatPanel.gd`
- Scene: `res://scenes/chat/PrivateChatPanel.tscn`
- Backend: `internal/api/handlers.go` (chat handlers)
- Database: SQLite `messages` table

---

## Success Criteria

You know it's working when:

1. ✅ Two users can see each other's conversations
2. ✅ Messages appear immediately after sending
3. ✅ Chat history loads when selecting a conversation
4. ✅ Unread count decreases when opening a conversation
5. ✅ Timestamps appear on messages
6. ✅ Backend logs show all requests being processed
7. ✅ Database stores messages persistently

---

## Need Help?

Check the detailed guide: `PRIVATE_CHAT_IMPLEMENTATION.md`

Or ask about:
- Custom message styling
- Group chats
- Message notifications
- Typing indicators
- Message reactions
