# Setting Up UserSystem as AutoLoad

The UserSystem needs to be available globally throughout the game. Here's how to set it up:

## Option 1: AutoLoad (Recommended)

### Steps:
1. Open **Project → Project Settings → Autoload** tab
2. Add the UserSystem script:
   - **Path:** `res://UserSystem.gd`
   - **Node Name:** `UserSystem`
3. Click **Add** button
4. **Restart the editor**

After restart, UserSystem will be automatically available as a global singleton.

### Usage:
```gdscript
# Anywhere in your code:
UserSystem.register_user("alice")
UserSystem.add_user_points("alice", 10)
```

## Option 2: Manual Instantiation

If you prefer not to use AutoLoad, you can instantiate it manually:

```gdscript
# In your main scene or NetworkController:
var user_system = load("res://UserSystem.gd").new()
add_child(user_system)
```

Then access it:
```gdscript
var user_system = get_node("/root/UserSystem")  # or whatever path you set
```

## Verification

After setup, you can verify it's working:

1. Run the game
2. Open **Scene → Remote** in the bottom panel
3. You should see **UserSystem** in the node tree
4. Or check the console for: `✓ UserSystem initialized with X users`

## If Using Option 1 (AutoLoad):

The UserSystem will:
- Auto-load when the game starts
- Be available globally as `UserSystem`
- Persist across scene changes
- Automatically load user data from file

No additional code needed!

## Troubleshooting

**"Error: Can't instantiate class 'UserSystem'"**
- Make sure the path `res://UserSystem.gd` is correct
- File should be in the project root directory

**"UserSystem is not a valid unique name or does not exist"**
- You need to add it to AutoLoad settings
- Or reference it with full path: `/root/UserSystem`

**Users not saving**
- Check that `user://` directory is writable
- Make sure `UserSystem` is being called before study ends
- Check console for error messages

## Current Integration

In `study_logic.gd`:
```gdscript
var user_system = get_node_or_null("/root/UserSystem")
if user_system:
    user_system.register_user(username)
    user_system.add_user_points(username, points_earned)
    user_system.increment_user_sessions(username, had_perfect_focus)
```

This will automatically save user data when study sessions complete!
