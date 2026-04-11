# 🎮 Private Chat System - Implementation Guide

## Overview

The private chat system allows players to send private messages to each other through the backend API. The system consists of:

1. **Backend**: API endpoints for storing and retrieving messages
2. **PrivateChatSystem**: Godot script that handles API communication
3. **PrivateChatPanel**: UI for displaying and managing conversations

---

## Architecture

```
Backend (Go)                  Godot Frontend
┌──────────────┐             ┌──────────────────┐
│ Message API  │◄────────────┤ PrivateChatSystem├────────┐
│              │   HTTP      │                  │         │
└──────────────┘             └──────────────────┘         │
     Database                          △                  │
   (messages)                          │                  ▼
                                       │            ┌──────────────┐
                                       └────────────┤ ChatPanel UI │
                                                    │              │
                                                    └──────────────┘
```

---

## Backend API Endpoints

### 1. Send Message
**POST** `/api/v1/chat/send`
```json
Headers: Authorization: Bearer <token>
Body: {
  "to_user_id": "recipient-user-id",
  "content": "Hello! How are you?"
}
Response: {
  "message": "Message sent successfully",
  "data": { message object }
}
```

### 2. Get Messages (Chat History)
**GET** `/api/v1/chat/messages/:user_id?limit=50&offset=0`
```
Headers: Authorization: Bearer <token>
Response: {
  "data": [ array of message objects ],
  "count": 50
}
```

### 3. Get Conversations (List)
**GET** `/api/v1/chat/conversations`
```
Headers: Authorization: Bearer <token>
Response: {
  "data": [
    {
      "other_user_id": "...",
      "username": "alice",
      "last_message": "Hey there!",
      "last_time": "2026-03-07T12:34:56Z",
      "unread_count": 2
    }
  ],
  "count": 5
}
```

### 4. Mark Messages as Read
**PUT** `/api/v1/chat/messages/:user_id/read`
```
Headers: Authorization: Bearer <token>
Response: {
  "message": "Messages marked as read",
  "updated": 2
}
```

### 5. Get Unread Count
**GET** `/api/v1/chat/unread`
```
Headers: Authorization: Bearer <token>
Response: {
  "unread_count": 5
}
```

---

## Godot Scripts

### PrivateChatSystem.gd

Main system script that handles all backend communication.

**Location**: `res://scripts/systems/PrivateChatSystem.gd`

**Key Methods**:
```gdscript
# Send a message
send_message(to_user_id: String, content: String) -> void

# Load chat history with a user
load_messages(user_id: String, limit: int = 50) -> void

# Get all conversations
load_conversations() -> void

# Mark messages as read
mark_messages_as_read(from_user_id: String) -> void

# Get unread message count
get_unread_count() -> void
```

**Signals**:
```gdscript
signal message_received(from_user: Dictionary, message: String)
signal messages_loaded(messages: Array)
signal conversations_loaded(conversations: Array)
signal unread_count_updated(count: int)
signal message_sent_successfully
```

---

### PrivateChatPanel.gd

UI controller for the chat interface.

**Location**: `res://scripts/ui/PrivateChatPanel.gd`

**Features**:
- Lists all conversations with unread count badges
- Shows message history with timestamps
- Send new messages via text input
- Auto-marks messages as read when conversation opened
- Displays unread message count

---

## Scene Setup

### 1. Add PrivateChatSystem to Autoload (Optional)

Edit `project.godot`:
```ini
[autoload]
PrivateChatSystem="*res://scripts/systems/PrivateChatSystem.gd"
```

Or add as child of root node programmatically.

### 2. Create ChatPanel Scene

Create a new scene with this structure:

```
ChatPanel (Control)
├── VBoxContainer
│   ├── UnreadLabel (Label) - "📬 Unread: 5"
│   ├── HBoxContainer
│   │   ├── ConversationList (ItemList)
│   │   │   └── [Shows list of users with unread badges]
│   │   └── ChatArea (VBoxContainer)
│   │       ├── VBoxContainer
│   │       │   ├── MessageList (ItemList)
│   │       │   │   └── [Shows message history]
│   │       │   ├── MessageInput (LineEdit)
│   │       │   │   └── placeholder: "Type message..."
│   │       │   └── SendButton (Button)
│   │       │       └── text: "Send"
```

