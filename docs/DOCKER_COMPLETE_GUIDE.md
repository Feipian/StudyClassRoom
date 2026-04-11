# 🐳 Docker Backend - Complete Setup ✅

## Current Status

```
┌─────────────────────────────────────┐
│   Learning Classroom Backend        │
├─────────────────────────────────────┤
│ Status:     ✅ UP (healthy)         │
│ Container:  learning-classroom-backend
│ Port:       8080                    │
│ Health:     200 OK                  │
│ Database:   ✅ SQLite (classroom.db)│
│ Uptime:     3 minutes               │
└─────────────────────────────────────┘
```

---

## Architecture

```
Your Computer
├── Port 8080
│   └── Docker Container (learning-classroom-backend)
│       ├── Go Application (./classroom-server)
│       │   ├── API Handlers
│       │   ├── Database (SQLite)
│       │   └── Routes
│       └── Volume Mount
│           └── classroom.db (persists between restarts)
│
└── Godot Client (on localhost)
    └── Connects to http://localhost:8080/api/v1/
```

---

## How It Works

### 1. You Start Docker
```bash
docker-compose up -d
```

### 2. Docker Builds Image
```
Dockerfile
  ↓
Go 1.25-Alpine image
  ↓
Downloads dependencies
  ↓
Compiles Go code to binary
  ↓
Runs on Alpine Linux (small, fast)
```

### 3. Container Runs
```
classroom-server binary starts
  ↓
Loads .env file
  ↓
Initializes SQLite database
  ↓
Creates tables (migrations)
  ↓
Listens on port 8080
  ↓
Health checks every 10s
```

### 4. Godot Connects
```
Godot Client
  ↓
HTTP Request to localhost:8080
  ↓
Backend Handler
  ↓
Process Request
  ↓
Database Operation
  ↓
Return JSON Response
```

---

## What Each File Does

| File | Purpose |
|------|---------|
| `docker-compose.yml` | Main configuration - port, env vars, volumes |
| `Dockerfile` | Instructions to build the image |
| `cmd/server/main.go` | Entry point - starts the server |
| `internal/api/handlers.go` | API endpoint handlers |
| `internal/api/routes.go` | Route definitions |
| `internal/database/db.go` | Database initialization |
| `internal/models/user.go` | Data models |
| `.env` | Environment variables |
| `classroom.db` | SQLite database file |

---

## Development Workflow

```
Step 1: Start Backend
  docker-compose up -d
              ↓
Step 2: Check Logs
  docker logs learning-classroom-backend -f
              ↓
Step 3: Modify Code
  Edit .go files
              ↓
Step 4: Rebuild Image
  docker-compose up -d --build
              ↓
Step 5: Test in Godot
  Run game client
              ↓
Step 6: Monitor
  Check backend logs
              ↓
Step 7: Done?
  docker-compose down
```

---

## API Available

### Authentication
```
POST   /api/v1/auth/register
POST   /api/v1/auth/login
POST   /api/v1/auth/logout
```

### Users
```
GET    /api/v1/users
GET    /api/v1/users/:id
GET    /api/v1/users/:id/stats
PUT    /api/v1/users/:id
POST   /api/v1/users/:id/stats
DELETE /api/v1/users/:id
```

### Friends
```
GET    /api/v1/friends
POST   /api/v1/friends/request
POST   /api/v1/friends/request/:id/accept
POST   /api/v1/friends/request/:id/decline
DELETE /api/v1/friends/:id
GET    /api/v1/friends/requests
```

### Chat
```
POST   /api/v1/chat/send
GET    /api/v1/chat/messages/:user_id
GET    /api/v1/chat/conversations      ← Used by PrivateChatSystem
PUT    /api/v1/chat/messages/:user_id/read
GET    /api/v1/chat/unread
```

### Utilities
```
GET    /health                          ← Health check
POST   /api/v1/maintenance/cleanup-sessions
POST   /api/v1/maintenance/force-cleanup
```

