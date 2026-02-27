# 💬 Chat Toggle Feature - Show/Hide Chat Box

## What's New

A **chat toggle button** is now at the top-left corner of the screen! Players can click it to show/hide the chat box.

---

## Visual Layout

### Button Position
```
┌─────────────────────────────────────┐
│ 💬 ← Toggle button (top-left)       │ 0%
│ [Other UI elements]                 │
│                                     │
│ [Game area - click to play]         │
│                                     │
├─────────────────┐                   │ 65%
│ Chat            │ [Visible/Hidden] │
│ (toggles here)  │                  │
└─────────────────┘                   │ 100%
```

### Chat Visible (Default)
```
💬 [Toggle button]
[Game area]
┌─────────────────┐
│ Chat            │
│ ┌─────────────┐ │
│ │ Message 1   │ │
│ │ Message 2   │ │
│ ├─────────────┤ │
│ │Type...│Send │ │
│ └─────────────┘ │
└─────────────────┘
```

### Chat Hidden (After Click)
```
💬 [Toggle button - still visible]
[Game area - MORE SPACE NOW]
[Player can see more of the game!]


[Chat is hidden below]
```

---

## How to Use

### Show/Hide Chat
1. Click the **💬 button** at top-left
2. Chat box toggles between visible/hidden
3. Button stays visible so you can toggle anytime

### Keyboard Shortcut (Optional)
You can also add a keyboard shortcut to toggle. Example in ChatUI.gd:

```gdscript
func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed:
        if event.keycode == KEY_T:  # Press T to toggle
            _on_chat_toggle_pressed()
            get_tree().root.set_input_as_handled()
```

---

## Code Changes

### StudyScene.tscn - Added Chat Toggle Button

```gdscene
[node name="ChatToggleButton" type="Button" parent="CanvasLayer"]
unique_name_in_owner = true          ← So ChatUI can find it
offset_left = 10.0                   ← 10px from left
offset_top = 10.0                    ← 10px from top
offset_right = 35.0                  ← 25px wide
offset_bottom = 35.0                 ← 25px tall
custom_minimum_size = Vector2(25, 25) ← Button size
text = "💬"                           ← Chat emoji icon
tooltip_text = "Toggle chat visibility"
```

### ChatUI.gd - Added Variables

```gdscript
@onready var chat_panel: PanelContainer = %ChatPanel
@onready var chat_toggle_button: Button = %ChatToggleButton

var chat_visible: bool = true        ← Track visibility state
```

### ChatUI.gd - Added Toggle Function

```gdscript
func _on_chat_toggle_pressed() -> void:
    """Toggle chat visibility"""
    chat_visible = not chat_visible
    if chat_panel:
        chat_panel.visible = chat_visible  ← Show/hide the panel
        if chat_visible:
            print("✓ Chat shown")
        else:
            print("✓ Chat hidden")
```

### ChatUI.gd - Connected Button in _ready()

```gdscript
# Connect toggle button
if chat_toggle_button and not chat_toggle_button.pressed.is_connected(_on_chat_toggle_pressed):
    chat_toggle_button.pressed.connect(_on_chat_toggle_pressed)
    print("✓ Connected chat toggle button")
```

---

## Features

✅ **Toggle Visibility** - Click button to show/hide chat
✅ **Persistent Button** - Button stays visible even when chat hidden
✅ **Space Saving** - Hide chat when you want to see more game area
✅ **Easy Toggle** - One click to switch
✅ **Smooth UX** - No loading delay, instant toggle
✅ **State Tracking** - Remembers if chat is visible

---

## Button Styling Ideas

### Current (Emoji)
```
💬 ← Chat emoji icon
```

### Alternative Ideas

**Text button:**
```gdscene
text = "Chat"
custom_minimum_size = Vector2(60, 25)
```

**Hide/Show indicator:**
```gdscript
if chat_visible:
    chat_toggle_button.text = "Hide Chat"
else:
    chat_toggle_button.text = "Show Chat"
```

**Color changing:**
```gdscript
if chat_visible:
    chat_toggle_button.modulate = Color.GREEN
else:
    chat_toggle_button.modulate = Color.RED
```

