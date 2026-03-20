# 📊 VISUAL DIAGRAM - Complete Chat Integration

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        GODOT GAME                               │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  ┌────────────────────────────────────────────────────────┐   │
│  │ Lobby.tscn                                             │   │
│  │                                                        │   │
│  │  ┌────────────────────────────────────────────┐        │   │
│  │  │ VBox                                       │        │   │
│  │  │                                            │        │   │
│  │  │  [Refresh] [Join] [Back]                  │        │   │
│  │  │  [👥 Friends] [💬 Chat] ← Click here!    │        │   │
│  │  │                                            │        │   │
│  │  │  Server List (Room List)                  │        │   │
│  │  │  Manual IP Configuration                  │        │   │
│  │  │  [Start Game]                             │        │   │
│  │  └────────────────────────────────────────────┘        │   │
│  │                                                        │   │
│  │  ┌──────────────────────────────────┐                 │   │
│  │  │ FriendsPanelContainer (hidden)   │                 │   │
│  │  │  └─ FriendsPanel                 │                 │   │
│  │  └──────────────────────────────────┘                 │   │
│  │                                                        │   │
│  │  ┌──────────────────────────────────┐ ← NEW           │   │
│  │  │ PrivateChatPanelContainer        │                 │   │
│  │  │  └─ PrivateChatPanel             │                 │   │
│  │  │     ├─ ConversationList          │                 │   │
│  │  │     ├─ ChatArea                  │                 │   │
│  │  │     │  ├─ ScrollContainer        │                 │   │
│  │  │     │  │  └─ MessagesVBox        │                 │   │
│  │  │     │  │     ├─ MessageBubble    │                 │   │
│  │  │     │  │     ├─ MessageBubble    │                 │   │
│  │  │     │  │     └─ ...              │                 │   │
│  │  │     │  └─ MessageInput           │                 │   │
│  │  │     │  └─ SendButton             │                 │   │
│  │  └──────────────────────────────────┘                 │   │
│  │                                                        │   │
│  └────────────────────────────────────────────────────────┘   │
│                                                                 │
│  Controlled by: lobby_ui.gd                                     │
│  - Handles Chat button click                                    │
│  - Toggles PrivateChatPanelContainer.visible                    │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                      BACKEND (Go/Echo)                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  PrivateChatSystem.gd communicates with:                       │
│                                                                 │
│  POST   /api/v1/chat/send                → Send message        │
│  GET    /api/v1/chat/messages/:user_id   → Load history        │
│  GET    /api/v1/chat/conversations       → List conversations  │
│  PUT    /api/v1/chat/messages/:id/read   → Mark as read        │
│  GET    /api/v1/chat/unread              → Unread count        │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
                              ↓
┌─────────────────────────────────────────────────────────────────┐
│                    DATABASE (SQLite)                            │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  messages table:                                               │
│  ├─ id (UUID primary key)                                      │
│  ├─ from_user_id (sender)                                      │
│  ├─ to_user_id (recipient)                                     │
│  ├─ content (message text)                                     │
│  ├─ is_read (status)                                           │
│  ├─ read_at (when read)                                        │
│  └─ created_at (timestamp)                                     │
│                                                                 │
└─────────────────────────────────────────────────────────────────┘
```

---

## User Flow

```
┌──────────────────────────────────────────────────────────────┐
│ STEP 1: Lobby Opens                                          │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  User sees:                                                 │
│  ┌────────────────────────────────────────────────────┐    │
│  │ [Refresh] [Join] [Back] [👥 Friends] [💬 Chat] ← │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
│  PrivateChatPanelContainer is hidden (visible = false)      │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                          ↓
                    User clicks
                   [💬 Chat] button
                          ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 2: lobby_ui._on_chat_pressed() Executes                │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  private_chat_panel_container.visible = true                │
│  PrivateChatPanelContainer becomes visible                  │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                          ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 3: PrivateChatPanel Appears                            │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ 💬 Private Chat Panel                              │    │
│  ├──────────────────┬─────────────────────────────────┤    │
│  │ Conversations    │ Chat Area (empty)               │    │
│  │                  │                                 │    │
│  │ ⏳ Loading...    │ (waiting for selection)          │    │
│  │                  │                                 │    │
│  └──────────────────┴─────────────────────────────────┘    │
│                                                              │
│  PrivateChatPanel._ready() called                           │
│  PrivateChatSystem.load_conversations() called              │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                          ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 4: Backend Returns Conversations                       │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  Backend API: GET /api/v1/chat/conversations                │
│                                                              │
│  Returns:                                                    │
│  [{                                                         │
│    "other_user_id": "john-123",                            │
│    "username": "John",                                      │
│    "unread_count": 2,                                       │
│    "last_message": "Hey, how are you?"                     │
│  }, ...]                                                    │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                          ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 5: Conversations Display                               │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ 💬 Private Chat Panel                              │    │
│  ├──────────────────┬─────────────────────────────────┤    │
│  │ Conversations    │ Chat Area (empty)               │    │
│  │                  │                                 │    │
│  │ John 🔴 (2)  ← │ (waiting for selection)          │    │
│  │ Sarah            │                                 │    │
│  │ Mike             │                                 │    │
│  │                  │                                 │    │
│  └──────────────────┴─────────────────────────────────┘    │
│                                                              │
│  Conversations loaded! User can see:                        │
│  - Friend names                                             │
│  - Unread badges (🔴 means unread)                          │
│  - Ready to select                                          │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                          ↓
                    User clicks
                   "John 🔴 (2)"
                          ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 6: Load Messages                                       │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  Backend API: GET /api/v1/chat/messages/john-123            │
