# Friends Panel - "All Users" Tab Not Showing Users

## Issue
The "All Users" tab displays "No other users available" even when there are users in the system.

## Root Causes & Solutions

### 1. Backend API Endpoint Not Implemented
**Symptom**: Console shows `❌ Failed to fetch users: HTTP 404`

**Cause**: Backend doesn't have `/api/v1/users` endpoint implemented

**Solution**: Implement the endpoint in Go backend
```go
// Expected endpoint
GET /api/v1/users?limit=100&offset=0

// Expected response
{
  "data": [
    {
      "id": "uuid-1",
      "username": "john_doe",
      "points": 1000,
      "sessions": 5
    },
    ...
  ]
}
```

### 2. Empty Users Response
**Symptom**: Console shows `✅ All users fetched: 0 users`

**Cause**: Backend endpoint returns empty data array or wrong JSON structure

**Solution**: Check backend response:
```gdscript
# Console will show the response body:
DEBUG: Parsed JSON: {"data": []}  # Empty array

# Or wrong structure:
DEBUG: Parsed JSON: {"users": [...]}  # Wrong key
```

### 3. All Users Filtered Out
**Symptom**: Console shows users fetched but `No other users available` displayed

**Cause**: 
- All users are yourself (unlikely)
- All users are already your friends
- User IDs don't match between stored friends and all_users

**Solution**: Check the debug output:
```
=== _update_all_users() ===
DEBUG: all_users.size() = 5
DEBUG: current_user_id = uuid-123
DEBUG: friends_list.size() = 1
DEBUG: friend_ids = [uuid-456]

DEBUG: Checking user - ID: uuid-789, Username: alice
  Is self? false
  Is friend? false
  ✓ Added to list
```

### 4. Friends List Not Loaded First
**Symptom**: Only your friends are shown, no other users

**Cause**: `_fetch_friends()` and `_fetch_all_users()` are async, but `_update_all_users()` might be called before friends finish loading

**Solution**: The fix already handles this - debug output shows if friends_list is empty

## Debug Steps

To troubleshoot "All Users" not working:

### Step 1: Check Godot Console
Look for these messages:

```
✅ FriendsPanel ready for user: john_doe
📡 Fetching all users from backend...
   URL: http://localhost:8080/api/v1/users?limit=100
   Token: eyJhbGc...
   Request error code: 0
```

### Step 2: Check HTTP Response
If you see `❌ Failed to fetch users: HTTP 404`:

```powershell
# Test endpoint directly
curl -H "Authorization: Bearer {your-token}" http://localhost:8080/api/v1/users
```

Expected response:
```json
{
  "data": [
    {"id": "...", "username": "alice", "points": 500},
    {"id": "...", "username": "bob", "points": 300}
  ]
}
```

### Step 3: Check JSON Structure
Console will show:
```
DEBUG: _on_users_fetched - Response code: 200
DEBUG: _on_users_fetched - Response body: {"data":[...]}
```

**Common wrong structures**:
- `{"users": [...]}` instead of `{"data": [...]}`
- `[...]` array instead of object
- Missing `id`, `username`, or `points` fields

### Step 4: Check Filtering Logic
When _update_all_users runs, it shows:
```
=== _update_all_users() ===
DEBUG: all_users.size() = 5
DEBUG: current_user_id = uuid-123
DEBUG: friend_ids = [uuid-456]
DEBUG: user_list.size() after filtering = 4  # Should be > 0
```

**If user_list is 0**:
- Check if all user IDs match `current_user_id` (yourself)
- Check if friend_ids contains all user IDs (all are friends)

## Manual Testing

### Option 1: Test with Backend
```bash
# Start backend
docker-compose up -d

# Check it's running
docker-compose ps

# Get health status
curl http://localhost:8080/health

# Try users endpoint (need valid JWT token)
curl -H "Authorization: Bearer {token}" http://localhost:8080/api/v1/users
```

### Option 2: Mock Data in Godot
Temporarily add test data to bypass backend:

```gdscript
func _fetch_all_users() -> void:
    # TEMPORARY: Mock data for testing
    all_users = [
        {
            "id": "user-1",
            "username": "alice",
            "points": 500,
            "sessions": 5
        },
        {
            "id": "user-2",
            "username": "bob",
            "points": 300,
            "sessions": 3
        }
    ]
    print("✅ Mock users loaded")
    _update_all_users()
```

## Common Error Messages & Fixes

| Error | Cause | Fix |
|-------|-------|-----|
| `HTTP 404` | Endpoint not implemented | Implement `/api/v1/users` in backend |
| `HTTP 401` | Invalid JWT token | Login again, token expired |
| `HTTP 500` | Backend error | Check backend logs: `docker-compose logs` |
| JSON parse error | Wrong response format | Check response structure matches expected |
| No users after filtering | All filtered out | Check debug output, might be expected if you have no other users |

## Expected Behavior

**Correct flow:**
1. ✅ FriendsPanel loads
2. ✅ Fetches friends list from `/api/v1/friends`
3. ✅ Fetches all users from `/api/v1/users`
4. ✅ Filters out: yourself + people already friends
5. ✅ Displays remaining users in "All Users" tab
6. ✅ Can click "➕ Add" to send friend request

**If step 3 fails**, All Users tab shows "No other users available"

## Verification Checklist

Before reporting an issue:

- [ ] Backend is running: `docker-compose ps`
- [ ] Backend is healthy: `curl http://localhost:8080/health`
- [ ] You're logged in (FriendsPanel shows your username)
- [ ] Checked console for error messages
- [ ] Verified JWT token is valid
- [ ] Checked if `/api/v1/users` endpoint exists in backend
- [ ] Tested endpoint manually with curl/Postman

## Performance Notes

- **Initial load**: Fetches all users (may be slow with 1000+ users)
- **Caching**: all_users array cached in memory
- **Refresh**: Click Refresh button to reload from backend
- **Network latency**: Typical 100-500ms per request

## Next Steps

1. **Add pagination** for large user bases:
   ```
   GET /api/v1/users?limit=50&offset=0
   GET /api/v1/users?limit=50&offset=50
   ```

2. **Add server-side search** instead of client search:
   ```
   GET /api/v1/users/search?q=john
   ```

3. **Add real-time updates** via WebSocket for user list changes

## Files Modified

- `FriendsPanel.gd` - Added detailed debug logging to:
  - `_fetch_all_users()` - Shows URL, token, request error
  - `_on_users_fetched()` - Shows response code, body, JSON parsing
  - `_update_all_users()` - Shows filtering logic step-by-step

Check Godot Console (View → Output) to see all debug messages!
