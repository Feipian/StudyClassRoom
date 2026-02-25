# ⚡ Quick Reference - Backend Integration

Fast lookup for common operations.

## Setup (Do This First)

```bash
# 1. Start Go backend
cd learningClassRoomBackend-Go
go run cmd/server/main.go

# 2. Verify it's running
curl http://localhost:8080/api/v1/leaderboard
```

## In Your Godot Game

### Global Setup (Autoload)

Add to `project.godot`:
```ini
[autoload]
CloudAuth="*res://core/CloudAuthSystem.gd"
```

Then use anywhere:
```gdscript
CloudAuth.login_user("username", "password")
CloudAuth.get_leaderboard()
```

### Local Setup

```gdscript
var cloud_auth = load("res://core/CloudAuthSystem.gd").new()
add_child(cloud_auth)
cloud_auth.register_user("user", "pass", "email@example.com")
```

## Common Methods

### Authentication

```gdscript
# Register new user
CloudAuth.register_user(username, password, email)
CloudAuth.auth_success.connect(_on_login_success)
CloudAuth.auth_failed.connect(_on_login_failed)

# Login
CloudAuth.login_user(username, password)

# Check if logged in
if CloudAuth.is_authenticated():
    print("User is logged in")

# Logout
CloudAuth.logout()

# Get current user
var username = CloudAuth.get_username()
var user_id = CloudAuth.get_user_id()
var token = CloudAuth.get_token()
```

### User Profile

```gdscript
# Get current user
CloudAuth.get_current_user()
CloudAuth.user_loaded.connect(_on_user_loaded)

# Get any user by ID (public)
CloudAuth.get_user_by_id(user_id)

# Get all user data
var user_data = CloudAuth.current_user_data
print(user_data["username"])
print(user_data["points"])
print(user_data["sessions"])
```

### Statistics

```gdscript
# Update after study session
CloudAuth.update_user_stats(
    points_earned,      # int: points to add
    sessions_completed, # int: sessions to add
    study_streak        # int: current streak (optional)
)

# Connect to response
CloudAuth.stats_updated.connect(_on_stats_updated)

func _on_stats_updated(user_data):
    print("New points: ", user_data["points"])
```

### Leaderboard

```gdscript
# Get top 10 players
CloudAuth.get_leaderboard(10, 0)
CloudAuth.leaderboard_loaded.connect(_on_leaderboard_loaded)

# Get top 50 with pagination
CloudAuth.get_leaderboard(50, 0)

func _on_leaderboard_loaded(leaderboard: Array):
    for entry in leaderboard:
        print("#", entry["rank"], " - ", entry["username"])
```

## Complete Example

```gdscript
extends Control

var cloud_auth: Node

func _ready() -> void:
	# Setup
	cloud_auth = load("res://core/CloudAuthSystem.gd").new()
	add_child(cloud_auth)
	cloud_auth.auth_success.connect(_on_login_success)
	cloud_auth.auth_failed.connect(_on_login_failed)
	cloud_auth.stats_updated.connect(_on_stats_updated)

func login() -> void:
	cloud_auth.login_user("testuser", "password123")

func register() -> void:
	cloud_auth.register_user("newuser", "password123", "user@example.com")

func update_stats() -> void:
	cloud_auth.update_user_stats(100, 1, 5)

func _on_login_success(token: String, user_data: Dictionary) -> void:
	print("✅ Logged in: ", user_data["username"])
	print("   Token: ", token.substr(0, 20), "...")
	get_tree().change_scene_to_file("res://Lobby.tscn")

func _on_login_failed(error: String) -> void:
	print("❌ Login failed: ", error)

func _on_stats_updated(user_data: Dictionary) -> void:
	print("📊 Stats updated!")
	print("   Points: ", user_data["points"])
	print("   Sessions: ", user_data["sessions"])
```

## API Endpoints Quick Reference

| Method | Endpoint | Requires Auth | Purpose |
|--------|----------|---------------|---------|
| POST | `/v1/auth/register` | No | Create account |
| POST | `/v1/auth/login` | No | Get JWT token |
| GET | `/v1/auth/verify` | Yes | Check token validity |
| GET | `/v1/users/me` | Yes | Get current user |
| GET | `/v1/users/{id}` | No | Get public profile |
| PUT | `/v1/users/me` | Yes | Update profile |
| POST | `/v1/users/{id}/stats` | Yes | Update stats |
| GET | `/v1/leaderboard` | No | Get top users |

## Signals Reference

```gdscript
# When login/register succeeds
signal auth_success(token: String, user_data: Dictionary)

# When login/register/any auth fails
signal auth_failed(error: String)

# When user profile loaded
signal user_loaded(user_data: Dictionary)

# When stats successfully updated
signal stats_updated(user_data: Dictionary)

# When leaderboard loaded
signal leaderboard_loaded(leaderboard: Array)
```

## Error Responses

```json
{
  "status": "error",
  "message": "Error description",
  "error_code": "ERROR_CODE"
}
```

Common error codes:
- `INVALID_CREDENTIALS` - Wrong username/password
- `USER_EXISTS` - Username already taken
- `USER_NOT_FOUND` - User doesn't exist
- `INVALID_TOKEN` - JWT invalid or expired
- `UNAUTHORIZED` - Not authenticated
- `VALIDATION_ERROR` - Invalid input

## Debugging

### Enable Verbose Logging

Add to CloudAuthSystem:
```gdscript
func _make_request(url: String, method: int, data: Dictionary, callback: String, requires_auth: bool = false) -> void:
	print("🔍 DEBUG: ", url)
	print("🔍 Method: ", method)
	print("🔍 Data: ", data)
	# ... rest of function
```

### Check Network in Browser

Open browser DevTools (F12):
```
Network tab → Filter XHR
Check requests to http://localhost:8080/api
```

### Test Endpoints with cURL

```bash
# Register
curl -X POST http://localhost:8080/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"pass123","email":"test@example.com"}'

# Login
curl -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","password":"pass123"}'

# Get leaderboard
curl http://localhost:8080/api/v1/leaderboard?limit=10
```

## Connection Issues

**Backend won't connect?**
```gdscript
# Try this to test
var http = HTTPRequest.new()
add_child(http)
http.request("http://localhost:8080/api/v1/leaderboard")
```

**Port already in use?**
```bash
# Find what's using port 8080
netstat -ano | findstr :8080

# Kill it (Windows)
taskkill /PID <PID> /F

# Or change port in .env
SERVER_PORT=8081
```

**CORS errors?**
```bash
# In backend .env
CORS_ALLOWED_ORIGINS=*
```

## Performance Tips

1. **Cache leaderboard** - Don't reload every frame
2. **Batch stats** - Update once per session, not every point
3. **Use pagination** - Load top 10, add pagination for more
4. **Verify token on startup** - Resume if still valid
5. **Store token locally** - Avoid re-login

## Security Notes

⚠️ **For Production:**
- Never hardcode backend URL (use config)
- Use HTTPS, not HTTP
- Store token securely (encrypted)
- Add rate limiting (prevent brute force)
- Validate all inputs client-side
- Use strong JWT secret server-side
- Rotate tokens regularly
- Don't log sensitive data

---

**Need more help?** Check `BACKEND_INTEGRATION_GUIDE.md` for detailed explanations.
