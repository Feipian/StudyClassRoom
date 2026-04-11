# How to Test GetConversations Endpoint in Docker

## 🎯 Quick Start (3 Steps)

### Step 1: Check Docker is Running
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\check-docker-status.ps1
```

Expected output:
```
✅ Docker is running
✅ Backend container is running
✅ Backend is healthy
✅ GetConversations endpoint is registered
```

### Step 2: Start Backend (if not running)
```powershell
docker-compose up -d
docker-compose logs -f learning-classroom-backend  # Watch logs
```

Wait for:
```
backend_1  | ✅ .env file loaded from: /app/.env
backend_1  | 🚀 Starting Learning Classroom Backend on port 8080
```

### Step 3: Run the Test
```powershell
.\test_conversations_docker.ps1
```

---

## ✅ The Endpoint is Already Set Up!

Found in your code:
- **Location:** `learningClassRoomBackend-Go/internal/api/routes.go:64`
- **Route:** `GET /api/v1/conversations`
- **Handler:** `GetConversations(db)` function in `handlers.go`

---

## 📊 What You're Testing

Your `GetConversations` function:
1. ✅ Gets the current user from JWT token
2. ✅ Queries database for all unique users you've messaged with
3. ✅ For each user, retrieves:
   - Username
   - Last message content
   - Timestamp
   - Unread count
4. ✅ Returns JSON array

### Example Response:
```json
{
  "data": [
    {
      "other_user_id": "uuid-123",
      "username": "alice",
      "last_message": "Let's study!",
      "last_time": "2026-03-12T14:30:45Z",
      "unread_count": 2
    }
  ],
  "count": 1
}
```

---

## 🧪 Test Options

### **Option A: Full Automated Test** (RECOMMENDED)
Creates test data and tests the endpoint:
```powershell
.\test_conversations_docker.ps1
```

**Time:** ~30 seconds
**Results:** Shows if everything works end-to-end

### **Option B: Quick Manual Test**
If you already have test users:
```powershell
.\test_conversations_quick.ps1
```

Paste your JWT token when asked.

### **Option C: Docker Logs**
See what's happening inside the container:
```powershell
docker logs -f learning-classroom-backend
```

Look for:
```
✓ Retrieved 2 conversations for user uuid-123
```

---

## 🔍 How to Verify It Works

### ✅ If the Test Succeeds:
```
✅ GET /conversations returned status 200
✅ Conversations found! (1 conversation)
  Conversation with: alice_test_12345
    - Other User ID: uuid-1234...
    - Last Message: Sure! When do you want to start?
```

**Next:** Verify it works in your Godot client!

### ❌ If the Test Fails:

**Error: "Backend not running"**
```powershell
docker-compose up -d
```

**Error: "Unauthorized"**
- Token is invalid or expired
- Check JWT_SECRET in docker-compose.yml

**Error: "Failed to retrieve conversations"**
```powershell
docker logs learning-classroom-backend
```

**No conversations found (empty data)**
- No messages exist in database
- Run the automated test to create test messages

---

## 📁 Files Created for Testing

1. **`test_conversations_docker.ps1`** ← Full automated test (recommended)
2. **`test_conversations_quick.ps1`** ← Quick manual test
3. **`check-docker-status.ps1`** ← Check Docker health
4. **`TESTING_GET_CONVERSATIONS.md`** ← Detailed troubleshooting

---

## 🚀 Recommended Testing Order

1. Check Docker status:
   ```powershell
   .\check-docker-status.ps1
   ```

2. Run full test:
   ```powershell
   .\test_conversations_docker.ps1
   ```

3. Check Docker logs if anything fails:
   ```powershell
   docker-compose logs learning-classroom-backend
   ```

4. If all green, verify in Godot:
   - Open Lobby scene
   - Click a friend's chat button
   - Check console for GetConversations response

---

## 💡 Understanding the Code

### Your GetConversations Function:

```go
func GetConversations(db *gorm.DB) echo.HandlerFunc {
    return func(c echo.Context) error {
        // 1. Get user ID from JWT
        userID := c.Get("user_id").(string)
        
        // 2. Find all distinct users you've messaged
        db.Model(&models.Message{}).
            Select("CASE WHEN from_user_id = ? THEN to_user_id ELSE from_user_id END").
            Distinct("other_user_id").
            Find(&conversations)
        
        // 3. For each conversation:
        //    - Get username from users table
        //    - Get last message
        //    - Get unread count
        
        // 4. Return JSON
        return c.JSON(http.StatusOK, map[string]interface{}{
            "data":  details,
            "count": len(details),
        })
    }
}
```

### The Key Queries:
```sql
-- Find unique conversation partners
SELECT DISTINCT 
  CASE WHEN from_user_id = 'YOUR_ID' 
    THEN to_user_id 
    ELSE from_user_id 
  END as other_user_id
FROM messages

-- Get user details
SELECT * FROM users WHERE id = 'OTHER_USER_ID'

-- Get last message
SELECT * FROM messages 
WHERE (from_user_id = 'YOUR_ID' AND to_user_id = 'OTHER_ID')
   OR (from_user_id = 'OTHER_ID' AND to_user_id = 'YOUR_ID')
ORDER BY created_at DESC LIMIT 1

-- Count unread
SELECT COUNT(*) FROM messages
WHERE from_user_id = 'OTHER_ID' 
  AND to_user_id = 'YOUR_ID' 
  AND is_read = false
```

---

## 🎬 Now Run The Test!

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
.\check-docker-status.ps1
```

If all green, then:
```powershell
.\test_conversations_docker.ps1
```

Good luck! 🚀
