# Friends Panel - Backend Integration Guide

## Overview

The **FriendsPanel.gd** has been updated to read friends data directly from the **Go backend database** via HTTP API instead of using the local **UserSystem**. This enables real-time friend management across multiple clients.

## ✨ Features

### Display Friends from Database
- ✅ Shows friends with their stats (points, sessions)
- ✅ Displays friend count badge
- ✅ Updates in real-time when backend data changes

### Search & Add Friends
- ✅ Search all users by username
- ✅ Send friend requests to any user
- ✅ Prevents adding yourself or existing friends
- ✅ Real-time search across entire user database

### Manage Friend Requests
- ✅ View pending friend requests
- ✅ Accept friend requests (creates bidirectional friendship)
- ✅ Decline friend requests
- ✅ Request counter badge

### Remove Friends
- ✅ Remove friends via button in friends list
- ✅ Automatic UI refresh after removal

### Browse All Users
- ✅ See all users in the system
- ✅ Add friends from the browsing tab
- ✅ Sorted by points (highest first)
- ✅ Filters out self and current friends

## 🏗️ Architecture

```
FriendsPanel.gd (Godot UI)
        │
        ├─ CloudAuthSystem.gd (Token management)
        │
        └─ HTTPRequest (Backend API calls)
               │
               ▼
        Go Backend API (port 8080)
               │
               ├─ GET /api/v1/friends
               ├─ GET /api/v1/friends/requests
               ├─ GET /api/v1/users
               ├─ POST /api/v1/friends/request
               ├─ DELETE /api/v1/friends/:id
               ├─ POST /api/v1/friends/request/:id/accept
               └─ POST /api/v1/friends/request/:id/decline
               │
               ▼
        SQLite Database
               │
               ├─ users table
               ├─ friendships table
               └─ friend_requests table
```

## 🔌 API Endpoints Used

All requests require authentication with JWT token from `CloudAuthSystem.get_token()`.

### Get Friends
```
GET /api/v1/friends

Response (HTTP 200):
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

### Get Friend Requests
```
GET /api/v1/friends/requests

Response (HTTP 200):
{
  "data": [
    {
      "id": "request-uuid",
      "from_user": {
        "id": "uuid-1",
        "username": "jane_smith",
        "points": 800
      },
      "created_at": "2024-02-28T10:00:00Z"
    },
    ...
  ]
}
```

### Get All Users
```
GET /api/v1/users?limit=100

Response (HTTP 200):
{
  "data": [
    {
      "id": "uuid-1",
      "username": "alice",
      "points": 5000,
      "sessions": 20
    },
    ...
  ]
}
```

### Send Friend Request
```
POST /api/v1/friends/request

Request Body:
{
  "recipient_id": "uuid-of-target-user"
}

Response (HTTP 200/201):
{
  "message": "Friend request sent"
}
```

### Remove Friend
```
DELETE /api/v1/friends/{friend_id}

Response (HTTP 200):
{
  "message": "Friend removed"
}
```

### Accept Friend Request
```
POST /api/v1/friends/request/{request_id}/accept

Response (HTTP 200):
{
  "message": "Friend request accepted"
}
```

### Decline Friend Request
```
POST /api/v1/friends/request/{request_id}/decline

Response (HTTP 200):
{
  "message": "Friend request declined"
}
```

## 🔄 Data Flow

### Initial Load (on _ready)
```
1. FriendsPanel._ready()
   └─ Gets reference to CloudAuthSystem (for auth token)
   └─ Gets current user ID and username
   └─ Creates HTTPRequest node
   └─ Calls refresh_ui()

2. refresh_ui()
   ├─ _fetch_friends()          → GET /api/v1/friends
   ├─ _fetch_friend_requests()  → GET /api/v1/friends/requests
   └─ _fetch_all_users()        → GET /api/v1/users

3. Response Handling
   ├─ _on_friends_fetched()     → Updates friends_list array
   ├─ _on_requests_fetched()    → Updates friend_requests array
   └─ _on_users_fetched()       → Updates all_users array

4. UI Update
   ├─ _update_friends_list()    → Displays friends
   ├─ _update_friend_requests() → Displays requests
   └─ _update_all_users()       → Displays all users
```

### Add Friend Flow
```
1. User clicks "➕ Add" button
2. _on_send_request(to_user_id, to_username)
   ├─ Checks if already friends
   └─ Calls _send_friend_request()

3. _send_friend_request()
   └─ POST /api/v1/friends/request with recipient_id

4. _on_request_sent()
   ├─ Clear search input
   ├─ Clears search results
   └─ Shows success message
```

### Accept Friend Request Flow
```
1. User clicks "✓ Accept" button
2. _on_accept_request(request_id, from_username)
   └─ Calls _accept_friend_request_on_backend()

3. _accept_friend_request_on_backend()
   └─ POST /api/v1/friends/request/{id}/accept

4. _on_request_accepted()
   └─ refresh_ui() → Reloads all data from backend
