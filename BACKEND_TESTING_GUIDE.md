# 🧪 Backend Testing Guide - Register & Login

Complete guide to test your Go backend authentication system.

---

## 🚀 Quick Test (2 Minutes)

### Method 1: Browser Test
```
1. Open browser
2. Visit: http://localhost:8080/api/v1/leaderboard
3. Should see JSON response with leaderboard data
✅ If you see data → Backend is running
```

### Method 2: PowerShell Test
```powershell
# Test if backend is responding
curl http://localhost:8080/api/v1/leaderboard

# Should return JSON data
```

---

## 🔬 Full Testing Suite

### Test 1: Check Backend is Running

```powershell
# Check if server is listening on port 8080
netstat -ano | findstr :8080
```

Expected output:
```
TCP    0.0.0.0:8080    0.0.0.0:0    LISTENING    12345
```

If nothing shows → Backend is NOT running
If you see output → Backend IS running ✅

---

### Test 2: Test Registration Endpoint

**Using cURL (PowerShell):**

```powershell
# Register a new user
$body = @{
    username = "testuser1"
    password = "password123"
    email = "test@example.com"
} | ConvertTo-Json

curl -X POST http://localhost:8080/api/v1/auth/register `
  -Headers @{"Content-Type"="application/json"} `
  -Body $body
```

**Expected Response (201 Created):**
```json
{
  "status": "success",
  "message": "User registered successfully",
  "data": {
    "id": "some-uuid",
    "username": "testuser1",
    "email": "test@example.com",
    "created_at": "2025-02-26T10:30:00Z"
  }
}
```

**Possible Errors:**
- `"error_code": "USER_EXISTS"` → User already registered
- `"error_code": "VALIDATION_ERROR"` → Invalid input
- Connection refused → Backend not running

---

### Test 3: Test Login Endpoint

**Using cURL (PowerShell):**

```powershell
# Login with registered credentials
$body = @{
    username = "testuser1"
    password = "password123"
} | ConvertTo-Json

curl -X POST http://localhost:8080/api/v1/auth/login `
  -Headers @{"Content-Type"="application/json"} `
  -Body $body
```

**Expected Response (200 OK):**
```json
{
  "status": "success",
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": "some-uuid",
      "username": "testuser1",
      "email": "test@example.com",
      "points": 0,
      "sessions": 0
    }
  }
}
```

**Copy the token from response for next tests!**

---

### Test 4: Test Token Verification

**Using cURL (PowerShell):**

```powershell
# Verify the token you got from login
$token = "YOUR_TOKEN_HERE"  # Replace with actual token

curl -X GET http://localhost:8080/api/v1/auth/verify `
  -Headers @{"Authorization"="Bearer $token"}
```

**Expected Response (200 OK):**
```json
{
  "status": "success",
  "message": "Token is valid",
  "data": {
    "user_id": "some-uuid",
    "username": "testuser1",
    "exp": 1698765432
  }
}
```

---

### Test 5: Get Current User Profile

**Using cURL (PowerShell):**

```powershell
# Get profile of logged-in user
$token = "YOUR_TOKEN_HERE"  # Replace with actual token

curl -X GET http://localhost:8080/api/v1/users/me `
  -Headers @{"Authorization"="Bearer $token"}
```

**Expected Response (200 OK):**
```json
{
  "status": "success",
  "data": {
    "id": "some-uuid",
    "username": "testuser1",
    "email": "test@example.com",
    "points": 0,
    "sessions": 0,
    "study_streak": 0,
    "created_at": "2025-02-26T10:30:00Z"
  }
}
```

---

### Test 6: Update User Statistics

**Using cURL (PowerShell):**

```powershell
# Update stats after a study session
$token = "YOUR_TOKEN_HERE"  # Replace with actual token
$userId = "SOME_UUID"        # Replace with actual user ID from login response

$body = @{
    points = 100
    sessions = 1
    study_streak = 1
} | ConvertTo-Json

curl -X POST http://localhost:8080/api/v1/users/$userId/stats `
  -Headers @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
  } `
  -Body $body
```

