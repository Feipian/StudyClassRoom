# 🔧 Chat Toggle Button - Troubleshooting

## Problem: Button Not Visible

The toggle button might not be showing. Let's diagnose!

---

## Quick Checklist

- [ ] Button is in StudyScene.tscn
- [ ] Button has `unique_name_in_owner = true`
- [ ] Button has `offset_left = 10.0`, `offset_top = 10.0`
- [ ] Button has `text = "💬"`
- [ ] ChatUI.gd prints "chat_toggle_button:" in console
- [ ] ChatUI.gd prints "✓ Connected chat toggle button"

---

## Verification Steps

### Step 1: Check the Console Output
When you run StudyScene, look for these messages:

**Good - Button Found:**
```
=== ChatUI _ready() ===
chat_input: [LineEdit:1234]
send_button: [Button:5678]
chat_messages: [VBoxContainer:9012]
chat_log: [ScrollContainer:3456]
chat_panel: [PanelContainer:7890]
chat_toggle_button: [Button:2468]      ← Found!
✓ Connected chat toggle button           ← Connected!
```

**Bad - Button Not Found:**
```
=== ChatUI _ready() ===
chat_input: [LineEdit:1234]
...
chat_toggle_button: <null>              ← NOT FOUND!
ERROR: Cannot connect null button
```

If you see `<null>`, the button isn't in the scene or doesn't have `unique_name_in_owner = true`.

---

## Solution 1: Verify Button in Scene

Check StudyScene.tscn has this:

```gdscene
[node name="ChatToggleButton" type="Button" parent="CanvasLayer"]
unique_name_in_owner = true              ← MUST HAVE THIS
anchors_preset = 0                       ← Top-left corner
offset_left = 10.0                       ← 10px from left
offset_top = 10.0                        ← 10px from top
offset_right = 50.0                      ← 40px wide
offset_bottom = 50.0                     ← 40px tall
mouse_filter = 0                         ← Can receive clicks
z_index = 100                            ← On top of other UI
text = "💬"                              ← Chat emoji
theme_override_font_sizes/font_size = 20 ← Big emoji
```

---

## Solution 2: Check ChatUI.gd References

Verify ChatUI.gd has this at top:

```gdscript
@onready var chat_toggle_button: Button = %ChatToggleButton
```

And in _ready():

```gdscript
if chat_toggle_button and not chat_toggle_button.pressed.is_connected(_on_chat_toggle_pressed):
    chat_toggle_button.pressed.connect(_on_chat_toggle_pressed)
    print("✓ Connected chat toggle button")
```

---

## Solution 3: Check Button Visibility

If button exists but is invisible, it might be:

**Hidden behind other UI:**
```gdscene
z_index = 100                ← Add this to bring to front
```

**Wrong position:**
```gdscene
anchors_preset = 0           ← Top-left corner (not -1)
offset_left = 10.0           ← 10px from edge
offset_top = 10.0            ← 10px from top
offset_right = 50.0          ← Make it 40px wide
offset_bottom = 50.0         ← Make it 40px tall
```

**Can't receive clicks:**
```gdscene
mouse_filter = 0             ← Must be 0 (not 1 or 2)
```

---

## Solution 4: Manual Positioning

If positioning isn't working, try using `position` instead:

```gdscene
[node name="ChatToggleButton" type="Button" parent="CanvasLayer"]
unique_name_in_owner = true
position = Vector2(10, 10)       ← Direct position
custom_minimum_size = Vector2(40, 40)  ← Button size
mouse_filter = 0
z_index = 100
text = "💬"
```

---

## Solution 5: Add Debug Visuals

To make button more visible, add styling:

```gdscene
[node name="ChatToggleButton" type="Button" parent="CanvasLayer"]
unique_name_in_owner = true
anchors_preset = 0
offset_left = 10.0
offset_top = 10.0
offset_right = 50.0
offset_bottom = 50.0
mouse_filter = 0
z_index = 100
text = "💬"
theme_override_font_sizes/font_size = 20
theme_override_colors/font_color = Color.WHITE          ← Add white text
theme_override_colors/font_hover_color = Color.YELLOW   ← Yellow on hover
```

---

## Testing the Button

### Test 1: Visual Check
1. Open StudyScene in Godot editor
2. Look at top-left corner (10px from edges)
3. Should see **💬** button (40×40px)

### Test 2: Click Test
1. Run the scene
2. Click the **💬** button
3. Chat box should disappear
4. Console should print: `✓ Chat hidden`
5. Click again
6. Chat box should reappear
7. Console should print: `✓ Chat shown`

### Test 3: Console Output
Run and check for:
```
chat_toggle_button: [Button:1234]
✓ Connected chat toggle button
```

