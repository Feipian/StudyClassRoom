# JWT Authentication Debug Guide

## Problem
FriendsPanel getting HTTP 401 Unauthorized when trying to fetch users/friends:
```
❌ Failed to fetch users: HTTP 401
Response body: {"error":"Unauthorized"}
Request error code: 44
```

But manually testing with curl works:
```powershell
curl -H "Authorization: Bearer <token>" http://localhost:8080/api/v1/users
# Returns 200 OK with user list
```

## Root Cause Analysis

### 1. Backend Side - JWT Middleware Not Applied
The routes.go file was missing JWT middleware on protected endpoints!

**BEFORE (WRONG):**
```go
users := v1.Group("/users")
{
    users.GET("", GetAllUsers(db))  // ❌ No auth check!
}
```

**AFTER (FIXED):**
```go
users := v1.Group("/users")
users.Use(middleware.JWTMiddleware())  // ✅ Now checks JWT
{
    users.GET("", GetAllUsers(db))
}
```

### 2. Possible Godot HTTPRequest Issues

Error code 44 in Godot = SSL/HTTPS related error. This suggests:
- The request might be malformed
- Headers might not be formatted correctly
- The HTTPRequest node might be reused improperly

## Solution

### Step 1: Rebuild Backend with JWT Middleware
The backend has been updated to require JWT tokens on:
- `GET /api/v1/users` - List all users
- `GET /api/v1/users/:id` - Get user
- `PUT /api/v1/users/:id` - Update user
- `DELETE /api/v1/users/:id` - Delete user
- `POST /api/v1/users/:id/stats` - Update stats
- `GET /api/v1/users/:id/stats` - Get stats
- ALL `/api/v1/friends/*` endpoints

**Rebuild Docker:**
```powershell
cd learningClassRoomBackend-Go
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

### Step 2: Fix FriendsPanel HTTPRequest Reuse Issue

**Current Issue in FriendsPanel.gd:**
```gdscript
func _fetch_all_users() -> void:
    if http_request == null:
        http_request = HTTPRequest.new()  # ⚠️ Created once
        add_child(http_request)
    
    # ⚠️ Same node reused for multiple requests
    # Signal connections might stack up
    var callback = func(...): _on_users_fetched(...)
    http_request.request_completed.connect(callback, CONNECT_ONE_SHOT)
    http_request.request(url, headers, HTTPClient.METHOD_GET)
```

**Problem:** When reusing HTTPRequest, signal connections can cause issues. Better approach:

**SOLUTION: Create New HTTPRequest for Each Request**
```gdscript
func _fetch_all_users() -> void:
    """Fetch all users from backend"""
    var http = HTTPRequest.new()  # ✅ New node for each request
    add_child(http)
    
    var url = "http://localhost:8080/api/v1/users?limit=100"
    var headers = [
        "Content-Type: application/json",
        "Authorization: Bearer " + cloud_auth.get_token()
    ]
    
    var callback = func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
        _on_users_fetched(result, response_code, body)
        http.queue_free()  # Clean up after use
    
    http.request_completed.connect(callback, CONNECT_ONE_SHOT)
    var error = http.request(url, headers, HTTPClient.METHOD_GET)
    print("📡 Fetching all users - Request error code: ", error)
```

### Step 3: Debug Token in FriendsPanel

Add extra logging to verify token is present:
```gdscript
func _fetch_all_users() -> void:
    var token = cloud_auth.get_token()
    var is_auth = cloud_auth.is_authenticated()
    
    print("DEBUG: Is authenticated? ", is_auth)
    print("DEBUG: Token length: ", len(token) if token else 0)
    print("DEBUG: Token starts with 'eyJ'? ", token.begins_with("eyJ") if token else false)
    
    # Rest of function...
    var headers = [
        "Content-Type: application/json",
        "Authorization: Bearer " + token
    ]
    print("DEBUG: Authorization header: ", headers[1])  # Should show "Authorization: Bearer eyJ..."
```

## Testing Checklist

### Test 1: Backend is running and JWT middleware is active
```powershell
# Should fail with 401
curl http://localhost:8080/api/v1/users

# Should succeed with 200
$token = "your_jwt_token_here"
curl -H "Authorization: Bearer $token" http://localhost:8080/api/v1/users
```

### Test 2: Godot is sending headers correctly
Add debug output to FriendsPanel before each request:
```gdscript
print("DEBUG: Full Authorization header: ", headers[1])
print("DEBUG: Full URL: ", url)
print("DEBUG: Method: ", HTTPClient.METHOD_GET)
```

### Test 3: Token is valid
```gdscript
if not cloud_auth.is_authenticated():
    print("ERROR: Not authenticated!")
    return
```

## Expected Results After Fix

✅ `docker-compose build --no-cache && docker-compose up -d` rebuilds backend
✅ Backend now validates JWT on protected routes
✅ FriendsPanel sends proper Authorization header
✅ Response code 200 (or 401 if token is actually invalid)
✅ Users/friends data is fetched successfully

## Files Modified

### Backend
- `learningClassRoomBackend-Go/internal/api/routes.go`
  - Added `middleware.JWTMiddleware()` to `/users` group
  - Added `middleware.JWTMiddleware()` to `/friends` group
  - Added import: `"github.com/feipian/learning-classroom-backend/pkg/middleware"`

### Godot (Not yet fixed - TBD)
- `FriendsPanel.gd`
  - Should create new HTTPRequest for each call
  - Should add token validation logging
  - Should use CONNECT_ONE_SHOT properly

## Next Steps

1. **Rebuild Backend:**
   ```
   docker-compose down
   docker-compose build --no-cache
   docker-compose up -d
   ```

2. **Test with curl:**
   ```
   Get token from login
   curl -H "Authorization: Bearer <token>" http://localhost:8080/api/v1/users
   ```

3. **Test in Godot:**
   - Login successfully (this already works)
   - Open FriendsPanel
   - Check console for 200 status (not 401)

4. **If still failing:**
   - Check backend logs: `docker logs learning-classroom-backend`
   - Look for token validation errors
   - Verify token is being generated correctly during login

---

**Status: Backend JWT middleware added. Need to rebuild Docker and test.**
