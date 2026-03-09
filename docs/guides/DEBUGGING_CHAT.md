# 🐛 Debugging: Can't Select Friends or Send Messages

## Problem
"I can't select my friend and send message"

---

## Step-by-Step Debugging

### Step 1: Check if PrivateChatPanel is Visible
```
1. Run ChatTest.tscn (in res://scenes/chat/)
   OR
2. Manually add PrivateChatPanel to your main scene:
   - Right-click in scene tree
   - "Instance Child Scene"
   - Select res://scenes/chat/PrivateChatPanel.tscn
3. You should see:
   ✅ Left sidebar with "Conversations" header
   ✅ Right side with "Chat" header
   ✅ Input field at bottom
```

### Step 2: Check Godot Console for Errors
```
After running the scene, check the Output panel:

Look for messages like:
✅ "💬 PrivateChatSystem initialized"
✅ "💬 ChatPanel initialized"
✅ "🔄 Loading conversations..."
❌ "❌ Not authenticated - cannot load conversations"
❌ "Invalid get index" errors
```

### Step 3: Verify CloudAuthSystem Exists
```gdscript
# The chat system needs CloudAuthSystem to be running
# You should see this in console:
✅ "✅ Login successful!"

If you don't see this:
❌ Login to the game first before opening chat
❌ Make sure CloudAuthSystem is running
```

---

## Common Problems & Solutions

### Problem #1: No Conversations in List
**Symptoms**: 
- Chat panel opens but no friends listed on left side
- Console shows: "No conversations found!"

**Causes & Solutions**:
```
A) Backend not running
   Fix: docker ps
       Should show learning-classroom-backend UP
       If not: docker-compose up -d

B) Not logged in
   Fix: Login to game first (see login screen)
       Then open chat panel

C) Backend not returning data
   Fix: Test backend manually:
       curl -X GET "http://localhost:8080/api/v1/chat/conversations" \
            -H "Authorization: Bearer <token>"
```

### Problem #2: Click Friend But Nothing Happens
**Symptoms**:
- Conversation list shows friends
- Click on friend but chat doesn't load
- No error messages

**Causes & Solutions**:
```
A) Message loading failed
   Check console for:
   ❌ "Failed to load messages"
   
   Fix: Backend might not have messages table
       Rebuild Docker: docker-compose down; docker-compose up -d

B) PrivateChatSystem not connecting
   Check console for:
   ❌ "Not authenticated"
   
   Fix: Make sure CloudAuthSystem is running
       and token is valid
```

### Problem #3: Can Type But Send Button Does Nothing
**Symptoms**:
- Can type in input field
- Click Send or press Enter but nothing happens
- No messages appear

**Causes & Solutions**:
```
A) Message sending failed
   Check console for:
   ❌ "Failed to send message"
   ❌ "Cannot send empty message"
   ❌ "No conversation selected"
   
   Fix: Make sure you selected a conversation first
       Then type message and click Send

B) Backend endpoint not working
   Fix: Test manually with curl:
       curl -X POST "http://localhost:8080/api/v1/chat/send" \
            -H "Authorization: Bearer <token>" \
            -H "Content-Type: application/json" \
            -d '{"to_user_id":"user-id","content":"test"}'
```

---

## Debug Checklist

Run through these checks in order:

### Authentication Check
```
1. Open game and login
2. Console should show: "✅ Login successful!"
3. If not: You're not logged in, can't use chat
```

### CloudAuthSystem Check
```
1. Look in scene tree for CloudAuthSystem node
2. If missing: Create it or add as autoload in project.godot
3. Verify token exists: Check CloudAuthSystem output
```

### Backend Check
```
docker ps
# You should see:
# CONTAINER ID   IMAGE                        STATUS
# ...            learning_classroom-backend   Up (healthy)

# If not running:
docker-compose up -d
```

### Chat Panel Check
```
1. Instance PrivateChatPanel.tscn in your scene
2. Scene tree should show:
   PrivateChatPanel
   ├── VBoxContainer
   │   ├── UnreadLabel
   │   └── HBoxContainer
   │       ├── ConversationList
   │       │   ├── Label ("Conversations")
   │       │   └── ItemList ← Friends appear here
   │       └── ChatArea
   │           └── ...

3. If structure different: Check PrivateChatPanel.tscn
```

