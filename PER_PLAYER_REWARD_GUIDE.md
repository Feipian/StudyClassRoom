# Per-Player Reward System Guide

## Overview
Each player now has their own individual reward points that are tracked and saved independently.

## Key Features

### 1. Individual Point Tracking
- **Each player has separate points** stored in `player_points` dictionary
- Points are keyed by `peer_id` (unique ID per player)
- Example: Player 2 has 50 points, Player 3 has 45 points

### 2. Individual Session Tracking
- **Each player's session count** tracked independently in `player_sessions`
- Counts how many study sessions each player completed
- Example: Player 2 completed 5 sessions, Player 3 completed 4 sessions

### 3. Per-Player Penalties
- **Movement penalties are applied individually**
- Only the player who moved loses points
- Other players keep their full reward

### 4. Persistent Storage
- **Stats saved to file** (`user://settings.cfg`)
- Survives game restarts
- Both global and per-player data stored

## Reward Calculation

When a study session ends:

```
For each player:
  Base Reward = (study_duration_minutes / 5) × 2, minimum 5 points
  Player Penalty = movement_count × 1 point
  Final Reward = Base Reward - Player Penalty (minimum 0)
  
  player_points[player_id] += Final Reward
  player_sessions[player_id] += 1
```

## Example Scenario

**25-minute study session with 2 players:**
- Base reward per player: 10 points

**Player A (peer_id = 2):**
- Movements: 0
- Penalty: 0 points
- **Earns: 10 points** ⭐

**Player B (peer_id = 3):**
- Movements: 3
- Penalty: 3 points
- **Earns: 7 points** ⭐

Final totals:
- Player A: +10 (total 50)
- Player B: +7 (total 45)

## API Reference

### Get individual player's points
```gdscript
var points = study_logic.get_player_points(player_id)
```

### Get individual player's sessions
```gdscript
var sessions = study_logic.get_player_sessions(player_id)
```

### Get all player stats
```gdscript
var all_stats = study_logic.get_all_player_stats()
# Returns: {player_id: {"points": X, "sessions": Y}, ...}
```

## Display on UI

The `RewardLabel` now shows:
- Current total points (sum of all players for quick overview)
- During warning: Movement penalty and expected reward for that player

## Storage Format

In `user://settings.cfg`:
```ini
[study]
focus_minutes=25
total_sessions=10
total_points=350
player_points=2:50,3:45,
player_sessions=2:5,3:4,
```

## Multiplayer Behavior

- **Server processes all penalties** - ensures fair calculation
- **Each client only sees their own stats** - privacy maintained
- **Stats sync on study completion** - all players notified
- **Leaderboard ready** - can display top players by points

## Future Enhancements

1. **Leaderboard Scene** - Show all players sorted by points
2. **Achievements** - "Perfect Focus" (0 movements in session)
3. **Rankings** - Monthly/weekly statistics
4. **Rewards** - Unlock items/titles at certain point thresholds
5. **Multiplier Bonuses** - Extra points for group focus sessions
