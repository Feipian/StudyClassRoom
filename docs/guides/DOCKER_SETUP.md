# 🐳 Docker Setup Guide

## Prerequisites

You need to install **Docker Desktop**:

- **Windows 10/11:** https://www.docker.com/products/docker-desktop
- **Mac:** https://www.docker.com/products/docker-desktop  
- **Linux:** `sudo apt install docker.io docker-compose`

### System Requirements

- **Windows:** WSL 2 (Windows Subsystem for Linux 2) enabled
- **RAM:** At least 2GB allocated to Docker
- **Disk Space:** ~500MB for the image

---

## 🚀 Quick Start (3 Steps)

### Step 1: Install Docker

#### Windows:
1. Download Docker Desktop: https://www.docker.com/products/docker-desktop
2. Run the installer
3. Follow the installation wizard (default settings OK)
4. **Restart your computer**
5. Open PowerShell and verify: `docker --version`

**Expected output:**
```
Docker version 24.x.x, build xxxxx
```

#### Mac:
1. Download Docker Desktop from above link
2. Drag Docker.app to Applications
3. Open Applications → Docker.app
4. Grant permission when prompted
5. Wait for "Docker is running" in menu bar

#### Linux:
```bash
sudo apt update
sudo apt install docker.io docker-compose
sudo usermod -aG docker $USER
# Log out and back in for permissions to take effect
```

---

### Step 2: Start Backend with Docker

#### Windows (Easiest):
1. Navigate to project folder: `learning_classroom`
2. **Double-click:** `start-with-docker.bat`
3. Wait for: `BACKEND STARTED SUCCESSFULLY!`
4. **Keep the window open!**

#### Mac/Linux or PowerShell:
```bash
cd learning_classroom
docker-compose up -d
```

**Expected output:**
```
Creating learning-classroom-backend ... done
```

---

### Step 3: Open Godot and Test

1. Open Godot (in a **different** window)
2. Click Play (F5)
3. In console, you should see:
   ```
   ✅ Backend is already running!
   ```
4. Login screen appears
5. Try login/register
6. **Everything works!** ✅

---

## 📊 Architecture

```
Your Computer
├─ Godot Game (on localhost:4200)
│  └─ Makes HTTP requests to http://127.0.0.1:8080
│
└─ Docker Container (port 8080)
   └─ Learning Classroom Backend
      ├─ Go HTTP Server
      ├─ SQLite Database
      └─ JWT Authentication
```

---

## 📋 Useful Commands

### View Logs
```bash
docker-compose logs -f
```

Shows real-time backend output. Useful for debugging!

### Stop Backend
```bash
docker-compose down
```

Stops and removes container (data persists).

### Restart Backend
```bash
docker-compose restart
```

Restart without rebuilding.

### View Running Containers
```bash
docker ps
```

Shows all running Docker containers.

### Check Health Endpoint
```bash
curl http://localhost:8080/health

# PowerShell:
Invoke-WebRequest http://127.0.0.1:8080/health
```

### Rebuild Image (no cache)
```bash
docker-compose build --no-cache
```

Use if you updated Go dependencies.

### Clean Up Everything
```bash
docker-compose down -v
docker system prune -f
```

Removes containers, volumes, and images.

---

## 🔍 Troubleshooting

### Issue 1: "Docker not found" or "command not found"

**Problem:** Docker is not installed or not in PATH

**Solution:**
1. Verify Docker installation: `docker --version`
2. If not found, install Docker Desktop
3. **Restart your computer** after installation
4. Open new terminal/PowerShell window

---

### Issue 2: "Port 8080 already in use"

**Problem:** Another process is using port 8080

**Windows:**
```powershell
# Find what's using port 8080
netstat -ano | findstr :8080

# Kill the process (replace PID with actual ID)
taskkill /PID <PID> /F

# Or kill all classroom-server processes
taskkill /IM classroom-server.exe /F
```

**Mac/Linux:**
```bash
# Find process
lsof -i :8080

# Kill process
kill -9 <PID>
```

---

### Issue 3: "Backend not responding" after starting Docker

**Problem:** Container started but not responding yet

**Solution:**
1. Wait 5-10 seconds (building takes time)
2. Check logs: `docker-compose logs -f`
3. Look for errors in the output
4. If JWT_SECRET error, check `.env` file has correct value

---

### Issue 4: "WSL 2 installation is incomplete" (Windows)

**Problem:** Windows Subsystem for Linux 2 not installed

**Solution:**
1. Run PowerShell as Administrator
2. Execute: `wsl --install`
3. Restart computer
4. Try Docker again

---

### Issue 5: Database Errors

**Problem:** "database is locked" or migration errors

**Solution:**
```bash
# Reset everything
docker-compose down -v
docker-compose build --no-cache
docker-compose up -d
```

This removes old database and creates fresh one.

---

## 📁 File Structure

```
learning_classroom/
├── docker-compose.yml              ← Main Docker config ✨
├── start-with-docker.bat           ← Windows startup script
├── DOCKER_SETUP.md                 ← This guide
└── learningClassRoomBackend-Go/
    ├── Dockerfile                  ← Backend container config
    ├── .dockerignore                ← Files to exclude
    ├── .env                         ← Environment variables
    ├── classroom.db                 ← Database (created automatically)
    ├── go.mod, go.sum
    ├── cmd/
    │   └── server/
    │       └── main.go
    ├── internal/
    ├── pkg/
    └── migrations/
```

---

## 🎯 Benefits of Docker

✅ **One-click startup** - No complex setup  
✅ **Consistent environment** - Works on any machine  
✅ **No Go installation needed** - Docker has everything  
✅ **Database persists** - Data survives container restart  
✅ **Easy to stop** - `docker-compose down`  
✅ **Professional** - Same setup as production  
✅ **Portable** - Share with team members  

---

## 🧹 Godot Code is Now Clean

No more messy `OS.create_process()` code!

**Before (Complex):**
```gdscript
# Start backend, wait for it, handle timeouts, manage processes...
# ~300 lines of code!
```

**After (Simple):**
```gdscript
# Just check if backend is running
if await is_backend_running():
    print("✅ Backend detected!")
    await _initialize_cloud_auth()
else:
    show_error("Please start: start-with-docker.bat")
```

---

## 🚀 Deployment

The same Docker setup works for:
- Development (on your PC)
- Server deployment
- Production environment
- Team collaboration

Just build and run!

---

## 📞 Quick Reference

| Task | Command |
|------|---------|
| Start | `start-with-docker.bat` or `docker-compose up -d` |
| Stop | `docker-compose down` |
| View logs | `docker-compose logs -f` |
| Restart | `docker-compose restart` |
| Rebuild | `docker-compose build --no-cache` |
| Check health | `curl http://localhost:8080/health` |
| Clean up | `docker-compose down -v` |

---

## ✨ Next Steps

1. ✅ Install Docker Desktop
2. ✅ Run `start-with-docker.bat`
3. ✅ Open Godot and test
4. ✅ Celebrate! 🎉

---

**Questions?** Check the troubleshooting section or run:
```bash
docker-compose logs -f
```

This shows detailed logs of what's happening!
