# Docker Backend - Quick Commands

## Essential Commands

### Start Backend
```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom
docker-compose up -d
```

### Stop Backend  
```powershell
docker-compose down
```

### View Logs (Live)
```powershell
docker logs learning-classroom-backend -f
```

### View Logs (Last 30 lines)
```powershell
docker logs learning-classroom-backend --tail 30
```

### Restart Backend
```powershell
docker-compose restart
```

### Rebuild & Start (after code changes)
```powershell
docker-compose up -d --build
```

### Check if Running
```powershell
docker ps
```

---

## Test Endpoints

### Health Check
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/health" -Method GET
```

### Register User (PowerShell)
```powershell
$body = @{
    username = "alice"
    email = "alice@test.com"
    password = "password123"
} | ConvertTo-Json

Invoke-RestMethod -Uri "http://localhost:8080/api/v1/auth/register" `
  -Method POST `
  -Headers @{"Content-Type" = "application/json"} `
  -Body $body
```

### Login (PowerShell)
```powershell
$body = @{
    username = "alice"
    password = "password123"
} | ConvertTo-Json

$login = Invoke-RestMethod -Uri "http://localhost:8080/api/v1/auth/login" `
  -Method POST `
  -Headers @{"Content-Type" = "application/json"} `
  -Body $body

$token = $login.token
Write-Host "Token: $token"
```

### Get Conversations (with Token)
```powershell
$token = "YOUR_TOKEN_HERE"

Invoke-RestMethod -Uri "http://localhost:8080/api/v1/chat/conversations" `
  -Method GET `
  -Headers @{
    "Content-Type" = "application/json"
    "Authorization" = "Bearer $token"
  }
```

---

## Troubleshooting

### Port 8080 in Use?
```powershell
# Find what's using port 8080
netstat -ano | findstr :8080

# Kill it (replace PID with actual number)
taskkill /PID 1234 /F
```

### Container won't start?
```powershell
# Check detailed errors
docker logs learning-classroom-backend
```

### Need to reset database?
```powershell
# Stop container
docker-compose down

# Delete database
Remove-Item "learningClassRoomBackend-Go\classroom.db" -Force

# Start fresh
docker-compose up -d
```

---

## File Paths

| Item | Path |
|------|------|
| Main Config | `docker-compose.yml` |
| Dockerfile | `learningClassRoomBackend-Go/Dockerfile` |
| Database | `learningClassRoomBackend-Go/classroom.db` |
| Go Code | `learningClassRoomBackend-Go/cmd/server/main.go` |
| Handlers | `learningClassRoomBackend-Go/internal/api/handlers.go` |
| Routes | `learningClassRoomBackend-Go/internal/api/routes.go` |
| Models | `learningClassRoomBackend-Go/internal/models/user.go` |

---

## Environment Variables (in docker-compose.yml)

```yml
- PORT=8080
- DATABASE_PATH=./classroom.db
- JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

---

## Docker Status Meanings

| Status | Meaning |
|--------|---------|
| `Up` | Container is running |
| `Down` | Container is stopped |
| `(healthy)` | Health check passed ✅ |
| `(unhealthy)` | Health check failed ❌ |

---

## Useful Docker Commands

```powershell
# List all containers
docker ps -a

# View specific container logs
docker logs learning-classroom-backend

# Follow logs in real-time
docker logs learning-classroom-backend -f

# Get container stats
docker stats learning-classroom-backend

# Execute command in container
docker exec learning-classroom-backend ls -la

# Remove container
docker rm learning-classroom-backend

# Remove image
docker rmi learning_classroom-backend

# Clean up unused containers/images
docker system prune
```

---

## Common Workflow

1. **Start work**
   ```powershell
   docker-compose up -d
   docker logs learning-classroom-backend -f
   ```

2. **Modify code** in `learningClassRoomBackend-Go/`

3. **Rebuild**
   ```powershell
   docker-compose up -d --build
   ```

4. **Test** in Godot game

5. **Check logs** for errors
   ```powershell
   docker logs learning-classroom-backend --tail 50
   ```

6. **Stop when done**
   ```powershell
   docker-compose down
   ```

---

## Backend URL for Godot

```gdscript
const BACKEND_URL = "http://localhost:8080/api/v1"
```

All API calls should go to: `http://localhost:8080/api/v1/[endpoint]`

---

## Status Right Now ✅

```
Container: learning-classroom-backend
Status: Up (healthy)
Port: 8080
Health: ✅ OK
Database: ✅ Initialized
Ready for: Godot connections
```

Start testing! 🚀
