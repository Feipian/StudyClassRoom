# Quick Rebuild & Test Guide

## Rebuild Docker Backend

### Step 1: Stop current container
```powershell
docker-compose down
```

### Step 2: Rebuild the image
```powershell
docker-compose build --no-cache
```

### Step 3: Start the new container
```powershell
docker-compose up -d
```

### Step 4: Verify it's running
```powershell
docker-compose ps
```

Expected output:
```
NAME                         STATUS
learning-classroom-backend   Up 10 seconds (healthy)
```

### Step 5: Check logs
```powershell
docker-compose logs -f learning-classroom-backend
```

Look for messages like:
```
✅ Server is running on :8080
✅ Database connected
```

## Quick Test

### Test 1: Health Check
```powershell
curl http://localhost:8080/health
```

Expected: `{"status":"ok"}`

### Test 2: Get All Users
```powershell
curl http://localhost:8080/api/v1/users
```

Expected: JSON array of users (or empty array)

### Test 3: In Godot
1. Open FriendsPanel
2. Check Godot Console (View → Output)
3. Look for: `✅ All users fetched: X users`
4. Users should appear in "All Users" tab

## Troubleshooting

### Docker won't build
```powershell
# Check for syntax errors
docker-compose build --no-cache

# If error shows Go compilation error:
# - Check handlers.go for correct syntax
# - Check routes.go for correct syntax
```

### Backend runs but returns 500 errors
```powershell
# Check logs
docker-compose logs learning-classroom-backend | Select-String "error"

# Restart to get fresh logs
docker-compose restart learning-classroom-backend
```

### Still no users in Godot
1. Check Godot Console for HTTP errors
2. Verify curl command works manually
3. Check backend logs for authorization issues
4. Verify database has users (they were created on login/register)

## Files Modified

### ✅ `learningClassRoomBackend-Go/internal/api/routes.go`
- Changed `/api` → `/api/v1`
- Added `GetAllUsers` route
- Added friend routes group

### ✅ `learningClassRoomBackend-Go/internal/api/handlers.go`
- Added 7 new handler functions:
  - `GetAllUsers()`
  - `GetUserFriends()`
  - `GetFriendRequests()`
  - `SendFriendRequest()`
  - `AcceptFriendRequest()`
  - `DeclineFriendRequest()`
  - `RemoveFriend()`

## Next Steps After Testing

Once users appear in FriendsPanel:
1. ✅ Test search functionality
2. ✅ Test sending friend requests
3. ✅ Test accepting/declining (these still need database implementation)
4. ✅ Implement friend database tables

See `BACKEND_API_ROUTES_ADDED.md` for detailed API documentation.

## Commands Summary

```powershell
# Stop and remove
docker-compose down

# Build and start
docker-compose build --no-cache
docker-compose up -d

# Check status
docker-compose ps

# View logs
docker-compose logs -f

# Test endpoint
curl http://localhost:8080/api/v1/users
```

That's it! Your backend API is ready! 🚀