---

## Key Configuration

### docker-compose.yml
```yaml
version: '3.8'

services:
  backend:
    build:
      context: ./learningClassRoomBackend-Go
      dockerfile: Dockerfile
    container_name: learning-classroom-backend
    ports:
      - "8080:8080"           # Port mapping
    environment:
      - PORT=8080
      - DATABASE_PATH=./classroom.db
      - JWT_SECRET=...        # Change in production!
    volumes:
      - ./learningClassRoomBackend-Go/classroom.db:/app/classroom.db
    restart: unless-stopped   # Auto-restart on crash
    healthcheck:
      test: ["CMD", "wget", "--quiet", "--tries=1", "--spider", "http://localhost:8080/health"]
      interval: 10s
      timeout: 5s
      retries: 5
      start_period: 10s
```

---

## Debugging Tips

### 1. Check if running
```bash
docker ps
```

### 2. View logs
```bash
docker logs learning-classroom-backend -f
```

### 3. Test endpoint directly
```bash
curl http://localhost:8080/health
```

### 4. Check database
```bash
# View with SQLite Browser or:
# Open: learningClassRoomBackend-Go/classroom.db
```

### 5. Verify port
```bash
netstat -ano | findstr :8080
```

### 6. Check resources
```bash
docker stats learning-classroom-backend
```

---

## Performance

From logs:
- Health check: **~100µs** (very fast!)
- Database operations: **typically <10ms**
- Response time: **<100ms for most requests**

Container uses:
- **Memory**: ~20-30 MB
- **CPU**: Minimal when idle
- **Disk**: ~50 MB image + database

---

## Environment Variables

```
PORT=8080                              # Server port
DATABASE_PATH=./classroom.db           # Database location
JWT_SECRET=your-secret-key-here        # JWT signing key (change in prod!)
```

Change in `docker-compose.yml` and restart:
```bash
docker-compose down
docker-compose up -d
```

---

## Database Info

- **Type**: SQLite (single file)
- **Location**: `learningClassRoomBackend-Go/classroom.db`
- **Auto-created**: Yes, on first startup
- **Auto-migrated**: Yes, tables created automatically
- **Persists**: Yes, volumes ensure data survives restarts
- **Backup**: Just copy the .db file!

---

## Production Considerations

⚠️ For production, change:

1. **JWT_SECRET**
   ```yaml
   JWT_SECRET=<generate-a-secure-random-string-at-least-32-chars>
   ```

2. **Database**
   - Use PostgreSQL/MySQL instead of SQLite
   - Use connection pooling
   - Setup backups

3. **Security**
   - Enable HTTPS
   - Add rate limiting
   - Use environment secrets

4. **Monitoring**
   - Setup logging
   - Monitor health checks
   - Alert on failures

---

## Troubleshooting Checklist

- [ ] Docker installed and running
- [ ] Port 8080 not in use
- [ ] docker-compose.yml in correct directory
- [ ] Dockerfile exists in backend directory
- [ ] go.mod and go.sum present
- [ ] .env file exists (if required)
- [ ] Health check passing (docker ps shows "healthy")
- [ ] Can curl http://localhost:8080/health

---

## Quick Reference Card

| Need | Command |
|------|---------|
| Start | `docker-compose up -d` |
| Stop | `docker-compose down` |
| Logs | `docker logs learning-classroom-backend -f` |
| Rebuild | `docker-compose up -d --build` |
| Status | `docker ps` |
| Test | `curl http://localhost:8080/health` |
| Reset DB | `rm classroom.db && docker-compose restart` |

---

## You're All Set! ✅

Backend is running and ready for:
- ✅ Godot client connections
- ✅ API testing
- ✅ Development
- ✅ Debugging

**Next**: Run your Godot game and watch the logs! 🚀

```bash
docker logs learning-classroom-backend -f
```

You should see requests coming in from Godot! 📡
