# StudyClassRoom — Multiplayer Game User Data Storage

This project demonstrates how to store and manage user data for a multiplayer game using **Node.js**, **Express**, and **JSON file-based persistence**.

## Features

- **User management** — create, read, update, and delete player profiles (username, score, level)
- **Room management** — create game rooms, join/leave rooms, automatic status tracking (`waiting` → `playing`)
- **REST API** — all operations exposed via simple HTTP endpoints
- **Persistent storage** — data is stored in JSON files under the `data/` directory

## Project Structure

```
src/
  database.js       # JSON file read/write helpers
  server.js         # Express application entry point
  models/
    user.js         # User CRUD model
    room.js         # Room (multiplayer session) model
  routes/
    users.js        # /users REST routes
    rooms.js        # /rooms REST routes
  utils/
    uuid.js         # UUID helper
tests/
  models.test.js    # Unit tests for User and Room models
```

## Getting Started

```bash
npm install
npm start          # start server on port 3000 (override with PORT env var)
npm test           # run unit tests
```

## API Reference

### Users

| Method | Path          | Description               | Body                                  |
|--------|---------------|---------------------------|---------------------------------------|
| GET    | /users        | List all users            | —                                     |
| GET    | /users/:id    | Get user by ID            | —                                     |
| POST   | /users        | Create a user             | `{ "username": "alice" }`             |
| PATCH  | /users/:id    | Update score/level        | `{ "score": 100, "level": 3 }`        |
| DELETE | /users/:id    | Delete a user             | —                                     |

### Rooms

| Method | Path               | Description                    | Body                         |
|--------|--------------------|--------------------------------|------------------------------|
| GET    | /rooms             | List all rooms                 | —                            |
| GET    | /rooms/:id         | Get room by ID                 | —                            |
| POST   | /rooms             | Create a room                  | `{ "name": "room1", "maxPlayers": 4 }` |
| POST   | /rooms/:id/join    | Player joins a room            | `{ "userId": "<user-id>" }`  |
| POST   | /rooms/:id/leave   | Player leaves a room           | `{ "userId": "<user-id>" }`  |
| DELETE | /rooms/:id         | Delete a room                  | —                            |

## How User Data Storage Works

1. **Each resource type** (users, rooms) is stored in a separate JSON file inside `data/`.
2. **Reads** load the entire file, parse it, and return the requested record(s).
3. **Writes** load the file, modify the in-memory object, and write it back atomically.
4. The `data/` directory is created automatically on first write.
5. Set the `DATA_DIR` environment variable to override the default storage location (useful for testing).

## Example: Create a user and join a room

```bash
# Create a user
curl -s -X POST http://localhost:3000/users \
  -H 'Content-Type: application/json' \
  -d '{"username":"alice"}' | jq .

# Create a room
curl -s -X POST http://localhost:3000/rooms \
  -H 'Content-Type: application/json' \
  -d '{"name":"Arena 1","maxPlayers":2}' | jq .

# Join the room (replace <userId> and <roomId> with actual IDs)
curl -s -X POST http://localhost:3000/rooms/<roomId>/join \
  -H 'Content-Type: application/json' \
  -d '{"userId":"<userId>"}' | jq .
```
