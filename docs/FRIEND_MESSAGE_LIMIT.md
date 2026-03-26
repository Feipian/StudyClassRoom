# Non-Friend Message Limit Implementation

## Overview
Implemented a 3-message limit for non-friends in the private chat system to promote friend-building while still allowing limited communication.

## Features Implemented

### 1. **Message Limit Enforcement (Backend)**

#### WebSocket Handler (`cmd/server/main.go`)
- **Location**: `case "send_message"` in WebSocket handler
- **Logic**:
  - Check if sender and recipient are friends (accepted friendship status)
  - If NOT friends:
    - Count existing messages from sender to recipient
    - If count >= 3: Send error response back to client
    - If count < 3: Allow message and save to database
  - If friends: Allow unlimited messages

#### HTTP API Handler (`internal/api/handlers.go`)
- **Location**: `SendMessage()` function
- **Logic**: Same as WebSocket - enforces 3-message limit for non-friends
- **Response**: Returns HTTP 403 (Forbidden) with error message

### 2. **Error Handling (Frontend)**

#### PrivateChatSystem.gd
- Listens for error messages from backend via WebSocket
- Emits `message_send_failed` signal when limit exceeded
- Signal format:
  ```gdscript
  {
    "type": "error",
    "message": "You can only send 3 messages to non-friends. Limit reached. Please add them as a friend."
  }
  ```

#### PrivateChatPanel.gd
- Connects to `message_send_failed` signal
- Displays error message in chat header (temporary display, resets after 3 seconds)
- Can be enhanced with toast notifications or popups

### 3. **Database Checks**

The implementation checks:
1. **Friendship Table**: `WHERE status = "accepted"`
2. **Message Count**: Counts messages FROM sender TO recipient only
3. **Bi-directional Friend Check**: Checks both directions
   ```sql
   (user_id = ? AND friend_user_id = ?) OR (user_id = ? AND friend_user_id = ?)
   ```

## Code Changes

### Backend Changes

#### `cmd/server/main.go` (lines 154-220)
```go
case "send_message":
    // ... extract payload ...
    
    // ============ FRIENDSHIP & MESSAGE LIMIT CHECK ============
    var friendship models.Friendship
    isFriend := db.Where(
        "(user_id = ? AND friend_user_id = ?) OR (user_id = ? AND friend_user_id = ?)",
        fromUserID, toUserID, toUserID, fromUserID,
    ).Where("status = ?", "accepted").First(&friendship).RowsAffected > 0
    
    if !isFriend {
        const MAX_MESSAGES_NON_FRIENDS = 3
        var messageCount int64
        db.Model(&models.Message{}).
            Where("from_user_id = ? AND to_user_id = ?", fromUserID, toUserID).
            Count(&messageCount)
        
        if messageCount >= MAX_MESSAGES_NON_FRIENDS {
            // Send error response
            errorJSON, _ := json.Marshal(map[string]interface{}{
                "type": "error",
                "message": "You can only send 3 messages to non-friends...",
            })
            ws.WriteMessage(websocket.TextMessage, errorJSON)
            continue
        }
    }
    // ============ END FRIENDSHIP & MESSAGE LIMIT CHECK ============
```

#### `internal/api/handlers.go` (lines 790-820)
- Same friendship and message limit check in HTTP SendMessage handler
- Returns HTTP 403 Forbidden if limit exceeded

### Frontend Changes

#### `scripts/systems/PrivateChatSystem.gd`
- Added error message handling in `_on_data_received()`
- When error type received: `message_send_failed.emit(error_msg)`

#### `scripts/ui/PrivateChatPanel.gd`
- Connected `_on_message_send_failed()` handler
- Displays error in chat header for 3 seconds

## User Flow

### For Friends
1. User A (friend) sends message to User B (friend) ✅
2. Message appears immediately in both UIs
3. Unlimited messages can be exchanged

### For Non-Friends (Limited)
1. User A (non-friend) sends message to User B
2. 1st, 2nd, 3rd messages: ✅ Sent successfully
3. 4th message attempt:
   - ❌ Error from backend: "You can only send 3 messages..."
   - Error displayed in chat header
   - User prompted to add as friend

## Testing

### Test Case 1: Friend Messaging
```
1. Create friendship between User A and B
2. Accept friendship
3. Send unlimited messages
4. Verify all messages appear in real-time
```

### Test Case 2: Non-Friend Limit
```
1. Two users NOT in friendship
2. Send message 1 → ✅ Success
3. Send message 2 → ✅ Success
4. Send message 3 → ✅ Success
5. Send message 4 → ❌ Error: "Limit reached"
6. Add as friend and accept
7. Send message 4 again → ✅ Success
```

### Test Case 3: Bi-directional Limits
```
1. User A sends 3 messages to User B
2. User B can still send 3 messages to User A
3. Each direction has independent limits
```

## Configuration

### Adjust Message Limit
If you want to change the limit from 3 to another number:

**Backend (Go)**:
```go
// In cmd/server/main.go and internal/api/handlers.go
const MAX_MESSAGES_NON_FRIENDS = 3  // Change this value
```

**Rebuild**: `docker-compose up --build -d`

## Error Messages

### Backend Response
```json
{
  "type": "error",
  "message": "You can only send 3 messages to non-friends. Limit reached. Please add them as a friend."
}
```

### Frontend Display
- Error shown in chat header for 3 seconds
- Can be customized in `PrivateChatPanel.gd` `_on_message_send_failed()`
- Consider adding toast notifications for better UX

## Security Notes

✅ **Enforced at Backend**: Messages checked at both WebSocket and HTTP level
✅ **Database-backed**: Uses actual friendship status from database
✅ **Per-direction Limits**: Count is FROM → TO, independent in each direction
✅ **Case-sensitive**: Checks exact friendship acceptance status

## Future Enhancements

1. **Toast Notifications**: Replace header text with dedicated toast/popup
2. **Message Preview**: Show "Limited conversation with 2/3 messages used"
3. **Countdown Timer**: Show messages remaining before limit
4. **Friendship Suggestions**: Auto-suggest adding friend when limit reached
5. **Admin Override**: Allow admin/mods to ignore limits
6. **Per-day Limits**: Reset limits daily instead of permanent
7. **Tiered Access**: Different limits for friends-of-friends, groups, etc.

## Related Issues
- GitHub Issue #48: PrivateChatSystem.gd need to handle chat with some people not friend

## Status
✅ **COMPLETED**
- Backend: Friendship check + message limit enforcement
- Frontend: Error handling + user feedback
- Both WebSocket and HTTP paths secured
- Docker containers rebuilt and deployed
