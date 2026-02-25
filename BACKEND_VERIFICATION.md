# ✅ Backend Verification Checklist

Quick verification that your backend can handle registration and login.

---

## 🚀 Quick Start (5 Minutes)

### Step 1: Make sure backend is running

```powershell
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
go run cmd/server/main.go
```

**You should see:**
```
✅ Connected to database
✅ Starting server on 0.0.0.0:8080
🎯 API available at http://localhost:8080/api
```

### Step 2: Run the test script

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\test-backend.ps1
```

**You should see:**
```
✅ Backend is running
✅ User registered successfully!
✅ Login successful!
✅ Token is valid!
✅ User profile fetched!
✅ Statistics updated!
✅ Leaderboard fetched!
═══════════════════════════════════════════════════════════
        ✅ ALL TESTS PASSED SUCCESSFULLY!
═══════════════════════════════════════════════════════════
```

If everything shows ✅ → **Your backend is working!** 🎉

---

## 📋 Manual Verification (If script doesn't work)

### Test 1: Backend is Running

```powershell
# Simple test - try to fetch leaderboard
curl http://localhost:8080/api/v1/leaderboard
```

**Should return:** JSON data
**If failed:** Backend not running

### Test 2: Can Register User

```powershell
$body = @{
    username = "testuser123"
    password = "password123"
    email = "test@example.com"
} | ConvertTo-Json

curl -X POST http://localhost:8080/api/v1/auth/register `
  -H "Content-Type: application/json" `
  -d $body
```

**Should return:** 
```json
{
  "status": "success",
  "message": "User registered successfully"
}
```

### Test 3: Can Login User

```powershell
$body = @{
    username = "testuser123"
    password = "password123"
} | ConvertTo-Json

curl -X POST http://localhost:8080/api/v1/auth/login `
  -H "Content-Type: application/json" `
  -d $body
```

**Should return:**
```json
{
  "status": "success",
  "message": "Login successful",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

---

## ✅ Verification Checklist

Run through these checks:

- [ ] **Backend starts**
  ```powershell
  cd learningClassRoomBackend-Go
  go run cmd/server/main.go
  # Wait for: ✅ Starting server on 0.0.0.0:8080
  ```

- [ ] **Backend responds to requests**
  ```powershell
  curl http://localhost:8080/api/v1/leaderboard
  # Should return JSON, not error
  ```

- [ ] **Registration works**
  ```powershell
  # Create test user - see Test 2 above
  # Should return status: "success"
  ```

- [ ] **Login works**
  ```powershell
  # Login with created user - see Test 3 above
  # Should return token in response
  ```

- [ ] **Token is valid**
  ```powershell
  # Use token from login response
  $token = "YOUR_TOKEN_HERE"
  curl -H "Authorization: Bearer $token" `
    http://localhost:8080/api/v1/auth/verify
  # Should return status: "success"
  ```

- [ ] **Data persists in database**
  ```powershell
  cd learningClassRoomBackend-Go
  sqlite3 classroom.db "SELECT username FROM users LIMIT 1;"
  # Should show your test user
  ```

---

## 🎯 What Each Endpoint Does

### Registration Endpoint
**Path:** `POST /api/v1/auth/register`
**Purpose:** Create new user account
**Expects:** username, password, email
**Returns:** User ID, username, email
**Success Code:** 201
**Error Codes:** USER_EXISTS, VALIDATION_ERROR

### Login Endpoint  
**Path:** `POST /api/v1/auth/login`
**Purpose:** Authenticate user and get JWT token
**Expects:** username, password
**Returns:** JWT token, user data (id, username, points, sessions)
**Success Code:** 200
**Error Codes:** INVALID_CREDENTIALS, USER_NOT_FOUND

### Verify Token Endpoint
**Path:** `GET /api/v1/auth/verify`
**Purpose:** Check if JWT token is still valid
**Requires:** Bearer token in Authorization header
**Returns:** user_id, username, token expiry time
**Success Code:** 200
**Error Codes:** INVALID_TOKEN

---

## 🔍 Debugging

### If registration fails:

