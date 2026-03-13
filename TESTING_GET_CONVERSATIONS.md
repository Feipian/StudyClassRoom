# Testing GetConversations Endpoint in Docker

## ✅ Verification Checklist

### 1. **Is the endpoint registered?**
✅ YES - Found in `internal/api/routes.go` line 64:
```go
chat.GET("/conversations", GetConversations(db))  // Get list of conversations
```

### 2. **Is Docker running?**
Run this command to check:
```powershell
docker-compose ps
```

Expected output:
```
NAME                           STATUS
learning-classroom-backend    Up (healthy)
```

### 3. **Is the backend accessible?**
```powershell
curl http://localhost:8080/health
# Should return: {"status":"ok"}
```

---

## 🚀 How to Test GetConversations

### **Option 1: Full Automated Test (Recommended)**

This test creates test users, sends messages, then tests the endpoint:

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\test_conversations_docker.ps1
```

**What it does:**
1. ✅ Checks if backend is running
2. ✅ Creates 2 test users (Alice & Bob)
3. ✅ Sends test messages between them
4. ✅ Calls `/api/v1/conversations` for both users
5. ✅ Shows response data

**Expected output:**
```
✅ Backend is running
✅ User 1 registered with ID: uuid-1234...
✅ User 2 registered with ID: uuid-5678...
✅ Message sent (x4)

📊 Response Data:
  Count: 1
  Conversation with: alice_test_12345
    - Other User ID: uuid-1234...
    - Last Message: Sure! When do you want to start?
    - Last Time: 2026-03-12T14:30:45.123Z
    - Unread Count: 0
```

---

### **Option 2: Quick Manual Test**

If you already have users with messages:

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\test_conversations_quick.ps1
```

Then paste your JWT token when prompted.

---

### **Option 3: Manual cURL Test**

```powershell
# Get a JWT token first by logging in
$loginResponse = curl -Method POST `
  -Uri "http://localhost:8080/api/v1/auth/login" `
  -Headers @{"Content-Type"="application/json"} `
  -Body '{"email":"your_email@test.com","password":"YourPassword123!"}' | ConvertFrom-Json

$token = $loginResponse.token

# Now test GetConversations
curl -Method GET `
  -Uri "http://localhost:8080/api/v1/conversations" `
  -Headers @{"Authorization"="Bearer $token"} | ConvertTo-Json
```

---

## 🔍 Understanding the Response

### Success Response (HTTP 200):
```json
{
  "data": [
    {
      "other_user_id": "uuid-1234-5678",
      "username": "alice_smith",
      "last_message": "Hey! How are you?",
      "last_time": "2026-03-12T14:30:45.123Z",
      "unread_count": 2
    },
    {
      "other_user_id": "uuid-9999-8888",
      "username": "bob_jones",
      "last_message": "Great! Let's study",
      "last_time": "2026-03-12T10:15:30.456Z",
      "unread_count": 0
    }
  ],
  "count": 2
}
```

### Error Response (HTTP 401):
```json
{
  "error": "Unauthorized"
}
```
**Cause:** Invalid or missing JWT token

### Error Response (HTTP 500):
```json
{
  "error": "Failed to retrieve conversations"
}
```
**Cause:** Database error - check Docker logs

---

## 🐛 Troubleshooting

### ❌ "Backend not running on port 8080"
**Solution:**
```powershell
# Start Docker
docker-compose up -d

# Check if running
docker-compose logs -f learning-classroom-backend

# Wait for "healthy" status
docker-compose ps
```

### ❌ "Unauthorized" error
**Solution:**
- Make sure token is valid (not expired)
- Make sure Authorization header format: `Bearer <token>`
- Check if JWT_SECRET in docker-compose.yml matches your token generation

### ❌ "Failed to retrieve conversations"
**Solution:**
```powershell
# Check Docker logs
docker-compose logs learning-classroom-backend

# Look for SQL errors or database issues
# Check if database file exists
docker exec learning-classroom-backend ls -la /app/classroom.db

# Check if messages exist in database
docker exec learning-classroom-backend sqlite3 /app/classroom.db "SELECT COUNT(*) FROM messages;"
```

### ❌ No conversations returned (empty data array)
**Possible causes:**
1. No messages in database
2. User has no conversations
3. Database query issue

**Debug:**
```powershell
# Get current user's messages
$token = "your_jwt_token"

curl -Method GET `
  -Uri "http://localhost:8080/api/v1/messages" `
  -Headers @{"Authorization"="Bearer $token"}
```

---

## 📊 What the GetConversations Handler Does

### The Logic:
```
1. Extract user_id from JWT token
2. Find all unique users you've messaged with:
   - WHERE (from_user_id = YOUR_ID OR to_user_id = YOUR_ID)
3. For each conversation, get:
   - Username of the other person
   - Last message content
   - Timestamp of last message
   - Count of unread messages
4. Return JSON array of conversations
```

### Database Queries Made:
1. **Get distinct conversation users:**
   ```sql
   SELECT DISTINCT 
     CASE WHEN from_user_id = 'YOUR_ID' THEN to_user_id ELSE from_user_id END
   FROM messages
   ```

2. **For each user, get their username:**
   ```sql
   SELECT * FROM users WHERE id = 'OTHER_USER_ID'
   ```

3. **Get last message:**
   ```sql
   SELECT * FROM messages 
   WHERE (from_user_id = 'YOUR_ID' AND to_user_id = 'OTHER_ID')
      OR (from_user_id = 'OTHER_ID' AND to_user_id = 'YOUR_ID')
   ORDER BY created_at DESC LIMIT 1
   ```

4. **Count unread messages:**
   ```sql
   SELECT COUNT(*) FROM messages
   WHERE from_user_id = 'OTHER_ID' 
     AND to_user_id = 'YOUR_ID' 
     AND is_read = false
   ```

---

## ✨ Running the Tests

### **RECOMMENDED: Use the automated test**

```powershell
# Navigate to project directory
cd c:\Users\HongMingWang\Documents\learning_classroom

# Run full test (creates users, sends messages, tests endpoint)
.\test_conversations_docker.ps1
```

This will show you:
- ✅ If backend is running
- ✅ If you can create users
- ✅ If you can send messages
- ✅ If the GetConversations endpoint works
- ✅ What data it returns

---

## 📝 Docker Compose Setup

Current setup in `docker-compose.yml`:
```yaml
backend:
  ports:
    - "8080:8080"
  environment:
    - JWT_SECRET=your-super-secret-jwt-key-change-this...
  healthcheck:
    test: wget --spider http://localhost:8080/health
```

This means:
- Backend runs on `http://localhost:8080`
- Conversations endpoint: `http://localhost:8080/api/v1/conversations`
- Healthcheck happens every 10 seconds

---

## 🎯 Next Steps After Testing

If the endpoint works:
1. ✅ Verify it's called from your Godot client
2. ✅ Check response is parsed correctly in PrivateChatPanel.gd
3. ✅ Test signal flow: backend → ChatUI → PrivateChatPanel

If the endpoint fails:
1. Check Docker logs: `docker-compose logs backend`
2. Verify JWT_SECRET is set correctly
3. Test with simpler endpoints first (e.g., `/messages`)
4. Debug the database query

