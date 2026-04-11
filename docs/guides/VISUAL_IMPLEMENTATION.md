# 🎨 Visual Implementation Guide

## How Messages Appear on Screen

### Left Side (Other Person's Messages)
```
┌─────────────────────────────────┐
│ John: Hello there!    [12:34:56]│
│ (Dark Gray Background, Cyan Border)
│ (Text aligned LEFT)             │
└─────────────────────────────────┘
```

### Right Side (Your Messages)
```
        ┌─────────────────────────┐
        │      Hey! How's it      │
        │      going?  [12:35:02] │
        │ (Dark Cyan, Cyan Border)│
        │ (Text aligned RIGHT)    │
        └─────────────────────────┘
```

### Complete Chat Example
```
┌──────────────────────────────────────────────────────────┐
│                      💬 Chat                             │
├──────────────────────────────────────────────────────────┤
│ John: Hey! How's it going?           [12:34:56]         │
│ (Left aligned, Dark Gray box)                            │
│                                                          │
│              Good! You?      [12:35:02]                 │
│         (Right aligned, Cyan box)                        │
│                                                          │
│ John: Pretty good!                    [12:35:15]         │
│ (Left aligned, Dark Gray box)                            │
│                                                          │
│          Awesome! Wanna grab                  [12:35:28] │
│          coffee later?                                   │
│     (Right aligned, Cyan box, multi-line)                │
│                                                          │
│ John: Sure! Meet at 3pm?             [12:35:45]         │
│ (Left aligned, Dark Gray box)                            │
├──────────────────────────────────────────────────────────┤
│ [Type message...                   ] [Send 📤]          │
└──────────────────────────────────────────────────────────┘
```

---

## Bubble Component Breakdown

Each message is a **PanelContainer** with nested structure:

```
╔═══════════════════════════════════════════════╗
║           PanelContainer                      ║
║     (Background color set by script)          ║
║                                               ║
║  ┌──────────────────────────────────────────┐ ║
║  │      MarginContainer (12px padding)      │ ║
║  │                                          │ ║
║  │  ┌────────────────────────────────────┐ │ ║
║  │  │    VBoxContainer                   │ │ ║
║  │  │                                    │ │ ║
║  │  │ ┌──────────────────────────────┐  │ │ ║
║  │  │ │  MessageText (Label)         │  │ │ ║
║  │  │ │  "Hello there!"              │  │ │ ║
║  │  │ │  (White, word wrap enabled)  │  │ │ ║
║  │  │ └──────────────────────────────┘  │ │ ║
║  │  │                                    │ │ ║
║  │  │ ┌──────────────────────────────┐  │ │ ║
║  │  │ │  TimestampText (Label)       │  │ │ ║
║  │  │ │  "12:34:56"                  │  │ │ ║
║  │  │ │  (Gray, smaller font)        │  │ │ ║
║  │  │ └──────────────────────────────┘  │ │ ║
║  │  │                                    │ │ ║
║  │  └────────────────────────────────────┘ │ ║
║  │                                          │ ║
║  └──────────────────────────────────────────┘ ║
║                                               ║
╚═══════════════════════════════════════════════╝
```

---

## Color Reference

### Your Messages (RIGHT SIDE)
```
Background Color:    RGB(0.1, 0.4, 0.6, 0.8)  = Dark Cyan
                     ▓▓▓▓▓▓▓▓▓▓

Border Color:        RGB(0, 0.8, 1, 1)         = Bright Cyan
                     ░░░░░░░░░░

Text Color:          RGB(1, 1, 1, 1)           = White
                     "Your message here"
```

### Other's Messages (LEFT SIDE)
```
Background Color:    RGB(0.3, 0.3, 0.3, 0.8)  = Dark Gray
                     ▓▓▓▓▓▓▓▓▓▓

Border Color:        RGB(0.5, 0.5, 0.5, 1)    = Gray
                     ░░░░░░░░░░

Text Color:          RGB(1, 1, 1, 1)           = White
                     "Other message here"
```

---

## Layout Positioning