**Expected Response (200 OK):**
```json
{
  "status": "success",
  "message": "Stats updated successfully",
  "data": {
    "id": "some-uuid",
    "username": "testuser1",
    "points": 100,
    "sessions": 1,
    "study_streak": 1
  }
}
```

---

### Test 7: Get Leaderboard

**Using cURL (PowerShell):**

```powershell
# Get top 10 players
curl -X GET http://localhost:8080/api/v1/leaderboard?limit=10&offset=0
```

**Expected Response (200 OK):**
```json
{
  "status": "success",
  "data": [
    {
      "rank": 1,
      "username": "testuser1",
      "points": 100,
      "sessions": 1,
      "study_streak": 1
    }
  ]
}
```

---

## 📋 Complete Test Sequence (Automated)

Save this as `test-backend.ps1`:

```powershell
# ============ BACKEND TESTING SCRIPT ============

$BACKEND_URL = "http://localhost:8080/api/v1"

# Test data
$username = "testuser_$(Get-Random -Minimum 1000 -Maximum 9999)"
$password = "password123"
$email = "$username@test.com"

Write-Host "🧪 Backend Testing Script" -ForegroundColor Green
Write-Host "=========================" -ForegroundColor Green
Write-Host ""

# Test 1: Check backend is running
Write-Host "Test 1: Checking if backend is running..." -ForegroundColor Yellow
try {
    $response = curl -s http://localhost:8080/api/v1/leaderboard
    Write-Host "✅ Backend is running!" -ForegroundColor Green
} catch {
    Write-Host "❌ Backend is NOT running!" -ForegroundColor Red
    Write-Host "Start it with: go run cmd/server/main.go" -ForegroundColor Yellow
    exit 1
}

# Test 2: Register user
Write-Host ""
Write-Host "Test 2: Registering user: $username" -ForegroundColor Yellow
$body = @{
    username = $username
    password = $password
    email = $email
} | ConvertTo-Json

$registerResponse = curl -s -X POST "$BACKEND_URL/auth/register" `
  -Headers @{"Content-Type"="application/json"} `
  -Body $body

$registerData = $registerResponse | ConvertFrom-Json
if ($registerData.status -eq "success") {
    Write-Host "✅ Registration successful!" -ForegroundColor Green
    $userId = $registerData.data.id
    Write-Host "   Username: $username" -ForegroundColor Gray
    Write-Host "   User ID: $userId" -ForegroundColor Gray
} else {
    Write-Host "❌ Registration failed!" -ForegroundColor Red
    Write-Host "   Error: $($registerData.message)" -ForegroundColor Yellow
    exit 1
}

# Test 3: Login
Write-Host ""
Write-Host "Test 3: Logging in..." -ForegroundColor Yellow
$loginBody = @{
    username = $username
    password = $password
} | ConvertTo-Json

$loginResponse = curl -s -X POST "$BACKEND_URL/auth/login" `
  -Headers @{"Content-Type"="application/json"} `
  -Body $loginBody

$loginData = $loginResponse | ConvertFrom-Json
if ($loginData.status -eq "success") {
    Write-Host "✅ Login successful!" -ForegroundColor Green
    $token = $loginData.data.token
    Write-Host "   Token (first 20 chars): $($token.Substring(0,20))..." -ForegroundColor Gray
} else {
    Write-Host "❌ Login failed!" -ForegroundColor Red
    Write-Host "   Error: $($loginData.message)" -ForegroundColor Yellow
    exit 1
}

# Test 4: Verify token
Write-Host ""
Write-Host "Test 4: Verifying token..." -ForegroundColor Yellow
$verifyResponse = curl -s -X GET "$BACKEND_URL/auth/verify" `
  -Headers @{"Authorization"="Bearer $token"}

$verifyData = $verifyResponse | ConvertFrom-Json
if ($verifyData.status -eq "success") {
    Write-Host "✅ Token is valid!" -ForegroundColor Green
} else {
    Write-Host "❌ Token verification failed!" -ForegroundColor Red
    exit 1
}

