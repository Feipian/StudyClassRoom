# 🐳 How to Run Backend in Docker

## Quick Start (One Command)

```bash
docker-compose up -d
```

That's it! Your backend will:
- ✅ Build automatically
- ✅ Start on `http://localhost:8080`
- ✅ Create/use database
- ✅ Restart on crash
- ✅ Run in background

---

## What This Does

The `docker-compose.yml` file:

1. **Builds** the Go backend from `learningClassRoomBackend-Go/Dockerfile`
2. **Exposes** port `8080` on your machine → `8080` in container
3. **Sets environment variables**:
   - `PORT=8080`
   - `DATABASE_PATH=./classroom.db`
   - `JWT_SECRET=your-super-secret-jwt-key-...`
4. **Mounts volume** so database persists between restarts
5. **Health checks** every 10 seconds
6. **Auto-restarts** if it crashes

---

## Common Docker Commands

### Start Backend
```bash
docker-compose up -d
```
- `-d` = run in background (detached)

### Stop Backend
```bash
docker-compose down
```
- Stops container and removes it

### View Logs
```bash
docker logs learning-classroom-backend -f
```
- `-f` = follow logs (live streaming)

### View Just Latest Logs
```bash
docker logs learning-classroom-backend --tail 50
```
- Shows last 50 lines

### Restart Backend
```bash
docker-compose restart
```

### Rebuild (if you changed code)
```bash
docker-compose up -d --build
```
- `--build` = rebuild image before starting

### View Running Containers
```bash
docker ps
```

### View All Containers (including stopped)
```bash
docker ps -a
```

### Delete Container (not image)
```bash
docker-compose down
```

### Delete Everything (container + image)
```bash
docker-compose down --rmi all
```

---

## Testing Backend is Running

### Option 1: Health Check
```bash
curl http://localhost:8080/health
```

### Option 2: Test Backend API
```bash
curl http://localhost:8080/api/v1/auth/register \
  -X POST \
  -H "Content-Type: application/json" \
  -d '{"username":"test","email":"test@test.com","password":"password123"}'
```

### Option 3: PowerShell
```powershell
Invoke-RestMethod -Uri "http://localhost:8080/health" -Method GET
```

---

## File Structure

```
learning_classroom/
├── docker-compose.yml          ← Main config file
└── learningClassRoomBackend-Go/
    ├── Dockerfile              ← How to build image
    ├── go.mod                  ← Go dependencies
    ├── go.sum
    ├── classroom.db            ← Database (created by Docker)
    ├── cmd/
    │   └── server/
    │       └── main.go         ← Entry point
    └── internal/
        ├── api/
        │   ├── handlers.go
        │   └── routes.go
        ├── database/
        │   └── db.go
        ├── models/
        │   └── user.go
        └── ...
```

---

## Environment Variables

From `docker-compose.yml`:

```yml
environment:
  - PORT=8080                    # What port backend listens on
  - DATABASE_PATH=./classroom.db # Where database file is stored
  - JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

To change these, edit `docker-compose.yml` and restart:
```bash
docker-compose down
docker-compose up -d
```

---

## Troubleshooting

### Container won't start?
```bash
docker logs learning-classroom-backend
```
Shows error messages

### Port 8080 already in use?
```bash
# Stop whatever is using port 8080
netstat -ano | findstr :8080  # Find process using port 8080
taskkill /PID <PID> /F        # Kill that process
```

Then try again:
```bash
docker-compose up -d
```

### Need to reset database?
```bash
# Stop container
docker-compose down

# Delete database file
rm learningClassRoomBackend-Go/classroom.db

# Start fresh
docker-compose up -d
```

### Container keeps crashing?
Check logs:
```bash
docker logs learning-classroom-backend
```

Common issues:
- Port already in use
- Database permission issues
- Missing environment variables

---

## Full Workflow

### 1. Start Backend
```bash
cd c:\Users\HongMingWang\Documents\learning_classroom
docker-compose up -d
```

### 2. Check Logs
```bash
docker logs learning-classroom-backend -f
```

### 3. Test It
```bash
curl http://localhost:8080/health
```

Should respond with something like:
```json
{"status": "ok"}
```

### 4. Check Status
```bash
docker ps
```

Should show `learning-classroom-backend` as `Up` with `(healthy)`

### 5. Stop When Done
```bash
docker-compose down
```

---

## VS Code Integration

You can run docker commands directly in VS Code terminal:

1. Open **Terminal** in VS Code (Ctrl + `)
2. Navigate to project root:
   ```bash
   cd c:\Users\HongMingWang\Documents\learning_classroom
   ```
3. Run commands:
   ```bash
   docker-compose up -d
   docker logs learning-classroom-backend -f
   ```

---

## Auto-Start on System Boot

If you want Docker container to auto-start when Windows boots:

```bash
docker-compose up -d
```

The `restart: unless-stopped` in docker-compose.yml handles this.

---

## Development Workflow

### When you modify code:

1. **Edit Go code** in `learningClassRoomBackend-Go/`
2. **Rebuild Docker image**:
   ```bash
   docker-compose up -d --build
   ```
3. **Check logs**:
   ```bash
   docker logs learning-classroom-backend -f
   ```

### Without Docker (if you want to):

You can also run Go directly:
```bash
cd learningClassRoomBackend-Go
go run ./cmd/server/main.go
```

But Docker is recommended for consistency!

---

## Database Management

### View Database
The database file is at:
```
c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go\classroom.db
```

It's an SQLite database. You can open it with:
- **SQLite Browser**: https://sqlitebrowser.org/
- **VS Code SQLite Extension**
- **Command line**: `sqlite3 classroom.db`

### Backup Database
```bash
copy learningClassRoomBackend-Go\classroom.db classroom.db.backup
```

### Reset Database
```bash
del learningClassRoomBackend-Go\classroom.db
docker-compose restart
```

---

## Summary

| Task | Command |
|------|---------|
| Start Backend | `docker-compose up -d` |
| Stop Backend | `docker-compose down` |
| View Logs | `docker logs learning-classroom-backend -f` |
| Rebuild Image | `docker-compose up -d --build` |
| Check Status | `docker ps` |
| Test Backend | `curl http://localhost:8080/health` |
| Reset DB | `del classroom.db` + restart |

That's it! Your backend is now containerized and easy to manage! 🚀
