# 🏗️ Chat System Architecture - Message Display

## Complete Data Flow

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         GODOT GAME                                       │
└─────────────────────────────────────────────────────────────────────────┘

                              PrivateChatPanel.gd
                                      │
                    ┌───────────────────┼───────────────────┐
                    │                   │                   │
        Load Messages        Display Messages      Send Message
                    │                   │                   │
                    ▼                   ▼                   ▼
        load_messages()     _on_messages_loaded()  _send_message()
             │                        │                    │
             │ Signal                 │ Creates             │
             │ messages_loaded        │ MessageBubble      │ API Call
             │                        │ instances          │
             ▼                        ▼                    ▼
      PrivateChatSystem           MessageBubble        Backend API
        (API Layer)             (Individual Message)     /chat/send
             │                        │                    │
             └────────────────────────┼────────────────────┘
                                      │
                                      ▼
                            Database (SQLite)
                              messages table
```

---

## Visual Layout

```
┌────────────────────────────────────────────────────────────────┐
│  PrivateChatPanel.tscn - The Complete UI Structure             │
└────────────────────────────────────────────────────────────────┘

PrivateChatPanel (Control - Full screen)
│
└─ VBoxContainer
   │
   ├─ UnreadLabel (📬 Unread: 0)
   │
   └─ HBoxContainer (Main content area)
      │
      ├─ ConversationList (VBoxContainer, 250px wide)
      │  │
      │  ├─ Label ("Conversations")
      │  │
      │  └─ ItemList
      │     ├─ John 🔴 (2)
      │     ├─ Sarah
      │     └─ Mike
      │
      └─ ChatArea (VBoxContainer, expand)
         │
         ├─ ChatHeader (Label "💬 Chat")
         │
         └─ VBoxContainer
            │
            ├─ ScrollContainer ◄─── MESSAGES GO HERE
            │  │
            │  └─ MessagesVBox (VBoxContainer - dynamic children)
            │     │
            │     ├─ MessageBubble #1
            │     │  └─ PanelContainer
            │     │     └─ MarginContainer
            │     │        └─ VBoxContainer
            │     │           ├─ MessageText
            │     │           └─ TimestampText
            │     │
            │     ├─ MessageBubble #2
            │     │  └─ (same structure)
            │     │
            │     └─ MessageBubble #N
            │        └─ (same structure)
            │
            └─ HBoxContainer (Input area)
               │
               ├─ MessageInput (LineEdit)
               │
               └─ SendButton
```

---

## Message Display Cycle

### User Sends Message

```
User types: "Hello!"
     ↓
User clicks Send or presses Enter
     ↓
_on_send_pressed() / _on_message_input_submitted()
     ↓
_send_message()
  ├─ Get message text: "Hello!"
  ├─ Get recipient: other_user_id
  ├─ Call: PrivateChatSystem.send_message()
  └─ Clear input field
     ↓
PrivateChatSystem.send_message(to_user_id, "Hello!")
  ├─ Create HTTPRequest
  ├─ POST to http://localhost:8080/api/v1/chat/send
  ├─ Body: {to_user_id: "xyz", content: "Hello!"}
  ├─ Include JWT token in header
  └─ Emit signal: message_sent_successfully
     ↓
_on_message_sent() callback
  ├─ Reload conversation
  └─ Call: PrivateChatSystem.load_messages()
     ↓
Messages reload with your new message included!
     ↓
_on_messages_loaded(messages: Array)
  ├─ For each message in array:
  │  ├─ Create: var bubble = message_bubble_scene.instantiate()
  │  ├─ Setup: bubble.setup_message(content, timestamp, is_from_you)
  │  └─ Add: message_container.add_child(bubble)
  │
  └─ Auto-scroll to bottom
```

---

## Message Bubble Creation

```
MessageBubble Instance Created
     ↓
setup_message(content="Hello!", timestamp="12:34:56", from_you=true)
     ↓
