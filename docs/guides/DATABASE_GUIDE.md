# 🗄️ Database Query Guide

How to check and inspect your backend database.

---

## 🚀 Quick Check

Run this command to see all users in the database:

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\check-database.ps1
```

**Output shows:**
- Total number of users
- Each user's rank, username, points, and sessions

---

## 📊 Current Database Status

The test created **3 users**:

| Rank | Username | Points | Sessions |
|------|----------|--------|----------|
| 1 | testuser_5960 | 0 | 0 |
| 2 | testuser1 | 0 | 0 |
| 3 | testuser_2762 | 0 | 0 |

---

## 🔍 API Endpoints to Query Database

### 1. View All Users (Leaderboard)
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/api/leaderboard" `
  -Method Get -UseBasicParsing | ConvertFrom-Json
```

**Response:**
```json
{
  "count": 3,
  "leaderboard": [
    {
      "rank": 1,
      "username": "testuser_5960",
      "points": 0,
      "sessions": 0
    },
    ...
  ]
}
```

### 2. Get Specific User Details
```powershell
$userId = "c314cd8b-07bf-44b6-becf-99d1ced4ff63"
Invoke-WebRequest -Uri "http://localhost:8080/api/users/$userId" `
  -Method Get -UseBasicParsing | ConvertFrom-Json
```

**Response:**
```json
{
  "id": "c314cd8b-07bf-44b6-becf-99d1ced4ff63",
  "username": "testuser_2762",
  "email": "testuser_9410@test.com",
  "points": 0,
  "sessions": 0,
  "created_at": "2026-02-26T07:29:30Z"
}
```

### 3. Register New User (Create Database Entry)
```powershell
$body = @{
  username = "newuser"
  password = "SecurePass123!"
  email = "newuser@example.com"
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:8080/api/auth/register" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body `
  -UseBasicParsing | ConvertFrom-Json
```

---

## 📁 Database File Location

**Path:** `c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db`

This is a SQLite database file. The database contains:

### Table: users
Stores all user accounts

| Column | Type | Purpose |
|--------|------|---------|
| id | UUID | Unique user identifier |
| username | TEXT | User's login name (unique) |
| email | TEXT | User's email address (unique) |
| password_hash | TEXT | Hashed password (bcrypt) |
| points | INTEGER | User's current points/score |
| sessions | INTEGER | Number of study sessions |
| created_at | TIMESTAMP | Account creation time |
| updated_at | TIMESTAMP | Last update time |

---

## 🛠️ Manual Database Inspection

### WITHOUT SQLite3 Installed (Recommended)
Use the PowerShell script - no installation needed:

```powershell
# View all users
.\check-database.ps1

# Or use the direct query tool
.\query-db.ps1
```

### WITH SQLite3 Installed (Optional)
If you have SQLite installed, you can query directly:

```powershell
# List all tables
sqlite3 c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db ".tables"

# View all users
sqlite3 c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db "SELECT id, username, email, points, sessions FROM users;"

# View specific user
sqlite3 c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db "SELECT * FROM users WHERE username='testuser_5960';"

# Count total users
sqlite3 c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db "SELECT COUNT(*) FROM users;"
```

**Note:** If you get "sqlite3 is not recognized", install from https://www.sqlite.org/download.html

---

## 🔄 Modify Database via API

### Update User Statistics
```powershell
$userId = "c314cd8b-07bf-44b6-becf-99d1ced4ff63"
$token = "eyJhbGciOiJIUzI1NiIs..."  # JWT token from login

$body = @{
  points = 150
  sessions = 5
  streak = 3
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:8080/api/users/$userId/stats" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body `
  -Headers @{ Authorization = "Bearer $token" } `
  -UseBasicParsing | ConvertFrom-Json
```

---

## 🔐 Security Notes

- **Passwords are hashed** using bcrypt before storage
- **Never stored in plaintext** in the database
- **JWT tokens** are generated during login (not stored in database)
- **Database file** should be backed up regularly

---

## 🧹 Reset Database

To clear all data and start fresh:

```powershell
# Stop the backend server first
# Then delete the database file:
Remove-Item c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db

# Restart the backend - it will create a new database:
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
go run cmd/server/main.go
```

---

## 📊 Example: Complete Database Workflow

### Step 1: Register User
```powershell
$body = @{
  username = "alice"
  password = "Alice123!"
  email = "alice@example.com"
} | ConvertTo-Json

$reg = Invoke-WebRequest -Uri "http://localhost:8080/api/auth/register" `
  -Method Post -ContentType "application/json" -Body $body -UseBasicParsing | 
  ConvertFrom-Json

$userId = $reg.user.id
```

### Step 2: Login to Get Token
```powershell
$body = @{
  username = "alice"
  password = "Alice123!"
} | ConvertTo-Json

$login = Invoke-WebRequest -Uri "http://localhost:8080/api/auth/login" `
  -Method Post -ContentType "application/json" -Body $body -UseBasicParsing | 
  ConvertFrom-Json

$token = $login.token
```

### Step 3: Update Statistics
```powershell
$body = @{
  points = 500
  sessions = 10
} | ConvertTo-Json

Invoke-WebRequest -Uri "http://localhost:8080/api/users/$userId/stats" `
  -Method Post `
  -ContentType "application/json" `
  -Body $body `
  -Headers @{ Authorization = "Bearer $token" } `
  -UseBasicParsing | ConvertFrom-Json
```

### Step 4: Check Leaderboard
```powershell
Invoke-WebRequest -Uri "http://localhost:8080/api/leaderboard" `
  -Method Get -UseBasicParsing | ConvertFrom-Json
```

---

## 🆘 Troubleshooting

**Q: "Cannot connect to backend"**
- Make sure backend is running: `go run cmd/server/main.go`
- Check port 8080 is available

**Q: "Database file not found"**
- Path: `c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db`
- Start backend once to create the file

**Q: "User not found" when querying**
- Check the exact user ID from leaderboard first
- IDs are UUIDs, not integers

**Q: Want to inspect raw database**
- Install SQLite: Download from https://www.sqlite.org/download.html
- Or use: `.\check-database.ps1` script

---

## 📝 Quick Commands Reference

```powershell
# View all users
.\check-database.ps1

# Test backend and database together
.\test-backend.ps1

# Manual: Get leaderboard
curl http://localhost:8080/api/leaderboard

# Manual: Get specific user (replace ID)
curl http://localhost:8080/api/users/{user-id}
```

---

## ✅ Database Health Check

Your database is healthy if:
- ✅ Users can register (POST /api/auth/register returns 201)
- ✅ Users can login (POST /api/auth/login returns 200 + token)
- ✅ User data persists (GET /api/leaderboard shows registered users)
- ✅ Statistics can be updated (POST /api/users/{id}/stats returns 200)
- ✅ No error logs in backend console

---

**Need more info?** Check `BACKEND_INTEGRATION_GUIDE.md` for advanced topics.
