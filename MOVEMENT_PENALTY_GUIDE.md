# 📊 Movement Penalty System - Study Focus Feature

## Overview

Players lose reward points when they move during study sessions. This encourages focus and stationary study.

---

## How It Works

### Flow Diagram

```
Player starts study session
    ↓
Movement penalties reset (0 points)
    ↓
Player moves while studying
    ↓
Movement detected! (distance > 5px)
    ↓
notify_movement_penalty.rpc() sent to server
    ↓
apply_movement_penalty() called
    ↓
Penalty recorded for player
    ↓
UI shows warning: "⚠️ Stay focused! Movement detected."
    ↓
Study session ends (timer reaches 0)
    ↓
grant_reward() calculates final points
    ↓
Deduct all movement penalties from reward
    ↓
Player receives final points
```

---

## Configuration

### Current Settings

```gdscript
# In study_logic.gd
const MOVEMENT_PENALTY = 2              # Points deducted per movement
const MOVEMENT_THRESHOLD = 5.0          # Pixels before penalty (in Player.gd)
```

### Customization Examples

**Harsh Penalty (5 points per movement):**
```gdscript
const MOVEMENT_PENALTY = 5
```

**Lenient Penalty (1 point per movement):**
```gdscript
const MOVEMENT_PENALTY = 1
```

**More sensitive detection (3px):**
```gdscript
# In Player.gd
const MOVEMENT_THRESHOLD = 3.0
```

**More forgiving detection (10px):**
```gdscript
# In Player.gd
const MOVEMENT_THRESHOLD = 10.0
```

---

## Example Scenarios

### Scenario 1: Perfect Focus
```
Study duration: 25 minutes
Base reward: 5 points (25 min ÷ 5)
Movements: 0
Penalties: 0 points
FINAL REWARD: 5 points ✅
```

### Scenario 2: One Movement
```
Study duration: 25 minutes
Base reward: 5 points
Movements: 1
Penalties: 1 × 2 = 2 points
FINAL REWARD: 5 - 2 = 3 points
```

### Scenario 3: Multiple Movements
```
Study duration: 25 minutes
Base reward: 5 points
Movements: 3
Penalties: 3 × 2 = 6 points
FINAL REWARD: max(0, 5 - 6) = 0 points ⚠️
```

### Scenario 4: Long Study, Few Movements
```
Study duration: 60 minutes
Base reward: 12 points (60 min ÷ 5)
Movements: 2
Penalties: 2 × 2 = 4 points
FINAL REWARD: 12 - 4 = 8 points
```

---

## Files Modified

### 1. Player.gd
**Added:**
- `last_position` - Tracks previous position
- `has_moved_while_studying` - Flag to detect movement
- `MOVEMENT_THRESHOLD = 5.0` - Detection sensitivity
- Movement detection in `_physics_process()`
- `notify_movement_penalty()` RPC
- `reset_movement_flag()` function

**Changes:**
```gdscript
# New in _physics_process()
if is_studying:
    # Check if player tried to move while studying
    if not has_moved_while_studying:
        var movement = position.distance_to(last_position)
        if movement > MOVEMENT_THRESHOLD:
            has_moved_while_studying = true
            notify_movement_penalty.rpc()  # Report to server
```

### 2. study_logic.gd
**Added:**
- `movement_penalties = {}` - Track penalties per player
- `MOVEMENT_PENALTY = 2` - Points per movement
- `apply_movement_penalty(player_id)` - Process movement penalty
- Movement reset in `start_study()`
- Penalty deduction in `grant_reward()`

**Changes:**
```gdscript
# In grant_reward()
# Apply movement penalties
var total_penalties = 0
for player_id in movement_penalties:
    var penalty_amount = movement_penalties[player_id] * MOVEMENT_PENALTY
    total_penalties += penalty_amount

# Deduct from final reward
points_earned = maxi(0, points_earned - total_penalties)
```

---

## Console Output Examples

### Session Start
```
Starting study session...
Study session started for 25 minutes
✓ Movement penalty flag reset for player 1
✓ Movement penalty flag reset for player 2
```

### During Study (Movement Detected)
```
⚠️ Player 1 moved while studying! Penalty applied.
⚠️ Movement detected! Player 1 - Total movements: 1 (2 points penalty)
```

### Session End
```
⚠️ Player 1 moved 2 time(s) - penalty: 4 points
🎉 Study session completed! Earned 1 points (after penalties)
```

---

## UI Feedback

### Normal State
```
Stars: 5 (current points)
```

### Movement Detected
```
⚠️ Stay focused! Movement detected.
```

