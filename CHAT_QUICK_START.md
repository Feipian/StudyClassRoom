# 🚀 Chat Quick Start (3 Minutes)

## Step 1: Start Host (Terminal 1)

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
godot --path . --scene Lobby.tscn
```

In Godot: **Click "Host"**

Expected output:
```
Server created successfully
✓ multiplayer_peer set
```

## Step 2: Start Client (Terminal 2)

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
godot --path . --scene Lobby.tscn
```

In Godot: **Click "Join by IP"**
- IP: `127.0.0.1`
- Port: `7000`
- Click "Join by IP"

Expected output:
```
✓ CLIENT: Connected to server!
```

## Step 3: Chat!

Both should load **StudyScene** with:
- Host player on left
- Client player on right
- **Chat panel at bottom-left** ↙️

### Send a Message

1. **Type** in the chat input field (bottom-left)
2. **Press Enter** or **click Send**
3. **Both see:** `[HostName] Your message`

Example:
- Host types: "Hello!"
- Appears as: `[Host] Hello!`
- Client sees it immediately

---

## 🎯 What to See

### Successful Connection
```
✓ ChatManager initialized
✓ ChatUI ready
✓ Connected to chat messages
✓ Connected send button
```

### Sending a Message
```
You type: "Hello everyone!"
You press: Enter
Result: "[PlayerName] Hello everyone!" appears

Other player also sees it! ✅
```

---

## ✅ Test Checklist

- [ ] Host started successfully
- [ ] Client connected to host
- [ ] Both in StudyScene
- [ ] Chat panel visible (bottom-left)
- [ ] Can type in input field
- [ ] Can click Send button
- [ ] Message appears with player name
- [ ] Remote player sees your message
- [ ] You see remote player's messages

---

## 🎮 Test with 3+ Players

```bash
# Terminal 1: Host
godot --path . --scene Lobby.tscn
# Click "Host"

# Terminal 2: Client 1
godot --path . --scene Lobby.tscn
# Click "Join by IP" → 127.0.0.1:7000

# Terminal 3: Client 2
godot --path . --scene Lobby.tscn
# Click "Join by IP" → 127.0.0.1:7000
```

All 3 can chat together! 💬

---

## 🐛 If Not Working

### Chat Panel Not Visible
1. Check StudyScene loaded
2. Check CanvasLayer visible
3. Try resizing window

### Messages Not Sending
1. Check network connected
2. Check ChatManager in console
3. Verify input field not empty

### Wrong Player Names
1. Check Lobby entered correct name
2. Check NetworkController.players
3. Check Player.gd get_player_name()

---

## 💡 Tips

- **Press Enter** faster than clicking Send
- **Scroll** in chat if messages hidden
- **Clear input** happens automatically
- **History** stored for 100 messages
- **Works offline** too (single player)

---

**That's it! Enjoy chatting! 💬🎉**
