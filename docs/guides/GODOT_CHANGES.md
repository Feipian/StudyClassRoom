# 🎮 Godot Code Changes - Quick Reference

A quick reference guide for integrating the Go backend into your Godot game.

## Changes Required

### 1. **LoginScreen.gd** - Replace entire file

**Key Changes:**
- Remove local `UserSystem` dependency
- Add `BACKEND_URL` constant  
- Add `auth_token` and `current_user_id` variables
- Replace local save/load with HTTP requests to backend
- Add response handlers for each API call

**Key Functions to Implement:**
```gdscript
register_user(username, password, email)
login_user(username, password)
update_user_stats(points, sessions, streak)
fetch_leaderboard(limit)
get_user_profile(user_id)
delete_account()
```

See `GODOT_INTEGRATION.md` for complete code.

### 2. **NetworkController.gd** - Add these lines

When a study session completes, add:
```gdscript
func _on_study_session_complete(points: int, sessions: int) -> void:
	var login_screen = get_node("/root/LoginScreen")
	if login_screen and login_screen.auth_token != "":
		login_screen.update_user_stats(points, sessions)
```

### 3. **StudyScene.gd** - Update when study ends

```gdscript
func _on_study_complete() -> void:
	var points = calculate_points()
	var session = 1
	
	var login_screen = get_node("/root/LoginScreen")
	if login_screen:
		login_screen.update_user_stats(points, session)
```

### 4. **Create StatsManager.gd** (Optional)

```gdscript
extends Node

class_name StatsManager

var login_screen: Node

func _ready() -> void:
	login_screen = get_node("/root/LoginScreen")

func sync_stats(points: int, sessions: int) -> void:
	if login_screen:
		login_screen.update_user_stats(points, sessions)

func fetch_leaderboard() -> void:
	if login_screen:
		login_screen.fetch_leaderboard()
```

## Backend URL Configuration

Change based on your server location:

```gdscript
# Local development (your computer)
const BACKEND_URL = "http://localhost:8080/api"

# Remote server
const BACKEND_URL = "http://your-domain.com/api"

# Production with HTTPS
const BACKEND_URL = "https://your-domain.com/api"
```

## Response Codes to Handle

| Code | Meaning | Action |
|------|---------|--------|
| 200 | Success | Proceed normally |
| 201 | Created (register) | User created, auto-login |
| 400 | Bad request | Check data format |
| 401 | Unauthorized | Token expired, re-login |
| 404 | Not found | User doesn't exist |
| 409 | Conflict | User already exists |
| 500 | Server error | Backend issue |

## HTTP Request Pattern

All requests follow this pattern:

```gdscript
func my_request(endpoint: String, method: int, data: Dictionary = {}) -> void:
	var url = BACKEND_URL + endpoint
	var http = HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_response)
	
	var headers = ["Content-Type: application/json"]
	if auth_token != "":
		headers.append("Authorization: Bearer " + auth_token)
	
	var json_data = JSON.stringify(data) if data else ""
	http.request(url, headers, method, json_data)

func _on_response(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray) -> void:
	var text = body.get_string_from_utf8()
	var json = JSON.new()
	json.parse(text)
	
	if response_code == 200 or response_code == 201:
		print("✅ Success: ", json.data)
	else:
		print("❌ Error: ", json.data.get("error", text))
```

## Testing Integration

Test each step:

```gdscript
# Step 1: Register
login_screen.register_user("testplayer", "password123", "test@example.com")

# Step 2: Login (after registration completes)
login_screen.login_user("testplayer", "password123")

# Step 3: Update Stats (after login)
login_screen.update_user_stats(100, 1, 1)

# Step 4: Get Leaderboard
login_screen.fetch_leaderboard(10)

# Step 5: Get Profile
login_screen.get_user_profile(login_screen.current_user_id)
```

## Debugging Tips

### Check if backend is running
```bash
# In another terminal
curl http://localhost:8080/health
# Should return: {"status":"ok"}
```

### View backend logs
```bash
# Terminal where server is running shows all requests
# Look for:
# - 📝 [POST] /api/auth/register - Status: 201
# - 📝 [POST] /api/auth/login - Status: 200
# - 📝 [POST] /api/users/xxx/stats - Status: 200
```

### Enable Godot debug output
```gdscript
# All LoginScreen functions print debug info
# Check Output tab in Godot editor

# Look for:
# - ✅ Registration successful!
# - ✅ Login successful!
# - ✅ Stats updated on backend!
```

## Common Issues

### "Connection refused"
- Backend not running
- Wrong URL in BACKEND_URL
- Wrong port (should be 8080)

### "Cannot parse response"
- Backend sent error response
- Check backend logs for details

### "401 Unauthorized"
- Token is invalid
- User not logged in
- Need to call login_user() first

### "409 Conflict"
- Username already exists
- Try different username

## Environment Variables for Backend

Located in `.env` file:
```env
PORT=8080                    # Server port
DB_PATH=./classroom.db      # Database location
JWT_SECRET=your-secret-key  # Token secret
JWT_EXPIRY=24h              # Token expiry time
```

Change JWT_SECRET before production deployment!

## Production Checklist

- [ ] Change BACKEND_URL to your domain
- [ ] Use `https://` instead of `http://`
- [ ] Change JWT_SECRET in backend .env
- [ ] Test registration/login
- [ ] Test stats update
- [ ] Test leaderboard
- [ ] Enable CORS on backend for your domain
- [ ] Set up SSL certificate
- [ ] Monitor backend logs
- [ ] Regular database backups

## File Checklist

| File | Status | Notes |
|------|--------|-------|
| LoginScreen.gd | ✏️ UPDATE | Replace with backend code |
| NetworkController.gd | ✏️ UPDATE | Add stats sync |
| StudyScene.gd | ✏️ UPDATE | Send points on complete |
| StatsManager.gd | ✨ NEW | Optional centralized stats |
| UserSystem.gd | ❌ REMOVE | No longer needed (local file storage) |

## Next Steps

1. ✅ Copy new LoginScreen.gd code
2. ✅ Update NetworkController.gd
3. ✅ Update StudyScene.gd
4. ✅ Test registration
5. ✅ Test login
6. ✅ Test stats update
7. ✅ Test leaderboard
8. ✅ Deploy to production

Good luck! Questions? Check GODOT_INTEGRATION.md for complete examples. 🚀