---

## Common Issues & Fixes

### Issue 1: Button Not Found (null)
**Cause:** Missing `unique_name_in_owner = true`
**Fix:** Add it to StudyScene.tscn ChatToggleButton node

### Issue 2: Button Exists But Invisible
**Cause:** Hidden behind other UI or wrong position
**Fix:** Add `z_index = 100` and verify `offset_left/top = 10`

### Issue 3: Button Doesn't Respond to Clicks
**Cause:** `mouse_filter` is wrong
**Fix:** Set `mouse_filter = 0` (not 1 or 2)

### Issue 4: Button Visible but Chat Toggle Doesn't Work
**Cause:** ChatUI.gd connection failed
**Fix:** Check console for "chat_toggle_button: <null>"

### Issue 5: Can't See Emoji
**Cause:** Font size too small or emoji not supported
**Fix:** Add `theme_override_font_sizes/font_size = 20`

---

## Full Correct Configuration

### StudyScene.tscn - ChatToggleButton Node

```gdscene
[node name="ChatToggleButton" type="Button" parent="CanvasLayer"]
unique_name_in_owner = true                              ← REQUIRED
anchors_preset = 0                                       ← Top-left
offset_left = 10.0                                       ← 10px from left
offset_top = 10.0                                        ← 10px from top
offset_right = 50.0                                      ← 40px width
offset_bottom = 50.0                                     ← 40px height
mouse_filter = 0                                         ← Accept clicks
z_index = 100                                            ← On top
tooltip_text = "Toggle chat visibility"
text = "💬"                                              ← Chat emoji
theme_override_font_sizes/font_size = 20                 ← Big emoji
```

### ChatUI.gd - Toggle Connection

```gdscript
@onready var chat_toggle_button: Button = %ChatToggleButton

func _ready() -> void:
    # Connect toggle button
    if chat_toggle_button and not chat_toggle_button.pressed.is_connected(_on_chat_toggle_pressed):
        chat_toggle_button.pressed.connect(_on_chat_toggle_pressed)
        print("✓ Connected chat toggle button")
    else:
        print("ERROR: chat_toggle_button is null!")

func _on_chat_toggle_pressed() -> void:
    """Toggle chat visibility"""
    chat_visible = not chat_visible
    if chat_panel:
        chat_panel.visible = chat_visible
        if chat_visible:
            print("✓ Chat shown")
        else:
            print("✓ Chat hidden")
```

---

## Verification Checklist

Run through this checklist:

- [ ] StudyScene.tscn has ChatToggleButton node
- [ ] ChatToggleButton has `unique_name_in_owner = true`
- [ ] ChatToggleButton has correct positioning (10,10,50,50)
- [ ] ChatToggleButton has `mouse_filter = 0`
- [ ] ChatToggleButton has `z_index = 100`
- [ ] ChatUI.gd has `@onready var chat_toggle_button` at top
- [ ] ChatUI.gd connects button in _ready()
- [ ] Console shows "chat_toggle_button: [Button:...]"
- [ ] Console shows "✓ Connected chat toggle button"
- [ ] Button is visible at top-left corner
- [ ] Button responds to clicks
- [ ] Chat toggles on/off when clicked

---

## If Still Not Working

### Option A: Rebuild the Button
1. In StudyScene.tscn, delete ChatToggleButton node
2. Create new Button node as child of CanvasLayer
3. Name it "ChatToggleButton"
4. Add `unique_name_in_owner = true`
5. Set position to 10, 10
6. Set size to 40, 40
7. Set text to "💬"
8. Set mouse_filter to 0
9. Set z_index to 100

### Option B: Use Code to Create Button
Add this to ChatUI.gd in _ready():

```gdscript
if not chat_toggle_button:
    print("Creating ChatToggleButton in code...")
    chat_toggle_button = Button.new()
    chat_toggle_button.text = "💬"
    chat_toggle_button.position = Vector2(10, 10)
    chat_toggle_button.size = Vector2(40, 40)
    chat_toggle_button.add_theme_font_size_override("font_size", 20)
    add_child(chat_toggle_button)
    chat_toggle_button.pressed.connect(_on_chat_toggle_pressed)
    print("✓ Created chat toggle button")
```

---

## Need Help?

Check these in this order:
1. **Console output** - Does button exist?
2. **Visual inspection** - Can you see 💬 at top-left?
3. **Click test** - Does it respond?
4. **File contents** - Are all settings correct?

Print relevant console outputs when asking for help:
```
=== ChatUI _ready() ===
chat_toggle_button: ???
```

---

**Chat toggle button debugging guide complete! 🔧**
