# Friend System Guide

## Overview

The friend system allows users to:
- ✅ Add friends by sending friend requests
- ✅ Accept/decline friend requests  
- ✅ Remove friends
- ✅ View friends with their stats (points, sessions)
- ✅ Search for other users
- ✅ Track friend requests

## How It Works

### Architecture

**UserSystem.gd** - Core friend management logic
- Stores friend lists per user in ConfigFile
- Manages friend requests (pending invitations)
- Provides APIs for friend operations

**FriendsUI.gd** - UI Controller
- Displays friends list with stats
- Handles search functionality
- Shows pending friend requests
- Manages add/remove/accept/decline actions

**FriendItem.gd** - Friend display item
- Shows individual friend info
- Displays points and sessions
- Has remove button

## API Reference

### Adding a Friend (Request System)

```gdscript
# Send a friend request
user_system.send_friend_request("player1", "player2")

# Accept a friend request
user_system.accept_friend_request("player2", "player1")

# Decline a friend request
user_system.decline_friend_request("player2", "player1")
```

### Direct Friend Addition

```gdscript
# Directly add friend (both directions recommended)
user_system.add_friend("player1", "player2")
user_system.add_friend("player2", "player1")

# Remove friend
user_system.remove_friend("player1", "player2")
```

### Getting Friend Information

```gdscript
# Get friend list (usernames only)
var friends = user_system.get_friends("player1")

# Get friends with full stats
var friends_stats = user_system.get_friends_with_stats("player1")
for friend in friends_stats:
    print(friend["username"], ": ", friend["total_points"], " points")

# Check friend count
var count = user_system.get_friend_count("player1")

# Check if two users are friends
if user_system.are_friends("player1", "player2"):
    print("They are friends!")

# Get friend requests
var requests = user_system.get_friend_requests("player1")
```

### Searching

```gdscript
# Search for users
var results = user_system.search_users("john")
for result in results:
    print(result["username"], " - ", result["points"], " points")
```

### Debugging

```gdscript
# Print friends list to console
user_system.print_friends_list("player1")
```

## Data Storage

Friends are stored in the ConfigFile at `user://users.cfg`:

```
[users]
player1 = {user data including "friends": ["player2", "player3"]}

[passwords]
player1 = password_hash
```

The data persists automatically when:
- Friends are added/removed
- Friend requests are accepted/declined

## Integration Steps

### 1. Update User Data Structure

When creating new users, they now have:
```gdscript
{
    "username": "...",
    "points": 0,
    "sessions": 0,
    "friends": [],              # NEW
    "friend_requests": [],      # NEW
    "password_hash": "...",
    # ... other fields
}
```

### 2. Add Friends UI to Your Scene

Create a new scene with FriendsUI.gd attached:

```gdscript
# In your Lobby or main scene
var friends_ui = preload("res://FriendsUI.tscn").instantiate()
add_child(friends_ui)
```

Or create it manually in the editor:
- Create a Control node with FriendsUI.gd script
- Add child PanelContainer named "FriendsPanel"
  - Add VBoxContainer with these children:
    - TitleLabel (Label): "Friends"
    - SearchInput (LineEdit): placeholder "Search users..."
    - AddButton (Button): "🔍 Search"
    - RequestsLabel (Label): "Friend Requests (0)"
    - RequestsList (VBoxContainer)
    - FriendsLabel (Label): "Friends"
    - FriendsList (VBoxContainer)

### 3. Use in Study Scene

To show friend activity during study:

```gdscript
# In study_logic.gd
var friends = user_system.get_friends(current_player)
for friend in friends:
    var friend_stats = user_system.get_user_stats(friend)
    print(friend, " has ", friend_stats["total_points"], " points")
```

### 4. Show Friends on Leaderboard

```gdscript
func show_friends_leaderboard(current_user: String) -> void:
    var friends = user_system.get_friends_with_stats(current_user)
    # Sort and display friends with their ranks
```

## Features by Use Case

### Social Experience
- **See who's playing**: Check last_played time of friends
- **Friendly competition**: Compare points on leaderboard
- **Invite to study**: Add notifications when friends start studying

### Game Balance
- **Anti-griefing**: Friends can be trusted study partners
- **Guild/team system**: Friends as team members for group challenges
- **Social rewards**: Bonus points for studying with friends

## Future Enhancements

Optional features you could add:

1. **Friend Levels**
   - Best friend, regular friend, acquaintance
   - Different reward bonuses based on friend level

2. **Friend Activity Log**
   - "John finished a study session with 5 stars!"
   - Notifications in real-time

3. **Study Together**
   - Both friends studying same subject gets bonus points
   - Synchronized focus challenges

4. **Friend Blocking**
   - Block users from sending requests
   - Hide stats from specific users

5. **Friend Tags/Groups**
   - Organize friends by study group
   - Filter by tag

## Troubleshooting

### Friends not persisting after reload
- Check that `save_user()` is being called
- Verify file path: `user://users.cfg`

### Friend requests not showing
- Ensure `get_friend_requests()` is being called
- Check that `accept_friend_request()` properly handles both users

### Search not working
- Verify user data is loaded with `load_all_users()`
- Check case-insensitive handling in search

## Example Usage

```gdscript
# In LoginScreen after login
var user_system = get_node("/root/UserSystem")
var current_user = user_system.get_current_user()

# In Lobby scene
var friends_ui = preload("res://FriendsUI.tscn").instantiate()
$UILayer.add_child(friends_ui)

# Send friend request
if Input.is_action_just_pressed("add_friend"):
    var friend_name = $SearchDialog.get_input()
    user_system.send_friend_request(current_user, friend_name)

# Check if studying with friend
var studying_with_friends = []
for friend in user_system.get_friends(current_user):
    if is_friend_studying(friend):
        studying_with_friends.append(friend)
```

## Performance Notes

- Friend lists stored in memory after loading
- Searching is O(n) - acceptable for typical user counts (< 10,000)
- ConfigFile I/O happens per operation (can batch if needed)

## Data Privacy

- Password hashes never exposed in friend lists
- Friend lists visible to friends only (implement if needed)
- Requests are private until accepted