### 3. Attach Script

Attach `PrivateChatPanel.gd` to the ChatPanel node.

---

## Usage Example

### In Your Game Scene

```gdscript
# Get reference to systems
var cloud_auth = get_tree().root.get_node_or_null("CloudAuthSystem")
var private_chat = get_tree().root.find_child("PrivateChatSystem", true, false)

# Load conversations
private_chat.load_conversations()

# Send a message
private_chat.send_message("user-id-123", "Hey! Wanna study together?")

# Load chat history with a user
private_chat.load_messages("user-id-123")

# Get unread count
private_chat.get_unread_count()
```

---

## Database Schema

### messages table

```sql
CREATE TABLE messages (
    id TEXT PRIMARY KEY,
    from_user_id TEXT NOT NULL,
    to_user_id TEXT NOT NULL,
    content TEXT NOT NULL,
    is_read BOOLEAN DEFAULT false,
    read_at DATETIME,
    created_at DATETIME NOT NULL
);

CREATE INDEX idx_messages_from_user ON messages(from_user_id);
CREATE INDEX idx_messages_to_user ON messages(to_user_id);
```

---

## Features

✅ **Private Messaging** - Send messages to specific users
✅ **Message History** - View chat history with any user
✅ **Conversations List** - See all users you've chatted with
✅ **Unread Tracking** - Know how many unread messages you have
✅ **Read Status** - Mark messages as read when viewed
✅ **Timestamps** - See when each message was sent
✅ **Backend Storage** - Messages persist in database
✅ **Authentication** - Only authenticated users can chat

---

## Security

✅ **JWT Authentication** - All endpoints require valid JWT token
✅ **User Isolation** - Users can only see their own messages
✅ **Token Validation** - Backend validates sender identity
✅ **Recipient Validation** - Can only send to existing users

---

## Testing

### Test with PowerShell

```powershell
# Get auth token
$login = Invoke-WebRequest -Uri "http://localhost:8080/api/v1/auth/login" `
    -Method POST `
    -Headers @{"Content-Type"="application/json"} `
    -Body '{"username":"alice","password":"password"}' | ConvertFrom-Json

$token = $login.token

# Send a message
Invoke-WebRequest -Uri "http://localhost:8080/api/v1/chat/send" `
    -Method POST `
    -Headers @{
        "Content-Type"="application/json"
        "Authorization"="Bearer $token"
    } `
    -Body '{"to_user_id":"bob-id","content":"Hello Bob!"}' `
    -UseBasicParsing
```

---

## Next Steps

1. ✅ Add PrivateChatSystem.gd script to your project
2. ✅ Add PrivateChatPanel.gd script to your project
3. ✅ Create ChatPanel scene with proper UI hierarchy
4. ✅ Test sending and receiving messages
5. ✅ Integrate into your main game UI
6. ✅ (Optional) Add typing indicators
7. ✅ (Optional) Add message reactions/emojis
8. ✅ (Optional) Add voice message support

---

## Troubleshooting

### Issue: "Not authenticated - cannot send message"
**Solution**: Make sure CloudAuthSystem is initialized and user is logged in

### Issue: "PrivateChatSystem not found"
**Solution**: Make sure PrivateChatSystem is added as a child node before using it

### Issue: HTTPRequest callback not firing
**Solution**: PrivateChatSystem keeps requests alive in `active_requests` array - should be fine

### Issue: Messages not showing
**Solution**: Check that `_on_messages_loaded` is receiving data - may need to debug API response

---

## Performance Tips

- Limit message history loading to last 50 messages
- Cache conversation list instead of reloading every time
- Implement pagination for large message histories
- Clear old messages periodically (database cleanup)

---

## Future Enhancements

- Group chats
- Message reactions/emojis
- Typing indicators ("alice is typing...")
- Message edit/delete
- Voice messages
- Image attachments
- Message search
- Message pinning