### Complete Chat Area Layout
```
┌────────────────────────────────────────────────────────┐
│ Conversations                │ Chat                     │
├──────────────────────────────┼──────────────────────────┤
│ John        🔴 (2)           │ 💬 Chat                  │
│ Sarah                         │ ────────────────────────  │
│ Mike                          │                          │
│                               │ John: Hello!   [12:34]  │
│                               │                          │
│                               │        Hey!    [12:35]  │
│                               │                          │
│ (250px width)                 │ John: Good?    [12:36]  │
│                               │                          │
│                               │        Fine!   [12:37]  │
│                               │                          │
│                               │ (Scrollable area)        │
│                               │ ────────────────────────  │
│                               │ [Input...    ] [Send 📤] │
│                               │                          │
│ (250px)        (remaining)    │  (50px height)          │
└────────────────────────────────┴──────────────────────────┘
```

---

## Message Creation Process (Visual)

```
Step 1: Backend sends array of messages
        ┌─────────────────────────────────┐
        │ Array:                          │
        │ [{                              │
        │   from_user_id: "john-123",    │
        │   to_user_id: "you-456",       │
        │   content: "Hello!",            │
        │   created_at: "2026-03-07T12..." │
        │ },                              │
        │ ...]                            │
        └─────────────────────────────────┘
                      │
                      ▼
Step 2: PrivateChatPanel loops through array
        ┌─────────────────────────────────┐
        │ for msg in messages:            │
        │   bubble = instantiate()        │
        │   is_from_you = msg...=="you"  │
        │   bubble.setup(msg, is...)     │
        │   add_child(bubble)             │
        └─────────────────────────────────┘
                      │
                      ▼
Step 3: MessageBubble.setup_message() called
        ┌─────────────────────────────────┐
        │ if from_you:                    │
        │   align = RIGHT                 │
        │   color = CYAN                  │
        │   position = 40-100% width      │
        │ else:                           │
        │   align = LEFT                  │
        │   color = GRAY                  │
        │   position = 0-60% width        │
        └─────────────────────────────────┘
                      │
                      ▼
Step 4: Message appears on screen!
        ┌──────────────────────────────────┐
        │ John: Hello!        [12:34]       │ ← LEFT
        │                                  │
        │          Hi!       [12:35]        │ ← RIGHT
        │                                  │
        └──────────────────────────────────┘
```

---

## Customization Points

### 1. Colors (MessageBubble.gd, lines 28-38)
```
// Change these RGB values:
Color(0.1, 0.4, 0.6, 0.8)  ← Your messages background
Color(0, 0.8, 1, 1)         ← Your messages border
Color(0.3, 0.3, 0.3, 0.8)  ← Other's background
Color(0.5, 0.5, 0.5, 1)    ← Other's border
```

### 2. Size (MessageBubble.gd, line 37)
```
custom_minimum_size = Vector2(400, 0)
                                ^^^
Change 400 to max width in pixels
```

### 3. Timestamp Format (PrivateChatPanel.gd, line 113)
```
time_text = time_parts[1].split(".")[0]  # Extracts HH:MM:SS
```

### 4. Padding (MessageBubble.tscn)
```
theme_override_constants/margin_left = 12
theme_override_constants/margin_top = 8
theme_override_constants/margin_right = 12
theme_override_constants/margin_bottom = 8
```

---

## Theme Customization Ideas

### WhatsApp Style
```
Your: Light Green (#25D366)
Other: Light Gray (#E5E5EA)
```

### Discord Style
```
Your: Blurple (#5865F2)
Other: Dark Gray (#36393F)
```

### iMessage Style
```
Your: Blue (#007AFF)
Other: Gray (#E5E5EA)
```

### Dark Mode (Current)
```
Your: Cyan (#00CCFF)
Other: Gray (#4D4D4D)
```

---

## Animation Ideas (Optional)

Currently: Messages just appear

Could add:
- Fade in animation
- Scale up animation
- Slide from side animation
- Bounce effect
- Typing indicator animation

---

## Responsive Behavior

- Message bubbles max out at 400px width
- Text wraps at word boundaries
- Timestamp shows below on new line
- Scroll auto-focuses latest message
- Mobile-friendly layout

---

This is the complete visual implementation! Everything is ready to test. 🎉
