# 🚀 QUICK TEST COMMANDS

Run these commands to test your backend registration and login.

---

## ⚡ 30-SECOND TEST

**In PowerShell, run:**

```powershell
# Test 1: Is backend running?
curl http://localhost:8080/api/v1/leaderboard

# If you see JSON → Backend works ✅
# If error → Start: go run cmd/server/main.go
```

---

## 📝 REGISTER & LOGIN TEST (2 Minutes)

**Step 1: Register a user**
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

**Expected response:**
```json
{"status":"success","message":"User registered successfully"}
```

---

**Step 2: Login with that user**
```powershell
$body = @{
    username = "testuser123"
    password = "password123"
} | ConvertTo-Json

curl -X POST http://localhost:8080/api/v1/auth/login `
  -H "Content-Type: application/json" `
  -d $body
```

**Expected response:**
```json
{
  "status": "success",
  "data": {
    "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "user": {
      "id": "...",
      "username": "testuser123",
      "points": 0,
      "sessions": 0
    }
  }
}
```

**Copy the token for next test!**

---

## ✅ FULL AUTOMATED TEST

**Just run this script:**

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\test-backend.ps1
```

**You'll see:**
```
✅ Backend is running on http://localhost:8080/api/v1
✅ User registered successfully!
✅ Login successful!
✅ Token is valid!
✅ User profile fetched!
✅ Statistics updated!
✅ Leaderboard fetched!
═══════════════════════════════════════════════════════════
        ✅ ALL TESTS PASSED SUCCESSFULLY!
```

---

## 🔍 TROUBLESHOOTING

**Q: "Connection refused"**
```powershell
# Start backend:
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
go run cmd/server/main.go
```

**Q: "User already exists"**
```powershell
# Clear database:
rm c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db
# Restart backend
```

**Q: "Invalid credentials"**
- Check username exists: `sqlite3 classroom.db "SELECT username FROM users;"`
- Check password is correct
- Try registering again

---

## 📊 CHECK DATABASE

```powershell
cd c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go
sqlite3 classroom.db

# Inside SQLite:
SELECT username, email, points FROM users;

# Exit
.exit
```

---

## ✨ SUCCESS CHECKLIST

- [ ] Backend starts: `go run cmd/server/main.go`
- [ ] Get leaderboard works
- [ ] Can register user
- [ ] Can login user
- [ ] Get valid token
- [ ] Data in database
- [ ] Test script passes

All checked? Your backend is ready! 🎉

---

**Next:** Read `BACKEND_INTEGRATION_GUIDE.md` to integrate with Godot