1. Check error message
   ```
   "error_code": "USER_EXISTS" 
   → User already registered, use different username
   
   "error_code": "VALIDATION_ERROR"
   → Invalid input (username too short, etc.)
   ```

2. Check backend logs for details
3. Try with different username

### If login fails:

1. Check error message
   ```
   "error_code": "INVALID_CREDENTIALS"
   → Wrong username or password
   
   "error_code": "USER_NOT_FOUND"
   → User doesn't exist, register first
   ```

2. Verify user exists in database:
   ```powershell
   sqlite3 learningClassRoomBackend-Go/classroom.db
   SELECT username FROM users;
   ```

### If token is rejected:

1. Check Authorization header format:
   ```
   Correct:   Authorization: Bearer eyJh...
   Wrong:     Authorization: eyJh...
   Wrong:     Bearer: eyJh...
   ```

2. Check if token is expired
3. Try logging in again to get new token

---

## 📊 Database Check

Verify data is being saved:

```powershell
# Open database
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
sqlite3 classroom.db

# Inside SQLite:
.tables                          # List all tables
SELECT COUNT(*) FROM users;      # How many users
SELECT * FROM users;             # All user data
SELECT username, points FROM users;  # Just username and points

# Exit
.exit
```

---

## 🔧 Troubleshooting Guide

### Problem: "Connection refused"

**Cause:** Backend not running

**Solution:**
```powershell
cd learningClassRoomBackend-Go
go run cmd/server/main.go
```

### Problem: "Port 8080 already in use"

**Cause:** Another process using port 8080

**Solution:**
```powershell
# Find process using port 8080
netstat -ano | findstr :8080

# Kill it (replace PID with actual number)
taskkill /PID <PID> /F

# Or change port in .env
SERVER_PORT=8081
```

### Problem: "User already exists"

**Cause:** Username was already registered

**Solution:**
```powershell
# Option 1: Use different username
$username = "testuser_$(Get-Random)"

# Option 2: Clear database
rm classroom.db
# Restart backend: go run cmd/server/main.go
```

### Problem: "Invalid credentials"

**Cause:** Wrong password or user doesn't exist

**Solution:**
1. Check username exists: `sqlite3 classroom.db "SELECT username FROM users;"`
2. Check password is exactly as registered (case-sensitive)
3. Re-register with new password if needed

---

## ✨ Success Indicators

Your backend is working correctly if:

✅ Backend starts without errors
✅ You can register a new user
✅ Registration returns status: "success"
✅ You can login with registered credentials
✅ Login returns a valid JWT token
✅ Token starts with "eyJh"
✅ Token verification succeeds
✅ User data appears in database
✅ All error codes are properly returned
✅ Test script shows all tests passed

---

## 🎯 Next Steps

**After verifying backend works:**

1. ✅ Backend verified ← You are here
2. 📖 Read BACKEND_INTEGRATION_GUIDE.md
3. 🎮 Update your LoginScreen.gd
4. 🔗 Integrate CloudAuthSystem in your game
5. 🧪 Test register/login in Godot
6. 🚀 Deploy when ready

---

## 📞 Quick Commands

```powershell
# Start backend
cd learningClassRoomBackend-Go
go run cmd/server/main.go

# Run test script
cd learning_classroom
.\test-backend.ps1

# Check database
sqlite3 learningClassRoomBackend-Go/classroom.db "SELECT * FROM users;"

# Clear database
rm learningClassRoomBackend-Go/classroom.db

# Test specific endpoint
curl -X POST http://localhost:8080/api/v1/auth/login `
  -H "Content-Type: application/json" `
  -d '{"username":"testuser","password":"password123"}'
```

---

## 📋 Test Report

Copy this template to document your verification:

```
BACKEND VERIFICATION REPORT
Date: [Today's date]
Time: [Time]
Tester: [Your name]

RESULTS:
[ ] Backend starts successfully
[ ] Registration endpoint works
[ ] Login endpoint works
[ ] Token is generated
[ ] Token verification works
[ ] Database stores data
[ ] All tests passed

NOTES:
[Any issues or observations]

CONCLUSION:
[ ] PASS - Backend is ready for Godot integration
[ ] FAIL - See notes above for issues
```

---

**Your backend is ready to test! Run the test script now.** 🚀
