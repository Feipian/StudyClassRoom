# ✅ Backend Integration Setup Checklist

Complete checklist for integrating your Go backend with Godot game.

## Phase 1: Review (5 min) ✨

- [ ] Read `BACKEND_SETUP_COMPLETE.md`
- [ ] Read `BACKEND_INTEGRATION_GUIDE.md`
- [ ] Understand file structure from `PROJECT_STRUCTURE.md`
- [ ] Bookmark `CLOUD_AUTH_QUICK_REFERENCE.md`

## Phase 2: Backend Setup (10 min) 🖥️

- [ ] Open terminal in backend folder
  ```bash
  cd learningClassRoomBackend-Go
  ```
- [ ] Verify Go is installed
  ```bash
  go version
  ```
- [ ] Install dependencies
  ```bash
  go mod download
  ```
- [ ] Start backend server
  ```bash
  go run cmd/server/main.go
  ```
- [ ] See startup messages
  ```
  ✅ Connected to database
  ✅ Starting server on 0.0.0.0:8080
  ```
- [ ] Test in browser: `http://localhost:8080/api/v1/leaderboard`
  - Should return JSON with leaderboard data

## Phase 3: Godot Setup (15 min) 🎮

### Option A: Use CloudAuthLoginScreen (Recommended for Beginners)

- [ ] Copy `CloudAuthLoginScreen.gd` 
- [ ] Replace your current `LoginScreen.gd` with it
  ```bash
  cp CloudAuthLoginScreen.gd LoginScreen.gd
  ```
- [ ] Open `project.godot` and verify autoload (optional)
  ```ini
  [autoload]
  CloudAuth="*res://core/CloudAuthSystem.gd"
  ```

### Option B: Update Your Existing LoginScreen

- [ ] Load `CloudAuthSystem` in your scene:
  ```gdscript
  var cloud_auth = load("res://core/CloudAuthSystem.gd").new()
  add_child(cloud_auth)
  ```
- [ ] Connect signals:
  ```gdscript
  cloud_auth.auth_success.connect(_on_auth_success)
  cloud_auth.auth_failed.connect(_on_auth_failed)
  ```
- [ ] Replace login logic:
  ```gdscript
  # Instead of: user_system.login_user(username, password)
  # Use:
  cloud_auth.login_user(username, password)
  ```

## Phase 4: Test Integration (10 min) 🧪

### Test 1: Register New User
- [ ] Start Godot game
- [ ] Click Register button
- [ ] Enter username: `testuser1`
- [ ] Enter password: `password123`
- [ ] Check backend logs for success message
- [ ] See redirect to Lobby or Login page

### Test 2: Login
- [ ] Click Login button
- [ ] Enter `testuser1` / `password123`
- [ ] Should see success message in logs
- [ ] Should redirect to Lobby
- [ ] Check console output for token info

### Test 3: Update Stats
- [ ] After login, trigger stat update:
  ```gdscript
  cloud_auth.update_user_stats(100, 1)  # 100 points, 1 session
  ```
- [ ] Check backend logs for update confirmation
- [ ] Verify in database:
  ```bash
  sqlite3 classroom.db "SELECT points, sessions FROM users WHERE username='testuser1';"
  ```

### Test 4: Leaderboard
- [ ] Call in your code:
  ```gdscript
  cloud_auth.get_leaderboard(10)
  ```
- [ ] Check callback receives data
- [ ] Display top users

## Phase 5: Update Your Game (20 min) 🎯

### For Study Scenes:
- [ ] Add CloudAuthSystem reference
- [ ] After study session completes:
  ```gdscript
  cloud_auth.update_user_stats(points_earned, 1)
  ```
- [ ] Connect to signal:
  ```gdscript
  cloud_auth.stats_updated.connect(_on_stats_synced)
  ```

### For Leaderboard UI:
- [ ] Add CloudAuthSystem reference
- [ ] On scene load:
  ```gdscript
  cloud_auth.get_leaderboard(10)
  cloud_auth.leaderboard_loaded.connect(_on_leaderboard_ready)
  ```
- [ ] Display data in UI

### For User Profile:
- [ ] Add CloudAuthSystem reference
- [ ] Get current user:
  ```gdscript
  cloud_auth.get_current_user()
  cloud_auth.user_loaded.connect(_on_profile_loaded)
  ```

## Phase 6: Verification ✔️

- [ ] Backend running? 
  - [ ] Check terminal shows no errors
- [ ] Godot connects?
  - [ ] Check console logs
  - [ ] Look for "📡 Request sent to: http://..."
- [ ] Database created?
  - [ ] File exists: `learningClassRoomBackend-Go/classroom.db`
  - [ ] Has users: `sqlite3 classroom.db "SELECT COUNT(*) FROM users;"`
- [ ] Tokens working?
  - [ ] See "Token: eyJh..." in console
  - [ ] Token not empty string

## Phase 7: Troubleshooting 🔧

If something doesn't work:

### Connection Refused
```bash
# 1. Backend not running?
cd learningClassRoomBackend-Go
go run cmd/server/main.go

# 2. Wrong port?
curl http://localhost:8080/api/v1/leaderboard

# 3. Port in use?
netstat -ano | findstr :8080
# Kill it or change port in .env
```