│                                                              │
│  Returns:                                                    │
│  [{                                                         │
│    "from_user_id": "john-123",                             │
│    "content": "Hey, how are you?",                         │
│    "created_at": "2026-03-07T12:34:56Z"                   │
│  }, {                                                       │
│    "from_user_id": "you-456",                              │
│    "content": "Good! You?",                                │
│    "created_at": "2026-03-07T12:35:02Z"                   │
│  }]                                                         │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                          ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 7: Messages Displayed with Styling                     │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ 💬 Private Chat Panel                              │    │
│  ├──────────────────┬─────────────────────────────────┤    │
│  │ Conversations    │ Chat Area                       │    │
│  │                  │                                 │    │
│  │ John 🔴 (2) ← │ John: Hey, how are you?          │    │
│  │ Sarah           │ [12:34:56] (LEFT, GRAY)        │    │
│  │ Mike            │                                 │    │
│  │                  │          Good! You?            │    │
│  │                  │     [12:35:02] (RIGHT, CYAN)   │    │
│  │                  │                                 │    │
│  │                  │ [Type message...] [Send 📤]    │    │
│  └──────────────────┴─────────────────────────────────┘    │
│                                                              │
│  Each message created as MessageBubble instance             │
│  Positioned left/right based on sender                      │
│  Colored gray/cyan based on sender                          │
│  Timestamps displayed below message                         │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                          ↓
                  User types message
                 "Hi John, I'm great!"
                          ↓
                    Clicks [Send]
                          ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 8: Message Sent to Backend                             │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  Backend API: POST /api/v1/chat/send                        │
│                                                              │
│  Body:                                                       │
│  {                                                          │
│    "to_user_id": "john-123",                               │
│    "content": "Hi John, I'm great!"                        │
│  }                                                          │
│                                                              │
│  Backend:                                                    │
│  1. Validates recipient exists                             │
│  2. Creates Message record                                 │
│  3. Saves to database                                      │
│  4. Returns 201 Created                                    │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                          ↓
┌──────────────────────────────────────────────────────────────┐
│ STEP 9: Message Added to Chat                               │
├──────────────────────────────────────────────────────────────┤
│                                                              │
│  PrivateChatPanel reloads messages                          │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ 💬 Private Chat Panel                              │    │
│  ├──────────────────┬─────────────────────────────────┤    │
│  │ Conversations    │ Chat Area                       │    │
│  │                  │                                 │    │
│  │ John             │ John: Hey, how are you?        │    │
│  │ Sarah            │ [12:34:56] (LEFT, GRAY)       │    │
│  │ Mike             │                                 │    │
│  │                  │          Good! You?            │    │
│  │                  │     [12:35:02] (RIGHT, CYAN)   │    │
│  │                  │                                 │    │
│  │                  │   Hi John, I'm great!          │    │
│  │                  │ [12:36:15] (RIGHT, CYAN) ← NEW │    │
│  │                  │                                 │    │
│  │                  │ [Type message...] [Send 📤]    │    │
│  └──────────────────┴─────────────────────────────────┘    │
│                                                              │
│  Message appears on RIGHT with CYAN styling                │
│  Auto-scrolled to bottom                                   │
│  Input field cleared                                        │
│                                                              │
└──────────────────────────────────────────────────────────────┘
                          ↓
                  Conversation Stored!
             John will see it when they open chat
```

---

## Color & Position Reference

```
┌──────────────────────────────────────────────────────────┐
│               Chat Display Reference                     │
├──────────────────────────────────────────────────────────┤
│                                                          │
│  OTHER USER MESSAGE:                                    │
│  ┌────────────────────────────────────────┐            │
│  │ John: Hello there!        [12:34:56]  │            │
│  │ (Dark Gray Background, Cyan Border)    │            │
│  │ (Text aligned LEFT)                    │            │
│  └────────────────────────────────────────┘            │
│                                                          │
│  YOUR MESSAGE:                                          │
│            ┌──────────────────────────────────┐         │
│            │      Hey! How's it going?        │         │
│            │              [12:35:02]          │         │
│            │ (Dark Cyan Background, Cyan Bdr) │         │
│            │ (Text aligned RIGHT)             │         │
│            └──────────────────────────────────┘         │
│                                                          │
│  COLORS:                                                │
│  Your Messages:   bg=Cyan(0.1,0.4,0.6),                │
│                   border=Cyan(0,0.8,1)                  │
│  Other Messages:  bg=Gray(0.3,0.3,0.3),                │
│                   border=Gray(0.5,0.5,0.5)             │
│                                                          │
└──────────────────────────────────────────────────────────┘
```

---

## Complete Integration Map

```
                    Godot Editor
                         │
         ┌───────────────┼───────────────┐
         │               │               │
      Lobby.tscn     lobby_ui.gd    PrivateChatPanel.tscn
         │               │               │
         ├─ ChatButton   ├─ References   ├─ PrivateChatPanel.gd
         ├─ Handler(   ├─ _on_chat()    ├─ MessageBubble.tscn
         │   opens)     │               ├─ ScrollContainer
         │              │               └─ MessagesVBox
         │              │
         └──────────────┴───────────────────────┐
                                                 │
                          PrivateChatSystem.gd
                                 │
                ┌────────────────┼────────────────┐
                │                │                │
           HTTP Requests      Signals        Active Requests
                │                │                │
         Backend API          UI Updates     GC Prevention
                │
                └─── SQLite Database
                     (messages table)
```

---

This is the complete integration! Everything flows together seamlessly. 🎉
