# Chat Feature - Quick Reference

## 📁 Files Created

| File | Purpose |
|------|---------|
| `ChatManager.gd` | Core chat logic, RPC messaging, history management |
| `ChatUI.gd` | Chat interface - input field, send button, message display |
| `ChatExample.gd` | Example code showing how to use the chat system |
| `CHAT_GUIDE.md` | Complete documentation and customization guide |
| `CHAT_IMPLEMENTATION.md` | Summary of what was implemented |

## 📝 Files Modified

| File | Changes |
|------|---------|
| `StudyScene/StudyScene.tscn` | Added ChatUI node + resource reference |
| `study_scene.gd` | Added `setup_chat_manager()` function in `_ready()` |

## 🎯 How Players Use It

```
┌─────────────────────────────────┐
│      Chat UI (Top Left)         │
├─────────────────────────────────┤
│ [1] Alice: Let's study!         │
│ [2] Bob: I'm in!                │
│ [3] Alice: 25 min focus?        │
│ [4] Bob: Sounds good!           │
│                                 │
│ [Input] Type message... | Send  │
└─────────────────────────────────┘
```

## 🔄 How It Works (Multiplayer)

```
┌─────────┐                    ┌─────────┐
│ Player  │                    │ Player  │
│    A    │                    │    B    │
└────┬────┘                    └────┬────┘
     │ Sends: "Hello B!"            │
     │         │                    │
     │         └──► RPC ────────────┼──► Receives: "Hello B!"
     │                              │     Updates display
     │ ◄─── RPC ─────────────────── │     Sends back message
     │ Receives message                   │
     │ Updates display                    │
```

## 💻 Basic Usage Code

### Send a Message
```gdscript
var chat_manager = get_node("/root/StudyScene/ChatManager")
chat_manager.send_message("Hello everyone!")
```

### Listen to Messages
```gdscript
var chat_manager = get_node("/root/StudyScene/ChatManager")
chat_manager.message_received.connect(func(sender_id, sender_name, msg):
    print("%s: %s" % [sender_name, msg])
)
```

### Get Chat History
```gdscript
var chat_manager = get_node("/root/StudyScene/ChatManager")
var history = chat_manager.get_chat_history()
for entry in history:
    print(entry.sender_name + ": " + entry.message)
```

## ⚙️ Configuration Values

**ChatManager.gd:**
- `MAX_CHAT_HISTORY = 100` - How many messages to keep

**ChatUI.gd:**
- `MAX_VISIBLE_MESSAGES = 20` - How many to show on screen
- `MESSAGE_TEMPLATE = "[%s] %s: %s"` - Message format
- Anchor/offset values - UI positioning

## 🧪 Testing Checklist

- [ ] Server and clients can connect to lobby
- [ ] All clients can see each other in StudyScene
- [ ] ChatUI appears in top-left corner
- [ ] Can type in the input field
- [ ] Sending message updates local chat log
- [ ] Message appears for all connected players
- [ ] Chat history persists for the session
- [ ] New messages auto-scroll into view

## 🚀 Quick Start

1. **Build & Run:**
   ```bash
   godot --path . --scene Lobby.tscn
   ```

2. **Host a server** (press button on Host)

3. **Join with another instance** (same IP, different terminal)

4. **Go to StudyScene** together

5. **Chat away!** 💬

## 📞 Troubleshooting

**Chat not showing?**
- Check console for errors
- Verify `multiplayer.is_connected_to_server()` returns true

**Messages not syncing?**
- Ensure all peers are in StudyScene
- Check network connection is active

**Missing player names?**
- Set `NetworkController.player_info["name"]` before joining

## 📚 Full Documentation

See **CHAT_GUIDE.md** for:
- Detailed architecture
- Advanced usage
- Customization options
- Enhancement ideas
- Troubleshooting guide
