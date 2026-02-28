# ChatUI Fix - Signal Connection Error

## Problem

```
Invalid access to property or key 'message_received' on a base object of type 'Node'.
```

This error occurred in ChatUI.gd when trying to connect to the `message_received` signal:

```gdscript
if not chat_manager.message_received.is_connected(_on_message_received):
    chat_manager.message_received.connect(_on_message_received)
```

## Root Cause

When dynamically creating a Node and setting its script like this:

```gdscript
# ❌ OLD APPROACH - Doesn't work reliably
chat_manager = Node.new()
chat_manager.set_script(load("res://core/ChatManager.gd"))
chat_manager.name = "ChatManager"
get_tree().root.add_child(chat_manager)
```

The problem is:
1. **Script loads late**: The script may not be fully attached when you immediately try to access signals
2. **Signals not registered**: Signals defined in the script aren't available until script initialization completes
3. **Race condition**: Accessing the signal before it's registered causes the error

## Solution

Create a proper **ChatManager.tscn** scene file (like we did with CloudAuthSystem):

### Step 1: Create ChatManager.tscn

```
[gd_scene load_steps=2 format=3 uid="uid://dp8clcvhyokwbn9a"]

[ext_resource type="Script" path="res://core/ChatManager.gd"]

[node name="ChatManager" type="Node"]
script = ExtResource("Script_0")
```

This ensures:
- ✅ Script is registered before instantiation
- ✅ Signals are available immediately
- ✅ Proper Godot scene initialization

### Step 2: Update ChatUI.gd to use the scene

```gdscript
# ✅ NEW APPROACH - Load from scene
chat_manager = get_tree().root.get_node_or_null("ChatManager")
if not chat_manager:
    print("Creating ChatManager from scene...")
    var chat_manager_scene = load("res://core/ChatManager.tscn")
    if chat_manager_scene:
        chat_manager = chat_manager_scene.instantiate()
        chat_manager.name = "ChatManager"
        get_tree().root.add_child(chat_manager)
        print("✓ ChatManager created from scene")
    else:
        print("❌ ERROR: Could not load ChatManager.tscn")
        return
else:
    print("✓ Found existing ChatManager")

# Connect chat signals (now ChatManager script is properly loaded)
if chat_manager and chat_manager.has_signal("message_received"):
    if not chat_manager.message_received.is_connected(_on_message_received):
        chat_manager.message_received.connect(_on_message_received)
        print("✓ Connected to chat_manager.message_received")
else:
    print("❌ ERROR: ChatManager does not have 'message_received' signal!")
```

**Key improvements:**
1. **Scene instantiation**: Uses `.instantiate()` instead of `.new()` + `set_script()`
2. **Signal safety**: Checks `has_signal()` before accessing
3. **Error handling**: Clear error messages if anything goes wrong

## Files Changed

1. **Created**: `core/ChatManager.tscn` - Scene wrapper for ChatManager
2. **Updated**: `StudyScene/ChatUI.gd` - Uses scene instantiation instead of dynamic script loading

## How It Works

### Before (Broken)
```
ChatUI._ready()
  └─ Node.new()
     └─ set_script(ChatManager.gd)  ← Script not fully loaded yet
        └─ Try to access signal  ❌ ERROR!
```

### After (Fixed)
```
ChatUI._ready()
  └─ load("ChatManager.tscn").instantiate()
     └─ Scene with script already attached ✓
        └─ All signals registered
           └─ Safe to connect ✅
```

## Why This Pattern Works

Godot scenes ensure proper initialization order:

1. **Node created** with proper class type
2. **Script attached** to the node
3. **All signals registered** when node is instantiated
4. **Ready to use** immediately after instantiation

This is exactly what we did with `CloudAuthSystem.tscn` - the same pattern for reliable signal connections!

## Testing

To verify the fix works:

1. **Open ChatUI scene** or run study scene with chat
2. **Check Godot Console** - should see:
   ```
   ✓ ChatManager created from scene
   ✓ Connected to chat_manager.message_received
   ✓ ChatUI ready complete
   ```

3. **Try sending a message** - should display in chat without errors

## Related Pattern

This is the **same pattern we use everywhere now**:

- ✅ **CloudAuthSystem.tscn** - Scene-based instantiation
- ✅ **ChatManager.tscn** - Scene-based instantiation (fixed)
- ✅ Signals always accessible
- ✅ No race conditions

## Future Reference

Whenever you need to dynamically instantiate a custom script:

```gdscript
# ✅ CORRECT - Use .tscn scene
var my_script = load("res://path/MyScript.tscn").instantiate()

# ❌ WRONG - Dynamic script loading
var my_script = Node.new()
my_script.set_script(load("res://path/MyScript.gd"))
```

## Summary

- **Problem**: Dynamic script loading caused signal registration timing issues
- **Solution**: Created ChatManager.tscn scene for proper initialization
- **Result**: ChatUI can now safely connect to signals without errors
- **Pattern**: All autoload-style managers should use scene files, not dynamic scripts