### Conversation Loading Check
```
Console should show:
✅ "🔄 Loading conversations..."
✅ "📋 Conversations loaded: X"

Where X > 0

If X = 0:
❌ No conversations in database
❌ Backend not responding
❌ Wrong user ID
```

### Message Loading Check
```
1. Click on a friend in the list
2. Console should show:
   ✅ "💬 Loading chat with: John"
   ✅ "📧 Messages loaded: X"

If nothing appears:
❌ Check console for error messages
❌ Backend might be down
❌ Message table doesn't exist
```

### Message Sending Check
```
1. Type a message
2. Press Enter or click Send
3. Console should show:
   ✅ "📤 Sending message..."
   ✅ "✅ Message sent successfully!"

If doesn't work:
❌ Check "No conversation selected" error
❌ Check backend is running
❌ Verify JWT token is valid
```

---

## Test with Console Output

### Minimal Test (Follow Console)

**Step 1: Run the game**
```
Play the scene
You should see:
✅ "✅ Login successful!"
✅ "💬 PrivateChatSystem initialized"
✅ "💬 ChatPanel initialized"
✅ "🔄 Loading conversations..."
✅ "📋 Conversations loaded: X" (X > 0)
```

**Step 2: Click a friend**
```
In the Conversations list, click on a friend name
Console should show:
✅ "💬 Loading chat with: John"
✅ "📧 Messages loaded: X"

And you should see messages appear on screen!
```

**Step 3: Send a message**
```
Type "Hello!" in the message input
Press Enter or click Send button
Console should show:
✅ "📤 Sending message: Hello!"
✅ "✅ Message sent successfully!"
✅ "📧 Loading messages with user..."
✅ "📧 Messages loaded: X+1"

And your message should appear on the RIGHT in CYAN!
```

---

## Enable Extra Debug Mode

To see MORE details, add this to top of PrivateChatPanel.gd:

```gdscript
const DEBUG = true  # Set to true for verbose logging

func _ready() -> void:
    if DEBUG:
        print("🔍 DEBUG MODE ENABLED")
        print("   CloudAuthSystem: %s" % ("Found" if get_tree().root.get_node_or_null("CloudAuthSystem") else "NOT FOUND"))
        print("   PrivateChatSystem: %s" % ("Found" if private_chat_system else "NOT FOUND"))
```

---

## If Still Not Working

1. **Restart Godot completely** (sometimes needed)
2. **Check Docker logs**:
   ```powershell
   docker logs learning-classroom-backend -f
   # Watch for errors when you try to use chat
   ```

3. **Reset database**:
   ```powershell
   cd c:\Users\HongMingWang\Documents\learning_classroom
   rm classroom.db
   docker-compose down
   docker-compose up -d
   ```

4. **Create test users**:
   ```powershell
   curl -X POST "http://localhost:8080/api/v1/auth/register" \
        -H "Content-Type: application/json" \
        -d '{"username":"test1","password":"test123"}'
        
   curl -X POST "http://localhost:8080/api/v1/auth/register" \
        -H "Content-Type: application/json" \
        -d '{"username":"test2","password":"test123"}'
   ```

5. **Make them friends** (if you have friend system)

6. **Try chatting**

---

## Expected Output When Working

```
✅ Login successful!
✅ CloudAuthSystem found
✅ PrivateChatSystem initialized
✅ ChatPanel initialized
✅ Loading conversations...
✅ Conversations loaded: 2
  - John (unread: 0)
  - Sarah (unread: 1)

[Click on John]
✅ Loading chat with: John
✅ Loaded 5 messages

[Message appears on screen]
[Type "Hi John"]
[Click Send]
✅ Sending message to user...
✅ Message sent successfully!
✅ Loading messages with user...
✅ Loaded 6 messages
[Your message appears on RIGHT in CYAN!]
```

---

## Quick Test Scene

Created for you: `res://scenes/chat/ChatTest.tscn`

1. Open it in Godot
2. Click Play
3. Should see:
   - Login screen or chat panel
   - If already logged in: Chat panel with conversations

---

## Next Steps

Once you confirm it's working:
1. ✅ Can see friend list
2. ✅ Can click friend and see chat
3. ✅ Can send message and see it appear
4. ✅ Can receive message from friend

Then integrate PrivateChatPanel into your main game scene!

---

**Need more help? Check the console output first - it tells you exactly what's wrong!** 🔍
