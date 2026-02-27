# Learning ClassRoom

A cloud-based multiplayer classroom management system built with **Godot Engine (C#)** and a **Go REST API** backend.

## 🚀 Quick Start

### Prerequisites
- **Windows 10/11** with **Docker Desktop** installed
- **Godot 4.4.1 Stable Mono** (for development)
- **PowerShell** (included with Windows)

### 1. Start the Backend

The project includes an automated startup script:

```powershell
.\start-with-docker.bat
```

This script:
- Builds the Docker image from the Go backend
- Starts the database (SQLite in Docker volume)
- Launches the REST API server on port `8080`
- Performs health checks automatically
- **No manual backend setup needed!**

### 2. Open the Project

1. Open **Godot 4.4.1 Stable Mono**
2. Import the project folder
3. Play the scene (F5)
4. The client automatically detects the running backend via HTTP health checks

## 📋 Architecture

```
┌─────────────────────────────────────────────────────────────┐
│                   Godot Game Client (C#)                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐       │
│  │  Login UI    │  │ Main Scene   │  │  Multiplayer │       │
│  └──────────────┘  └──────────────┘  └──────────────┘       │
│         │                 │                 │                │
│         └─────────────────┼─────────────────┘                │
│                           ▼                                  │
│         ┌─────────────────────────────────┐                  │
│         │   CloudAuthSystem (HTTP)        │                  │
│         │  Base: http://localhost:8080    │                  │
│         └─────────────────────────────────┘                  │
└─────────────────────────────────────────────────────────────┘
                          │ HTTP/JSON
                          ▼
┌─────────────────────────────────────────────────────────────┐
│              Go REST API Backend (port 8080)                │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐      │
│  │    Auth      │  │   Friends    │  │   Chat       │      │
│  │  (JWT)       │  │   System     │  │   System     │      │
│  └──────────────┘  └──────────────┘  └──────────────┘      │
│         │                 │                 │               │
│         └─────────────────┼─────────────────┘               │
│                           ▼                                 │
│         ┌─────────────────────────────────┐                 │
│         │   SQLite Database (classroom.db)│                 │
│         │  (persistent Docker volume)     │                 │
│         └─────────────────────────────────┘                 │
└─────────────────────────────────────────────────────────────┘
```

## 🔧 Technology Stack

### Frontend
- **Godot 4.4.1 Stable** - Game engine with C# scripting
- **HTTPRequest API** - HTTP client for REST calls
- **Godot Signals** - Event-driven architecture

### Backend
- **Go 1.25** - High-performance REST API
- **Echo Framework** - HTTP router and middleware
- **SQLite 3** - Lightweight relational database
- **JWT** - Stateless authentication (golang-jwt/v5)
- **UUID v4** - Unique identifier generation

### Deployment
- **Docker** & **Docker Compose** - Container orchestration
- **Alpine Linux** - Minimal Docker base image
- **Volume Mounts** - Persistent database storage

## 📁 Project Structure

```
learning_classroom/
├── README.md                          # This file
├── project.godot                      # Godot project configuration
├── docker-compose.yml                 # Docker orchestration config
├── classroom.db                       # SQLite database (auto-created)
│
├── scenes/                            # Godot scene files
│   ├── LoginScreen.tscn
│   ├── MainScene.tscn
│   └── ...
│
├── scripts/                           # GDScript code
│   ├── managers/
│   │   └── BackendLauncher.gd        # Auto-detects running backend
│   ├── systems/
│   │   ├── CloudAuthSystem.gd        # HTTP API wrapper
│   │   ├── AuthenticationManager.gd
│   │   ├── FriendSystem.gd
│   │   └── ChatSystem.gd
│   └── ...
│
├── core/
│   └── CloudAuthSystem.tscn          # Scene wrapper for instantiation
│
└── learningClassRoomBackend-Go/       # Go backend code
    ├── Dockerfile                     # Multi-stage build with Go 1.25
    ├── go.mod                         # Go dependencies
    ├── go.sum
    ├── main.go
    ├── handlers/                      # HTTP endpoint handlers
    ├── models/                        # Data structures
    ├── database/                      # SQLite operations
    └── middleware/                    # JWT, CORS, etc.
```

## 🔑 Authentication Flow

The system uses **JWT (JSON Web Tokens)** for stateless authentication:

```
1. User enters credentials on LoginScreen
2. CloudAuthSystem sends POST request to /api/login
3. Backend validates credentials against SQLite database
4. Backend returns JWT token in response
5. Client stores JWT token
6. All subsequent API calls include JWT in Authorization header
7. Backend validates JWT signature with JWT_SECRET
```

**Environment Variable:**
```
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

⚠️ **Important**: Change `JWT_SECRET` in production to a secure 32+ character key.

## 🏥 Backend Health Checks

The client automatically detects if the backend is running using HTTP health checks:

```gdscript
// BackendLauncher.gd performs:
GET http://127.0.0.1:8080/health
// Expected response: {"status":"ok"} with HTTP 200
```

**Automatic Detection:**
- ✅ Checks every 1 second (configurable)
- ✅ Waits up to 120 seconds for backend to start
- ✅ Tolerates temporary network errors
- ✅ No manual backend startup needed

## 🐳 Docker Configuration

### Starting the Backend

```powershell
# Windows PowerShell - includes all startup, health checks, and logging
.\start-with-docker.bat
```

### Docker Compose Configuration

The `docker-compose.yml` file configures:

```yaml
services:
  learning-classroom-backend:
    image: learning-classroom-backend:latest
    ports:
      - "8080:8080"                    # Maps port 8080
    environment:
      - PORT=8080
      - DATABASE_PATH=./classroom.db
      - JWT_SECRET=${JWT_SECRET}
    healthcheck:
      test: wget --quiet --tries=1 --spider http://localhost:8080/health
      interval: 10s                    # Check every 10 seconds
      timeout: 5s
      retries: 5
      start_period: 10s
    restart: unless-stopped            # Auto-restart on failure
    volumes:
      - ./classroom.db:/app/classroom.db  # Persistent database
```

### Docker Commands

```powershell
# Build the Docker image
docker-compose build

# Start the backend (daemon mode)
docker-compose up -d

# View logs
docker-compose logs -f learning-classroom-backend

# Check container health
docker-compose ps

# Stop the backend
docker-compose down
```

## 🧪 Health Check Verification

### From Godot (Automatic)
The `BackendLauncher.gd` script checks automatically on startup.

### From Windows PowerShell (Manual)
```powershell
# Option 1: Using curl
curl http://localhost:8080/health

# Option 2: Using Invoke-WebRequest
(Invoke-WebRequest -Uri http://localhost:8080/health).Content

# Expected output: {"status":"ok"}
```

### From Docker
```powershell
# Check if container is healthy
docker-compose ps

# View health check logs
docker-compose logs learning-classroom-backend | Select-String "health"
```

## 🔗 API Endpoints

All endpoints are accessible at: `http://localhost:8080/api`

### Authentication
- `POST /api/login` - User login (returns JWT)
- `POST /api/register` - User registration
- `POST /api/logout` - User logout

### User Management
- `GET /api/users` - Browse all users (requires auth)
- `GET /api/users/:id` - Get specific user
- `PUT /api/users/:id` - Update user profile

### Friends System
- `GET /api/friends` - List current user's friends
- `POST /api/friends/add` - Send friend request
- `DELETE /api/friends/:id` - Remove friend

### Chat System
- `GET /api/messages/:friendId` - Get chat history
- `POST /api/messages/send` - Send message
- `WS /api/chat/ws` - WebSocket for real-time chat (if supported)

### Health & Status
- `GET /health` - Backend health check

See detailed API documentation in `AUTHENTICATION_GUIDE.md` and related guide files.

## 🐛 Troubleshooting

### Problem: "Docker is not running"

**Solution:**
```powershell
# Start Docker Desktop
docker ps

# If still not working:
docker-compose config  # Validates docker-compose.yml
```

### Problem: "Backend not responding (timeout)"

**Diagnostics:**
```powershell
# 1. Check if container is running
docker-compose ps

# 2. View backend logs
docker-compose logs learning-classroom-backend

# 3. Check port 8080 is listening
netstat -ano | findstr ":8080"

# 4. Try manual health check
curl http://localhost:8080/health

# 5. Rebuild and restart
docker-compose build --no-cache
docker-compose down
docker-compose up -d
```

### Problem: "Godot can't detect backend"

**In Godot Console, look for:**
```
[DEBUG] Checking backend health...
[DEBUG] HTTP callback fired! Result: 0, Code: 200
✓ Backend is ready!
```

If you don't see these messages:
1. Check Docker is running: `docker-compose ps`
2. Check port 8080: `netstat -ano | findstr ":8080"`
3. Check firewall: Allow localhost:8080
4. Look at logs: `docker-compose logs -f`

### Problem: "JWT_SECRET not set" error

**Solution:**
Edit `docker-compose.yml` and ensure JWT_SECRET is configured:
```yaml
environment:
  - JWT_SECRET=your-secret-key-minimum-32-chars
```

Then restart:
```powershell
docker-compose restart learning-classroom-backend
```

### Problem: Database locked error

**Solution:**
```powershell
# Stop the container
docker-compose down

# Remove the database to reset
Remove-Item classroom.db

# Restart
docker-compose up -d
```

## 📚 Detailed Guides

For in-depth information, see:

- **`AUTHENTICATION_GUIDE.md`** - Complete authentication system and JWT implementation
- **`FRIEND_SYSTEM_GUIDE.md`** - Friend request and management system
- **`CHAT_SYSTEM_GUIDE.md`** - Chat messaging and real-time features
- **`MULTIPLAYER_GUIDE.md`** - Multiplayer gameplay and synchronization
- **`DATABASE_GUIDE.md`** - SQLite schema and queries
- **`DOCKER_QUICK_START.md`** - Docker-specific setup and commands

## 🛠️ Development Workflow

### Backend Development
```powershell
# 1. Navigate to backend directory
cd learningClassRoomBackend-Go

# 2. Make code changes

# 3. Rebuild Docker image
cd ..
docker-compose build --no-cache

# 4. Restart container
docker-compose restart learning-classroom-backend

# 5. Verify health check
curl http://localhost:8080/health
```

### Frontend Development
```
1. Edit GDScript files in Godot Editor
2. Run scene (F5) - backend auto-detects via health checks
3. Use Godot debugger for breakpoints and variable inspection
4. Check Godot Output for HTTP debug messages
```

### Testing Integration
```powershell
# 1. Start backend
.\start-with-docker.bat

# 2. Open project in Godot 4.4.1 Stable Mono

# 3. Run main scene (F5)

# 4. Check Godot console for:
#    - "Waiting for backend..." messages
#    - "✓ Backend is ready!" confirmation
#    - HTTP callback debug output
```

## 🔐 Security Considerations

1. **JWT Secret**: Change `JWT_SECRET` to a secure 32+ character key in production
2. **HTTPS**: Use TLS/SSL in production (currently HTTP for local development)
3. **CORS**: Configure CORS properly for cross-domain requests
4. **Database**: Use encrypted database in production
5. **Docker**: Don't run Docker as root in production

## 📝 Contributing

1. Create a feature branch: `git checkout -b feature/my-feature`
2. Make changes following the code style
3. Test integration with `docker-compose up`
4. Submit pull request with description of changes

## 🎯 Key Implementation Details

### HTTPRequest Callback Pattern (Godot)
This project uses a robust lambda-based HTTP callback pattern for health checks:

```gdscript
var callback = func(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray):
    response_data["received"] = true
    response_data["code"] = response_code

http_request.request_completed.connect(callback)
var error = http_request.request(BACKEND_URL)
```

This ensures callbacks fire reliably even under network latency.

### CloudAuthSystem Initialization
The `CloudAuthSystem` uses flag-based readiness detection to avoid race conditions:

```gdscript
var is_ready: bool = false  # Set to true in _ready()

# In LoginScreen:
await_until(cloud_auth.get("is_ready") == true)  # Polls the flag safely
```

This eliminates timing issues with signal-based initialization.

## 📊 Project Statistics

- **Frontend**: ~2000+ lines of GDScript (C#)
- **Backend**: ~1500+ lines of Go code
- **Database**: SQLite with 5+ tables for users, friends, messages, etc.
- **Docker**: Multi-stage build for optimized image size
- **Documentation**: 40+ guides covering all subsystems

## 🔄 Development Branches

- `main` - Production-ready releases
- `development` - Active development branch
- `dockernizer` - Docker integration and improvements

## 📞 Support

For issues or questions:

1. Check the **Troubleshooting** section above
2. Review relevant guide file (e.g., `AUTHENTICATION_GUIDE.md`)
3. Check Docker logs: `docker-compose logs -f`
4. Check Godot console for HTTP debug output

## 📄 License

[Specify your license here - MIT, Apache 2.0, GPL, etc.]

## 👥 Authors

- **Lead Developer**: [Your Name]
- **Backend**: Go/Echo framework implementation
- **Frontend**: Godot 4.4.1 C# implementation
- **Infrastructure**: Docker & Docker Compose setup

---

**Last Updated**: 2024-12-XX  
**Godot Version**: 4.4.1 Stable Mono  
**Go Version**: 1.25  
**Docker Version**: Latest