### Session Complete
```
Stars: 3 (updated after penalties)
```

---

## Technical Details

### Movement Detection

**Trigger:**
- Player position changes by more than `MOVEMENT_THRESHOLD` (5px)
- While `is_studying == true`
- Only records first movement (per session)

**Report:**
- `notify_movement_penalty.rpc()` sends to server
- Server applies penalty via `apply_movement_penalty()`

### Penalty Calculation

```
Base Reward = max(1, session_minutes / 5)
Penalty Per Movement = 2 points (configurable)
Total Penalty = number_of_movements × MOVEMENT_PENALTY
Final Reward = max(0, Base Reward - Total Penalty)
```

### Server Authority

- **Detection:** Each client detects own movement
- **Reporting:** RPC sent to server
- **Processing:** Server applies penalties
- **Reward:** Server calculates and awards final points

---

## Testing Checklist

- [ ] Start study session
- [ ] Don't move - receive full reward
- [ ] Move once during study - lose 2 points
- [ ] Move multiple times - lose more points
- [ ] Console shows movement warnings
- [ ] UI shows "⚠️ Stay focused!" when moving
- [ ] Final points reflect penalties
- [ ] Works with multiple players
- [ ] Penalties reset on new session

---

## Edge Cases

### Edge Case 1: Minimum Reward
```
25 min study → 5 points
Move 3 times → 6 point penalty
Result: max(0, 5 - 6) = 0 points
Player gets nothing
```

**Solution:** This is intentional! Encourages staying focused.

### Edge Case 2: Very Long Study
```
180 min study → 36 points
Move 10 times → 20 point penalty
Result: max(0, 36 - 20) = 16 points
Still get substantial reward
```

**Balance:** Longer sessions are more forgiving of small movements.

### Edge Case 3: Accidental Slight Movement
```
Position changes by 2px (under threshold)
Result: No penalty (requires 5px+ movement)
```

**Feature:** Threshold prevents accidental detections.

---

## Customization Ideas

### Idea 1: Progressive Penalty
Increase penalty for repeated movements:
```gdscript
# First movement: 1 point
# Second movement: 2 points
# Third movement: 3 points
var penalty = movement_penalties[player_id] * (movement_penalties[player_id] + 1) / 2
```

### Idea 2: Time-Based Tolerance
Allow movement in first 2 minutes:
```gdscript
if time_left > study_duration - 120:  # First 2 minutes
    return  # No penalty in grace period
```

### Idea 3: Different Penalties by Session Length
```gdscript
var penalty = 1 if session_minutes < 30 else 2
```

### Idea 4: Movement Points Instead
Convert movements to negative points:
```gdscript
var movement_points = -movement_penalties[player_id] * 2
total_points += movement_points
```

---

## Multiplayer Behavior

### Two-Player Study

```
Player A (focused):
- No movements
- Penalty: 0
- Reward: 5 points ✅

Player B (distracted):
- 2 movements
- Penalty: 4
- Reward: 1 point
```

### Independent Tracking

Each player has independent:
- Movement detection
- Penalty counting
- Final reward calculation

---

## Future Enhancements

- [ ] Add movement counter display during study
- [ ] Show movement history after session
- [ ] Add bonus points for perfect focus (0 movements)
- [ ] Configurable penalty in UI
- [ ] Weekly focus streak tracking
- [ ] Leaderboard considering focus quality
- [ ] Rewards for consecutive perfect sessions
- [ ] Visual indicators when crossing threshold

---

## Troubleshooting

### Issue: No Penalty Applied
**Check:**
1. Is `is_studying` set to true?
2. Is movement > 5px?
3. Check console for "⚠️ Player X moved while studying!"
4. Verify `apply_movement_penalty()` is called

### Issue: Penalties Too High
**Solution:** Reduce `MOVEMENT_PENALTY` or increase `MOVEMENT_THRESHOLD`

### Issue: Movement Not Detected
**Solution:** Increase `MOVEMENT_THRESHOLD` or check position updates

---

## Code Snippets

### Check Movement History
```gdscript
# In study_logic.gd after session
for player_id in movement_penalties:
    print("Player %d: %d movements" % [player_id, movement_penalties[player_id]])
```

### Adjust Penalties Per Difficulty
```gdscript
# Easy: 1 point penalty
# Normal: 2 points penalty
# Hard: 5 points penalty
```

### Reset Without Ending Session
```gdscript
movement_penalties.clear()
print("Penalties reset!")
```

---

**Movement Penalty System is now COMPLETE! 🎯**

Players now have incentive to stay focused and still during study sessions!
