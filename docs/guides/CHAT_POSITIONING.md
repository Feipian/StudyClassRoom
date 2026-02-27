# 📍 Chat Box Positioning & Mouse Filtering Guide

## What Was Changed

### 1. **Fixed Position at Bottom-Left**
```gdscene
[node name="ChatPanel" type="PanelContainer" parent="CanvasLayer"]
anchors_preset = 1              ← Bottom-left corner preset
anchor_left = 0.0               ← Left edge of screen (0%)
anchor_top = 1.0                ← Bottom of screen (100%)
anchor_right = 0.35             ← 35% of screen width
anchor_bottom = 1.0             ← Bottom of screen
offset_top = -280               ← Move up 280px from bottom
```

### 2. **Blocked Mouse Clicks**
```gdscene
mouse_filter = 1                ← STOP - Blocks all clicks to this node
```

**Mouse Filter Options:**
| Value | Name | Effect |
|-------|------|--------|
| 0 | IGNORE | Clicks pass through ❌ |
| 1 | STOP | Blocks all clicks ✅ |
| 2 | PASS | Clicks pass through |

---

## Visual Layout

### Before (Floating)
```
┌─────────────────────────────────────┐
│ 0%                              100%│
│                                     │ 0%
│                                     │
│                                     │
│  [Chat Box]          (Position unclear) │
│                                     │
│                                     │
│                                     │ 100%
└─────────────────────────────────────┘
```

### After (Fixed Bottom-Left) ✅
```
┌─────────────────────────────────────┐
│ 0%                              100%│
│                                     │ 0%
│  [Game area - player can click]     │
│  [Players can interact here]        │
│                                     │
├─────────────────┐                   │ 65%
│ Chat           │ [Protected zone]   │
│ ┌─────────────┐│ 35% width × 35%   │
│ │Message area ││ height             │
│ │             ││ Clicks blocked ✅  │
│ ├─────────────┤│                    │
│ │Type...│Send ││                    │
│ └─────────────┘│                    │
└─────────────────┘                   │ 100%
```

---

## Position Explanation

### Anchors Preset = 1 (Bottom-Left)
```
Standard presets in Godot:
0 = Top-Left
1 = Bottom-Left    ← We use this
2 = Top-Right
3 = Bottom-Right
...
```

### Coordinates
- **anchor_left = 0.0** → Stick to left edge (0% from left)
- **anchor_right = 0.35** → Extend to 35% of screen width
- **anchor_top = 1.0** → Start from bottom (100% from top)
- **anchor_bottom = 1.0** → End at bottom
- **offset_top = -280** → Move UP 280 pixels from the bottom

### Result
```
Width:  35% of screen width
Height: 280 pixels
Position: Bottom-left corner
```

---

## Mouse Filtering

### Why `mouse_filter = 1` is Important

Without it (mouse_filter = 0):
```
Player clicks on chat area
    ↓
Chat receives click
    ↓
Click PASSES THROUGH to game world behind
    ↓
Player accidentally moves/interacts with desk! ❌
```

With it (mouse_filter = 1):
```
Player clicks on chat area
    ↓
Chat receives click
    ↓
Chat BLOCKS the click
    ↓
Click does NOT pass to game world ✅
    ↓
Chat input/button handles it only
```

---

## Size Calculation

### Old Size
```
custom_minimum_size = Vector2(300, 250)
```

### New Size
```
custom_minimum_size = Vector2(350, 280)
Width:  350px (increased for better messages)
Height: 280px (increased for better message display)
```

### Why Bigger?
- More space for longer chat messages
- Better readability with padding
- Doesn't feel cramped on larger screens
- Still fits in bottom-left area

---

## Current Layout Structure

