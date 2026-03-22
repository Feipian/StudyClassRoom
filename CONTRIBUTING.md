# Contributing to Learning Classroom

Thanks for your interest in this project. This guide explains how to set up your environment, where things live in the repo, and how to propose changes.

## Ways you can help

- **Report issues** — bugs, confusing behavior, or missing documentation (include steps to reproduce when possible).
- **Improve docs** — guides under `docs/guides/` and inline comments where something is hard to follow.
- **Submit code** — bug fixes, features, or tests (see below for workflow and expectations).

## Project overview

| Area | Location | Stack |
|------|----------|--------|
| Game client | Repo root (`scenes/`, `scripts/`) | Godot 4.4+, GDScript (C# feature flag present) |
| REST API | `learningClassRoomBackend-Go/` | Go, Echo, SQLite, JWT |
| Infra (optional) | `docker-compose.yml`, `nginx.conf` | Docker, Redis, Nginx load-balancing |

The client talks to the backend over HTTP (`HTTPRequest` in GDScript). See `docs/guides/` for integration notes.

## Development setup

### Prerequisites

- **Godot 4.4** (or compatible with `project.godot` `config/features`)
- **Go 1.21+** (see `learningClassRoomBackend-Go/go.mod` for the exact toolchain)
- **Docker** (optional) — for Redis, multi-replica backend, and Nginx as in `docker-compose.yml`

### Run the backend locally

```bash
cd learningClassRoomBackend-Go
cp .env.example .env   # edit if needed
go mod tidy
go run ./cmd/server/main.go
```

API base URL for local dev is typically `http://localhost:8080`. Godot scripts use a `BACKEND_URL` constant; align it with how you run the server (direct port or through Nginx).

### Run the full stack with Docker

From the repository root:

```bash
docker compose up --build
```

Nginx is exposed on port **80**; see `nginx.conf` for routing. Adjust client `BACKEND_URL` if you test through the proxy instead of `:8080`.

### Open the Godot project

Open `project.godot` in the Godot editor and run the main scene (or press F5). `BackendLauncher` and other autoloads are configured in `project.godot`.

## How to propose changes

1. **Fork** the repository (if you use GitHub/GitLab fork workflow) or create a **branch** from the main development branch your team uses.
2. **Keep changes focused** — one logical change per PR is easier to review than a large mixed diff.
3. **Describe the PR** — what problem it solves, how to test it, and any trade-offs.
4. **Match existing style** — naming, formatting, and patterns in the files you touch.

### Branch naming (suggestion)

Examples: `fix/login-timeout`, `feature/friends-panel`, `docs/api-quickstart`.

### Before you open a PR

- Backend: `go build ./...` and `go test ./...` from `learningClassRoomBackend-Go/` when you change Go code.
- Client: run the project in the editor and exercise the flows you changed.
- Do not commit secrets — use `.env` locally and keep `JWT_SECRET` and similar values out of version control.

## Code style

- **GDScript** — follow existing scripts under `scripts/`; keep HTTP handling consistent with `CloudAuthSystem.gd` patterns (e.g. keep `HTTPRequest` nodes referenced until the request completes).
- **Go** — run `gofmt` on changed files; follow existing package layout under `internal/` and `cmd/`.
- **Comments** — add them where behavior is non-obvious; avoid restating what the code already says.

## Documentation

- Deeper guides live in **`docs/guides/`** (quickstart, architecture, Godot integration).
- Backend API overview: `docs/guides/README.md` (Go backend section).

## Questions and coordination

Use your team’s usual channel (issue tracker, chat, or email). If something in this guide is wrong or out of date, a PR that updates **CONTRIBUTING.md** or **README.md** is welcome.

Thank you for contributing.