Set content:
  ├─ message_label.text = "Hello!"
  └─ timestamp_label.text = "12:34:56"
     ↓
If from_you == true:
  ├─ Text alignment: RIGHT
  ├─ Background: Dark Cyan (0.1, 0.4, 0.6, 0.8)
  ├─ Border: Bright Cyan (0, 0.8, 1, 1)
  ├─ Position: 40-100% of screen width (right side)
  └─ Results in: ┌─────────────────────────┐
                 │         "Hello!"  [TIME]│
                 └─────────────────────────┘
Else (from_you == false):
  ├─ Text alignment: LEFT
  ├─ Background: Dark Gray (0.3, 0.3, 0.3, 0.8)
  ├─ Border: Gray (0.5, 0.5, 0.5, 1)
  ├─ Position: 0-60% of screen width (left side)
  └─ Results in: ┌─────────────────────────┐
                 │"Hello!"  [TIME]         │
                 └─────────────────────────┘
```

---

## File Interaction Diagram

```
                    ┌──────────────────────────────┐
                    │   PrivateChatSystem.gd       │
                    │   (Backend Communication)    │
                    │                              │
                    │ • send_message()             │
                    │ • load_messages()            │
                    │ • load_conversations()       │
                    │ • mark_as_read()             │
                    └──────────────────────────────┘
                                 ▲
                                 │
                    ┌────────────┴────────────┐
                    │                         │
         ┌──────────────────────────┐   ┌─────────────────────────┐
         │  PrivateChatPanel.gd     │   │  Backend (Go/Echo)      │
         │  (Main UI Controller)    │   │  /api/v1/chat/*         │
         │                          │   │                         │
         │ • _ready()               │   │ • SendMessage()         │
         │ • _on_messages_loaded()  │───► • GetMessages()         │
         │ • _send_message()        │   │ • GetConversations()    │
         │ • _on_conversation...()  │   │ • MarkMessagesAsRead()  │
         └──────────────────────────┘   │ • GetUnreadCount()      │
                    │                    └─────────────────────────┘
                    │                              ▲
                    │ Creates instances           │
                    │                             │
                    ▼                             │
         ┌──────────────────────────┐             │
         │  MessageBubble.gd        │             │
         │  (Individual Message)    │             │
         │                          │        Database
         │ • setup_message()        │        (SQLite)
         │ • Positioning Logic      │
         │ • Color/Style Logic      │        messages
         │                          │        table
         └──────────────────────────┘
```

---

## Signal Flow

```
PrivateChatSystem (Backend Communication)
  │
  ├─ conversations_loaded(convs: Array)
  │  └─ Emitted when GET /chat/conversations completes
  │     └─ PrivateChatPanel receives: _on_conversations_loaded()
  │
  ├─ messages_loaded(messages: Array)
  │  └─ Emitted when GET /chat/messages/:user_id completes
  │     └─ PrivateChatPanel receives: _on_messages_loaded()
  │        └─ Creates MessageBubble instances
  │
  ├─ message_sent_successfully()
  │  └─ Emitted when POST /chat/send completes
  │     └─ PrivateChatPanel receives: _on_message_sent()
  │        └─ Reloads conversation with new message
  │
  └─ unread_count_updated(count: int)
     └─ Emitted when GET /chat/unread completes
        └─ PrivateChatPanel receives: _on_unread_count_updated()
           └─ Updates UnreadLabel
```

---

## Node Hierarchy (PrivateChatPanel.tscn)

```
PrivateChatPanel: Control
├─ VBoxContainer
│  ├─ UnreadLabel: Label
│  │  └─ text = "📬 Unread: 0"
│  │
│  └─ HBoxContainer
│     ├─ ConversationList: VBoxContainer
│     │  ├─ Label
│     │  │  └─ text = "Conversations"
│     │  │
│     │  └─ ItemList (conversation_list)
│     │     └─ item_selected → _on_conversation_selected()
│     │
│     └─ ChatArea: VBoxContainer
│        ├─ ChatHeader: Label
│        │  └─ text = "💬 Chat"
│        │
│        └─ VBoxContainer
│           ├─ ScrollContainer (message_scroll)
│           │  └─ MessagesVBox: VBoxContainer (message_container)
│           │     ├─ MessageBubble (instance)
│           │     ├─ MessageBubble (instance)
│           │     └─ ... (dynamic)
│           │
│           └─ HBoxContainer
│              ├─ MessageInput: LineEdit (message_input)
│              │  └─ text_submitted → _on_message_input_submitted()
│              │
│              └─ SendButton: Button (send_button)
│                 └─ pressed → _on_send_pressed()
```

---

## Complete Request/Response Flow

```
User Interface (Godot)
       ↓
[Send Button Pressed]
       ↓
PrivateChatPanel._on_send_pressed()
       ↓
_send_message()
  ├─ message_text = "Hello!"
  ├─ to_user_id = "other-user-uuid"
  └─ PrivateChatSystem.send_message(to_user_id, message_text)
       ↓
PrivateChatSystem.send_message()
  ├─ Create HTTPRequest node
  ├─ POST to http://localhost:8080/api/v1/chat/send
  ├─ Headers: Authorization: Bearer {JWT_TOKEN}
  ├─ Body: {to_user_id: "...", content: "Hello!"}
  └─ Callback: _on_message_sent()
       ↓
Backend API Handler
       ↓
handlers.go::SendMessage()
  ├─ Get sender from JWT: user_id
  ├─ Validate recipient exists
  ├─ Create Message record
  ├─ Save to database
  └─ Return: {success: true, message_id: "..."}
       ↓
HTTP Response 201 Created
       ↓
HTTPRequest.done signal fired
       ↓
PrivateChatSystem._on_message_sent()
  ├─ Emit: message_sent_successfully
  └─ Call: load_messages() to get latest
       ↓
PrivateChatPanel._on_message_sent()
  └─ Call: PrivateChatSystem.load_messages(user_id)
       ↓
PrivateChatSystem.load_messages()
  ├─ Create HTTPRequest node
  ├─ GET http://localhost:8080/api/v1/chat/messages/user-id
  ├─ Headers: Authorization: Bearer {JWT_TOKEN}
  └─ Callback: _on_messages_loaded()
       ↓
Backend API Handler
       ↓
handlers.go::GetMessages()
  ├─ Get sender from JWT
  ├─ Query database for messages between sender and recipient
  ├─ Return array of Message records
  └─ Response: [{id, from_user_id, to_user_id, content, created_at}, ...]
       ↓
HTTP Response 200 OK
       ↓
HTTPRequest.done signal fired
       ↓
PrivateChatSystem._on_messages_loaded()
  ├─ Parse JSON response into Array
  └─ Emit: messages_loaded(messages)
       ↓
PrivateChatPanel._on_messages_loaded(messages)
  ├─ Clear existing MessageBubble instances
  ├─ For each message in array:
  │  ├─ Create: bubble = message_bubble_scene.instantiate()
  │  ├─ Call: bubble.setup_message(content, timestamp, is_from_you)
  │  └─ Add: message_container.add_child(bubble)
  │
  ├─ Bubble.setup_message() handles:
  │  ├─ Set message_label.text = content
  │  ├─ Set timestamp_label.text = timestamp
  │  ├─ If is_from_you:
  │  │  ├─ Align RIGHT
  │  │  ├─ Color CYAN
  │  │  └─ Position at 40-100% width
  │  └─ Else:
  │     ├─ Align LEFT
  │     ├─ Color GRAY
  │     └─ Position at 0-60% width
  │
  └─ Auto-scroll to bottom: message_scroll.scroll_vertical = INT_MAX
       ↓
✅ DONE - Message appears in UI!
```

---

This is the complete implementation! All pieces work together to create a modern, professional chat interface. 🎉
