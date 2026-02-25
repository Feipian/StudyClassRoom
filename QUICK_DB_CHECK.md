# ✅ Database Check - Easy Methods

You don't need SQLite3 installed! Here are the simplest ways to check your database:

---

## 🚀 Method 1: Easiest (Recommended)

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\check-database.ps1
```

**Output:**
```
Total Users: 3

Rank #1: testuser_5960
  Points:   0
  Sessions: 0

Rank #2: testuser1
  Points:   0
  Sessions: 0

Rank #3: testuser_2762
  Points:   0
  Sessions: 0
```

---

## 📡 Method 2: Using REST API

```powershell
# View all users
Invoke-WebRequest -Uri "http://localhost:8080/api/leaderboard" `
  -Method Get -UseBasicParsing | ConvertFrom-Json | ConvertTo-Json
```

---

## 🗂️ Method 3: Direct SQLite (if installed)

```powershell
sqlite3 c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db "SELECT id, username, email, points, sessions FROM users;"
```

**If you get "sqlite3 is not recognized":**
- Don't worry! Use Method 1 instead
- Or install SQLite from: https://www.sqlite.org/download.html

---

## 📊 Current Database

**Location:** `c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db`

**Tables:**
- `users` - All user accounts with their data

**Columns in users table:**
- `id` - Unique user ID
- `username` - Login name
- `email` - Email address
- `points` - User's score/points
- `sessions` - Number of study sessions
- `created_at` - Account creation date
- `password_hash` - Hashed password (bcrypt)

---

## 🎯 What to Do

**Just use this command:**
```powershell
.\check-database.ps1
```

That's it! No installation needed. ✅
