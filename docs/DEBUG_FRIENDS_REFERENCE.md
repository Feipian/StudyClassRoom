## FriendsUI.gd - Debug Reference Guide

### How to Use Direct Path References for Debugging

The `FriendsUI.gd` script now has **direct path references** for easy debugging.

### Direct Reference

```gdscript
@onready var user_system = get_node("/root/UserSystem") as Node
```

This directly assigns the node at path `/root/UserSystem` instead of using `get_node_or_null()`.
- ✅ Easier to access from debugger
- ✅ Type-safe with `as Node`
- ✅ Fails immediately if node doesn't exist (good for debugging)

---

## Debug Methods Available

You can call these directly from the Godot debugger or console:

### 1. Get User System Reference
```gdscript
get_node("path/to/FriendsUI").debug_get_user_system()
```
**Returns**: The user_system node reference
**Output**: Shows path and class type

### 2. Send Friend Request (Debug)
```gdscript
get_node("path/to/FriendsUI").debug_send_request("bob")
```
**Sends** a friend request from current user to "bob"
**Refreshes** UI on success

### 3. Get Current User
```gdscript
get_node("path/to/FriendsUI").debug_get_current_user()
```
**Returns**: Current logged-in username
**Output**: Prints current user ID

### 4. List All Friends
```gdscript
get_node("path/to/FriendsUI").debug_list_friends()
```
**Returns**: Array of friend dictionaries
**Output**: Prints each friend with points and sessions

### 5. List Pending Requests
```gdscript
get_node("path/to/FriendsUI").debug_list_requests()
```
**Returns**: Array of pending friend requests
**Output**: Prints username of each requester

### 6. Search Users
```gdscript
get_node("path/to/FriendsUI").debug_search_users("alice")
```
**Returns**: Array of matching users
**Output**: Prints found users with their points

### 7. Accept Friend Request
```gdscript
get_node("path/to/FriendsUI").debug_accept_request("alice")
```
**Accepts** request from "alice"
**Refreshes** UI on success

### 8. Remove Friend
```gdscript
get_node("path/to/FriendsUI").debug_remove_friend("bob")
```
**Removes** "bob" from friends
**Refreshes** UI on success

---

## Short Path Reference in Code

Since the variable is `user_system`, you can directly call methods on it:

```gdscript
# In any script that has access to FriendsUI:
var friends_ui = get_node("path/to/FriendsUI")
friends_ui.user_system.send_friend_request("alice", "bob")  # Direct access!
```

---

## How Path References Work

### Old Way (with null checking):
```gdscript
var user_system: Node = null

func _ready() -> void:
    user_system = get_node_or_null("/root/UserSystem")
    if not user_system:
        print("ERROR")
        return
    # Now use user_system
```

**Problems**:
- ❌ Need null checks everywhere
- ❌ Harder to debug (null assignment is silent)
- ❌ Less obvious in code where it comes from

### New Way (direct path):
```gdscript
@onready var user_system = get_node("/root/UserSystem") as Node

func _ready() -> void:
    if not user_system:
        print("ERROR: UserSystem not found")
        return
    # Immediately know it's from /root/UserSystem
```

**Benefits**:
- ✅ Obvious where the node comes from (path is right there)
- ✅ Fails fast if path is wrong (red error at startup)
- ✅ Easier to inspect in debugger
- ✅ IDE can provide better autocompletion

---

## Example Debug Session

1. **Run the game** in Godot
2. **Open the debugger** (F5)
3. **Call the debug method**:
   ```
   get_node("ChatUI/FriendsUI").debug_send_request("bob")
   ```
4. **Check the output** in the console
5. **Inspect results** with:
   ```
   get_node("ChatUI/FriendsUI").debug_list_friends()
   ```

---

## Key Advantages for Your Use Case

Since you want to directly use `user_system.send_friend_request()`:

**Old**: Had to find the node, check for null, hope it worked
**New**: Direct path reference = instant access to `user_system`

You can now easily debug from console:
```
# Get the reference
var ui = get_node("ChatUI/FriendsUI")

# Direct access to user_system!
ui.user_system.send_friend_request(ui.debug_get_current_user(), "bob")

# Or use the helper method
ui.debug_send_request("bob")
```

---

## Testing in Console

Paste this in the Godot debugger console:

```gdscript
# Get FriendsUI node
var ui = get_node_or_null("/root/ChatUI/FriendsUI")
if ui: 
    # Send request directly
    ui.debug_send_request("testuser")
else:
    print("FriendsUI not found at /root/ChatUI/FriendsUI")
```

The exact path depends on your scene hierarchy, but the debug methods make it easy to test!
