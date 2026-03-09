## Quick Start Guide

### 1. Prerequisites
- Go 1.21+ installed
- Port 8080 available

### 2. Build the Server
```bash
cd learningClassRoomBackend-Go
go mod tidy
go build -o classroom-server.exe ./cmd/server/main.go
```

### 3. Configure Environment
```bash
cp .env.example .env
```

Edit `.env` with your settings (optional - defaults work for local development):
```env
PORT=8080
DB_PATH=./classroom.db
JWT_SECRET=your-super-secret-jwt-key-change-this-in-production
JWT_EXPIRY=24h
```

### 4. Run the Server
```bash
.\classroom-server.exe
```

Server will start on `http://localhost:8080`

### 5. Test the API

#### Register a User
```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testplayer",
    "password": "password123",
    "email": "test@example.com"
  }'
```

Expected Response:
```json
{
  "message": "User registered successfully",
  "user": {
    "id": "uuid-string",
    "username": "testplayer",
    "email": "test@example.com",
    "created_at": "2026-02-25T22:36:00Z"
  }
}
```

#### Login
```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testplayer",
    "password": "password123"
  }'
```

Expected Response:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "id": "uuid-string",
    "username": "testplayer",
    "email": "test@example.com",
    "points": 0,
    "sessions": 0
  }
}
```

#### Get Leaderboard
```bash
curl http://localhost:8080/api/leaderboard?limit=10
```

#### Update User Stats
```bash
curl -X POST http://localhost:8080/api/users/{user-id}/stats \
  -H "Content-Type: application/json" \
  -d '{
    "points": 100,
    "sessions": 1,
    "study_streak": 1,
    "perfect_focus_sessions": 1
  }'
```

### 6. Available Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| POST | `/api/auth/register` | Register new user |
| POST | `/api/auth/login` | Login user |
| GET | `/api/users/:id` | Get user profile |
| PUT | `/api/users/:id` | Update user profile |
| DELETE | `/api/users/:id` | Delete user |
| GET | `/api/leaderboard` | Get top players |
| POST | `/api/users/:id/stats` | Update user stats |
| GET | `/api/users/:id/stats` | Get user stats |

### 7. Connect from Godot Game

Update your Godot client (LoginScreen.gd):

```gdscript
const BACKEND_URL = "http://localhost:8080/api"

func register_user(username: String, password: String, email: String) -> bool:
	var url = BACKEND_URL + "/auth/register"
	var data = {
		"username": username,
		"password": password,
		"email": email
	}
	
	var http = HTTPRequest.new()
	add_child(http)
	var response = await http.request_completed
	
	if response[1] == 201:  # Created
		var body = response[3].get_string_from_utf8()
		var json = JSON.new()
		json.parse(body)
		print("✅ Registration successful!")
		return true
	return false
```

### Troubleshooting

**Port already in use:**
```bash
# Change PORT in .env
PORT=8081
```

**Database locked:**
The pure Go SQLite is single-writer, so concurrent writes may cause issues. For production, migrate to PostgreSQL.

**Cannot build:**
Ensure Go 1.21+ is installed:
```bash
go version
```

### Production Deployment

For production, follow these steps:

1. Set strong JWT_SECRET (minimum 32 characters)
2. Change DATABASE to PostgreSQL (update driver in code)
3. Use environment-specific .env files
4. Enable HTTPS (add reverse proxy like Nginx)
5. Set proper CORS_ORIGINS (don't use "*")
6. Run behind a load balancer

See README.md for more details.