# Test 5: Get current user
Write-Host ""
Write-Host "Test 5: Getting user profile..." -ForegroundColor Yellow
$userResponse = curl -s -X GET "$BACKEND_URL/users/me" `
  -Headers @{"Authorization"="Bearer $token"}

$userData = $userResponse | ConvertFrom-Json
if ($userData.status -eq "success") {
    Write-Host "✅ Got user profile!" -ForegroundColor Green
    Write-Host "   Username: $($userData.data.username)" -ForegroundColor Gray
    Write-Host "   Points: $($userData.data.points)" -ForegroundColor Gray
} else {
    Write-Host "❌ Failed to get user profile!" -ForegroundColor Red
    exit 1
}

# Test 6: Update stats
Write-Host ""
Write-Host "Test 6: Updating user statistics..." -ForegroundColor Yellow
$statsBody = @{
    points = 100
    sessions = 1
    study_streak = 1
} | ConvertTo-Json

$statsResponse = curl -s -X POST "$BACKEND_URL/users/$userId/stats" `
  -Headers @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
  } `
  -Body $statsBody

$statsData = $statsResponse | ConvertFrom-Json
if ($statsData.status -eq "success") {
    Write-Host "✅ Stats updated!" -ForegroundColor Green
    Write-Host "   New Points: $($statsData.data.points)" -ForegroundColor Gray
    Write-Host "   New Sessions: $($statsData.data.sessions)" -ForegroundColor Gray
} else {
    Write-Host "❌ Failed to update stats!" -ForegroundColor Red
    exit 1
}

# Test 7: Get leaderboard
Write-Host ""
Write-Host "Test 7: Fetching leaderboard..." -ForegroundColor Yellow
$leaderboardResponse = curl -s -X GET "$BACKEND_URL/leaderboard?limit=10"

$leaderboardData = $leaderboardResponse | ConvertFrom-Json
if ($leaderboardData.status -eq "success") {
    Write-Host "✅ Leaderboard fetched!" -ForegroundColor Green
    Write-Host "   Users in leaderboard: $($leaderboardData.data.Count)" -ForegroundColor Gray
    if ($leaderboardData.data.Count -gt 0) {
        Write-Host "   Top user: $($leaderboardData.data[0].username) ($($leaderboardData.data[0].points) pts)" -ForegroundColor Gray
    }
} else {
    Write-Host "❌ Failed to fetch leaderboard!" -ForegroundColor Red
    exit 1
}

# Summary
Write-Host ""
Write-Host "=========================" -ForegroundColor Green
Write-Host "✅ ALL TESTS PASSED!" -ForegroundColor Green
Write-Host "=========================" -ForegroundColor Green
Write-Host ""
Write-Host "Your backend is working correctly!" -ForegroundColor Green
Write-Host "You can now integrate it with Godot." -ForegroundColor Green
```

**Run the test:**
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\test-backend.ps1
```

---

## 🗄️ Verify Database

After testing, verify data was saved:

```powershell
# Open SQLite database
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
sqlite3 classroom.db

# List all users
SELECT username, email, points, sessions FROM users;

# Exit SQLite
.exit
```

---

## 📊 Backend Logs

While testing, watch the backend logs:

```
✅ Connected to database
✅ Starting server on 0.0.0.0:8080
🎯 API available at http://localhost:8080/api

[Request] POST /auth/register
[Response] 201 Created
[User] testuser1 registered successfully

[Request] POST /auth/login
[Response] 200 OK
[User] testuser1 logged in with token: eyJh...

[Request] GET /users/me
[Response] 200 OK
[Verified] Token is valid