### CORS Errors
```bash
# In backend .env file
CORS_ALLOWED_ORIGINS=*
# Then restart backend
```

### Database Errors
```bash
# Clear and recreate
rm classroom.db
go run cmd/server/main.go
```

### JSON Parse Errors
- [ ] Check backend is running
- [ ] Check network tab in browser DevTools
- [ ] Check actual API response format
- [ ] Enable verbose logging in CloudAuthSystem

## Phase 8: Optimization (Optional) ⚡

Once everything works:

- [ ] Cache leaderboard (don't reload every frame)
- [ ] Batch stats updates (once per session)
- [ ] Store token locally for auto-login
- [ ] Add loading indicators while waiting
- [ ] Show error messages to user
- [ ] Log important events

## Phase 9: Production Prep 🚀

Before releasing:

- [ ] Change JWT_SECRET in `.env` to random 32+ char string
- [ ] Switch from HTTP to HTTPS
- [ ] Update CORS_ALLOWED_ORIGINS with real domain
- [ ] Test with PostgreSQL database (upgrade from SQLite)
- [ ] Add rate limiting for auth endpoints
- [ ] Setup monitoring and logging
- [ ] Regular security audits
- [ ] Keep dependencies updated

## Reference Checklist

### Key Files Created
- [ ] `res://core/CloudAuthSystem.gd` - Main integration class
- [ ] `CloudAuthLoginScreen.gd` - Example login screen
- [ ] `BACKEND_INTEGRATION_GUIDE.md` - Full integration guide
- [ ] `CLOUD_AUTH_QUICK_REFERENCE.md` - Method reference
- [ ] `BACKEND_SETUP_COMPLETE.md` - Overview
- [ ] `PROJECT_STRUCTURE.md` - File organization

### Backend Files
- [ ] `learningClassRoomBackend-Go/cmd/server/main.go` - Server entry
- [ ] `learningClassRoomBackend-Go/.env` - Configuration
- [ ] `learningClassRoomBackend-Go/classroom.db` - Auto-created database

### API Endpoints Available
- [ ] POST `/auth/register` - Create account
- [ ] POST `/auth/login` - Get token
- [ ] GET `/auth/verify` - Check token
- [ ] GET `/users/me` - Get current user
- [ ] GET `/users/{id}` - Get public profile
- [ ] POST `/users/{id}/stats` - Update stats
- [ ] GET `/leaderboard` - Get top players

## Quick Command Reference

```bash
# Start backend
cd learningClassRoomBackend-Go
go run cmd/server/main.go

# Check database
sqlite3 classroom.db "SELECT * FROM users;"

# Test API
curl http://localhost:8080/api/v1/leaderboard

# Clear database
rm classroom.db

# Run tests
go test ./...
```

## Success Indicators ✅

You know it's working when:

1. ✅ Backend starts without errors
2. ✅ Database file is created
3. ✅ Browser can fetch leaderboard
4. ✅ Godot can register new user
5. ✅ Godot can login successfully
6. ✅ Token shows in console
7. ✅ Stats update successfully
8. ✅ Leaderboard displays correctly
9. ✅ Database has user data
10. ✅ Game redirects after login

## Common Mistakes to Avoid ❌

- ❌ Not starting backend server
- ❌ Copying CloudAuthSystem code instead of using as-is
- ❌ Forgetting to add CloudAuthSystem to scene
- ❌ Not connecting signals properly
- ❌ Wrong HTTP method (POST vs GET)
- ❌ Missing authorization header
- ❌ Not parsing JSON response
- ❌ Hardcoding backend URL in multiple places
- ❌ Not handling auth_failed signal
- ❌ Storing token in plain text

## Next Steps After Setup

1. ✅ Customize CloudAuthLoginScreen for your UI
2. ✅ Update all game scenes to use cloud auth
3. ✅ Add profile pictures/user data
4. ✅ Implement friends system
5. ✅ Add chat persistence
6. ✅ Create admin dashboard
7. ✅ Email verification
8. ✅ Password reset flow
9. ✅ Payment system
10. ✅ Mobile app sync

---

## Need Help?

**Documentation:**
- `BACKEND_INTEGRATION_GUIDE.md` - Detailed examples
- `CLOUD_AUTH_QUICK_REFERENCE.md` - Method signatures
- `PROJECT_STRUCTURE.md` - File organization

**Common Issues:**
- See "Troubleshooting" section above
- Check backend logs: `go run cmd/server/main.go`
- Check Godot console output
- Review network tab in browser DevTools

**Status:**
- [x] Backend created and ready
- [x] CloudAuthSystem implemented
- [x] Documentation complete
- [ ] Your game integrated (do this!)
- [ ] Testing completed
- [ ] Deployed to production

---

## Estimated Timeline

| Phase | Time | Status |
|-------|------|--------|
| Review | 5 min | ⏳ Do this |
| Backend Setup | 10 min | ⏳ Do this |
| Godot Setup | 15 min | ⏳ Do this |
| Test Integration | 10 min | ⏳ Do this |
| Update Game | 20 min | ⏳ Do this |
| Verification | 10 min | ⏳ Do this |
| **Total** | **70 min** | |

**You can have a working cloud-integrated game in under 2 hours!** 🚀

---

**Start with Phase 1 and work through systematically. You've got this!** 💪