```

## 📊 Data Storage

### Arrays in Memory (Updated on refresh_ui)
```gdscript
var friends_list: Array = []           # Current user's friends
var friend_requests: Array = []        # Pending requests TO current user
var all_users: Array = []              # All users in system
var search_results: Array = []         # Last search results
```

### Request Tracking
```gdscript
var pending_requests: Dictionary = {}  # Tracks in-flight API requests
```

## 🔐 Authentication

All API requests include JWT token in Authorization header:

```gdscript
var headers = [
    "Content-Type: application/json",
    "Authorization: Bearer " + cloud_auth.get_token()
]
```

Token comes from `CloudAuthSystem` which authenticates user at login:
- Store `auth_token` after successful login
- Include in every subsequent API request
- Backend validates token signature before processing

## ⚙️ Configuration

### API Endpoint
```gdscript
const API_BASE = "http://localhost:8080/api/v1"
```

If running on different host/port, update all URLs in:
- `_fetch_friends()`
- `_fetch_friend_requests()`
- `_fetch_all_users()`
- `_send_friend_request()`
- `_remove_friend_from_backend()`
- `_accept_friend_request_on_backend()`
- `_decline_friend_request_on_backend()`

### Request Timeout
Default HTTPRequest timeout is 30 seconds. For slow networks, increase:

```gdscript
http_request.set_meta("timeout", 60.0)
```

## 📝 Implementation Details

### HTTPRequest Callback Pattern
Uses CONNECT_ONE_SHOT to ensure callbacks fire reliably:

```gdscript
var callback = func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
    _on_friends_fetched(result, response_code, body)

http_request.request_completed.connect(callback, CONNECT_ONE_SHOT)
http_request.request(url, headers, HTTPClient.METHOD_GET)
```

### JSON Parsing
Safe JSON parsing with null checks:

```gdscript
var json = JSON.new()
json.parse(response_text)
var parsed = json.data

var friends_list = parsed.get("data", []) as Array
```

### Error Handling
All API responses check HTTP status code:
- HTTP 200/201 = Success
- HTTP 4xx/5xx = Show error message

```gdscript
if response_code == 200:
    # Success - process data
else:
    print("❌ Failed to fetch friends: HTTP ", response_code)
    friends_list = []
```

## 🔧 Troubleshooting

### Issue: "CloudAuthSystem not found"
**Cause**: FriendsPanel opened before login  
**Solution**: Ensure CloudAuthSystem is in `/root/CloudAuthSystem` and user is logged in first

### Issue: "Not authenticated"
**Cause**: User not logged in  
**Solution**: Login first via LoginScreen before opening FriendsPanel

### Issue: Empty friends list (no data shown)
**Cause**: Backend API not responding  
**Solution**: 
- Check backend is running: `docker-compose ps`
- Check health: `curl http://localhost:8080/health`
- Check API responds: `curl http://localhost:8080/api/v1/users -H "Authorization: Bearer {token}"`
- Check Godot console for HTTP error messages

### Issue: Search doesn't work
**Cause**: All users not loaded yet  
**Solution**: Click Refresh button first, then search

### Issue: Can't add friend
**Possible Causes**:
- Already friends (prevents duplicate)
- Can't add yourself (prevents self-friendship)
- Backend API not reachable
- Invalid JWT token (expired or corrupted)

**Solution**:
- Check Godot console for error messages
- Verify backend logs: `docker-compose logs learning-classroom-backend`
- Verify JWT token hasn't expired

## 📚 Reference Implementation

### Complete Example - Search and Add Friend
```gdscript
# User enters search term
func _on_search_submitted(query: String) -> void:
    var results = []
    for user in all_users:  # Search in fetched data
        if user.get("username", "").to_lower().contains(query.to_lower()):
            results.append(user)
    _update_search_results(results)

# User clicks "Add" button
func _on_send_request(to_user_id: String, to_username: String) -> void:
    # Check not already friends
    for friend in friends_list:
        if friend.get("id") == to_user_id:
            print("Already friends")
            return
    
    # Send request to backend
    _send_friend_request(to_user_id, to_username)

# Backend sends friend request
func _send_friend_request(to_user_id: String, to_username: String) -> void:
    var url = "http://localhost:8080/api/v1/friends/request"
    var request_data = {"recipient_id": to_user_id}
    var body = JSON.stringify(request_data)
    
    http_request.request(url, headers, HTTPClient.METHOD_POST, body)

# Handle response
func _on_request_sent(_result, response_code, body, to_username) -> void:
    if response_code == 201:
        print("✅ Request sent to ", to_username)
        _update_search_results([])  # Clear results
```

## 🚀 Performance Notes

- **Initial Load**: Fetches all users (may be slow with 1000+ users)
- **Search**: Local filtering (instant, no server call)
- **Friend Requests**: Cached in memory, refreshed on action
- **Friend List**: Cached in memory, refreshed on action
- **Network Latency**: Each action requires ~1 HTTP request (50-500ms typical)

For large user bases (1000+), consider:
- Pagination in `/api/v1/users?limit=50&offset=0`
- Server-side search `/api/v1/users/search?q=john`
- WebSocket for real-time updates

## 🔄 Backend Sync

FriendsPanel automatically syncs with backend on:
- **Manual Refresh**: Click Refresh button
- **After Actions**: Auto-refresh after accept/decline/remove
- **Initial Load**: On _ready()

To add auto-refresh timer:
```gdscript
func _ready():
    # ... existing code ...
    var timer = Timer.new()
    add_child(timer)
    timer.timeout.connect(_periodic_refresh)
    timer.start(30.0)  # Refresh every 30 seconds

func _periodic_refresh():
    if visible:  # Only refresh when panel is visible
        refresh_ui()
```

## 📞 Support

For issues, check:
1. Godot Console output (shows all debug messages)
2. Backend logs: `docker-compose logs -f learning-classroom-backend`
3. Network tab in browser dev tools (if using web export)
4. Backend health check: `curl http://localhost:8080/health`

## 🔄 Future Enhancements

- [ ] Real-time updates via WebSocket
- [ ] Friend message notifications
- [ ] Friend online status indicator
- [ ] Friend activity timeline
- [ ] Block friend functionality
- [ ] Friend groups/tags
- [ ] Custom friend nicknames
- [ ] Friend statistics comparison