[Request] POST /users/{id}/stats
[Response] 200 OK
[Updated] User stats saved
```

---

## ❌ Common Issues & Solutions

### Issue: Connection Refused
```
Error: Unable to connect to http://localhost:8080
```
**Solution:**
1. Check backend is running: `go run cmd/server/main.go`
2. Check port 8080 is free: `netstat -ano | findstr :8080`
3. Change port in `.env` if needed

### Issue: 401 Unauthorized
```
"error_code": "UNAUTHORIZED"
```
**Solution:**
1. Token might be expired → Re-login
2. Token format wrong → Must be: `Authorization: Bearer <token>`
3. Header missing → Include Authorization header

### Issue: User Already Exists
```
"error_code": "USER_EXISTS"
```
**Solution:**
1. Use different username: `testuser_$(date +%s)`
2. Clear database: `rm classroom.db`
3. Restart backend

### Issue: Invalid Password
```
"error_code": "INVALID_CREDENTIALS"
```
**Solution:**
1. Check password matches registration
2. Passwords are case-sensitive
3. No spaces before/after

---

## ✅ Success Checklist

After all tests pass:

```
✅ Backend starts without errors
✅ Register endpoint returns 201
✅ User data saved to database
✅ Login endpoint returns 200
✅ Token is generated correctly
✅ Token verification works
✅ Get user profile works
✅ Update stats works
✅ Leaderboard endpoint works
✅ Data persists in database
```

---

## 📈 Performance Test

Test backend under load:

```powershell
# Register 10 users quickly
for ($i = 1; $i -le 10; $i++) {
    $username = "testuser_$i"
    $body = @{
        username = $username
        password = "password123"
        email = "$username@test.com"
    } | ConvertTo-Json
    
    curl -s -X POST http://localhost:8080/api/v1/auth/register `
      -Headers @{"Content-Type"="application/json"} `
      -Body $body | Out-Null
    
    Write-Host "Registered: $username"
}

# Check leaderboard
curl http://localhost:8080/api/v1/leaderboard
```

---

## 🔒 Security Test

Verify security is working:

```powershell
# Try invalid token
curl -X GET http://localhost:8080/api/v1/users/me `
  -Headers @{"Authorization"="Bearer invalid_token"}

# Should return 401 Unauthorized

# Try SQL injection
$badBody = @{
    username = "test' OR '1'='1"
    password = "anything"
} | ConvertTo-Json

curl -X POST http://localhost:8080/api/v1/auth/login `
  -Headers @{"Content-Type"="application/json"} `
  -Body $badBody

# Should return validation error, not execute injection
```

---

## 📋 Test Report Template

Use this to document your testing:

```
BACKEND TEST REPORT
Date: [Date]
Backend Version: [Version]

Tester: [Your Name]
Environment: Windows PowerShell

REGISTRATION TESTS:
- [ ] Valid registration (new user)
- [ ] Duplicate username error
- [ ] Missing email handling
- [ ] Invalid password handling

LOGIN TESTS:
- [ ] Valid login with correct credentials
- [ ] Invalid username error
- [ ] Invalid password error
- [ ] Token generation
- [ ] Token format validation

AUTHENTICATION TESTS:
- [ ] Token verification
- [ ] Expired token handling
- [ ] Invalid token error
- [ ] Missing authorization header

USER PROFILE TESTS:
- [ ] Get current user profile
- [ ] Get public profile by ID
- [ ] Update user profile
- [ ] Profile persistence

STATISTICS TESTS:
- [ ] Update user points
- [ ] Update sessions
- [ ] Update study streak
- [ ] Stats persistence

LEADERBOARD TESTS:
- [ ] Fetch leaderboard
- [ ] Pagination works
- [ ] Sorting by points
- [ ] Correct rankings

OVERALL RESULT: [ ] PASS [ ] FAIL

Notes:
[Your notes here]
```

---

## 🚀 Next Steps After Testing

If all tests pass ✅:
1. Your backend is ready for Godot integration
2. Start updating your game code
3. Use CloudAuthSystem class
4. Test register/login in Godot
5. Deploy to production

If any tests fail ❌:
1. Check error messages carefully
2. Review backend logs
3. Check database state
4. Restart backend and retry
5. Contact support if needed

---

## 📞 Quick Command Reference

```powershell
# Start backend
cd learningClassRoomBackend-Go
go run cmd/server/main.go

# Test leaderboard (simple test)
curl http://localhost:8080/api/v1/leaderboard

# Run full test script
.\test-backend.ps1

# Check database
sqlite3 learningClassRoomBackend-Go/classroom.db "SELECT * FROM users;"

# Clear database
rm learningClassRoomBackend-Go/classroom.db

# Check port usage
netstat -ano | findstr :8080

# Restart backend (stop and start)
# Ctrl+C in terminal, then: go run cmd/server/main.go
```

---

**Your backend is ready to be tested! Follow the tests above to verify it works.** 🚀
