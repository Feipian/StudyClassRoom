# Learning Classroom Backend - Go

A robust REST API backend for the Learning Classroom multiplayer game, built with Go. Handles user registration, authentication, and player data management.

## Features

- ✅ User registration and authentication
- ✅ JWT-based token authentication
- ✅ Password hashing with bcrypt
- ✅ SQLite database (production-ready SQLite or PostgreSQL)
- ✅ RESTful API endpoints
- ✅ User profile management
- ✅ Leaderboard system
- ✅ CORS support for cross-origin requests

## Project Structure

```
learningClassRoomBackend-Go/
├── cmd/
│   └── server/          # Main application entry point
├── internal/
│   ├── api/            # HTTP handlers and routes
│   ├── auth/           # Authentication logic
│   ├── database/       # Database initialization and helpers
│   └── models/         # Data models
├── pkg/
│   └── middleware/     # HTTP middleware (JWT, CORS, etc.)
├── config/             # Configuration files
├── migrations/         # Database migrations
├── .env.example        # Environment variables template
├── go.mod              # Go module definition
├── go.sum              # Go dependencies
└── README.md           # This file
```

## Prerequisites

- Go 1.21 or higher
- SQLite 3.x (included in most systems)
- Optional: PostgreSQL (for production)

## Installation

### 1. Clone and Setup

```bash
cd learningClassRoomBackend-Go
go mod download
go mod tidy
```

### 2. Create Environment File

Copy `.env.example` to `.env`:

```bash
cp .env.example .env
```

Edit `.env` with your settings:

```env
PORT=8080
DB_PATH=./classroom.db
JWT_SECRET=your-super-secret-jwt-key-change-this
JWT_EXPIRY=24h
LOG_LEVEL=debug
```

### 3. Run the Server

```bash
go run ./cmd/server/main.go
```

The server will start on `http://localhost:8080`

## API Endpoints

### Authentication

- `POST /api/auth/register` - Register a new user
- `POST /api/auth/login` - Login and get JWT token
- `POST /api/auth/refresh` - Refresh JWT token

### Users

- `GET /api/users/:id` - Get user profile
- `PUT /api/users/:id` - Update user profile
- `DELETE /api/users/:id` - Delete user account

### Leaderboard

- `GET /api/leaderboard` - Get top players
- `GET /api/leaderboard?limit=50` - Get custom number of players

### Stats

- `POST /api/users/:id/stats` - Update user statistics
- `GET /api/users/:id/stats` - Get user statistics

## Example API Usage

### Register User

```bash
curl -X POST http://localhost:8080/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "player123",
    "password": "secure_password",
    "email": "player@example.com"
  }'
```

Response:
```json
{
  "id": "uuid-string",
  "username": "player123",
  "email": "player@example.com",
  "created_at": "2026-02-25T10:00:00Z"
}
```

### Login

```bash
curl -X POST http://localhost:8080/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "player123",
    "password": "secure_password"
  }'
```

Response:
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "user": {
    "id": "uuid-string",
    "username": "player123",
    "email": "player@example.com"
  }
}
```

### Get User Profile (with JWT)

```bash
curl -X GET http://localhost:8080/api/users/uuid-string \
  -H "Authorization: Bearer eyJhbGciOiJIUzI1NiIs..."
```

## Building for Production

```bash
# Build binary
go build -o classroom-server ./cmd/server/main.go

# Run
./classroom-server
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `PORT` | Server port | 8080 |
| `DB_PATH` | SQLite database path | ./classroom.db |
| `JWT_SECRET` | JWT signing secret | (required) |
| `JWT_EXPIRY` | JWT token expiry time | 24h |
| `LOG_LEVEL` | Logging level (debug/info/warn/error) | info |
| `CORS_ORIGINS` | CORS allowed origins | http://localhost:* |

## Integration with Godot Client

In your Godot game (`LoginScreen.gd`), modify the authentication to use this backend:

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
	http.request(url, [], HTTPClient.METHOD_POST, JSON.stringify(data))
	
	var response = await http.request_completed
	var body = response[3].get_string_from_utf8()
	var json = JSON.new()
	json.parse(body)
	
	if response[1] == 200:  # Success
		return true
	return false

func login_user(username: String, password: String) -> bool:
	var url = BACKEND_URL + "/auth/login"
	var data = {
		"username": username,
		"password": password
	}
	
	var http = HTTPRequest.new()
	add_child(http)
	http.request(url, [], HTTPClient.METHOD_POST, JSON.stringify(data))
	
	var response = await http.request_completed
	var body = response[3].get_string_from_utf8()
	var json = JSON.new()
	json.parse(body)
	
	if response[1] == 200:
		var token = json.data["token"]
		# Store token for authenticated requests
		return true
	return false
```

## Database Schema

### Users Table

```sql
CREATE TABLE users (
  id TEXT PRIMARY KEY,
  username TEXT UNIQUE NOT NULL,
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  points INTEGER DEFAULT 0,
  sessions INTEGER DEFAULT 0,
  study_streak INTEGER DEFAULT 0,
  last_played DATETIME,
  joined_date DATETIME DEFAULT CURRENT_TIMESTAMP,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

## Development

### Running Tests

```bash
go test ./...
```

### Formatting Code

```bash
go fmt ./...
```

### Linting

```bash
go vet ./...
golangci-lint run
```

## Security Considerations

- ✅ Passwords are hashed with bcrypt (not stored in plaintext)
- ✅ JWT tokens for stateless authentication
- ✅ CORS properly configured
- ✅ Input validation on all endpoints
- ✅ SQL injection protection via GORM ORM
- ⚠️ Always use HTTPS in production
- ⚠️ Change JWT_SECRET in production
- ⚠️ Use strong, random JWT_SECRET (minimum 32 characters)

## Troubleshooting

### Port Already in Use

```bash
# Change PORT in .env file
PORT=8081
```

### Database Locked

SQLite has limitations with concurrent writes. For production, consider PostgreSQL:

Update `go.mod` and use PostgreSQL driver instead.

### CORS Issues

Update `CORS_ORIGINS` in your `.env`:

```env
CORS_ORIGINS=http://localhost:4200,http://localhost:3000
```

## License

MIT

## Support

For issues or questions, please create an issue in the repository.