---

## Testing

### Test 1: Click Toggle Button
1. Run StudyScene
2. Look for **💬** at top-left (10px from edges)
3. Click it
4. Chat box should **disappear** ✅
5. Game area should expand to fill space
6. Click again
7. Chat box should **reappear** ✅

### Test 2: Check Console Output
Look for these messages:
```
✓ Connected chat toggle button
✓ Chat shown
✓ Chat hidden
```

### Test 3: Send Message While Hidden
1. Click toggle to hide chat
2. Messages still arrive in background
3. Click toggle to show chat
4. All messages are there ✅ (history preserved)

---

## Advanced: Add Keyboard Shortcut

Add this to ChatUI.gd to toggle with keyboard:

```gdscript
func _input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed:
        # Press 'C' to toggle chat
        if event.keycode == KEY_C:
            _on_chat_toggle_pressed()
            get_tree().root.set_input_as_handled()
```

Then update the toggle function:

```gdscript
func _on_chat_toggle_pressed() -> void:
    """Toggle chat visibility"""
    chat_visible = not chat_visible
    if chat_panel:
        chat_panel.visible = chat_visible
        if chat_visible:
            print("✓ Chat shown (Press C to hide)")
        else:
            print("✓ Chat hidden (Press C to show)")
```

---

## Layout Structure (Updated)

```
CanvasLayer (ChatUI script)
├─ Background (game background)
├─ TimerLabel (top-left timer)
├─ FocusLabel (focus label)
├─ StudyTimeSpinBox (time control)
├─ RewardLabel (stars display)
├─ ChatToggleButton ← NEW (💬 button at 10,10)
└─ ChatPanel (toggles visible/hidden)
   └─ ChatContainer
      ├─ ChatLabel (title "Chat")
      ├─ ChatLog (scrollable)
      │  └─ ChatMessages (message list)
      └─ InputContainer
         ├─ ChatInput (text field)
         └─ SendButton (send button)
```

---

## Chat Behavior When Hidden

| State | Behavior |
|-------|----------|
| **Hidden** | Messages still arrive and stored |
| **Hidden** | Input field not accessible |
| **Hidden** | Send button not clickable |
| **Shown** | All messages visible |
| **Toggle** | No animation delay |

---

## Default State

The chat starts **visible** (chat_visible = true):
```gdscript
var chat_visible: bool = true
```

If you want it to start hidden:
```gdscript
var chat_visible: bool = false

func _ready() -> void:
    # ... existing code ...
    # Hide chat on startup
    if chat_panel:
        chat_panel.visible = false
```

---

## Mobile Friendly

The toggle button is **small** (25×25px) so it doesn't interfere with gameplay:
- Positioned at 10px from edges
- Easy to tap on mobile
- Doesn't block important UI

---

## Known Behaviors

✅ Chat messages continue arriving when hidden
✅ Messages persist after toggling
✅ No message loss when hiding
✅ Input focus is lost when hidden (intentional)
✅ Button always visible for quick toggle
✅ Smooth immediate toggle (no animation)

---

## Future Enhancements

- [ ] Add smooth animation when toggling (fade in/out)
- [ ] Add keyboard shortcut (C key)
- [ ] Add "Unread message" indicator on button
- [ ] Remember toggle state across sessions
- [ ] Add different icons for show/hide
- [ ] Add click sound effect

---

## File Changes Summary

**Modified:**
- ✅ `StudyScene/StudyScene.tscn` - Added ChatToggleButton node
- ✅ `StudyScene/ChatUI.gd` - Added toggle logic and button connection

**Unchanged:**
- ✅ `ChatManager.gd` - Still works normally
- ✅ `study_scene.gd` - No changes needed
- ✅ `study_logic.gd` - No changes needed
- ✅ `Player.gd` - No changes needed

---

**Chat toggle feature is now COMPLETE! 🎉**

Players can now:
✅ Show chat for messaging
✅ Hide chat to see more game area
✅ Toggle anytime with one click
✅ Messages still arrive when hidden
