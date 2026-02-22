# User System Documentation

## Overview
The UserSystem provides persistent user data storage that survives game restarts. Each user's information is saved with their username as the key.

## Features

### 1. User Registration
```gdscript
user_system.register_user("alice")  # Creates or gets existing user
```

### 2. Points Management
```gdscript
user_system.add_user_points("alice", 10)  # Add 10 points to Alice
```

### 3. Session Tracking
```gdscript
user_system.increment_user_sessions("alice", true)  # true = perfect focus
```

### 4. User Statistics
```gdscript
var stats = user_system.get_user_stats("alice")
# Returns: {
#   "username": "alice",
#   "total_points": 50,
#   "total_sessions": 5,
#   "average_points_per_session": 10,
#   "perfect_focus_sessions": 2,
#   "rank": 3,
#   "joined_date": timestamp,
#   "last_played": timestamp
# }
```

### 5. Leaderboard
```gdscript
var top10 = user_system.get_leaderboard(10)
# Returns array of top 10 users sorted by points
```

### 6. User Ranking
```gdscript
var rank = user_system.get_user_rank("alice")  # Get rank (1st, 2nd, etc)
```

## Data Structure

Each user stores:
- **username** - Unique identifier (case-insensitive)
- **points** - Total reward points earned
- **sessions** - Total study sessions completed
- **perfect_focus_sessions** - Sessions with 0 movements
- **last_played** - Last study time (milliseconds since epoch)
- **joined_date** - When user first joined (milliseconds since epoch)

## File Storage

User data is persisted in `user://users.cfg`:

```ini
[users]
user_alice_points=50
user_alice_sessions=5
user_alice_last_played=1708640000000
user_alice_joined_date=1708550000000
user_alice_perfect_focus=2

user_bob_points=35
user_bob_sessions=3
user_bob_last_played=1708635000000
user_bob_joined_date=1708560000000
user_bob_perfect_focus=1
```

## Integration with StudyLogic

When a study session completes:

1. **Each player's username is mapped to peer_id** during session start
2. **UserSystem registers the user** if they're new
3. **Points are awarded** and persisted to file
4. **Session count incremented** with perfect focus tracking
5. **Data survives game restart** - users keep their points

## API Reference

### Core Functions

#### register_user(username, peer_id = 0) → Dictionary
Create new user or get existing user data

#### add_user_points(username, points) → void
Add points to a user's total

#### increment_user_sessions(username, had_perfect_focus = false) → void
Increase session count (with optional perfect focus flag)

#### get_user(username) → Dictionary
Get user data by username

#### get_user_stats(username) → Dictionary
Get detailed statistics for a user

#### get_user_rank(username) → int
Get user's ranking (1 = top player)

#### get_leaderboard(limit = 10) → Array
Get sorted leaderboard of top players

#### get_all_users() → Dictionary
Get all user data

#### delete_user(username) → bool
Delete a user and clear their data

### Utility Functions

#### save_user(username) → void
Manually save a single user to file

#### load_all_users() → void
Load all users from file

#### get_user_stats(username) → Dictionary
Get detailed stats including rank and averages

#### print_user_info(username) → void
Debug print user information

## Example Usage

```gdscript
# Get UserSystem
var user_system = get_node("/root/UserSystem")

# Register a new player
user_system.register_user("player_alice")

# Award points for completing a study session
user_system.add_user_points("player_alice", 10)
user_system.increment_user_sessions("player_alice", true)  # Perfect focus!

# Check stats
var stats = user_system.get_user_stats("player_alice")
print("Alice's rank: #", stats["rank"])
print("Alice's points: ", stats["total_points"])

# Get leaderboard
var leaders = user_system.get_leaderboard(5)
for player in leaders:
    print(player["rank"], ". ", player["username"], ": ", player["points"], " ⭐")
```

## Setup

1. Create UserSystem as an AutoLoad in Project Settings:
   - **Project → Project Settings → Autoload**
   - Add `UserSystem.gd` as `UserSystem`
   - Restart editor

OR manually instantiate:
```gdscript
var user_system = UserSystem.new()
add_child(user_system)
```

## Notes

- Usernames are case-insensitive (internally converted to lowercase)
- All data is persisted automatically on changes
- User data survives game restart
- Leaderboard is calculated dynamically from saved data
- Perfect focus tracking enables "focus streak" achievements
