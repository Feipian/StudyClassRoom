# 🚀 Backend is Running! Quick Reference

## ✅ Status
```
Container: learning-classroom-backend
Status: Up 3 minutes (healthy)
Port: 8080
Health: ✅ OK
```

## 📍 Access Backend
```
http://localhost:8080
```

## 🔗 Key Endpoints

### Authentication
- **Register**: `POST /api/v1/auth/register`
- **Login**: `POST /api/v1/auth/login`
- **Logout**: `POST /api/v1/auth/logout`

### Friends
- **Get Friends**: `GET /api/v1/friends`
- **Send Request**: `POST /api/v1/friends/request`
- **Accept Request**: `POST /api/v1/friends/request/:id/accept`
- **Decline Request**: `POST /api/v1/friends/request/:id/decline`

### Chat
- **Send Message**: `POST /api/v1/chat/send`
- **Get Messages**: `GET /api/v1/chat/messages/:user_id`
- **Get Conversations**: `GET /api/v1/chat/conversations` ← FOR PRIVATECHATSYSTEM
- **Mark as Read**: `PUT /api/v1/chat/messages/:user_id/read`

### Users
- **Get User**: `GET /api/v1/users/:id`
- **Get All Users**: `GET /api/v1/users`
- **Get Stats**: `GET /api/v1/users/:id/stats`

## 💻 Common Commands

### View Live Logs
```bash
docker logs learning-classroom-backend -f
```

### Stop Backend
```bash
docker-compose down
```

### Restart Backend
```bash
docker-compose restart
```

### Rebuild & Restart (after code changes)
```bash
docker-compose up -d --build
```

### Check Status
```bash
docker ps
```

### View Last 50 Lines
```bash
docker logs learning-classroom-backend --tail 50
```

## 🧪 Test Endpoints

### Test Health
```bash
curl http://localhost:8080/health
```

### Register User
```bash
curl -X POST http://localhost:8080/api/v1/auth/register \
  -H "Content-Type: application/json" \
  -d '{"username":"alice","email":"alice@test.com","password":"password123"}'
```

### Login
```bash
curl -X POST http://localhost:8080/api/v1/auth/login \
  -H "Content-Type: application/json" \
  -d '{"username":"alice","password":"password123"}'
```

Response will include `token` - save this for authenticated requests!

### Get Conversations (with token)
```bash
curl -X GET http://localhost:8080/api/v1/chat/conversations \
  -H "Authorization: Bearer YOUR_TOKEN_HERE"
```

## 📊 Database
- **Location**: `learningClassRoomBackend-Go/classroom.db`
- **Type**: SQLite
- **Auto-created**: Yes
- **Auto-migrated**: Yes (all tables created automatically)

## 🔐 JWT Secret
```
your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```
⚠️ Change this in production!

## 📝 Logs Show

```
✅ Database initialized successfully
🚀 Starting Learning Classroom Backend on port 8080
⇨ http server started on [::]:8080
📝 [GET] /health - Status: 200
```

## 🎯 For Godot Client

Your Godot scripts should connect to:
```
http://localhost:8080/api/v1
```

For example:
- Register: `http://localhost:8080/api/v1/auth/register`
- Get Conversations: `http://localhost:8080/api/v1/chat/conversations`

## ✨ Next Steps

1. **Backend is running** ✅
2. **Test in Godot** - Run your game and check console logs
3. **Monitor logs** - `docker logs learning-classroom-backend -f`
4. **Adjust if needed** - Edit code and rebuild with `--build` flag

You're all set! 🚀