```
CanvasLayer (UI layer - above game)
├─ Background (game background)
├─ TimerLabel (top-left timer)
├─ FocusLabel (focus label)
├─ StudyTimeSpinBox (time control)
├─ RewardLabel (stars display)
└─ ChatPanel ← POSITIONED HERE ✅
   └─ ChatContainer
      ├─ ChatLabel (title "Chat")
      ├─ ChatLog (scrollable message area)
      │  └─ ChatMessages (message list)
      └─ InputContainer (input + send button)
         ├─ ChatInput (text field)
         └─ SendButton (send button)
```

---

## Testing the Position

### Visual Check ✓
1. Open StudyScene in Godot editor
2. Look at bottom-left corner
3. Chat box should be positioned there

### Click Block Check ✓
1. Run the scene
2. Click on chat area
3. Message should NOT reach game world
4. Only chat input/button should respond

### Position on Different Screen Sizes
```
1920×1080 (Full HD):
├─ Chat width: 1920 × 0.35 = 672px
└─ Chat height: 280px

1280×720 (HD):
├─ Chat width: 1280 × 0.35 = 448px
└─ Chat height: 280px

800×600 (Tablet):
├─ Chat width: 800 × 0.35 = 280px
└─ Chat height: 280px (square-ish)
```

---

## Code in StudyScene.tscn

```gdscene
[node name="ChatPanel" type="PanelContainer" parent="CanvasLayer"]
custom_minimum_size = Vector2(350, 280)    ← Size
anchors_preset = 1                         ← Bottom-left corner
anchor_left = 0.0                          ← Left edge
anchor_top = 1.0                           ← Bottom of screen
anchor_right = 0.35                        ← 35% width
anchor_bottom = 1.0                        ← Bottom
offset_top = -280                          ← Move up 280px
mouse_filter = 1                           ← Block mouse clicks
```

---

## If You Want to Change Position

### Move to Top-Left
```gdscene
anchors_preset = 0                 ← Top-left instead
anchor_left = 0.0
anchor_top = 0.0                   ← Top instead of bottom
anchor_right = 0.35
anchor_bottom = 0.35               ← 35% height from top
offset_top = 0                     ← No offset needed
```

### Move to Top-Right
```gdscene
anchors_preset = 2                 ← Top-right
anchor_left = 0.65                 ← 65% from left (right side)
anchor_top = 0.0
anchor_right = 1.0                 ← Right edge
anchor_bottom = 0.35
```

### Move to Bottom-Right
```gdscene
anchors_preset = 3                 ← Bottom-right
anchor_left = 0.65
anchor_top = 1.0
anchor_right = 1.0
anchor_bottom = 1.0
offset_top = -280
```

### Make Full Width at Bottom
```gdscene
anchors_preset = -1                ← Custom
anchor_left = 0.0                  ← Left edge
anchor_top = 0.9                   ← 90% down screen
anchor_right = 1.0                 ← Right edge
anchor_bottom = 1.0                ← Bottom
offset_top = 0
```

---

## Safe Zones (What Players Can Click)

```
Interaction blocked:
┌────────────┐
│ CHAT       │ 35% width
│ (mouse     │
│  filter=1) │ 35% height
└────────────┘

Everything else:
[Players can click/move freely]
```

---

## Chat Box Features Summary

✅ **Position:** Bottom-left, fixed
✅ **Size:** 350×280px (responsive to screen)
✅ **Mouse:** Clicks blocked (mouse_filter = 1)
✅ **Messages:** Displays with scrolling
✅ **Input:** Works for sending messages
✅ **Non-blocking:** Game continues normally

---

## Mobile Considerations

On mobile devices (small screens):
```
800×600 screen:
├─ Chat width: 280px (full width)
└─ Chat height: 280px

The chat will still fit bottom-left but take more of the screen.
Consider reducing to 25% width for mobile if needed:
anchor_right = 0.25    ← 25% instead of 35%
```

---

**Chat box is now perfectly positioned and mouse-safe! 🎉**

Players can:
✅ See all messages
✅ Type and send messages
✅ Scroll through chat history
✅ NOT accidentally click through to game world

Players CANNOT:
✅ Move the chat box
✅ Interact with game through the chat
✅ Accidentally trigger game actions
